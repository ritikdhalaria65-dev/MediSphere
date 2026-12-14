(6001, 1001, 501, 9001, '2026-12-20 11:15:00', 'Routine consultation'),
(6002, 1002, 502, 9002, '2026-12-21 12:15:00', 'Orthopedic consultation');

INSERT INTO Diagnosis VALUES
(1, 6001, 'CARD-01', 'Routine cardiac assessment'),
(2, 6002, 'ORTH-01', 'Joint pain assessment');

INSERT INTO Prescription VALUES
(1, 6001, 'Example Medicine A', 'As prescribed', '5 days', 'Follow physician instructions');

INSERT INTO LabOrder VALUES
(5001, 6001, '2026-12-20 11:30:00', 'Pending');

INSERT INTO LabTest VALUES
(1, 'Complete Blood Count', 'cells/uL'),
(2, 'Blood Glucose', 'mg/dL');

INSERT INTO LabOrderItem VALUES
(5101, 5001, 1, NULL, 'Pending'),
(5102, 5001, 2, NULL, 'Pending');

INSERT INTO Invoice VALUES
(4001, 1001, 6001, '2026-12-20 12:00:00', 'Partially Paid'),
(4002, 1002, 6002, '2026-12-21 13:00:00', 'Paid'),
(4003, 1002, NULL, '2026-12-22 09:00:00', 'Unpaid');

INSERT INTO InvoiceItem VALUES
(4101, 4001, 'Consultation', 1, 1500.00),
(4102, 4001, 'Diagnostic Test', 1, 1000.00),
(4201, 4002, 'Consultation', 1, 1200.00),
(4301, 4003, 'Room Charges', 2, 1700.25);

INSERT INTO Payment VALUES
(8001, 4001, 1250.00, '2026-12-20 12:30:00', 'Card'),
(8002, 4002, 1200.00, '2026-12-21 13:30:00', 'UPI');

INSERT INTO Insurer VALUES
(1, 'HealthSecure Insurance');

INSERT INTO InsuranceClaim VALUES
(90001, 4001, 1, 'HS-CLM-4001', 'Submitted');

-- =========================================================
-- PHASE 1 & 3: BASIC SQL / JOIN / REPORTING QUERIES
-- Run these SELECT statements whenever required.
-- =========================================================

-- 1. View all patients
SELECT * FROM Patient;

-- 2. Upcoming scheduled appointments with patient, doctor and department
SELECT a.appointment_id, p.full_name AS patient_name,
       d.doctor_name, dep.department_name,
       a.appointment_at, a.status
FROM Appointment a
JOIN Patient p ON p.patient_id = a.patient_id
JOIN Doctor d ON d.doctor_id = a.doctor_id
JOIN Department dep ON dep.department_id = d.department_id
WHERE a.status = 'Scheduled'
ORDER BY a.appointment_at;

-- 3. Count appointments by department
SELECT dep.department_name, COUNT(*) AS appointment_count
FROM Appointment a
JOIN Doctor d ON d.doctor_id = a.doctor_id
JOIN Department dep ON dep.department_id = d.department_id
GROUP BY dep.department_name;

-- 4. Bed occupancy report
SELECT r.room_number, r.room_type, b.bed_number, b.bed_status
FROM Bed b
JOIN Room r ON r.room_id = b.room_id
ORDER BY r.room_number, b.bed_number;

-- 5. Pending laboratory work
SELECT lo.lab_order_id, p.full_name, lt.test_name,
       loi.result_value, loi.result_status
FROM LabOrder lo
JOIN Encounter e ON e.encounter_id = lo.encounter_id
JOIN Patient p ON p.patient_id = e.patient_id
JOIN LabOrderItem loi ON loi.lab_order_id = lo.lab_order_id
JOIN LabTest lt ON lt.test_id = loi.test_id
WHERE loi.result_status = 'Pending';

-- 6. Outstanding invoice balance
SELECT i.invoice_id,
       COALESCE(SUM(ii.quantity * ii.unit_price), 0) AS invoice_total,
       COALESCE((SELECT SUM(p.amount)
                 FROM Payment p
                 WHERE p.invoice_id = i.invoice_id), 0) AS paid_amount,
       COALESCE(SUM(ii.quantity * ii.unit_price), 0)
       - COALESCE((SELECT SUM(p.amount)
                   FROM Payment p
                   WHERE p.invoice_id = i.invoice_id), 0) AS balance
FROM Invoice i
LEFT JOIN InvoiceItem ii ON ii.invoice_id = i.invoice_id
GROUP BY i.invoice_id;

