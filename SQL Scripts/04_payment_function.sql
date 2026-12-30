CREATE OR REPLACE FUNCTION process_bill_payment(
    p_bill_id INTEGER,
    p_amount NUMERIC,
    p_payment_reference VARCHAR,
    p_payment_method VARCHAR,
    p_received_by VARCHAR DEFAULT NULL
)
RETURNS INTEGER
LANGUAGE plpgsql
AS $$
DECLARE
    v_total_amount NUMERIC;
    v_amount_paid NUMERIC;
    v_payment_id INTEGER;
BEGIN
    IF p_amount <= 0 THEN
        RAISE EXCEPTION 'Payment amount must be greater than zero';
    END IF;

    SELECT total_amount, amount_paid
    INTO v_total_amount, v_amount_paid
    FROM bill
    WHERE bill_id = p_bill_id
    FOR UPDATE;

    IF NOT FOUND THEN
        RAISE EXCEPTION 'Bill does not exist';
    END IF;

    IF EXISTS (
        SELECT 1
        FROM payment
        WHERE payment_reference = p_payment_reference
    ) THEN
        RAISE EXCEPTION 'Duplicate payment reference';
    END IF;

    IF p_amount > (v_total_amount - v_amount_paid) THEN
        RAISE EXCEPTION 'Payment exceeds outstanding balance';
    END IF;

    INSERT INTO payment (
        bill_id,
        payment_reference,
        amount,
        payment_method,
        received_by
    )
    VALUES (
        p_bill_id,
        p_payment_reference,
        p_amount,
        p_payment_method,
        p_received_by
    )
    RETURNING payment_id INTO v_payment_id;

    UPDATE bill
    SET
        amount_paid = amount_paid + p_amount,
        status = CASE
            WHEN amount_paid + p_amount = total_amount THEN 'Paid'
            ELSE 'Partially Paid'
        END
    WHERE bill_id = p_bill_id;

    RETURN v_payment_id;
END;
$$;