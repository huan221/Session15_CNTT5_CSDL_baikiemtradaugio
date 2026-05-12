CREATE DATABASE student_management;
USE student_management;
CREATE TABLE students (
    student_id VARCHAR(5) PRIMARY KEY,
    full_name VARCHAR(50) NOT NULL,
    total_debt DECIMAL(10,2) DEFAULT 0
);
CREATE TABLE subjects (
    subject_id VARCHAR(5) PRIMARY KEY,
    subject_name VARCHAR(50) NOT NULL,
    credits INT,
    CHECK (credits > 0)
);
CREATE TABLE grades (
    student_id VARCHAR(5),
    subject_id VARCHAR(5),
    score DECIMAL(4,2),
    
    PRIMARY KEY (student_id, subject_id),

    FOREIGN KEY (student_id) REFERENCES students(student_id),
    FOREIGN KEY (subject_id) REFERENCES subjects(subject_id),

    CHECK (score BETWEEN 0 AND 10)
);
CREATE TABLE grade_log (
    log_id INT AUTO_INCREMENT PRIMARY KEY,
    student_id VARCHAR(5),
    old_score DECIMAL(4,2),
    new_score DECIMAL(4,2),
    change_date DATETIME DEFAULT CURRENT_TIMESTAMP,

    FOREIGN KEY (student_id) REFERENCES students(student_id)
);
INSERT INTO students (student_id, full_name, total_debt) VALUES
('SV01', 'Nguyen Van An', 6000000),
('SV03', 'Tran Minh Duc', 3000000),
('SV04', 'Le Thu Ha', 0);


INSERT INTO subjects (subject_id, subject_name, credits) VALUES
('MH01', 'Co so du lieu', 3),
('MH02', 'Lap trinh Java', 4),
('MH03', 'Thiet ke Web', 3);


INSERT INTO grades (student_id, subject_id, score) VALUES
('SV01', 'MH01', 8.5),
('SV01', 'MH02', 3.5),
('SV03', 'MH01', 7.0),
('SV04', 'MH03', 2.5);
DELIMITER $$

CREATE TRIGGER tg_check_score
BEFORE INSERT ON grades
FOR EACH ROW
BEGIN
    IF NEW.score < 0 THEN
        SET NEW.score = 0;
    ELSEIF NEW.score > 10 THEN
        SET NEW.score = 10;
    END IF;
END $$

DELIMITER ;
START TRANSACTION;

INSERT INTO students (student_id, full_name)
VALUES ('SV02', 'Ha Bich Ngoc');

UPDATE students
SET total_debt = 5000000
WHERE student_id = 'SV02';

COMMIT;
DELIMITER $$

CREATE TRIGGER tg_log_grade_update
AFTER UPDATE ON grades
FOR EACH ROW
BEGIN
    IF OLD.score <> NEW.score THEN
        INSERT INTO grade_log (student_id, old_score, new_score, change_date)
        VALUES (OLD.student_id, OLD.score, NEW.score, NOW());
    END IF;
END $$

DELIMITER ;
DELIMITER $$

CREATE PROCEDURE sp_pay_tuition()
BEGIN
    DECLARE current_debt DECIMAL(10,2);

    START TRANSACTION;

    -- Lấy nợ hiện tại
    SELECT total_debt INTO current_debt
    FROM students
    WHERE student_id = 'SV01';

    -- Trừ tiền
    SET current_debt = current_debt - 2000000;

    -- Kiểm tra
    IF current_debt < 0 THEN
        ROLLBACK;
    ELSE
        UPDATE students
        SET total_debt = current_debt
        WHERE student_id = 'SV01';

        COMMIT;
    END IF;
END $$

DELIMITER ;
CALL sp_pay_tuition();
DELIMITER $$

CREATE TRIGGER tg_prevent_pass_update
BEFORE UPDATE ON grades
FOR EACH ROW
BEGIN
    IF OLD.score >= 4.0 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Khong duoc sua diem vi sinh vien da qua mon';
    END IF;
END $$

DELIMITER ;