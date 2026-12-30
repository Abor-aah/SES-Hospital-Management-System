-- HOSPITAL MANAGEMENT SYSTEM
-- DATABASE SECURITY AND ACCESS CONTROL

-- ADMINISTRATOR: Full access to the main operational tables
GRANT ALL PRIVILEGES ON TABLE
    patient,
    doctor,
    appointment,
    consultation,
    bill,
    payment
TO hospital_admin;


-- DOCTOR: View patient, doctor and appointment records
GRANT SELECT ON
    patient,
    doctor,
    appointment
TO hospital_doctor;

-- DOCTOR: Manage consultation records
GRANT SELECT, INSERT, UPDATE ON consultation
TO hospital_doctor;


-- RECEPTIONIST: Manage patient records
GRANT SELECT, INSERT, UPDATE ON patient
TO hospital_receptionist;

-- RECEPTIONIST: Manage appointments
GRANT SELECT, INSERT, UPDATE ON appointment
TO hospital_receptionist;

-- RECEPTIONIST: View doctor information
GRANT SELECT ON doctor
TO hospital_receptionist;

-- RECEPTIONIST: Manage bills
GRANT SELECT, INSERT, UPDATE ON bill
TO hospital_receptionist;

-- RECEPTIONIST: View payment records
GRANT SELECT ON payment
TO hospital_receptionist;

-- RECEPTIONIST: Process payments through the controlled function
GRANT EXECUTE ON FUNCTION
process_bill_payment(
    INTEGER,
    NUMERIC,
    VARCHAR,
    VARCHAR,
    VARCHAR
)
TO hospital_receptionist;


-- VERIFY ROLE EXISTENCE
SELECT rolname, rolcanlogin
FROM pg_roles
WHERE rolname IN (
    'hospital_admin',
    'hospital_doctor',
    'hospital_receptionist'
)
ORDER BY rolname;