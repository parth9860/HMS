-- --------------------------------------------------------
-- Hospital Management System (HMS) Database Script
-- Compatible with XAMPP MySQL
-- --------------------------------------------------------

CREATE DATABASE IF NOT EXISTS hms_db;
USE hms_db;

-- --------------------------------------------------------
-- 1. `admin` table
-- --------------------------------------------------------
CREATE TABLE IF NOT EXISTS `admin` (
  `admin_id` INT AUTO_INCREMENT PRIMARY KEY,
  `username` VARCHAR(50) NOT NULL UNIQUE,
  `password` VARCHAR(255) NOT NULL,
  `full_name` VARCHAR(100) NOT NULL,
  `email` VARCHAR(100) NOT NULL,
  `created_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

INSERT INTO `admin` (`username`, `password`, `full_name`, `email`) VALUES
('admin', 'admin123', 'Vikram Adminsys', 'admin@hms.local');


-- --------------------------------------------------------
-- 2. `user_login` table (For universal role-based login)
-- --------------------------------------------------------
CREATE TABLE IF NOT EXISTS `user_login` (
  `login_id` INT AUTO_INCREMENT PRIMARY KEY,
  `username` VARCHAR(50) NOT NULL UNIQUE,
  `password` VARCHAR(255) NOT NULL,
  `role` ENUM('ADMIN', 'DOCTOR', 'PATIENT') NOT NULL,
  `status` ENUM('ACTIVE', 'INACTIVE') DEFAULT 'ACTIVE',
  `otp_code` VARCHAR(10) DEFAULT NULL,
  `otp_expiry` DATETIME DEFAULT NULL,
  `created_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- If the table already exists (created without OTP columns), run these:
ALTER TABLE `user_login` ADD COLUMN IF NOT EXISTS `otp_code` VARCHAR(10) DEFAULT NULL;
ALTER TABLE `user_login` ADD COLUMN IF NOT EXISTS `otp_expiry` DATETIME DEFAULT NULL;

INSERT INTO `user_login` (`username`, `password`, `role`) VALUES
('admin', 'admin123', 'ADMIN'),
('drsharma', 'doc123', 'DOCTOR'),
('drgupta', 'doc123', 'DOCTOR'),
('drverma', 'doc123', 'DOCTOR'),
('drpatil', 'doc123', 'DOCTOR'),
('rahul99', 'patient123', 'PATIENT'),
('priya_s', 'patient123', 'PATIENT'),
('amit_kumar', 'patient123', 'PATIENT'),
('sneha_r', 'patient123', 'PATIENT'),
('arjun_d', 'patient123', 'PATIENT');


-- --------------------------------------------------------
-- 3. `doctor` table
-- --------------------------------------------------------
CREATE TABLE IF NOT EXISTS `doctor` (
  `doctor_id` INT AUTO_INCREMENT PRIMARY KEY,
  `username` VARCHAR(50) NOT NULL UNIQUE, -- links to user_login
  `full_name` VARCHAR(100) NOT NULL,
  `specialization` VARCHAR(100) NOT NULL,
  `email` VARCHAR(100) NOT NULL,
  `phone` VARCHAR(20) NOT NULL,
  `availability` VARCHAR(100) DEFAULT '9 AM - 5 PM',
  `consultation_fee` DECIMAL(10, 2) NOT NULL DEFAULT 500.00,
  `profile_image` VARCHAR(255) DEFAULT 'default-doctor.png',
  `created_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  FOREIGN KEY (`username`) REFERENCES `user_login`(`username`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

INSERT INTO `doctor` (`username`, `full_name`, `specialization`, `email`, `phone`, `availability`, `consultation_fee`) VALUES
('drsharma', 'Dr. Ramesh Sharma', 'Cardiology', 'drsharma@hms.local', '9876543210', '10 AM - 2 PM', 800.00),
('drgupta', 'Dr. Anjali Gupta', 'Neurology', 'drgupta@hms.local', '9876543211', '1 PM - 6 PM', 1000.00),
('drverma', 'Dr. Sanjay Verma', 'Orthopedics', 'drverma@hms.local', '9876543212', '9 AM - 1 PM', 700.00),
('drpatil', 'Dr. Neha Patil', 'Pediatrics', 'drpatil@hms.local', '9876543213', '4 PM - 8 PM', 600.00);


-- --------------------------------------------------------
-- 4. `patient` table
-- --------------------------------------------------------
CREATE TABLE IF NOT EXISTS `patient` (
  `patient_id` INT AUTO_INCREMENT PRIMARY KEY,
  `username` VARCHAR(50) NOT NULL UNIQUE, -- links to user_login
  `full_name` VARCHAR(100) NOT NULL,
  `dob` DATE NOT NULL,
  `gender` ENUM('Male', 'Female', 'Other') NOT NULL,
  `blood_group` VARCHAR(5) DEFAULT NULL,
  `email` VARCHAR(100) NOT NULL,
  `phone` VARCHAR(20) NOT NULL,
  `address` TEXT,
  `created_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  FOREIGN KEY (`username`) REFERENCES `user_login`(`username`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

INSERT INTO `patient` (`username`, `full_name`, `dob`, `gender`, `blood_group`, `email`, `phone`, `address`) VALUES
('rahul99', 'Rahul Desai', '1995-08-20', 'Male', 'O+', 'rahul@example.com', '9123456780', '101, MG Road, Mumbai'),
('priya_s', 'Priya Singh', '1988-11-15', 'Female', 'A+', 'priya@example.com', '9123456781', '45, Park Street, Kolkata'),
('amit_kumar', 'Amit Kumar', '1975-03-10', 'Male', 'B+', 'amit@example.com', '9123456782', 'A-12, Vasant Vihar, Delhi'),
('sneha_r', 'Sneha Reddy', '2001-06-25', 'Female', 'O-', 'sneha@example.com', '9123456783', 'Flat 3B, Jubilee Hills, Hyderabad'),
('arjun_d', 'Arjun Das', '1992-01-30', 'Male', 'AB+', 'arjun@example.com', '9123456784', 'FC Road, Pune');


-- --------------------------------------------------------
-- 5. `appointment` table
-- --------------------------------------------------------
CREATE TABLE IF NOT EXISTS `appointment` (
  `appointment_id` INT AUTO_INCREMENT PRIMARY KEY,
  `patient_id` INT NOT NULL,
  `doctor_id` INT NOT NULL,
  `appointment_date` DATE NOT NULL,
  `appointment_time` TIME NOT NULL,
  `status` ENUM('PENDING', 'CONFIRMED', 'CANCELLED', 'COMPLETED') DEFAULT 'PENDING',
  `symptoms` TEXT,
  `created_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  FOREIGN KEY (`patient_id`) REFERENCES `patient`(`patient_id`) ON DELETE CASCADE,
  FOREIGN KEY (`doctor_id`) REFERENCES `doctor`(`doctor_id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

INSERT INTO `appointment` (`patient_id`, `doctor_id`, `appointment_date`, `appointment_time`, `status`, `symptoms`) VALUES
(1, 1, CURDATE(), '11:00:00', 'COMPLETED', 'Mild chest pain'),
(2, 2, CURDATE(), '14:30:00', 'CONFIRMED', 'Frequent headaches'),
(3, 3, CURDATE() + INTERVAL 1 DAY, '10:00:00', 'PENDING', 'Knee joint pain'),
(4, 4, CURDATE() + INTERVAL 2 DAY, '17:00:00', 'PENDING', 'Fever and cough since 2 days'),
(5, 1, CURDATE() - INTERVAL 1 DAY, '12:00:00', 'COMPLETED', 'Routine checkup');


-- --------------------------------------------------------
-- 6. `bill` table
-- --------------------------------------------------------
CREATE TABLE IF NOT EXISTS `bill` (
  `bill_id` INT AUTO_INCREMENT PRIMARY KEY,
  `patient_id` INT NOT NULL,
  `appointment_id` INT, 
  `total_amount` DECIMAL(10, 2) NOT NULL,
  `payment_status` ENUM('UNPAID', 'PAID') DEFAULT 'UNPAID',
  `payment_method` VARCHAR(50) DEFAULT NULL,
  `billing_date` TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  FOREIGN KEY (`patient_id`) REFERENCES `patient`(`patient_id`) ON DELETE CASCADE,
  FOREIGN KEY (`appointment_id`) REFERENCES `appointment`(`appointment_id`) ON DELETE SET NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

INSERT INTO `bill` (`patient_id`, `appointment_id`, `total_amount`, `payment_status`, `payment_method`) VALUES
(1, 1, 800.00, 'PAID', 'Credit Card'),
(5, 5, 800.00, 'PAID', 'UPI'),
(2, 2, 1000.00, 'UNPAID', NULL),
(3, 3, 700.00, 'UNPAID', NULL);

-- --------------------------------------------------------
-- End of Script
-- --------------------------------------------------------
