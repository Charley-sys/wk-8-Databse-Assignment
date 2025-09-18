    

# NextGen Clinic Management Database

## 📌 Overview
The **NextGen Clinic System** is a relational database built in **MySQL** to manage core operations in a healthcare clinic.  
It is designed to handle patients, doctors, appointments, services, billing, and medical equipment maintenance.  

This schema demonstrates:
- Well-structured **relational tables**
- Proper constraints (**PRIMARY KEY, FOREIGN KEY, UNIQUE, NOT NULL**)
- **One-to-One, One-to-Many, and Many-to-Many** relationships
- Example data to test queries

---

## 🏥 Use Case
A **Clinic Booking & Equipment Management System** for a medium-sized hospital/clinic.  

Key functionalities:
- Patient registration & records
- Doctor & department management
- Scheduling appointments and assigning services
- Generating invoices for services
- Tracking medical equipment and maintenance logs
- Activity logging for auditing

---

## ⚙️ Database Setup

### 1. Prerequisites
- Install **MySQL 8+** (or MariaDB)
- A MySQL client (CLI, phpMyAdmin, Workbench, etc.)

### 2. Import the Schema
Run the provided SQL file:

```bash    
mysql -u root -p < clinic_system.sql


This will:

Create a new database nextgen_clinic

Build all required tables

Insert sample data for testing

📂 Database Schema
Main Tables

patients → stores patient records

doctors → clinic doctors linked to departments

departments → clinical departments (Lab, Radiology, etc.)

specialties & doctor_specialties → many-to-many doctor specialties

rooms → rooms assigned to departments

services → medical services offered

appointments & appointment_services → patient bookings and associated services

invoices & invoice_items → billing system linked to appointments

equipment → medical equipment with status & location

equipment_maintenance → maintenance/job card logs linked to technicians

technicians → staff handling equipment servicing

activity_logs → audit trail for actions

🔗 Relationships

One-to-Many

Department → Doctors

Department → Rooms

Patient → Appointments

Appointment → Invoice

Many-to-Many

Doctors ↔ Specialties

Appointments ↔ Services

One-to-One

Invoice → Patient (per invoice)

📊 Example Queries

Get all appointments for a patient:

SELECT a.appointment_no, a.scheduled_at, d.first_name AS doctor
FROM appointments a
JOIN doctors d ON a.doctor_id = d.doctor_id
WHERE a.patient_id = 1;


List all equipment under maintenance:

SELECT e.name, em.problem_reported, em.status
FROM equipment e
JOIN equipment_maintenance em ON e.equipment_id = em.equipment_id
WHERE em.status <> 'Completed';

👨‍💻 Author

NextGen Healthcare Technologies
Designed by Charles Otieno

📜 License

This project is for academic purposes.
You are free to reuse and extend it for learning or research.
