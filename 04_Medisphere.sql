-- MEDISPHERE | PHASE 4: APPLIED STORED PROGRAMS IN MYSQL
-- Contains the 2 cursor programs, 2 stored procedures, 2 functions and 2 triggers
-- specified in the Phase 4 report.
-- IMPORTANT: Run Phase 3 first, then change to the MediSphere_Phase3 database.

USE MediSphere_Phase3;

-- PHASE 4: SUPPORT TABLES FOR STORED PROGRAMS
-- =========================================================

CREATE TABLE IF NOT EXISTS BillingReminderLog (
    log_id INT AUTO_INCREMENT PRIMARY KEY,
    invoice_id INT NOT NULL,
    patient_id INT NOT NULL,
    due_amount DECIMAL(10,2) NOT NULL,
    generated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE IF NOT EXISTS BedAuditLog (
    audit_id INT AUTO_INCREMENT PRIMARY KEY,
    bed_id INT NOT NULL,
    old_status VARCHAR(20) NOT NULL,
    new_status VARCHAR(20) NOT NULL,
    changed_by VARCHAR(80) NOT NULL,
    changed_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- =========================================================
-- PHASE 4: 2 CURSOR PROGRAMS, 2 PROCEDURES,
-- 2 FUNCTIONS AND 2 TRIGGERS
-- =========================================================

DELIMITER //

-- CURSOR PROGRAM 1:
-- Mark past scheduled appointments as No-Show and expire their slots.
CREATE PROCEDURE sp_process_daily_appointments(OUT p_updated_count INT)
BEGIN
    DECLARE v_done INT DEFAULT 0;
    DECLARE v_appt_id INT;
    DECLARE v_slot_id INT;

    DECLARE cur_missed_appts CURSOR FOR
        SELECT appointment_id, slot_id
        FROM Appointment
        WHERE status = 'Scheduled'
          AND appointment_at < NOW();

    DECLARE CONTINUE HANDLER FOR NOT FOUND SET v_done = 1;

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        SET p_updated_count = -1;
        RESIGNAL;
    END;

    SET p_updated_count = 0;
    START TRANSACTION;
    OPEN cur_missed_appts;

    read_loop: LOOP
        FETCH cur_missed_appts INTO v_appt_id, v_slot_id;

        IF v_done = 1 THEN
            LEAVE read_loop;
        END IF;

        UPDATE Appointment
        SET status = 'No-Show'
        WHERE appointment_id = v_appt_id;

        IF v_slot_id IS NOT NULL THEN
            UPDATE DoctorSlot
            SET slot_status = 'Expired'
            WHERE slot_id = v_slot_id;
        END IF;

        SET p_updated_count = p_updated_count + 1;
    END LOOP;

    CLOSE cur_missed_appts;
    COMMIT;
END//

-- CURSOR PROGRAM 2:
-- Scan unpaid invoices and create reminders for outstanding balances.
CREATE PROCEDURE sp_generate_pending_invoice_summary()
BEGIN
    DECLARE v_done INT DEFAULT 0;
    DECLARE v_invoice_id INT;
    DECLARE v_patient_id INT;
    DECLARE v_billed DECIMAL(10,2);
    DECLARE v_paid DECIMAL(10,2);
    DECLARE v_balance DECIMAL(10,2);
