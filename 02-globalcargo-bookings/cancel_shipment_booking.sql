USE COMP2350_WO1TeamF;
-- =====================================================================
-- TASK 3.2: Cancel_Shipment_Booking (JB)
-- BR14. A shipment booking can only be cancelled while its status is BOOKED, it cannot be cancelled after loading or dispatch.
-- BR15. The cancelation must simultaneously free up capacity and update the invoice.
-- BR16. A shipment that has a DELIVERED or CANCELLED status cannot change its status.
-- =====================================================================

DROP PROCEDURE IF EXISTS Cancel_Shipment_Booking;
DELIMITER $$

CREATE PROCEDURE Cancel_Shipment_Booking(
	IN p_shipmentID INT
)
BEGIN 
	DECLARE v_status VARCHAR(20);
    SELECT shipmentStatus INTO v_status FROM Shipment WHERE shipmentID = p_shipmentID;
    IF v_status IN ('DELIVERED', 'CANCELLED') THEN
		SIGNAL SQLSTATE '45000'
			SET  MESSAGE_TEXT = 'BR16. A shipment that has a DELIVERED or CANCELLED status cannot change its status.';
	ELSEIF v_status <> 'BOOKED' THEN
		SIGNAL SQLSTATE '45000'
			SET MESSAGE_TEXT = 'BR14. A shipment booking can only be cancelled while its status is BOOKED.';
	END IF;
    
    UPDATE Shipment SET shipmentStatus = 'CANCELLED' WHERE shipmentID = p_shipmentID;
   
	UPDATE TransportDeparture 
    SET reservedWeightKg = reservedWeightKg - (SELECT reservedWeightKg FROM CapacityReservation
    WHERE shipmentID = p_shipmentID AND reservationStatus = 'ACTIVE'),
    reservedVolumeM3 = reservedVolumeM3 - (SELECT reservedVolumeM3 FROM CapacityReservation
    WHERE shipmentID = p_shipmentID AND reservationStatus = 'ACTIVE')
	WHERE departureID = (SELECT departureID FROM CapacityReservation -- ?
    WHERE shipmentID = p_shipmentID AND reservationStatus = 'ACTIVE');
    
    UPDATE CapacityReservation
    SET reservationStatus = 'RELEASED', releasedAt = NOW()
    WHERE shipmentID = p_shipmentID AND reservationStatus = 'ACTIVE';
    
	UPDATE Invoice SET invoiceStatus = 'REFUND_REQUIRED', adjustmentAmount = totalAmount
    WHERE shipmentID = p_shipmentID AND amountPaid > 0;
 
    UPDATE Invoice SET invoiceStatus = 'CANCELLED', adjustmentAmount = totalAmount
    WHERE shipmentID = p_shipmentID AND amountPaid = 0;
END$$
DELIMITER ;

-- ===== Task 3.3 Test Data (JB) =====
-- delete created test data to allow reruns
DELETE FROM ShipmentStatusHistory WHERE shipmentID BETWEEN 301 AND 399;
DELETE FROM Invoice WHERE shipmentID BETWEEN 301 AND 399;
DELETE FROM CapacityReservation WHERE shipmentID BETWEEN 301 AND 399;
DELETE FROM Shipment WHERE shipmentID BETWEEN 301 AND 399;
DELETE FROM TransportDeparture WHERE departureID BETWEEN 301 AND 399;

INSERT INTO TransportDeparture
(departureID, departureCode, carrierID, originPortID, destinationPortID, transportMode, departureAt,
estimatedArrivalAt, maxWeightKg, maxVolumeM3, reservedWeightKg, reservedVolumeM3, departureStatus)
VALUES
(301, 'TST-AIR-301', 1, 1, 3, 'AIR', DATE_ADD(NOW(), INTERVAL 40 DAY), DATE_ADD(NOW(), 
INTERVAL 41 DAY), 1000.000, 10.000, 150.000, 1.500, 'SCHEDULED');

INSERT INTO Shipment
(shipmentID, customerID, originPortID, destinationPortID, transportMode, selectedDepartureID, shipmentStatus)
VALUES
(301, 1, 1, 3, 'AIR', 301, 'BOOKED'),
(302, 1, 1, 3, 'AIR', 301, 'BOOKED'),
(303, 1, 1, 3, 'AIR', 301, 'LOADED'),
(304, 1, 1, 3, 'AIR', 301, 'DELIVERED');

INSERT INTO CapacityReservation
(shipmentID, departureID, reservedWeightKg, reservedVolumeM3, reservationStatus, reservedAt, releasedAt)
VALUES
(301, 301, 100.000, 1.000, 'ACTIVE', DATE_SUB(NOW(), INTERVAL 1 DAY), NULL),
(302, 301, 50.000, 0.500, 'ACTIVE', DATE_SUB(NOW(), INTERVAL 1 DAY), NULL);

INSERT INTO Invoice
(shipmentID, invoiceNumber, issuedAt, dueAt, totalAmount, adjustmentAmount, amountPaid, invoiceStatus)
VALUES
(301, 'INV-T301', DATE_SUB(NOW(), INTERVAL 1 DAY), DATE_ADD(NOW(), INTERVAL 7 DAY), 500.00, 0.00, 0.00, 'UNPAID'),
(302, 'INV-T302', DATE_SUB(NOW(), INTERVAL 1 DAY), DATE_ADD(NOW(), INTERVAL 7 DAY), 400.00, 0.00, 150.00, 'PARTIALLY_PAID');

-- ===== Task 3.3 Tests (JB) =====
-- TEST 1: BOOKED shipment, UNPAID invoice
-- Expected: success; shipment CANELLED, reservation RELEASED, departure 301 = 50 / 0.500, invoice CANCELLED, 1 history row
CALL Cancel_Shipment_Booking(301);
SELECT s.shipmentStatus, r.reservationStatus, d.reservedWeightKg, 
d.reservedVolumeM3, i.invoiceStatus, i.adjustmentAmount, i.amountPaid
FROM Shipment s
JOIN CapacityReservation r ON r.shipmentID = s.shipmentID
JOIN TransportDeparture d ON d.departureID = r.departureID
JOIN Invoice i ON i.shipmentID = s.shipmentID
WHERE s.shipmentID = 301;
SELECT * FROM ShipmentStatusHistory WHERE shipmentID = 301;

-- TEST 2: BOOKED shipment, PARTIALLY_PAID invoice
-- Expected: success; invoice REFUND_REQUIRED (amountPaid = 150.00), departure 301 = 0 / 0.000, 1 history row
CALL Cancel_Shipment_Booking(302);
SELECT s.shipmentStatus, r.reservationStatus, d.reservedWeightKg, 
d.reservedVolumeM3, i.invoiceStatus, i.adjustmentAmount, i.amountPaid
FROM Shipment s
JOIN CapacityReservation r ON r.shipmentID = s.shipmentID
JOIN TransportDeparture d ON d.departureID = r.departureID
JOIN Invoice i ON i.shipmentID = s.shipmentID
WHERE s.shipmentID = 302;
SELECT * FROM ShipmentStatusHistory WHERE shipmentID = 302;

-- TEST 3: LOADED shipment cannot be cancelled (BR14)
-- Expected: ERROR, status stays LOADED
CALL Cancel_Shipment_Booking(303);
SELECT shipmentID, shipmentStatus FROM Shipment WHERE shipmentID = 303;

-- TEST 4: DELIVERED shipment cannot be cancelled (BR16)
-- Expected: ERROR, status stays DELIVERED
CALL Cancel_Shipment_Booking(304);
SELECT shipmentID, shipmentStatus FROM Shipment WHERE shipmentID = 304;

-- TEST 5: Already CANCELLED shipment cannot be cancelled again (BR16)
-- Expected: ERROR, departure 301 stays 0 / 0.000 (not released twice), still 1 history row
CALL Cancel_Shipment_Booking(301);
SELECT reservedWeightKg, reservedVolumeM3 FROM TransportDeparture WHERE departureID = 301;
SELECT * FROM ShipmentStatusHistory WHERE shipmentID = 301;