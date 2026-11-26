/* ============================================================
   TASK C: SQL QUERIES
   ============================================================

   Write one SQL query for each question in Task C (I to VI).
   Enter your answers in the dedicated sections below.

   
*/

-- ------------------------------------------------------------
-- Query I
-- ------------------------------------------------------------

SELECT *
FROM Patient p
WHERE p.patientAddress LIKE '%Street%' OR p.patientAddress LIKE '%St%'
ORDER BY p.patientName ASC;

-- ------------------------------------------------------------
-- Query II
-- ------------------------------------------------------------

SELECT p.patientID, p.patientName, COUNT(a.appointmentID) AS appointmentCount
FROM Patient p
	LEFT JOIN Appointment a ON a.patientID = p.patientID
GROUP BY p.patientID, p.patientName
ORDER BY appointmentCount DESC, p.patientID ASC;

-- ------------------------------------------------------------
-- Query III
-- ------------------------------------------------------------

SELECT a.appointmentID,
a.appointmentDate,
a.appointmentTime,
a.appointmentStatus,
p.patientName,
s.staffName,
COALESCE(pb.totalBilled, 0.00) AS totalBilledForPatient
FROM Appointment a
JOIN Patient p ON p.patientID  = a.patientID
JOIN Staff s ON s.staffID = a.staffID
LEFT JOIN (SELECT i.patientID, SUM(ii.quantity * ii.unitPrice) AS totalBilled
FROM Invoice i
JOIN InvoiceItem ii ON ii.invoiceID = i.invoiceID
GROUP BY i.patientID) pb
ON pb.patientID = a.patientID
ORDER BY a.appointmentDate ASC, a.appointmentID ASC;

-- ------------------------------------------------------------
-- Query IV
-- ------------------------------------------------------------

SELECT i.invoiceID, i.invoiceDate, i.invoiceStatus, p.patientName,
COALESCE(it.invoiceTotal, 0.00) as invoiceTotal,
COALESCE(pd.paidToDate, 0.00) as paidToDate,
COALESCE(it.invoiceTotal, 0.00) - COALESCE(pd.paidToDate, 0.00) AS amountOutstanding
FROM Invoice i JOIN Patient p ON p.patientID = i.patientID
LEFT JOIN (SELECT ii.invoiceID, SUM(ii.quantity * ii.unitPrice) AS invoiceTotal
FROM InvoiceItem ii
GROUP BY ii.invoiceID) it -- it = invoiceTotal
ON it.invoiceID = i.invoiceID
LEFT JOIN (select pis.invoiceID, SUM(pis.splitAmount) as paidToDate
FROM PaymentInvoiceSplit pis
GROUP BY pis.invoiceID) pd
ON pd.invoiceID = i.invoiceID
ORDER BY amountOutstanding DESC;

-- ------------------------------------------------------------
-- Query V (Distinction)
-- ------------------------------------------------------------

SELECT s.staffID, s.staffName,
MIN(daily.appointmentDate) AS busiestDate,
MAX(daily.appointmentCount) AS appointmentsOnThatDate
FROM Staff s
JOIN (SELECT a.staffID, a.appointmentDate, 
COUNT(*) AS appointmentCount
FROM Appointment a
GROUP BY a.staffID, a.appointmentDate) daily
ON daily.staffID = s.staffID
JOIN (SELECT busiest.staffID,
MAX(busiest.appointmentCount) AS maxCount
FROM (SELECT a.staffID, a.appointmentDate,
COUNT(*) AS appointmentCount
FROM Appointment a
GROUP BY a.staffID, a.appointmentDate) busiest
GROUP BY busiest.staffID) peak
ON peak.staffID = daily.staffID
AND peak.maxCount = daily.appointmentCount
GROUP BY s.staffID, s.staffName
ORDER BY appointmentsOnThatDate DESC, s.staffID ASC;

-- ------------------------------------------------------------
-- Query VI (High Distinction)
-- ------------------------------------------------------------

SELECT pay.paymentID,
pay.paymentDate,
pay.paymentTime,
pay.method,
pay.externalRef,
pay.paymentAmount,
COALESCE(sp.totalAllocated, 0.00) AS totalAllocated,
pay.paymentAmount - COALESCE(sp.totalAllocated, 0.00) AS difference
FROM Payment pay
LEFT JOIN (SELECT pis.paymentID, SUM(pis.splitAmount) AS totalAllocated
FROM PaymentInvoiceSplit pis
GROUP BY pis.paymentID) sp -- sum payment
ON sp.paymentID = pay.paymentID
WHERE pay.paymentAmount <> COALESCE(sp.totalAllocated, 0.00)
ORDER BY ABS(pay.paymentAmount - COALESCE(sp.totalAllocated, 0.00)) DESC;

/* =========================
   END OF TEMPLATE
   ========================= */