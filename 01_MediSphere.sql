-- MEDISPHERE | PHASE 1: CASE STUDY SQL EXAMPLES
-- Based on Phase 1 report, Section 5: SQL Implementation Examples.
-- This phase demonstrates the basic Patient, Department, Doctor and Appointment
-- tables, sample records, and retrieval queries.
-- Run this in a fresh MySQL 8.0+ schema.

CREATE DATABASE IF NOT EXISTS MediSphere_Phase1;
USE MediSphere_Phase1;

CREATE TABLE Patient (
    patient_id INT PRIMARY KEY,
    full_name VARCHAR(100) NOT NULL,
    date_of_birth DATE,
    phone VARCHAR(20) UNIQUE,
    email VARCHAR(120),
    address VARCHAR(250)
);

CREATE TABLE Department (
    department_id INT PRIMARY KEY,
    department_name VARCHAR(80) NOT NULL UNIQUE
);

CREATE TABLE Doctor (
    doctor_id INT PRIMARY KEY,
    department_id INT NOT NULL,
    doctor_name VARCHAR(100) NOT NULL,
    specialization VARCHAR(80),
    FOREIGN KEY (department_id) REFERENCES Department(department_id)
);

CREATE TABLE Appointment (
    appointment_id INT PRIMARY KEY,
    patient_id INT NOT NULL,
    doctor_id INT NOT NULL,
    appointment_at TIMESTAMP NOT NULL,
    status VARCHAR(20) NOT NULL,
    CHECK (status IN ('Scheduled', 'Completed', 'Cancelled', 'No-Show')),
    FOREIGN KEY (patient_id) REFERENCES Patient(patient_id),
    FOREIGN KEY (doctor_id) REFERENCES Doctor(doctor_id)
);

-- Sample records from the Phase 1 report
INSERT INTO Department VALUES (10, 'Cardiology');

INSERT INTO Patient
    (patient_id, full_name, date_of_birth, phone)
VALUES
    (1001, 'Aarav Sharma', '2002-04-12', '9876500001');

INSERT INTO Doctor
    (doctor_id, department_id, doctor_name, specialization)
VALUES
    (501, 10, 'Dr. Meera Kapoor', 'Cardiology');

INSERT INTO Appointment
    (appointment_id, patient_id, doctor_id, appointment_at, status)
VALUES
    (9001, 1001, 501, '2026-11-02 10:30:00', 'Scheduled');

-- Upcoming appointments with patient and doctor names
SELECT a.appointment_id, p.full_name, d.doctor_name,
       a.appointment_at, a.status
FROM Appointment a
JOIN Patient p ON p.patient_id = a.patient_id
JOIN Doctor d ON d.doctor_id = a.doctor_id
WHERE a.appointment_at >= CURRENT_TIMESTAMP
  AND a.status = 'Scheduled'
ORDER BY a.appointment_at;

-- Count appointments by department
SELECT dep.department_name, COUNT(*) AS appointment_count
FROM Appointment a
JOIN Doctor d ON d.doctor_id = a.doctor_id
JOIN Department dep ON dep.department_id = d.department_id
GROUP BY dep.department_name;
