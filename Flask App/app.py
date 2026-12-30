
import os
from decimal import Decimal, InvalidOperation

import psycopg
from psycopg.rows import dict_row
from flask import Flask, render_template, request, redirect, url_for, flash
from dotenv import load_dotenv

load_dotenv()

app = Flask(__name__)
app.secret_key = os.getenv("FLASK_SECRET_KEY", "development-key-change-later")


def get_db_connection():
    return psycopg.connect(
        host=os.getenv("DB_HOST", "localhost"),
        port=os.getenv("DB_PORT", "5432"),
        dbname=os.getenv("DB_NAME", "hospital_db"),
        user=os.getenv("DB_USER", "postgres"),
        password=os.getenv("DB_PASSWORD", ""),
        row_factory=dict_row
    )


@app.route("/")
def dashboard():
    with get_db_connection() as conn:
        with conn.cursor() as cur:
            cur.execute("SELECT COUNT(*) AS total FROM patient")
            patients = cur.fetchone()["total"]

            cur.execute("SELECT COUNT(*) AS total FROM doctor")
            doctors = cur.fetchone()["total"]

            cur.execute("SELECT COUNT(*) AS total FROM appointment")
            appointments = cur.fetchone()["total"]

            cur.execute("SELECT COUNT(*) AS total FROM bill")
            bills = cur.fetchone()["total"]

    return render_template(
        "dashboard.html",
        patients=patients,
        doctors=doctors,
        appointments=appointments,
        bills=bills
    )


@app.route("/patients")
def patients():
    with get_db_connection() as conn:
        with conn.cursor() as cur:
            cur.execute("""
                SELECT patient_id, patient_number, first_name,
                       last_name, phone, email
                FROM patient
                ORDER BY patient_id
            """)
            records = cur.fetchall()

    return render_template("patients.html", patients=records)


@app.route("/patients/add", methods=["GET", "POST"])
def add_patient():
    if request.method == "POST":
        try:
            with get_db_connection() as conn:
                with conn.cursor() as cur:
                    cur.execute("""
                        INSERT INTO patient
                        (patient_number, first_name, last_name,
                         date_of_birth, sex, phone, email, address)
                        VALUES (%s, %s, %s, %s, %s, %s, %s, %s)
                    """, (
                        request.form["patient_number"],
                        request.form["first_name"],
                        request.form["last_name"],
                        request.form["date_of_birth"] or None,
                        request.form["sex"],
                        request.form["phone"],
                        request.form["email"] or None,
                        request.form["address"]
                    ))
            flash("Patient registered successfully.", "success")
            return redirect(url_for("patients"))
        except Exception as error:
            flash(f"Could not register patient: {error}", "danger")

    return render_template("add_patient.html")


@app.route("/doctors")
def doctors():
    with get_db_connection() as conn:
        with conn.cursor() as cur:
            cur.execute("""
                SELECT d.doctor_id, d.staff_number, d.first_name,
                       d.last_name, d.specialty, d.phone,
                       dep.department_name
                FROM doctor d
                JOIN department dep
                  ON dep.department_id = d.department_id
                ORDER BY d.doctor_id
            """)
            records = cur.fetchall()

    return render_template("doctors.html", doctors=records)


@app.route("/appointments")
def appointments():
    with get_db_connection() as conn:
        with conn.cursor() as cur:
            cur.execute("""
                SELECT a.appointment_id, a.appointment_at, a.reason,
                       a.status,
                       p.first_name || ' ' || p.last_name AS patient_name,
                       d.first_name || ' ' || d.last_name AS doctor_name
                FROM appointment a
                JOIN patient p ON p.patient_id = a.patient_id
                JOIN doctor d ON d.doctor_id = a.doctor_id
                ORDER BY a.appointment_at DESC
                LIMIT 200
            """)
            records = cur.fetchall()

    return render_template("appointments.html", appointments=records)


@app.route("/bills")
def bills():
    with get_db_connection() as conn:
        with conn.cursor() as cur:
            cur.execute("""
                SELECT b.bill_id, b.bill_number, b.total_amount,
                       b.amount_paid,
                       b.total_amount - b.amount_paid AS balance,
                       b.status,
                       p.first_name || ' ' || p.last_name AS patient_name
                FROM bill b
                JOIN patient p ON p.patient_id = b.patient_id
                ORDER BY b.bill_id DESC
            """)
            records = cur.fetchall()

    return render_template("bills.html", bills=records)


@app.route("/payments", methods=["GET", "POST"])
def payments():
    if request.method == "POST":
        try:
            bill_id = int(request.form["bill_id"])
            amount = Decimal(request.form["amount"])
            reference = request.form["payment_reference"].strip()
            method = request.form["payment_method"]

            if amount <= 0:
                raise ValueError("Payment must be greater than zero.")

            with get_db_connection() as conn:
                with conn.cursor() as cur:
                    cur.execute("""
                        SELECT process_bill_payment(%s, %s, %s, %s, %s)
                    """, (
                        bill_id, amount, reference, method, "Hospital Cashier"
                    ))

            flash("Payment recorded successfully.", "success")
            return redirect(url_for("bills"))

        except (ValueError, InvalidOperation) as error:
            flash(f"Invalid payment: {error}", "danger")
        except Exception as error:
            flash(f"Payment could not be processed: {error}", "danger")

    with get_db_connection() as conn:
        with conn.cursor() as cur:
            cur.execute("""
                SELECT bill_id, bill_number,
                       total_amount - amount_paid AS balance
                FROM bill
                WHERE total_amount > amount_paid
                ORDER BY bill_id
            """)
            outstanding = cur.fetchall()

    return render_template("payments.html", bills=outstanding)


@app.errorhandler(Exception)
def handle_error(error):
    app.logger.exception("Application error")
    return render_template("error.html", message=str(error)), 500


if __name__ == "__main__":
    app.run(debug=True)
