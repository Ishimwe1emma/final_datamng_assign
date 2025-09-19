-- =====================================================
-- Medical Equipment Management System Database
-- Final Project Assignment - Database Design with SQL
-- =====================================================

-- Create the database
CREATE DATABASE IF NOT EXISTS medical_equipment_management;
USE medical_equipment_management;

-- =====================================================
-- Table: suppliers
-- =====================================================
CREATE TABLE suppliers (
    supplier_id INT AUTO_INCREMENT PRIMARY KEY,
    supplier_name VARCHAR(100) NOT NULL UNIQUE,
    contact_person VARCHAR(100),
    phone VARCHAR(20),
    email VARCHAR(100) UNIQUE,
    address TEXT,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
);

-- =====================================================
-- Table: categories
-- =====================================================
CREATE TABLE categories (
    category_id INT AUTO_INCREMENT PRIMARY KEY,
    category_name VARCHAR(50) NOT NULL UNIQUE,
    description TEXT,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- =====================================================
-- Table: equipment
-- =====================================================
CREATE TABLE equipment (
    equipment_id INT AUTO_INCREMENT PRIMARY KEY,
    equipment_code VARCHAR(50) NOT NULL UNIQUE,
    equipment_name VARCHAR(100) NOT NULL,
    purchase_date DATE,
    warranty_expiry DATE,
    status ENUM('Available','In Use','Maintenance','Retired') DEFAULT 'Available',
    cost DECIMAL(12,2),
    category_id INT,
    supplier_id INT,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,

    -- Constraints
    CONSTRAINT fk_equipment_category FOREIGN KEY (category_id) REFERENCES categories(category_id) ON DELETE SET NULL,
    CONSTRAINT fk_equipment_supplier FOREIGN KEY (supplier_id) REFERENCES suppliers(supplier_id) ON DELETE SET NULL,
    CONSTRAINT chk_cost CHECK (cost >= 0)
);

-- =====================================================
-- Table: departments
-- =====================================================
CREATE TABLE departments (
    department_id INT AUTO_INCREMENT PRIMARY KEY,
    department_name VARCHAR(100) NOT NULL UNIQUE,
    location VARCHAR(100),
    phone VARCHAR(20),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- =====================================================
-- Table: staff
-- =====================================================
CREATE TABLE staff (
    staff_id INT AUTO_INCREMENT PRIMARY KEY,
    employee_id VARCHAR(20) NOT NULL UNIQUE,
    first_name VARCHAR(50) NOT NULL,
    last_name VARCHAR(50) NOT NULL,
    email VARCHAR(100) NOT NULL UNIQUE,
    phone VARCHAR(20),
    position VARCHAR(50),
    department_id INT,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,

    -- Constraints
    CONSTRAINT fk_staff_department FOREIGN KEY (department_id) REFERENCES departments(department_id) ON DELETE SET NULL
);

-- =====================================================
-- Table: equipment_assignments
-- One-to-Many (equipment -> department/staff)
-- =====================================================
CREATE TABLE equipment_assignments (
    assignment_id INT AUTO_INCREMENT PRIMARY KEY,
    equipment_id INT NOT NULL,
    department_id INT,
    staff_id INT,
    assigned_date DATE NOT NULL DEFAULT (CURDATE()),
    return_date DATE,
    status ENUM('Assigned','Returned') DEFAULT 'Assigned',

    -- Foreign Keys
    CONSTRAINT fk_assignment_equipment FOREIGN KEY (equipment_id) REFERENCES equipment(equipment_id) ON DELETE CASCADE,
    CONSTRAINT fk_assignment_department FOREIGN KEY (department_id) REFERENCES departments(department_id) ON DELETE SET NULL,
    CONSTRAINT fk_assignment_staff FOREIGN KEY (staff_id) REFERENCES staff(staff_id) ON DELETE SET NULL
);

-- =====================================================
-- Table: maintenance
-- =====================================================
CREATE TABLE maintenance (
    maintenance_id INT AUTO_INCREMENT PRIMARY KEY,
    equipment_id INT NOT NULL,
    maintenance_date DATE NOT NULL,
    performed_by VARCHAR(100),
    cost DECIMAL(10,2) DEFAULT 0.00,
    notes TEXT,

    -- Foreign Key
    CONSTRAINT fk_maintenance_equipment FOREIGN KEY (equipment_id) REFERENCES equipment(equipment_id) ON DELETE CASCADE,
    CONSTRAINT chk_maintenance_cost CHECK (cost >= 0)
);

-- =====================================================
-- SAMPLE DATA
-- =====================================================
INSERT INTO suppliers (supplier_name, contact_person, phone, email, address) VALUES
('MediTech Supplies', 'John Doe', '+1-555-1001', 'contact@meditech.com', '123 Health St, NY'),
('Global Medical', 'Jane Smith', '+1-555-1002', 'sales@globalmedical.com', '45 Care Ave, LA');

INSERT INTO categories (category_name, description) VALUES
('Diagnostic', 'Equipment used for diagnosis'),
('Surgical', 'Surgical instruments and tools'),
('Life-Support', 'Machines supporting life functions'),
('General', 'General medical equipment');

INSERT INTO equipment (equipment_code, equipment_name, purchase_date, warranty_expiry, status, cost, category_id, supplier_id) VALUES
('EQP-001', 'X-Ray Machine', '2022-01-15', '2027-01-15', 'Available', 50000, 1, 1),
('EQP-002', 'Ventilator', '2021-05-20', '2026-05-20', 'In Use', 30000, 3, 2),
('EQP-003', 'Surgical Table', '2020-09-01', '2025-09-01', 'Available', 10000, 2, 1);

INSERT INTO departments (department_name, location, phone) VALUES
('Radiology', 'Building A', '+1-555-2001'),
('Surgery', 'Building B', '+1-555-2002'),
('ICU', 'Building C', '+1-555-2003');

INSERT INTO staff (employee_id, first_name, last_name, email, phone, position, department_id) VALUES
('EMP001', 'Alice', 'Williams', 'alice.williams@hospital.com', '+1-555-3001', 'Radiologist', 1),
('EMP002', 'Bob', 'Johnson', 'bob.johnson@hospital.com', '+1-555-3002', 'Surgeon', 2),
('EMP003', 'Carol', 'Smith', 'carol.smith@hospital.com', '+1-555-3003', 'ICU Nurse', 3);

INSERT INTO equipment_assignments (equipment_id, department_id, staff_id, assigned_date, status) VALUES
(1, 1, 1, '2023-03-01', 'Assigned'),
(2, 3, 3, '2023-04-10', 'Assigned');

INSERT INTO maintenance (equipment_id, maintenance_date, performed_by, cost, notes) VALUES
(1, '2024-02-01', 'TechCorp Engineers', 500.00, 'Routine maintenance'),
(2, '2024-01-15', 'Global Medical Support', 300.00, 'Ventilator software update');

-- =====================================================
-- VIEWS
-- =====================================================
CREATE VIEW available_equipment_view AS
SELECT 
    e.equipment_id,
    e.equipment_code,
    e.equipment_name,
    e.status,
    e.cost,
    c.category_name,
    s.supplier_name
FROM equipment e
LEFT JOIN categories c ON e.category_id = c.category_id
LEFT JOIN suppliers s ON e.supplier_id = s.supplier_id
WHERE e.status = 'Available';

CREATE VIEW active_assignments_view AS
SELECT 
    ea.assignment_id,
    e.equipment_name,
    d.department_name,
    CONCAT(st.first_name, ' ', st.last_name) AS staff_name,
    ea.assigned_date,
    ea.status
FROM equipment_assignments ea
JOIN equipment e ON ea.equipment_id = e.equipment_id
LEFT JOIN departments d ON ea.department_id = d.department_id
LEFT JOIN staff st ON ea.staff_id = st.staff_id
WHERE ea.status = 'Assigned';

-- =====================================================
-- INDEXES
-- =====================================================
CREATE INDEX idx_equipment_status ON equipment(status);
CREATE INDEX idx_staff_department ON staff(department_id);
CREATE INDEX idx_assignments_status ON equipment_assignments(status);

-- =====================================================
-- END OF MEDICAL EQUIPMENT MANAGEMENT SYSTEM DATABASE
-- =====================================================




// Import dependencies
const express = require('express');
const bodyParser = require('body-parser');
const mysql = require('mysql2');
const cors = require('cors');

const app = express();
app.use(cors());
app.use(bodyParser.json());

// ----------------------
// Database connection
// ----------------------
const db = mysql.createConnection({
  host: 'localhost',
  user: 'root',           // <-- your MySQL username
  password: '',           // <-- your MySQL password
  database: 'medical_equipment_management'
});

db.connect((err) => {
  if (err) {
    console.error('❌ Database connection failed:', err);
    return;
  }
  console.log('✅ Connected to MySQL Database');
});

// ----------------------
// CRUD for Equipment
// ----------------------

// CREATE Equipment
app.post('/api/equipment', (req, res) => {
  const { equipment_code, equipment_name, status, cost, category_id, supplier_id } = req.body;
  const sql = `INSERT INTO equipment 
    (equipment_code, equipment_name, status, cost, category_id, supplier_id) 
    VALUES (?, ?, ?, ?, ?, ?)`;
  db.query(sql, [equipment_code, equipment_name, status, cost, category_id, supplier_id], (err, result) => {
    if (err) return res.status(500).send(err);
    res.json({ message: "✅ Equipment added", id: result.insertId });
  });
});

// READ all Equipment
app.get('/api/equipment', (req, res) => {
  db.query("SELECT * FROM equipment", (err, results) => {
    if (err) return res.status(500).send(err);
    res.json(results);
  });
});

// READ single Equipment
app.get('/api/equipment/:id', (req, res) => {
  db.query("SELECT * FROM equipment WHERE equipment_id = ?", [req.params.id], (err, result) => {
    if (err) return res.status(500).send(err);
    res.json(result[0]);
  });
});

// UPDATE Equipment
app.put('/api/equipment/:id', (req, res) => {
  const { equipment_name, status, cost } = req.body;
  const sql = "UPDATE equipment SET equipment_name=?, status=?, cost=? WHERE equipment_id=?";
  db.query(sql, [equipment_name, status, cost, req.params.id], (err) => {
    if (err) return res.status(500).send(err);
    res.json({ message: "✅ Equipment updated" });
  });
});

// DELETE Equipment
app.delete('/api/equipment/:id', (req, res) => {
  db.query("DELETE FROM equipment WHERE equipment_id=?", [req.params.id], (err) => {
    if (err) return res.status(500).send(err);
    res.json({ message: "🗑️ Equipment deleted" });
  });
});

// ----------------------
// CRUD for Maintenance
// ----------------------

// CREATE Maintenance record
app.post('/api/maintenance', (req, res) => {
  const { equipment_id, maintenance_date, performed_by, cost, notes } = req.body;
  const sql = `INSERT INTO maintenance 
    (equipment_id, maintenance_date, performed_by, cost, notes) 
    VALUES (?, ?, ?, ?, ?)`;
  db.query(sql, [equipment_id, maintenance_date, performed_by, cost, notes], (err, result) => {
    if (err) return res.status(500).send(err);
    res.json({ message: "✅ Maintenance record added", id: result.insertId });
  });
});

// READ all Maintenance records
app.get('/api/maintenance', (req, res) => {
  db.query("SELECT * FROM maintenance", (err, results) => {
    if (err) return res.status(500).send(err);
    res.json(results);
  });
});

// UPDATE Maintenance record
app.put('/api/maintenance/:id', (req, res) => {
  const { performed_by, cost, notes } = req.body;
  const sql = "UPDATE maintenance SET performed_by=?, cost=?, notes=? WHERE maintenance_id=?";
  db.query(sql, [performed_by, cost, notes, req.params.id], (err) => {
    if (err) return res.status(500).send(err);
    res.json({ message: "✅ Maintenance record updated" });
  });
});

// DELETE Maintenance record
app.delete('/api/maintenance/:id', (req, res) => {
  db.query("DELETE FROM maintenance WHERE maintenance_id=?", [req.params.id], (err) => {
    if (err) return res.status(500).send(err);
    res.json({ message: "🗑️ Maintenance record deleted" });
  });
});

// ----------------------
// Start server
// ----------------------
const PORT = 5000;
app.listen(PORT, () => {
  console.log(`🚀 Server running on http://localhost:${PORT}`);
});
