-- HOSPITAL MANAGEMENT SYSTEM
-- TRANSACTION MANAGEMENT DEMONSTRATION

DROP TABLE IF EXISTS transaction_demo;

CREATE TEMP TABLE transaction_demo (
    test_id INTEGER PRIMARY KEY,
    description VARCHAR(100),
    amount NUMERIC(10,2)
);

INSERT INTO transaction_demo
VALUES (1, 'Initial test balance', 500.00);

-- ROLLBACK TEST
-- Execute these statements separately.

BEGIN;

UPDATE transaction_demo
SET amount = 600.00
WHERE test_id = 1;

ROLLBACK;

SELECT * FROM transaction_demo;
-- Expected amount: 500.00

-- COMMIT TEST
-- Execute these statements separately.

BEGIN;

UPDATE transaction_demo
SET amount = 550.00
WHERE test_id = 1;

COMMIT;

SELECT * FROM transaction_demo;
-- Expected amount: 550.00













































