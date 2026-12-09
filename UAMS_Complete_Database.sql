IF DB_ID('UAMS_DB') IS NOT NULL
BEGIN
    ALTER DATABASE UAMS_DB SET SINGLE_USER WITH ROLLBACK IMMEDIATE;
    DROP DATABASE UAMS_DB;
END;
GO

CREATE DATABASE UAMS_DB;
GO
USE UAMS_DB;
GO

CREATE TABLE Person (
    person_id INT IDENTITY(1,1) PRIMARY KEY,
    full_name VARCHAR(100) NOT NULL,
    cnic VARCHAR(15) UNIQUE NOT NULL,
    dob DATE NOT NULL,
    gender VARCHAR(10) CHECK (gender IN ('M', 'F')),
    email VARCHAR(100) UNIQUE NOT NULL,
    phone VARCHAR(20) NULL
);

CREATE TABLE Department (
    dept_id INT IDENTITY(1,1) PRIMARY KEY,
    dept_code VARCHAR(10) UNIQUE NOT NULL,
    dept_name VARCHAR(100) UNIQUE NOT NULL,
    head_id INT NULL
);

CREATE TABLE Faculty (
    person_id INT PRIMARY KEY FOREIGN KEY REFERENCES Person(person_id),
    designation VARCHAR(50) NOT NULL,
    hire_date DATE NOT NULL,
    dept_id INT NOT NULL FOREIGN KEY REFERENCES Department(dept_id)
);

ALTER TABLE Department
ADD CONSTRAINT FK_Department_Head FOREIGN KEY (head_id) REFERENCES Faculty(person_id);

CREATE TABLE Program (
    program_id INT IDENTITY(1,1) PRIMARY KEY,
    program_name VARCHAR(100) NOT NULL,
    total_credits INT NOT NULL CHECK (total_credits > 0),
    dept_id INT NOT NULL FOREIGN KEY REFERENCES Department(dept_id)
);

CREATE TABLE Student (
    person_id INT PRIMARY KEY FOREIGN KEY REFERENCES Person(person_id),
    roll_no VARCHAR(20) UNIQUE NOT NULL,
    batch VARCHAR(10) NOT NULL,
    admit_date DATE NOT NULL,
    program_id INT NOT NULL FOREIGN KEY REFERENCES Program(program_id),
    status VARCHAR(15) CHECK (status IN ('Active', 'Graduated'))
);

CREATE TABLE Course (
    course_id INT IDENTITY(1,1) PRIMARY KEY,
    course_code VARCHAR(15) UNIQUE NOT NULL,
    title VARCHAR(100) NOT NULL,
    credit_hours INT CHECK (credit_hours BETWEEN 1 AND 4),
    dept_id INT NOT NULL FOREIGN KEY REFERENCES Department(dept_id)
);

CREATE TABLE Prerequisite (
    course_id INT FOREIGN KEY REFERENCES Course(course_id),
    prereq_course_id INT FOREIGN KEY REFERENCES Course(course_id),
    PRIMARY KEY (course_id, prereq_course_id),
    CHECK (course_id <> prereq_course_id)
);

CREATE TABLE Semester (
    semester_id INT IDENTITY(1,1) PRIMARY KEY,
    term VARCHAR(15) NOT NULL,
    academic_year INT NOT NULL,
    start_date DATE NOT NULL,
    end_date DATE NOT NULL,
    CHECK (end_date > start_date),
    UNIQUE (term, academic_year)
);

CREATE TABLE Classroom (
    room_id INT IDENTITY(1,1) PRIMARY KEY,
    building VARCHAR(50) NOT NULL,
    room_no VARCHAR(10) NOT NULL,
    capacity INT CHECK (capacity > 0),
    UNIQUE (building, room_no)
);

CREATE TABLE GradeScale (
    grade_letter VARCHAR(2) PRIMARY KEY,
    min_pct DECIMAL(5,2) NOT NULL,
    max_pct DECIMAL(5,2) NOT NULL,
    grade_points DECIMAL(3,2) NOT NULL,
    is_pass BIT NOT NULL,
    CHECK (max_pct >= min_pct)
);

CREATE TABLE Section (
    section_id INT IDENTITY(1,1) PRIMARY KEY,
    course_id INT NOT NULL FOREIGN KEY REFERENCES Course(course_id),
    semester_id INT NOT NULL FOREIGN KEY REFERENCES Semester(semester_id),
    faculty_id INT NOT NULL FOREIGN KEY REFERENCES Faculty(person_id),
    section_name VARCHAR(5) NOT NULL,
    capacity INT NOT NULL CHECK (capacity > 0),
    UNIQUE (course_id, semester_id, section_name)
);

CREATE TABLE ClassSchedule (
    schedule_id INT IDENTITY(1,1) PRIMARY KEY,
    section_id INT NOT NULL FOREIGN KEY REFERENCES Section(section_id),
    room_id INT NOT NULL FOREIGN KEY REFERENCES Classroom(room_id),
    day_of_week VARCHAR(10) CHECK (day_of_week IN ('Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat')),
    start_time TIME NOT NULL,
    end_time TIME NOT NULL,
    CHECK (end_time > start_time)
);

CREATE TABLE Enrollment (
    enrollment_id INT IDENTITY(1,1) PRIMARY KEY,
    student_id INT NOT NULL FOREIGN KEY REFERENCES Student(person_id),
    section_id INT NOT NULL FOREIGN KEY REFERENCES Section(section_id),
    enroll_date DATE DEFAULT GETDATE(),
    status VARCHAR(15) CHECK (status IN ('Registered', 'Completed', 'Dropped')),
    grade_letter VARCHAR(2) NULL FOREIGN KEY REFERENCES GradeScale(grade_letter),
    UNIQUE (student_id, section_id)
);

CREATE TABLE Assessment (
    assessment_id INT IDENTITY(1,1) PRIMARY KEY,
    section_id INT NOT NULL FOREIGN KEY REFERENCES Section(section_id),
    assessment_type VARCHAR(20) CHECK (assessment_type IN ('Assignment', 'Quiz', 'Midterm', 'Final')),
    total_marks DECIMAL(6,2) CHECK (total_marks > 0),
    weightage DECIMAL(5,2) CHECK (weightage > 0 AND weightage <= 100)
);

CREATE TABLE Marks (
    enrollment_id INT FOREIGN KEY REFERENCES Enrollment(enrollment_id) ON DELETE CASCADE,
    assessment_id INT FOREIGN KEY REFERENCES Assessment(assessment_id),
    marks_obtained DECIMAL(6,2) CHECK (marks_obtained >= 0),
    PRIMARY KEY (enrollment_id, assessment_id)
);
GO

USE UAMS_DB;
GO

-- 1. Grade Scale
INSERT INTO GradeScale VALUES
('A',  85.00, 100.00, 4.00, 1),
('B+', 80.00,  84.99, 3.50, 1),
('B',  75.00,  79.99, 3.00, 1),
('C+', 70.00,  74.99, 2.50, 1),
('C',  60.00,  69.99, 2.00, 1),
('D',  50.00,  59.99, 1.00, 1),
('F',   0.00,  49.99, 0.00, 0);

-- 2. Departments
INSERT INTO Department (dept_code, dept_name) VALUES
('CS', 'Computer Science'),
('EE', 'Electrical Engineering');

-- 3. People (1-2: Faculty, 3-6: Initial Students)
INSERT INTO Person (full_name, cnic, dob, gender, email, phone) VALUES
('Dr. Tariq Mahmood',   '61101-1111111-1', '1980-05-12', 'M', 'tariq.cs@bahria.edu.pk',   '0300-1111111'),
('Dr. Ayesha Khan',     '61101-2222222-2', '1985-08-20', 'F', 'ayesha.cs@bahria.edu.pk',  '0300-2222222'),
('Muhammad Saad Nawaz', '61101-3333333-3', '2004-03-15', 'M', 'saad.nawaz132@gmail.com',  '0301-3333333'),
('Mahnoor Khalid',      '61101-4444444-4', '2004-07-22', 'F', 'manokhalid66@gmail.com',   '0301-4444444'),
('Ali Raza',            '61101-5555555-5', '2003-11-10', 'M', 'ali.raza@student.edu.pk',  '0301-5555555'),
('Zainab Fatima',       '61101-6666666-6', '2004-01-30', 'F', 'zainab.f@student.edu.pk',  '0301-6666666');

-- 4. Faculty & Head of Department
INSERT INTO Faculty VALUES
(1, 'Professor',           '2012-09-01', 1),
(2, 'Associate Professor', '2016-02-15', 1);

UPDATE Department SET head_id = 1 WHERE dept_id = 1;

-- 5. Programs
INSERT INTO Program (program_name, total_credits, dept_id) VALUES
('BS Computer Science',       130, 1),
('BS Electrical Engineering', 136, 2);

-- 6. Initial Students
INSERT INTO Student VALUES
(3, '01-134251-064', '2025', '2025-02-10', 1, 'Active'),
(4, '01-134251-098', '2025', '2025-02-10', 1, 'Active'),
(5, '01-134251-012', '2025', '2025-02-10', 1, 'Active'),
(6, '01-134251-045', '2025', '2025-02-10', 1, 'Active');

-- 7. Courses & Prerequisites
INSERT INTO Course (course_code, title, credit_hours, dept_id) VALUES
('CSC110', 'Programming Fundamentals',     4, 1),
('CSC210', 'Data Structures & Algorithms', 4, 1),
('CSC220', 'Database Management Systems',  4, 1);

INSERT INTO Prerequisite VALUES (2, 1);

-- 8. Semesters & Classrooms
INSERT INTO Semester (term, academic_year, start_date, end_date) VALUES
('Spring', 2026, '2026-02-09', '2026-06-15'),
('Fall',   2026, '2026-09-07', '2027-01-15');

INSERT INTO Classroom (building, room_no, capacity) VALUES
('OC Block', 'Room 204', 45),
('NC Block', 'Lab 03',   40);

-- 9. Sections (1: Spring CSC110, 2: Fall CSC220, 3: Fall CSC210)
INSERT INTO Section (course_id, semester_id, faculty_id, section_name, capacity) VALUES
(1, 1, 1, '4A', 40),
(3, 2, 2, '4A', 40),
(2, 2, 1, '4A', 40);

-- 10. Class Schedules
INSERT INTO ClassSchedule (section_id, room_id, day_of_week, start_time, end_time) VALUES
(2, 1, 'Mon', '09:00', '10:30'),
(2, 2, 'Wed', '11:00', '13:00');

-- 11. Enrollments
INSERT INTO Enrollment (student_id, section_id, status, grade_letter) VALUES
(3, 1, 'Completed',  'A'),
(4, 1, 'Completed',  'A'),
(5, 1, 'Completed',  'F'),
(3, 2, 'Registered', 'A'),
(4, 2, 'Registered', 'B+'),
(5, 2, 'Registered', 'F'),
(6, 2, 'Registered', 'C');

-- 12. Assessments (for Section 2: DBMS)
INSERT INTO Assessment (section_id, assessment_type, total_marks, weightage) VALUES
(2, 'Assignment', 10, 10),
(2, 'Quiz',       10, 10),
(2, 'Midterm',    30, 30),
(2, 'Final',      50, 50);

-- 13. Marks (for Enrollment IDs 4, 5, 6, 7)
INSERT INTO Marks VALUES
(4, 1, 9.5), (4, 2, 9.0), (4, 3, 27.0), (4, 4, 45.0),
(5, 1, 9.0), (5, 2, 8.5), (5, 3, 25.0), (5, 4, 41.0),
(6, 1, 4.0), (6, 2, 3.5), (6, 3, 11.0), (6, 4, 20.0),
(7, 1, 7.0), (7, 2, 6.5), (7, 3, 18.0), (7, 4, 31.0);

-- 14. Generate 100 Additional Realistic Students, Enrollments & Marks
DECLARE @i INT = 1;
DECLARE @NewPersonID INT;
DECLARE @FirstName VARCHAR(50);
DECLARE @LastName VARCHAR(50);
DECLARE @Gender VARCHAR(10);
DECLARE @RollNo VARCHAR(20);
DECLARE @Score DECIMAL(6,2);
DECLARE @Grade VARCHAR(2);
DECLARE @EnrollID INT;

WHILE @i <= 100
BEGIN
    IF @i % 2 = 1
    BEGIN
        SET @Gender = 'M';
        SET @FirstName = CHOOSE((@i % 10) + 1, 'Ahmed', 'Bilal', 'Usman', 'Hamza', 'Hassan', 'Zain', 'Taha', 'Daniyal', 'Subhan', 'Rayyan');
    END
    ELSE
    BEGIN
        SET @Gender = 'F';
        SET @FirstName = CHOOSE((@i % 10) + 1, 'Ayesha', 'Fatima', 'Hira', 'Sana', 'Maryam', 'Zoya', 'Noor', 'Amina', 'Eman', 'Laiba');
    END

    SET @LastName = CHOOSE((@i % 10) + 1, 'Khan', 'Ahmed', 'Malik', 'Raza', 'Siddiqui', 'Javed', 'Tariq', 'Iqbal', 'Butt', 'Sheikh');
    SET @RollNo = '01-134251-' + RIGHT('000' + CAST(100 + @i AS VARCHAR), 3);

    INSERT INTO Person (full_name, cnic, dob, gender, email, phone)
    VALUES (
        @FirstName + ' ' + @LastName + ' ' + CAST(@i AS VARCHAR),
        '61101-' + RIGHT('0000000' + CAST(7000000 + @i AS VARCHAR), 7) + '-1',
        DATEADD(DAY, -(@i * 15), '2005-06-01'),
        @Gender,
        LOWER(@FirstName) + '.' + LOWER(@LastName) + CAST(@i AS VARCHAR) + '@student.bahria.edu.pk',
        '0302-' + RIGHT('0000000' + CAST(1000000 + @i AS VARCHAR), 7)
    );

    SET @NewPersonID = SCOPE_IDENTITY();

    INSERT INTO Student (person_id, roll_no, batch, admit_date, program_id, status)
    VALUES (
        @NewPersonID,
        @RollNo,
        CASE WHEN @i <= 60 THEN '2025' ELSE '2024' END,
        '2025-02-10',
        CASE WHEN @i <= 70 THEN 1 ELSE 2 END,
        'Active'
    );

    INSERT INTO Enrollment (student_id, section_id, status, grade_letter)
    VALUES (
        @NewPersonID,
        1,
        'Completed',
        CASE WHEN @i % 12 = 0 THEN 'F' WHEN @i % 3 = 0 THEN 'A' ELSE 'B' END
    );

    SET @Score = 38.0 + ((@i * 17) % 58);
    SET @Grade = CASE
        WHEN @Score >= 85 THEN 'A'
        WHEN @Score >= 80 THEN 'B+'
        WHEN @Score >= 75 THEN 'B'
        WHEN @Score >= 70 THEN 'C+'
        WHEN @Score >= 60 THEN 'C'
        WHEN @Score >= 50 THEN 'D'
        ELSE 'F'
    END;

    INSERT INTO Enrollment (student_id, section_id, status, grade_letter)
    VALUES (@NewPersonID, 2, 'Registered', @Grade);

    SET @EnrollID = SCOPE_IDENTITY();

    INSERT INTO Marks VALUES
    (@EnrollID, 1, ROUND(@Score * 0.10, 1)),
    (@EnrollID, 2, ROUND(@Score * 0.10, 1)),
    (@EnrollID, 3, ROUND(@Score * 0.30, 1)),
    (@EnrollID, 4, ROUND(@Score * 0.50, 1));

    SET @i = @i + 1;
END;

-- 15. Generate 10 Additional Teachers (Person + Faculty)
DECLARE @t INT = 1;
DECLARE @NewFacultyPersonID INT;
DECLARE @FacFirstName VARCHAR(50);
DECLARE @FacLastName VARCHAR(50);
DECLARE @FacGender VARCHAR(10);
DECLARE @Designation VARCHAR(50);
DECLARE @DeptID INT;

WHILE @t <= 10
BEGIN
    IF @t % 2 = 1
    BEGIN
        SET @FacGender = 'M';
        SET @FacFirstName = CHOOSE((@t % 5) + 1, 'Dr. Kamran', 'Dr. Farhan', 'Sir Waqas', 'Dr. Adeel', 'Sir Salman');
    END
    ELSE
    BEGIN
        SET @FacGender = 'F';
        SET @FacFirstName = CHOOSE((@t % 5) + 1, 'Dr. Sadia', 'Ma''am Mehreen', 'Dr. Rubina', 'Ma''am Humaira', 'Dr. Sana');
    END

    SET @FacLastName = CHOOSE((@t % 10) + 1, 'Abbasi', 'Qureshi', 'Chaudhry', 'Hashmi', 'Mirza', 'Baig', 'Gillani', 'Farooq', 'Saeed', 'Zafar');
    SET @Designation = CASE
        WHEN @t IN (1, 2) THEN 'Professor'
        WHEN @t IN (3, 4, 5) THEN 'Associate Professor'
        WHEN @t IN (6, 7, 8) THEN 'Assistant Professor'
        ELSE 'Lecturer'
    END;
    SET @DeptID = CASE WHEN @t <= 6 THEN 1 ELSE 2 END;

    INSERT INTO Person (full_name, cnic, dob, gender, email, phone)
    VALUES (
        @FacFirstName + ' ' + @FacLastName,
        '61101-' + RIGHT('0000000' + CAST(8000000 + @t AS VARCHAR), 7) + '-2',
        DATEADD(YEAR, -(28 + (@t * 2)), '2026-01-01'),
        @FacGender,
        'faculty' + CAST(@t AS VARCHAR) + '.' + LOWER(@FacLastName) + '@bahria.edu.pk',
        '0300-' + RIGHT('0000000' + CAST(8000000 + @t AS VARCHAR), 7)
    );

    SET @NewFacultyPersonID = SCOPE_IDENTITY();

    INSERT INTO Faculty (person_id, designation, hire_date, dept_id)
    VALUES (
        @NewFacultyPersonID,
        @Designation,
        DATEADD(YEAR, -(@t % 10) - 1, '2026-09-01'),
        @DeptID
    );

    SET @t = @t + 1;
END;
GO

-- ============================================================
-- QUERIES, VIEWS & PREDICTIVE ANALYTICS
-- ============================================================

SELECT p.full_name, s.roll_no, s.batch, s.status
FROM Student s
JOIN Person p ON s.person_id = p.person_id;

SELECT 
    c.course_code,
    c.title AS course_name,
    p.full_name AS instructor,
    cs.day_of_week,
    cs.start_time,
    cs.end_time,
    r.building + ' - ' + r.room_no AS classroom
FROM ClassSchedule cs
JOIN Section s   ON cs.section_id = s.section_id
JOIN Course c    ON s.course_id = c.course_id
JOIN Person p    ON s.faculty_id = p.person_id
JOIN Classroom r ON cs.room_id = r.room_id;

SELECT 
    p.full_name AS faculty_name,
    f.designation,
    COUNT(s.section_id) AS total_sections_taught
FROM Faculty f
JOIN Person p       ON f.person_id = p.person_id
LEFT JOIN Section s ON f.person_id = s.faculty_id
GROUP BY p.full_name, f.designation;

SELECT 
    st.roll_no,
    p.full_name,
    SUM(m.marks_obtained) AS total_marks,
    e.grade_letter
FROM Enrollment e
JOIN Student st ON e.student_id = st.person_id
JOIN Person p   ON st.person_id = p.person_id
JOIN Marks m    ON e.enrollment_id = m.enrollment_id
WHERE e.section_id = 2
GROUP BY st.roll_no, p.full_name, e.grade_letter
ORDER BY total_marks DESC;

SELECT 
    p.full_name,
    SUM(m.marks_obtained) AS student_total
FROM Enrollment e
JOIN Person p ON e.student_id = p.person_id
JOIN Marks m  ON e.enrollment_id = m.enrollment_id
WHERE e.section_id = 2
GROUP BY p.full_name
HAVING SUM(m.marks_obtained) > (
    SELECT AVG(student_sum)
    FROM (
        SELECT SUM(marks_obtained) AS student_sum
        FROM Marks m2
        JOIN Enrollment e2 ON m2.enrollment_id = e2.enrollment_id
        WHERE e2.section_id = 2
        GROUP BY e2.student_id
    ) AS AvgTable
);
GO

CREATE VIEW vw_StudentTranscript AS
SELECT 
    st.roll_no,
    p.full_name AS student_name,
    sem.term + ' ' + CAST(sem.academic_year AS VARCHAR) AS semester,
    c.course_code,
    c.title AS course_title,
    c.credit_hours,
    e.grade_letter,
    gs.grade_points,
    (c.credit_hours * gs.grade_points) AS quality_points
FROM Enrollment e
JOIN Student st         ON e.student_id = st.person_id
JOIN Person p           ON st.person_id = p.person_id
JOIN Section s          ON e.section_id = s.section_id
JOIN Course c           ON s.course_id = c.course_id
JOIN Semester sem       ON s.semester_id = sem.semester_id
LEFT JOIN GradeScale gs ON e.grade_letter = gs.grade_letter;
GO

SELECT 
    roll_no,
    student_name,
    SUM(credit_hours) AS total_credits,
    CAST(SUM(quality_points) / SUM(credit_hours) AS DECIMAL(3,2)) AS CGPA
FROM vw_StudentTranscript
WHERE grade_letter IS NOT NULL
GROUP BY roll_no, student_name;
GO

CREATE OR ALTER VIEW vw_StudentsAtRisk AS
SELECT 
    st.roll_no,
    p.full_name,
    c.course_code,
    e.grade_letter,
    CASE 
        WHEN gs.grade_points = 0.00 THEN 'High Risk (Failed Course)'
        WHEN gs.grade_points <= 2.00 THEN 'Moderate Risk (Low Grade)'
        ELSE 'On Track'
    END AS risk_status
FROM Enrollment e
JOIN Student st    ON e.student_id = st.person_id
JOIN Person p      ON st.person_id = p.person_id
JOIN Section s     ON e.section_id = s.section_id
JOIN Course c      ON s.course_id = c.course_id
JOIN GradeScale gs ON e.grade_letter = gs.grade_letter
WHERE gs.grade_points <= 2.00;
GO

SELECT * FROM vw_StudentsAtRisk;
GO

SELECT 
    st.roll_no,
    p.full_name,
    c.course_code,
    SUM(m.marks_obtained) AS current_score,
    CASE 
        WHEN SUM(m.marks_obtained) >= 80 THEN 'Predicted A/B+ (Low Risk)'
        WHEN SUM(m.marks_obtained) >= 60 THEN 'Predicted C/C+ (Moderate Risk)'
        WHEN SUM(m.marks_obtained) >= 50 THEN 'Predicted D (Borderline Risk)'
        ELSE 'Predicted F (High Failure Risk)'
    END AS predictive_outcome
FROM Enrollment e
JOIN Student st ON e.student_id = st.person_id
JOIN Person p   ON st.person_id = p.person_id
JOIN Section s  ON e.section_id = s.section_id
JOIN Course c   ON s.course_id = c.course_id
JOIN Marks m    ON e.enrollment_id = m.enrollment_id
WHERE e.section_id = 2
GROUP BY st.roll_no, p.full_name, c.course_code;
GO