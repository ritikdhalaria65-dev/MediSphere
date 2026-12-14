    encounter_id INT NOT NULL,
    diagnosis_code VARCHAR(30),
    diagnosis_description VARCHAR(255) NOT NULL,
    FOREIGN KEY (encounter_id) REFERENCES Encounter(encounter_id)
);

CREATE TABLE IF NOT EXISTS Prescription (
    prescription_id INT PRIMARY KEY,
    encounter_id INT NOT NULL,
    medicine_name VARCHAR(100) NOT NULL,
    dosage VARCHAR(80),
    duration VARCHAR(50),
    instructions VARCHAR(255),
    FOREIGN KEY (encounter_id) REFERENCES Encounter(encounter_id)
);

CREATE TABLE IF NOT EXISTS LabOrder (
    lab_order_id INT PRIMARY KEY,
    encounter_id INT NOT NULL,
    ordered_at DATETIME NOT NULL,
    order_status VARCHAR(20) NOT NULL,
    CHECK (order_status IN ('Pending', 'In Progress', 'Completed', 'Cancelled')),
    FOREIGN KEY (encounter_id) REFERENCES Encounter(encounter_id)
);

CREATE TABLE IF NOT EXISTS LabTest (
    test_id INT PRIMARY KEY,
    test_name VARCHAR(100) NOT NULL UNIQUE,
    standard_unit VARCHAR(30)
);

CREATE TABLE IF NOT EXISTS LabOrderItem (
    order_item_id INT PRIMARY KEY,
    lab_order_id INT NOT NULL,
    test_id INT NOT NULL,
    result_value VARCHAR(100),
    result_status VARCHAR(20) NOT NULL DEFAULT 'Pending',
    CHECK (result_status IN ('Pending', 'Verified', 'Rejected')),
    FOREIGN KEY (lab_order_id) REFERENCES LabOrder(lab_order_id),
    FOREIGN KEY (test_id) REFERENCES LabTest(test_id)
);

CREATE TABLE IF NOT EXISTS Invoice (
    invoice_id INT PRIMARY KEY,
    patient_id INT NOT NULL,
    encounter_id INT NULL,
    invoice_date DATETIME NOT NULL,
    invoice_status VARCHAR(20) NOT NULL,
    CHECK (invoice_status IN ('Unpaid', 'Partially Paid', 'Paid')),
    FOREIGN KEY (patient_id) REFERENCES Patient(patient_id),
    FOREIGN KEY (encounter_id) REFERENCES Encounter(encounter_id)
);

CREATE TABLE IF NOT EXISTS InvoiceItem (
    invoice_item_id INT PRIMARY KEY,
    invoice_id INT NOT NULL,
    item_description VARCHAR(150) NOT NULL,
    quantity INT NOT NULL,
    unit_price DECIMAL(10,2) NOT NULL,
    CHECK (quantity > 0),
    CHECK (unit_price >= 0),
    FOREIGN KEY (invoice_id) REFERENCES Invoice(invoice_id)
);

CREATE TABLE IF NOT EXISTS Payment (
    payment_id INT PRIMARY KEY,
    invoice_id INT NOT NULL,
    amount DECIMAL(10,2) NOT NULL,
    payment_date DATETIME NOT NULL,
    payment_method VARCHAR(30) NOT NULL,
    CHECK (amount > 0),
    FOREIGN KEY (invoice_id) REFERENCES Invoice(invoice_id)
);

CREATE TABLE IF NOT EXISTS Insurer (
    insurer_id INT PRIMARY KEY,
    insurer_name VARCHAR(120) NOT NULL UNIQUE
);

CREATE TABLE IF NOT EXISTS InsuranceClaim (
    claim_id INT PRIMARY KEY,
    invoice_id INT NOT NULL,
    insurer_id INT NOT NULL,
    claim_reference VARCHAR(80) NOT NULL UNIQUE,
    claim_status VARCHAR(20) NOT NULL,
    CHECK (claim_status IN ('Submitted', 'Approved', 'Rejected', 'Pending')),
    FOREIGN KEY (invoice_id) REFERENCES Invoice(invoice_id),
    FOREIGN KEY (insurer_id) REFERENCES Insurer(insurer_id)
);

