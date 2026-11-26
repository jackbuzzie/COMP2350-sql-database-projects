CREATE SCHEMA IF NOT EXISTS `clinic_db`;
USE `clinic_db`;

/* ============================================================
   TASK B: CREATE TABLE STATEMENTS (MySQL) and SAMPLE DATA
   ============================================================ */


DROP TABLE IF EXISTS PaymentInvoiceSplit;
DROP TABLE IF EXISTS InvoiceItem;
DROP TABLE IF EXISTS Invoice;
DROP TABLE IF EXISTS Payment;
DROP TABLE IF EXISTS Appointment;
DROP TABLE IF EXISTS Patient;
DROP TABLE IF EXISTS Staff;

-- STAFF
CREATE TABLE Staff (
	staffID INT(11) NOT NULL,
    staffName VARCHAR(120) NOT NULL,
    staffRole VARCHAR(80) NOT NULL,
    PRIMARY KEY (staffID)
);

-- PATIENT
CREATE TABLE Patient (
	patientID INT(11) NOT NULL,
	patientName VARCHAR(120) NOT NULL,
	patientPhone VARCHAR(30) NULL,
	patientAddress VARCHAR(255) NOT NULL,
    PRIMARY KEY (patientID),
	CONSTRAINT chk_Patient_patientID CHECK (patientID > 0)
);

-- APPOINTMENT
CREATE TABLE Appointment (
	appointmentID INT(11) NOT NULL,
	patientID INT(11) NOT NULL,
    staffID INT(11) NOT NULL,
    appointmentDate DATE NOT NULL,
    appointmentTime TIME NOT NULL,
    appointmentStatus VARCHAR(30) NOT NULL,
    PRIMARY KEY (appointmentID),
    FOREIGN KEY (patientID) REFERENCES Patient (patientID),
    FOREIGN KEY (staffID) REFERENCES Staff (staffID),
	CONSTRAINT chk_Appointment_appointmentID CHECK (appointmentID > 0)
);

-- PAYMENT
CREATE TABLE Payment (
	paymentID INT(11) NOT NULL,
    paymentAmount DECIMAL(10, 2) NOT NULL,
    paymentDate DATE NOT NULL,
    paymentTime TIME NOT NULL,
    method VARCHAR(40) NOT NULL,
    externalRef VARCHAR(80) NULL,
    PRIMARY KEY (paymentID),
	CONSTRAINT chk_Payment_paymentID CHECK (paymentID > 0),
	CONSTRAINT chk_Payment_amount CHECK (paymentAmount > 0)
);

-- INVOICE
CREATE TABLE Invoice (
	invoiceID INT(11) NOT NULL,
    patientID INT(11) NOT NULL,
    invoiceDate DATE NOT NULL,
    invoiceStatus VARCHAR(30) NOT NULL,
    PRIMARY KEY (invoiceID),
    FOREIGN KEY (patientID) REFERENCES Patient (patientID),
	CONSTRAINT chk_Invoice_invoiceID CHECK (invoiceID > 0)
);

-- INVOICE ITEM
CREATE TABLE InvoiceItem(
	invoiceID INT(11) NOT NULL,
    itemSeqNo INT(11) NOT NULL,
    itemDescription VARCHAR(255) NOT NULL,
    quantity INT(11) NOT NULL,
    unitPrice DECIMAL(10, 2) NOT NULL,
    PRIMARY KEY (invoiceID, itemSeqNo),
    FOREIGN KEY (invoiceID) REFERENCES Invoice (invoiceID),
	CONSTRAINT chk_InvoiceItem_seqNo CHECK (itemSeqNo > 0),
    CONSTRAINT chk_InvoiceItem_quantity CHECK (quantity > 0),
    CONSTRAINT chk_InvoiceItem_unitPrice CHECK (unitPrice >= 0)
);

-- PAYMENT INVOICE SPLIT
CREATE TABLE PaymentInvoiceSplit (
	paymentID INT(11) NOT NULL,
    invoiceID INT(11) NOT NULL,
    splitAmount DECIMAL(10, 2) NOT NULL,
    PRIMARY KEY (paymentID, invoiceID),
    FOREIGN KEY (paymentID) REFERENCES Payment (paymentID),
    FOREIGN KEY (invoiceID) REFERENCES Invoice (invoiceID),
	CONSTRAINT chk_PaymentInvoiceSplit_amount CHECK (splitAmount > 0)
);

INSERT INTO Staff (staffID, staffName, staffRole) VALUES
(1, 'Minerva McGonagall', 'Physiotherapist'),
(2, 'Albus Dumbledore', 'Psychologist'),
(3, 'Severus Snape', 'Occupational Therapist');

INSERT INTO Patient (patientID, patientName, patientPhone, patientAddress) VALUES
(1, 'Hannah Abbott', '0412 345 678', '14 Kings Cross Street, North Ryde NSW 2113'),
(2, 'Neville Longbottom', NULL, '9 Kings Cross St, Marsfield NSW 2122'),
(3, 'Draco Malfoy', '0400 111 222', '3 Diagon Alley, Epping NSW 2121'),
(4, 'Hermione Granger', '0456 789 101', '22 Hillcrest Avenue, Chatswood NSW 2067');

INSERT INTO Appointment
(appointmentID, patientID, staffID, appointmentDate, appointmentTime, appointmentStatus) VALUES
(1, 1, 1, '2026-08-03', '09:00:00', 'Completed'),
(2, 2, 1, '2026-08-03', '10:00:00', 'Completed'),
(3, 1, 1, '2026-08-05', '09:00:00', 'Completed'),
(4, 3, 1, '2026-08-05', '11:00:00', 'Cancelled'),
(5, 1, 1, '2026-08-10', '14:00:00', 'Scheduled'),
(6, 2, 2, '2026-08-04', '09:30:00', 'Completed'),
(7, 3, 2, '2026-08-04', '13:00:00', 'Completed'),
(8, 2, 2, '2026-08-06', '15:00:00', 'Scheduled');

INSERT INTO Invoice (invoiceID, patientID, invoiceDate, invoiceStatus) VALUES
(1, 1, '2026-08-03', 'Paid'),
(2, 1, '2026-08-05', 'Partially Paid'),
(3, 2, '2026-08-04', 'Partially Paid'),
(4, 2, '2026-08-06', 'Issued');

INSERT INTO InvoiceItem (invoiceID, itemSeqNo, itemDescription, quantity, unitPrice) VALUES
(1, 1, 'Initial physiotherapy consultation', 1, 120.00),
(1, 2, 'Exercise resistance band', 2, 15.00),
(2, 1, 'Follow-up physiotherapy session', 1, 95.00),
(2, 2, 'Dry needling add-on', 1, 45.00),
(3, 1, 'Psychology initial assessment', 1, 220.00),
(4, 1, 'Psychology follow-up session', 1, 180.00);

INSERT INTO Payment
(paymentID, paymentAmount, paymentDate, paymentTime, method, externalRef) VALUES
(1, 150.00, '2026-08-04', '09:15:00', 'Card', 'TXN-88421'),
(2, 100.00, '2026-08-07', '11:00:00', 'Bank Transfer', 'TXN-88510'),
(3,  90.00, '2026-08-08', '16:45:00', 'Insurance', 'CLM-77310'),
(4,  60.00, '2026-08-09', '10:30:00', 'Cash', NULL),
(5,  30.00, '2026-08-11', '13:20:00', 'Card', 'TXN-88677');

INSERT INTO PaymentInvoiceSplit (paymentID, invoiceID, splitAmount) VALUES
(1, 1, 150.00),
(2, 2,  60.00),
(2, 3,  40.00),
(3, 2,  50.00),
(5, 3,  45.00);

/* =========================
   END OF TEMPLATE
   ========================= */