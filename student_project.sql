--SQL TABLE CREATION--
CREATE DATABASE student_project;
USE student_project;

-- 1. Tables
CREATE TABLE students (
    student_id INT AUTO_INCREMENT PRIMARY KEY,
    name VARCHAR(100) NOT NULL,
    age INT,
    gender VARCHAR(10)
);

CREATE TABLE courses (
    course_id INT AUTO_INCREMENT PRIMARY KEY,
    course_name VARCHAR(100) NOT NULL,
    credits INT
);

CREATE TABLE enrollment (
    enroll_id INT AUTO_INCREMENT PRIMARY KEY,
    student_id INT,
    course_id INT,
    enroll_date DATE,
    UNIQUE(student_id, course_id),
    FOREIGN KEY (student_id) REFERENCES students(student_id),
    FOREIGN KEY (course_id) REFERENCES courses(course_id)
);

CREATE TABLE exams (
    exam_id INT AUTO_INCREMENT PRIMARY KEY,
    student_id INT,
    course_id INT,
    exam_date DATE,
    FOREIGN KEY (student_id) REFERENCES students(student_id),
    FOREIGN KEY (course_id) REFERENCES courses(course_id)
);

CREATE TABLE results (
    result_id INT AUTO_INCREMENT PRIMARY KEY,
    exam_id INT UNIQUE,
    marks INT,
    grade CHAR(2),
    FOREIGN KEY (exam_id) REFERENCES exams(exam_id)
);

-- 2. Sample data
INSERT INTO students (name, age, gender) VALUES
('Arjun', 20, 'Male'),
('Nayana', 21, 'Female'),
('Ravi', 22, 'Male'),
('Divya', 20, 'Female'),
('Kiran', 23, 'Male');

INSERT INTO courses (course_name, credits) VALUES
('Database Systems', 4),
('Python Programming', 3),
('Statistics', 4),
('Machine Learning', 5),
('Computer Networks', 3);

INSERT INTO enrollment (student_id, course_id, enroll_date) VALUES
(1, 1, '2024-01-15'),
(1, 2, '2024-01-16'),
(2, 1, '2024-01-15'),
(3, 3, '2024-01-20'),
(4, 4, '2024-01-22');

INSERT INTO exams (student_id, course_id, exam_date) VALUES
(1, 1, '2024-02-20'),
(1, 2, '2024-02-21'),
(2, 1, '2024-02-20'),
(4, 4, '2024-02-25');

INSERT INTO results (exam_id, marks, grade) VALUES
(1, 85, 'A'),
(2, 78, 'B'),
(3, 92, 'A'),
(4, 65, 'C');


-- 1. List all students
SELECT * FROM students;

-- 2. Show all courses
SELECT * FROM courses;

-- 3. Students enrolled in "Database Systems"
SELECT s.student_id, s.name, c.course_name
FROM students s
JOIN enrollment e ON s.student_id = e.student_id
JOIN courses c ON e.course_id = c.course_id
WHERE c.course_name = 'Database Systems';

-- 4. Count total students enrolled in each course
SELECT c.course_name, COUNT(e.student_id) AS total_students
FROM courses c
LEFT JOIN enrollment e ON c.course_id = e.course_id
GROUP BY c.course_id, c.course_name;

-- 5. Display exam marks with student & course
SELECT s.name AS student_name,
       c.course_name,
       ex.exam_date,
       r.marks,
       r.grade
FROM results r
JOIN exams ex ON r.exam_id = ex.exam_id
JOIN students s ON ex.student_id = s.student_id
JOIN courses c ON ex.course_id = c.course_id;

-- 6. Highest scoring student
SELECT s.name AS student_name,
       c.course_name,
       r.marks
FROM results r
JOIN exams ex ON r.exam_id = ex.exam_id
JOIN students s ON ex.student_id = s.student_id
JOIN courses c ON ex.course_id = c.course_id
WHERE r.marks = (SELECT MAX(marks) FROM results);

-- 7. Students not enrolled in any course
SELECT s.student_id, s.name
FROM students s
LEFT JOIN enrollment e ON s.student_id = e.student_id
WHERE e.student_id IS NULL;

-- 8. Courses with no exams conducted
SELECT c.course_id, c.course_name
FROM courses c
LEFT JOIN exams ex ON c.course_id = ex.course_id
WHERE ex.exam_id IS NULL;

-- 9. Average marks per course
SELECT c.course_name,
       ROUND(AVG(r.marks), 2) AS average_marks
FROM results r
JOIN exams ex ON r.exam_id = ex.exam_id
JOIN courses c ON ex.course_id = c.course_id
GROUP BY c.course_id, c.course_name;

-- 10. Students with grade 'A'
SELECT DISTINCT s.student_id,
       s.name,
       r.grade
FROM results r
JOIN exams ex ON r.exam_id = ex.exam_id
JOIN students s ON ex.student_id = s.student_id
WHERE r.grade = 'A';

-- 11. List exams conducted in February
SELECT ex.exam_id,
       s.name AS student_name,
       c.course_name,
       ex.exam_date
FROM exams ex
JOIN students s ON ex.student_id = s.student_id
JOIN courses c ON ex.course_id = c.course_id
WHERE MONTH(ex.exam_date) = 2;

-- 12. Convert marks -> auto grade
SELECT r.result_id,
       s.name AS student_name,
       c.course_name,
       r.marks,
       CASE
           WHEN r.marks >= 85 THEN 'A'
           WHEN r.marks >= 70 THEN 'B'
           WHEN r.marks >= 50 THEN 'C'
           ELSE 'F'
       END AS auto_grade
FROM results r
JOIN exams ex ON r.exam_id = ex.exam_id
JOIN students s ON ex.student_id = s.student_id
JOIN courses c ON ex.course_id = c.course_id;

-- Optional update to store grades automatically in the table
UPDATE results r
JOIN (
    SELECT result_id,
           CASE
               WHEN marks >= 85 THEN 'A'
               WHEN marks >= 70 THEN 'B'
               WHEN marks >= 50 THEN 'C'
               ELSE 'F'
           END AS new_grade
    FROM results
) g ON r.result_id = g.result_id
SET r.grade = g.new_grade;

-- 13. Show student with most enrollments
SELECT s.student_id,
       s.name,
       COUNT(e.course_id) AS total_enrollments
FROM students s
JOIN enrollment e ON s.student_id = e.student_id
GROUP BY s.student_id, s.name
ORDER BY total_enrollments DESC
LIMIT 1;
