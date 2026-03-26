# 🏥 MediCore – Hospital Management System (HMS)

A full-stack **Hospital Management System** built with Java EE (Servlets + JSP), MySQL, and vanilla HTML/CSS/JS.  
It supports three user roles — **Admin**, **Doctor**, and **Patient** — each with their own dedicated panel and capabilities.

---

## 📋 Table of Contents

- [About the Project](#about-the-project)
- [Features](#features)
- [Technologies Used](#technologies-used)
- [APIs & Libraries Used](#apis--libraries-used)
- [Database Schema](#database-schema)
- [Project Structure](#project-structure)
- [Setup & Installation](#setup--installation)
- [Default Login Credentials](#default-login-credentials)

---

## About the Project

**MediCore HMS** is a web-based hospital management system designed to digitize and streamline core hospital operations including:
- Patient registration and management
- Doctor profile and availability management
- Appointment booking and tracking
- Billing and payment records
- Secure login with role-based access control
- OTP-based forgot password via email (SMTP/Gmail)

---

## ✨ Features

| Feature | Description |
|---|---|
| 🔐 Role-Based Login | Admin, Doctor, Patient roles with separate dashboards |
| 👨‍⚕️ Doctor Management | Add, edit, delete doctors; view specialization, fees, availability |
| 🧑‍🤝‍🧑 Patient Management | Register patients, view details, blood group, address |
| 📅 Appointment Management | Book, confirm, cancel, complete appointments |
| 💳 Billing System | Generate bills, track payment status (Paid/Unpaid) |
| 🔑 Forgot Password | OTP sent via Gmail SMTP; SHA-256 hashed password reset |
| 📊 Admin Dashboard | Summary stats for doctors, patients, appointments, revenue |
| 👨‍⚕️ Doctor Panel | Doctors view their own appointments and patient info |
| 🧑 Patient Panel | Patients view their appointments and bills |
| 🚪 Logout | Secure session invalidation on logout |

---

## 🛠️ Technologies Used

### Backend
| Technology | Version / Details |
|---|---|
| **Java** | Java 8+ |
| **Java Servlets** | javax.servlet (Java EE / Servlet API 3.0) |
| **JSP** (JavaServer Pages) | Used for all dynamic UI views |
| **JDBC** | Java Database Connectivity for MySQL interaction |
| **SHA-256 Hashing** | `java.security.MessageDigest` for password encryption |
| **Apache Tomcat** | Servlet container (recommended: Tomcat 9.x) |

### Frontend
| Technology | Details |
|---|---|
| **HTML5** | Page structure (`index.html`, all `.jsp` views) |
| **CSS3** | Custom styling (`css/style.css`) with animations |
| **Vanilla JavaScript** | Dynamic UI, form handling, AJAX calls (`js/app.js`) |
| **Font Awesome** | Icon library (via CDN) |
| **Google Fonts** | Typography (via CDN) |

### Database
| Technology | Details |
|---|---|
| **MySQL** | Relational database (`hms_db`) |
| **XAMPP** | Local MySQL server (default host: `localhost:3306`) |

### IDE / Tools
| Tool | Details |
|---|---|
| **Eclipse IDE** | Recommended IDE (Eclipse EE for Web Developers) |
| **XAMPP** | For running MySQL locally |
| **Apache Tomcat** | Application server for deploying the war/project |

---

## 📦 APIs & Libraries Used

| Library / API | JAR / Protocol | Purpose |
|---|---|---|
| **MySQL Connector/J** | `mysql-connector-j-9.6.0.jar` | JDBC driver to connect Java with MySQL database |
| **JavaMail API** | `javax.mail-1.6.2.jar` | Sending OTP emails via SMTP (Gmail) |
| **Gmail SMTP API** | `smtp.gmail.com:587` (STARTTLS) | Email transport for OTP-based password reset |
| **Servlet API** | Built into Tomcat | HTTP request/response handling via `@WebServlet` annotations |
| **Font Awesome CDN** | External CDN | UI icons throughout the application |
| **Google Fonts CDN** | External CDN | Premium web fonts for UI aesthetics |

---

## 🗃️ Database Schema

Database name: **`hms_db`**

| Table | Description |
|---|---|
| `admin` | Stores admin credentials and info |
| `user_login` | Universal login table with role (`ADMIN`, `DOCTOR`, `PATIENT`) and OTP fields |
| `doctor` | Doctor profiles (name, specialization, email, phone, fee, availability) |
| `patient` | Patient records (name, DOB, gender, blood group, address, contact) |
| `appointment` | Appointment records linking patients and doctors with status tracking |
| `bill` | Billing records linked to patients and appointments |

---

## 📁 Project Structure

```
HMS/
│
├── index.html                    ← Login page (entry point)
├── register.jsp                  ← New user registration page
├── forgot_password.jsp           ← OTP-based forgot password page
├── dashboard.jsp                 ← Admin dashboard (stats overview)
├── doctors.jsp                   ← Admin: Manage all doctors
├── patients.jsp                  ← Admin: Manage all patients
├── appointments.jsp              ← Admin: View & manage all appointments
├── billing.jsp                   ← Admin: Billing & payment records
├── doctor_panel.jsp              ← Doctor-specific panel & appointment view
├── patient_panel.jsp             ← Patient-specific panel & appointment view
├── logout.jsp                    ← Session invalidation & redirect to login
│
├── css/
│   └── style.css                 ← Global stylesheet (dark theme, layout, components)
│
├── js/
│   └── app.js                    ← Frontend logic, AJAX calls, UI interactions
│
├── img/                          ← Static images (profile pictures, logos, etc.)
│
├── src/
│   └── java/
│       ├── servlets/
│       │   ├── LoginServlet.java          ← Handles login, role detection, session creation
│       │   ├── RegisterServlet.java       ← New user/patient registration
│       │   ├── DoctorServlet.java         ← CRUD operations for doctors
│       │   ├── PatientServlet.java        ← CRUD operations for patients
│       │   ├── AppointmentServlet.java    ← Appointment booking & status management
│       │   ├── BillingServlet.java        ← Bill generation & payment management
│       │   └── ForgotPasswordServlet.java ← OTP send/verify + SHA-256 password reset
│       │
│       └── utils/
│           └── DBConnection.java          ← MySQL JDBC connection utility (singleton pattern)
│
├── WEB-INF/
│   ├── web.xml                   ← Deployment descriptor (welcome file, app name)
│   ├── email.properties          ← SMTP credentials config (Gmail username & app password)
│   └── lib/
│       ├── mysql-connector-j-9.6.0.jar   ← MySQL JDBC Driver
│       └── javax.mail-1.6.2.jar          ← JavaMail API for OTP emails
│
├── build/                        ← Compiled `.class` files (auto-generated by IDE)
├── db_setup.sql                  ← Full database setup script with sample data
├── .classpath                    ← Eclipse classpath configuration
├── .project                      ← Eclipse project metadata
└── .settings/                    ← Eclipse project settings
```

---

## ⚙️ Setup & Installation

### Prerequisites
- Java JDK 8 or above
- Apache Tomcat 9.x
- XAMPP (for MySQL)
- Eclipse IDE for Enterprise Java (recommended)

### Steps

1. **Clone / Download** the project into your workspace directory.

2. **Start XAMPP** and ensure **MySQL** service is running.

3. **Import the database:**
   Open **phpMyAdmin** (`http://localhost/phpmyadmin`) and run:
   ```sql
   SOURCE path/to/HMS/db_setup.sql;
   ```
   Or import `db_setup.sql` directly from the phpMyAdmin Import tab.

4. **Configure Email (for OTP):**
   Open `WEB-INF/email.properties` and fill in your Gmail credentials:
   ```properties
   email.username=your_email@gmail.com
   email.password=your_gmail_app_password
   ```
   > ℹ️ Use a [Gmail App Password](https://myaccount.google.com/apppasswords), not your regular password.

5. **Import into Eclipse:**
   - `File → Import → Existing Projects into Workspace`
   - Select the `HMS` folder
   - Add Tomcat server in Eclipse and deploy the project

6. **Run on Server:**
   Right-click the project → `Run As → Run on Server` → Select Tomcat 9.x

7. **Access the App:**
   Open your browser and go to:
   ```
   http://localhost:8080/HMS/
   ```

---

## 🔑 Default Login Credentials

| Role | Username | Password |
|---|---|---|
| **Admin** | `admin` | `admin123` |
| **Doctor** | `drsharma` | `doc123` |
| **Doctor** | `drgupta` | `doc123` |
| **Patient** | `rahul99` | `patient123` |
| **Patient** | `priya_s` | `patient123` |

> ⚠️ Change these credentials immediately in a production environment.

---

## 📧 Email (SMTP) Configuration

The **Forgot Password** feature uses Gmail SMTP to send OTPs.

| Property | Value |
|---|---|
| SMTP Host | `smtp.gmail.com` |
| Port | `587` (STARTTLS) |
| Auth | Gmail App Password |
| Config file | `WEB-INF/email.properties` |

---

## 👤 User Roles & Access

| Role | Access |
|---|---|
| **Admin** | Full access: doctors, patients, appointments, billing, dashboard |
| **Doctor** | View own appointments, patient details for their cases |
| **Patient** | View own appointments and billing records |

---

*Built with ❤️ as an internship project — MediCore HMS*
