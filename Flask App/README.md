\# SES Hospital Management System



\## Project Overview

SES Hospital is a web-based Hospital Management and Patient Record System developed using Python Flask, PostgreSQL, and Tailwind CSS.



The application supports basic hospital administration, patient registration, doctor records, appointment management, billing, and payment processing.



\## Technologies Used

\- Python 3

\- Flask

\- PostgreSQL

\- pg8000 (PostgreSQL database driver)

\- HTML

\- Tailwind CSS



\## Main Features

1\. Dashboard displaying hospital statistics.

2\. Patient registration and patient records.

3\. Doctor directory with search.

4\. Appointment records with search.

5\. Billing and outstanding balance display.

6\. Payment processing through a PostgreSQL function.

7\. Validation against duplicate payment references and overpayments.



\## Project Structure

```text

HospitalApp/

├── app.py

├── requirements.txt

├── .env

├── .gitignore

├── README.md

└── templates/

&#x20;   ├── dashboard.html

&#x20;   ├── patients.html

&#x20;   ├── add\_patient.html

&#x20;   ├── doctors.html

&#x20;   ├── appointments.html

&#x20;   ├── bills.html

&#x20;   ├── payments.html

&#x20;   └── error.html

```



\## Installation and Setup



\### 1. Install Python

Install Python 3 and ensure the Python launcher (`py`) is available.



\### 2. Install Dependencies

Open Command Prompt in the project directory and run:



```bash

py -m pip install -r requirements.txt

```



\### 3. Configure the Database

Create the PostgreSQL database named `hospital\_db`.



Update the local `.env` file with your PostgreSQL connection details:



```text

DB\_HOST=localhost

DB\_PORT=5432

DB\_NAME=hospital\_db

DB\_USER=postgres

DB\_PASSWORD=your\_postgresql\_password

FLASK\_SECRET\_KEY=your\_local\_secret\_key

```



Do not publish the `.env` file or share database passwords.



\### 4. Start the Application

Run:



```bash

py app.py

```



\### 5. Open the Application

Visit:



http://127.0.0.1:5000



\## Database

The application connects to PostgreSQL and uses the hospital database tables for patients, doctors, appointments, consultations, prescriptions, bills, bill items, and payments.



Payment processing calls the PostgreSQL function `process\_bill\_payment`, which validates payments and updates the outstanding bill balance.



\## Notes

This application was developed as an academic database systems project and is intended for local demonstration and testing.

