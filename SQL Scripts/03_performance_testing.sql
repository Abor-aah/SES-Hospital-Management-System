-- HOSPITAL MANAGEMENT SYSTEM
-- PERFORMANCE TESTING AND INDEXING

-- =========================================
-- PART A: REMOVE PERFORMANCE INDEXES
-- =========================================

DROP INDEX IF EXISTS idx_appointment_patient_date;
DROP INDEX IF EXISTS idx_appointment_doctor_date;
DROP INDEX IF EXISTS idx_bill_outstanding;
DROP INDEX IF EXISTS idx_payment_paid_at;
DROP INDEX IF EXISTS idx_bill_patient;


-- =========================================
-- PART B: PERFORMANCE BEFORE INDEXING
-- =========================================

-- TEST 1: Patient appointment history
EXPLAIN ANALYZE
SELECT *
FROM appointment
WHERE patient_id = 1
ORDER BY appointment_at DESC;


-- TEST 2: Outstanding bills
EXPLAIN ANALYZE
SELECT
    patient_id,
    bill_number,
    total_amount,
    amount_paid,
    total_amount - amount_paid AS balance
FROM bill
WHERE total_amount > amount_paid
ORDER BY patient_id;


-- TEST 3: Monthly revenue
EXPLAIN ANALYZE
SELECT
    DATE_TRUNC('month', paid_at) AS revenue_month,
    SUM(amount) AS monthly_revenue
FROM payment
GROUP BY DATE_TRUNC('month', paid_at)
ORDER BY revenue_month;


-- =========================================
-- PART C: CREATE PERFORMANCE INDEXES
-- =========================================

CREATE INDEX idx_appointment_patient_date
ON appointment (patient_id, appointment_at DESC);

CREATE INDEX idx_appointment_doctor_date
ON appointment (doctor_id, appointment_at DESC);

CREATE INDEX idx_bill_outstanding
ON bill (patient_id)
WHERE total_amount > amount_paid;

CREATE INDEX idx_payment_paid_at
ON payment (paid_at);

CREATE INDEX idx_bill_patient
ON bill (patient_id);


-- Update database statistics
ANALYZE;


-- =========================================
-- PART D: PERFORMANCE AFTER INDEXING
-- =========================================

-- TEST 1: Patient appointment history
EXPLAIN ANALYZE
SELECT *
FROM appointment
WHERE patient_id = 1
ORDER BY appointment_at DESC;


-- TEST 2: Outstanding bills
EXPLAIN ANALYZE
SELECT
    patient_id,
    bill_number,
    total_amount,
    amount_paid,
    total_amount - amount_paid AS balance
FROM bill
WHERE total_amount > amount_paid
ORDER BY patient_id;


-- TEST 3: Monthly revenue
EXPLAIN ANALYZE
SELECT
    DATE_TRUNC('month', paid_at) AS revenue_month,
    SUM(amount) AS monthly_revenue
FROM payment
GROUP BY DATE_TRUNC('month', paid_at)
ORDER BY revenue_month;