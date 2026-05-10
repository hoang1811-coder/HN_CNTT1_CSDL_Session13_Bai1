-- =========================================================
-- RIKKEI CLINIC DB
-- BÀI: FIX TRIGGER ĐỔI LỊCH KHÁM VỀ QUÁ KHỨ
-- =========================================================

DROP DATABASE IF EXISTS RikkeiClinicDB;
CREATE DATABASE RikkeiClinicDB;
USE RikkeiClinicDB;

-- tạo bảng
CREATE TABLE Patients (
    patient_id INT PRIMARY KEY,
    full_name VARCHAR(100) NOT NULL,
    phone VARCHAR(15) UNIQUE NOT NULL,
    date_of_birth DATE
);

CREATE TABLE Employees (
    employee_id INT PRIMARY KEY,
    full_name VARCHAR(100) NOT NULL,
    position VARCHAR(50) NOT NULL,
    salary DECIMAL(18,2) NOT NULL
);

CREATE TABLE Appointments (
    appointment_id INT PRIMARY KEY,
    patient_id INT NOT NULL,
    doctor_id INT NOT NULL,
    appointment_date DATETIME NOT NULL,
    status VARCHAR(20) NOT NULL DEFAULT 'Pending',
    FOREIGN KEY (patient_id) REFERENCES Patients(patient_id),
    FOREIGN KEY (doctor_id) REFERENCES Employees(employee_id)
);


INSERT INTO Patients (patient_id, full_name, phone, date_of_birth) VALUES
(1, 'Nguyen Van An', '0901111222', '1990-05-15'),
(2, 'Tran Thi Binh', '0912222333', '1985-08-20'),
(3, 'Le Hoang Cuong', '0923333444', '2000-12-01');

INSERT INTO Employees (employee_id, full_name, position, salary) VALUES
(101, 'Dr. Hoang Minh', 'Doctor', 20000.00),
(102, 'Dr. Lan Anh', 'Doctor', 25000.00);

INSERT INTO Appointments 
(appointment_id, patient_id, doctor_id, appointment_date, status)
VALUES
(104, 1, 101, '2026-06-10 08:30:00', 'Pending'),
(105, 2, 102, '2026-05-01 09:00:00', 'Completed'),
(106, 3, 101, '2026-05-02 10:00:00', 'Cancelled');

DELIMITER //

CREATE TRIGGER PreventPastAppointments
BEFORE UPDATE ON Appointments
FOR EACH ROW
BEGIN
    /*
        LỖI:
        OLD.appointment_date là ngày cũ trong DB
        Nếu ngày cũ ở tương lai thì điều kiện luôn FALSE
        => Không chặn được việc update về quá khứ
    */

    IF OLD.appointment_date < NOW() THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Loi: Khong duoc doi lich vao qua khu';
    END IF;
END //

DELIMITER ;


UPDATE Appointments
SET appointment_date = '2024-01-01 08:00:00'
WHERE appointment_id = 104;

-- Kiểm tra kết quả -> BUG xảy ra
SELECT * 
FROM Appointments
WHERE appointment_id = 104;


/*
2. Lỗi ở đây

- OLD.appointment_date:
  Là ngày khám cũ trước khi cập nhật.

- NEW.appointment_date:
  Là ngày khám mới mà người dùng muốn đổi sang.

Trigger cũ dùng OLD.appointment_date để so sánh với NOW()
nên chỉ kiểm tra lịch cũ có ở quá khứ hay không.

Trong khi điều cần kiểm tra phải là:
NEW.appointment_date < NOW()

=> Vì vậy hệ thống không chặn được việc đổi lịch về quá khứ.
*/

-- sửa lỗi
-- Xóa trigger sai
DROP TRIGGER IF EXISTS PreventPastAppointments;

-- Tạo lại trigger đúng logic
DELIMITER //

CREATE TRIGGER PreventPastAppointments
BEFORE UPDATE ON Appointments
FOR EACH ROW
BEGIN
    IF NEW.appointment_date < NOW() THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Khong duoc doi lich kham ve thoi diem trong qua khu';
    END IF;

END //

DELIMITER ;

SELECT * 
FROM Appointments
WHERE appointment_id = 104;