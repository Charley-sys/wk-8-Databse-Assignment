-- Nextgen_clinic_system.sql
-- Complete schema for "NextGen Clinic" Booking & Equipment Management
-- MySQL compatible (uses InnoDB and utf8mb4)

-- Drop database if exists (safe for re-run during development)
DROP DATABASE IF EXISTS nextgen_clinic;
CREATE DATABASE nextgen_clinic CHARACTER SET = 'utf8mb4' COLLATE = 'utf8mb4_unicode_ci';
USE nextgen_clinic;

-- -----------------------------------------------------
-- Patients (client) table
-- -----------------------------------------------------
CREATE TABLE patients (
    patient_id INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    first_name VARCHAR(100) NOT NULL,
    last_name VARCHAR(100) NOT NULL,
    date_of_birth DATE,
    gender ENUM('Male','Female','Other') DEFAULT 'Other',
    phone VARCHAR(30),
    email VARCHAR(255),
    national_id VARCHAR(50),
    address TEXT,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    UNIQUE (email),
    UNIQUE (national_id)
) ENGINE=InnoDB;

-- -----------------------------------------------------
-- Departments (e.g., Laboratory, Radiology, Outpatient)
-- -----------------------------------------------------
CREATE TABLE departments (
    department_id INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    name VARCHAR(100) NOT NULL UNIQUE,
    description TEXT
) ENGINE=InnoDB;

-- -----------------------------------------------------
-- Doctors
-- -----------------------------------------------------
CREATE TABLE doctors (
    doctor_id INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    first_name VARCHAR(100) NOT NULL,
    last_name VARCHAR(100) NOT NULL,
    phone VARCHAR(30),
    email VARCHAR(255),
    department_id INT UNSIGNED,
    employee_number VARCHAR(50) NOT NULL UNIQUE,
    hired_date DATE,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    FOREIGN KEY (department_id) REFERENCES departments(department_id)
        ON DELETE SET NULL ON UPDATE CASCADE
) ENGINE=InnoDB;

-- -----------------------------------------------------
-- Specialties and many-to-many relationship: doctor_specialties
-- (One doctor can have many specialties; a specialty can belong to many doctors)
-- -----------------------------------------------------
CREATE TABLE specialties (
    specialty_id INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    name VARCHAR(100) NOT NULL UNIQUE,
    description TEXT
) ENGINE=InnoDB;

CREATE TABLE doctor_specialties (
    doctor_id INT UNSIGNED NOT NULL,
    specialty_id INT UNSIGNED NOT NULL,
    PRIMARY KEY (doctor_id, specialty_id),
    FOREIGN KEY (doctor_id) REFERENCES doctors(doctor_id)
        ON DELETE CASCADE ON UPDATE CASCADE,
    FOREIGN KEY (specialty_id) REFERENCES specialties(specialty_id)
        ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB;

-- -----------------------------------------------------
-- Rooms (one department has many rooms; one-to-many)
-- -----------------------------------------------------
CREATE TABLE rooms (
    room_id INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    department_id INT UNSIGNED NOT NULL,
    room_number VARCHAR(50) NOT NULL,
    floor VARCHAR(50),
    notes TEXT,
    UNIQUE (department_id, room_number),
    FOREIGN KEY (department_id) REFERENCES departments(department_id)
        ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB;

-- -----------------------------------------------------
-- Services (consultation types, lab tests, scans, etc.)
-- -----------------------------------------------------
CREATE TABLE services (
    service_id INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    code VARCHAR(50) NOT NULL UNIQUE,
    name VARCHAR(150) NOT NULL,
    description TEXT,
    price DECIMAL(10,2) DEFAULT 0.00,
    duration_minutes SMALLINT DEFAULT 0 -- expected duration
) ENGINE=InnoDB;

-- -----------------------------------------------------
-- Appointments
-- - Many-to-one: appointment -> patient
-- - Many-to-one: appointment -> doctor
-- - One appointment can include multiple services (many-to-many via appointment_services)
-- -----------------------------------------------------
CREATE TABLE appointments (
    appointment_id INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    appointment_no VARCHAR(50) NOT NULL UNIQUE,
    patient_id INT UNSIGNED NOT NULL,
    doctor_id INT UNSIGNED NULL,
    room_id INT UNSIGNED NULL,
    scheduled_at DATETIME NOT NULL,
    duration_minutes SMALLINT,
    status ENUM('Scheduled','Checked-in','In Progress','Completed','Cancelled') DEFAULT 'Scheduled',
    reason TEXT,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    FOREIGN KEY (patient_id) REFERENCES patients(patient_id)
        ON DELETE RESTRICT ON UPDATE CASCADE,
    FOREIGN KEY (doctor_id) REFERENCES doctors(doctor_id)
        ON DELETE SET NULL ON UPDATE CASCADE,
    FOREIGN KEY (room_id) REFERENCES rooms(room_id)
        ON DELETE SET NULL ON UPDATE CASCADE
) ENGINE=InnoDB;

-- Appointment <-> Services (many-to-many)
CREATE TABLE appointment_services (
    appointment_id INT UNSIGNED NOT NULL,
    service_id INT UNSIGNED NOT NULL,
    quantity INT UNSIGNED DEFAULT 1,
    price_override DECIMAL(10,2) DEFAULT NULL, -- if applying a special price
    PRIMARY KEY (appointment_id, service_id),
    FOREIGN KEY (appointment_id) REFERENCES appointments(appointment_id)
        ON DELETE CASCADE ON UPDATE CASCADE,
    FOREIGN KEY (service_id) REFERENCES services(service_id)
        ON DELETE RESTRICT ON UPDATE CASCADE
) ENGINE=InnoDB;

-- -----------------------------------------------------
-- Invoices & invoice items (generated from appointments/services)
-- -----------------------------------------------------
CREATE TABLE invoices (
    invoice_id INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    invoice_no VARCHAR(50) NOT NULL UNIQUE,
    appointment_id INT UNSIGNED NULL,
    patient_id INT UNSIGNED NOT NULL,
    issue_date DATE NOT NULL DEFAULT CURRENT_DATE,
    due_date DATE,
    total_amount DECIMAL(12,2) DEFAULT 0.00,
    paid_amount DECIMAL(12,2) DEFAULT 0.00,
    status ENUM('Unpaid','Partially Paid','Paid','Cancelled') DEFAULT 'Unpaid',
    FOREIGN KEY (appointment_id) REFERENCES appointments(appointment_id)
        ON DELETE SET NULL ON UPDATE CASCADE,
    FOREIGN KEY (patient_id) REFERENCES patients(patient_id)
        ON DELETE RESTRICT ON UPDATE CASCADE
) ENGINE=InnoDB;

CREATE TABLE invoice_items (
    invoice_item_id INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    invoice_id INT UNSIGNED NOT NULL,
    service_id INT UNSIGNED NULL,
    description VARCHAR(255),
    unit_price DECIMAL(10,2) NOT NULL,
    quantity INT UNSIGNED NOT NULL DEFAULT 1,
    line_total DECIMAL(12,2) GENERATED ALWAYS AS (unit_price * quantity) STORED,
    FOREIGN KEY (invoice_id) REFERENCES invoices(invoice_id)
        ON DELETE CASCADE ON UPDATE CASCADE,
    FOREIGN KEY (service_id) REFERENCES services(service_id)
        ON DELETE SET NULL ON UPDATE CASCADE
) ENGINE=InnoDB;

-- -----------------------------------------------------
-- Equipment table (medical equipment used by the clinic)
-- -----------------------------------------------------
CREATE TABLE equipment (
    equipment_id INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    asset_tag VARCHAR(100) NOT NULL UNIQUE,
    name VARCHAR(150) NOT NULL,
    model VARCHAR(150),
    serial_number VARCHAR(150),
    department_id INT UNSIGNED,
    location_description VARCHAR(255),
    purchase_date DATE,
    warranty_end DATE,
    status ENUM('Operational','Under Maintenance','Out of Service','Decommissioned') DEFAULT 'Operational',
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (department_id) REFERENCES departments(department_id)
        ON DELETE SET NULL ON UPDATE CASCADE
) ENGINE=InnoDB;

-- -----------------------------------------------------
-- Technicians / Engineers who perform maintenance (could also be staff)
-- -----------------------------------------------------
CREATE TABLE technicians (
    technician_id INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    first_name VARCHAR(100) NOT NULL,
    last_name VARCHAR(100) NOT NULL,
    phone VARCHAR(30),
    email VARCHAR(255) UNIQUE
) ENGINE=InnoDB;

-- -----------------------------------------------------
-- Equipment maintenance log (work orders / job cards)
-- - Many-to-one: maintenance -> equipment
-- - Many-to-one: maintenance -> technician
-- - Example of job card like you previously created as PDF
-- -----------------------------------------------------
CREATE TABLE equipment_maintenance (
    maintenance_id INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    maintenance_no VARCHAR(50) NOT NULL UNIQUE,
    equipment_id INT UNSIGNED NOT NULL,
    reported_by VARCHAR(150),
    reported_date DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    scheduled_date DATETIME,
    completed_date DATETIME,
    technician_id INT UNSIGNED,
    problem_reported TEXT,
    actions_taken TEXT,
    parts_used TEXT,
    cost DECIMAL(12,2) DEFAULT 0.00,
    status ENUM('Open','Assigned','In Progress','Completed','Cancelled') DEFAULT 'Open',
    FOREIGN KEY (equipment_id) REFERENCES equipment(equipment_id)
        ON DELETE CASCADE ON UPDATE CASCADE,
    FOREIGN KEY (technician_id) REFERENCES technicians(technician_id)
        ON DELETE SET NULL ON UPDATE CASCADE
) ENGINE=InnoDB;

-- -----------------------------------------------------
-- Audit / Activity log (simple)
-- -----------------------------------------------------
CREATE TABLE activity_logs (
    log_id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    occurred_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    user_type ENUM('Admin','Doctor','Technician','Reception','System','Patient') DEFAULT 'System',
    user_identifier VARCHAR(150),
    action VARCHAR(255),
    details JSON
) ENGINE=InnoDB;

-- -----------------------------------------------------
-- Useful indexes for performance
-- -----------------------------------------------------
CREATE INDEX idx_appointments_patient ON appointments(patient_id);
CREATE INDEX idx_appointments_doctor ON appointments(doctor_id);
CREATE INDEX idx_equipment_department ON equipment(department_id);

-- -----------------------------------------------------
-- Example sample data (small set) -- optional; comment out if not needed
-- -----------------------------------------------------
INSERT INTO departments (name, description) VALUES
('Outpatient', 'General outpatient consultations'),
('Laboratory', 'Clinical laboratory services'),
('Radiology', 'Imaging services');

INSERT INTO specialties (name, description) VALUES
('Pathology', 'Laboratory pathology'),
('Internal Medicine', 'Internal medicine and consultations'),
('Radiology', 'Imaging and scans');

INSERT INTO doctors (first_name, last_name, phone, email, department_id, employee_number, hired_date)
VALUES
('Alice','Munyua','+254700111222','alice.munyua@example.com', 2, 'EMP-1001', '2020-03-10'),
('David','Karanja','+254700333444','david.karanja@example.com', 1, 'EMP-1002', '2019-06-01');

INSERT INTO doctor_specialties (doctor_id, specialty_id) VALUES (1,1), (2,2);

INSERT INTO patients (first_name, last_name, date_of_birth, gender, phone, email, national_id, address)
VALUES
('John','Doe','1985-07-20','Male','+254711000111','john.doe@example.com','ID123456','123 Main St, Nairobi'),
('Jane','Wanjiru','1990-01-05','Female','+254711000222','jane.wanjiru@example.com','ID654321','456 Market St, Kisumu');

INSERT INTO rooms (department_id, room_number, floor, notes) VALUES
(1,'OP-01','Ground','General consultation room'),
(2,'LAB-01','1','Hematology bench');

INSERT INTO services (code, name, description, price, duration_minutes)
VALUES
('CONSULT','Doctor Consultation','General doctor consultation', 2000.00, 30),
('CBC','Complete Blood Count','Full blood count test', 800.00, 60);

INSERT INTO appointments (appointment_no, patient_id, doctor_id, room_id, scheduled_at, duration_minutes, reason)
VALUES
('APT-2025-0001', 1, 1, 2, '2025-09-20 09:00:00', 60, 'Follow-up on lab results'),
('APT-2025-0002', 2, 2, 1, '2025-09-21 11:30:00', 30, 'New patient consultation');

INSERT INTO appointment_services (appointment_id, service_id, quantity, price_override)
VALUES (1, 2, 1, NULL), (2, 1, 1, NULL);

INSERT INTO equipment (asset_tag, name, model, serial_number, department_id, location_description, purchase_date)
VALUES
('EQ-0001','Sysmex Hematology Analyzer','XT-4000i','SN123456','2','Lab - Hematology bench','2022-06-15');

INSERT INTO technicians (first_name, last_name, phone, email)
VALUES ('Charles','Otieno','+254700555666','charles.otieno@example.com');

INSERT INTO equipment_maintenance (maintenance_no, equipment_id, reported_by, reported_date, scheduled_date, technician_id, problem_reported, actions_taken, status)
VALUES ('MAINT-2025-001', 1, 'Lab Supervisor', '2025-09-10 10:30:00', '2025-09-12 09:00:00', 1, 'Frequent power resets', 'Replaced UPS battery and verified grounding; performed calibration', 'Completed');

-- -----------------------------------------------------
-- End of file
-- -----------------------------------------------------
