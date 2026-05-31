-- =================================================================
-- FAPANESE DATABASE - TEST DATA INSERTION SCRIPT
-- =================================================================
-- This script inserts test data for:
-- - Roles
-- - Admin User
-- - Lecturer Users
-- - Student Users
-- - Courses
-- - Classes (ClassCourse)
-- - Student Enrollments
-- =================================================================

-- STEP 1: INSERT ROLES
-- =================================================================
IF NOT EXISTS (SELECT 1 FROM roles WHERE RoleName = 'Admin')
INSERT INTO roles (RoleName, [Description]) 
VALUES 
('Admin', 'Administrator role'),
('Lecturer', 'Lecturer role'),
('Student', 'Student role');

-- STEP 2: INSERT ADMIN USER
-- =================================================================
-- Password: Admin@123456 (hashed using BCrypt)
-- Note: You need to hash the password before inserting.
-- For testing, use a BCrypt tool or the application's AuthService to generate the hash

DECLARE @AdminId UNIQUEIDENTIFIER = NEWID();

IF NOT EXISTS (SELECT 1 FROM users WHERE Email = 'admin@fapanese.com')
BEGIN
    INSERT INTO users (Id, Email, PasswordHash, [Status], created_at)
    VALUES 
    (@AdminId, 'admin@fapanese.com', '$2a$11$abc123...', 3, GETUTCDATE());
    
    INSERT INTO user_roles (UserId, RoleName)
    VALUES (@AdminId, 'Admin');
END

-- STEP 3: INSERT LECTURER USERS
-- =================================================================
-- Lecturer 1: Tanaka Yuki
DECLARE @Lecturer1UserId UNIQUEIDENTIFIER = NEWID();
DECLARE @Lecturer1Id UNIQUEIDENTIFIER = @Lecturer1UserId;

IF NOT EXISTS (SELECT 1 FROM users WHERE Email = 'tanaka.yuki@fapanese.com')
BEGIN
    INSERT INTO users (Id, Email, PasswordHash, [Status], created_at)
    VALUES (@Lecturer1UserId, 'tanaka.yuki@fapanese.com', '$2a$11$lecture1...', 3, GETUTCDATE());
    
    INSERT INTO lecturers (Id, FirstName, LastName, Expertise, AvtUrl, Bio, DateOfBirth)
    VALUES (@Lecturer1Id, 'Yuki', 'Tanaka', 'Japanese Grammar & Literature', 
            'https://example.com/avatar/tanaka.jpg', 'Experienced Japanese language instructor', CAST('1985-05-15' AS DateOnly));
    
    INSERT INTO user_roles (UserId, RoleName)
    VALUES (@Lecturer1UserId, 'Lecturer');
END

-- Lecturer 2: Suzuki Haruka
DECLARE @Lecturer2UserId UNIQUEIDENTIFIER = NEWID();
DECLARE @Lecturer2Id UNIQUEIDENTIFIER = @Lecturer2UserId;

IF NOT EXISTS (SELECT 1 FROM users WHERE Email = 'suzuki.haruka@fapanese.com')
BEGIN
    INSERT INTO users (Id, Email, PasswordHash, [Status], created_at)
    VALUES (@Lecturer2UserId, 'suzuki.haruka@fapanese.com', '$2a$11$lecture2...', 3, GETUTCDATE());
    
    INSERT INTO lecturers (Id, FirstName, LastName, Expertise, AvtUrl, Bio, DateOfBirth)
    VALUES (@Lecturer2Id, 'Haruka', 'Suzuki', 'Japanese Pronunciation & Speaking', 
            'https://example.com/avatar/suzuki.jpg', 'Specialist in Japanese pronunciation', CAST('1990-08-22' AS DateOnly));
    
    INSERT INTO user_roles (UserId, RoleName)
    VALUES (@Lecturer2UserId, 'Lecturer');
END

-- Lecturer 3: Yamamoto Takeshi
DECLARE @Lecturer3UserId UNIQUEIDENTIFIER = NEWID();
DECLARE @Lecturer3Id UNIQUEIDENTIFIER = @Lecturer3UserId;

IF NOT EXISTS (SELECT 1 FROM users WHERE Email = 'yamamoto.takeshi@fapanese.com')
BEGIN
    INSERT INTO users (Id, Email, PasswordHash, [Status], created_at)
    VALUES (@Lecturer3UserId, 'yamamoto.takeshi@fapanese.com', '$2a$11$lecture3...', 3, GETUTCDATE());
    
    INSERT INTO lecturers (Id, FirstName, LastName, Expertise, AvtUrl, Bio, DateOfBirth)
    VALUES (@Lecturer3Id, 'Takeshi', 'Yamamoto', 'Japanese Kanji & Writing', 
            'https://example.com/avatar/yamamoto.jpg', 'Expert in Japanese writing system', CAST('1988-03-10' AS DateOnly));
    
    INSERT INTO user_roles (UserId, RoleName)
    VALUES (@Lecturer3UserId, 'Lecturer');
END

-- STEP 4: INSERT COURSES
-- =================================================================
IF NOT EXISTS (SELECT 1 FROM course WHERE Code = 'JP-N5')
INSERT INTO course (course_name, [description], imgUrl, price, [level], code, title, duration)
VALUES 
('Beginner Japanese N5', 'Learn basic Japanese - JLPT N5 level', 'https://example.com/img/n5.jpg', '49.99', 'N5', 'JP-N5', 'Japanese for Beginners', '12 weeks'),
('Elementary Japanese N4', 'Elementary Japanese - JLPT N4 level', 'https://example.com/img/n4.jpg', '59.99', 'N4', 'JP-N4', 'Japanese Elementary', '12 weeks'),
('Intermediate Japanese N3', 'Intermediate Japanese - JLPT N3 level', 'https://example.com/img/n3.jpg', '69.99', 'N3', 'JP-N3', 'Japanese Intermediate', '16 weeks'),
('Advanced Japanese N2', 'Advanced Japanese - JLPT N2 level', 'https://example.com/img/n2.jpg', '79.99', 'N2', 'JP-N2', 'Japanese Advanced', '16 weeks');

-- Get Course IDs for later use
DECLARE @CourseN5Id BIGINT = (SELECT TOP 1 Id FROM course WHERE Code = 'JP-N5');
DECLARE @CourseN4Id BIGINT = (SELECT TOP 1 Id FROM course WHERE Code = 'JP-N4');
DECLARE @CourseN3Id BIGINT = (SELECT TOP 1 Id FROM course WHERE Code = 'JP-N3');

-- STEP 5: INSERT STUDENT USERS
-- =================================================================
-- Student 1: Nguyen Van A
DECLARE @Student1UserId UNIQUEIDENTIFIER = NEWID();
DECLARE @Student1Id UNIQUEIDENTIFIER = @Student1UserId;

IF NOT EXISTS (SELECT 1 FROM users WHERE Email = 'nguyenvana@fapanese.com')
BEGIN
    INSERT INTO users (Id, Email, PasswordHash, [Status], created_at)
    VALUES (@Student1UserId, 'nguyenvana@fapanese.com', '$2a$11$student1...', 3, GETUTCDATE());
    
    INSERT INTO students (Id, FirstName, LastName, AvtUrl, DateOfBirth, StudentCode, Campus)
    VALUES (@Student1Id, 'Van A', 'Nguyen', 'https://example.com/avatar/student1.jpg', 
            CAST('2005-01-15' AS DateOnly), 'SV001', 'Hanoi');
    
    INSERT INTO user_roles (UserId, RoleName)
    VALUES (@Student1UserId, 'Student');
END

-- Student 2: Tran Thi B
DECLARE @Student2UserId UNIQUEIDENTIFIER = NEWID();
DECLARE @Student2Id UNIQUEIDENTIFIER = @Student2UserId;

IF NOT EXISTS (SELECT 1 FROM users WHERE Email = 'tranthib@fapanese.com')
BEGIN
    INSERT INTO users (Id, Email, PasswordHash, [Status], created_at)
    VALUES (@Student2UserId, 'tranthib@fapanese.com', '$2a$11$student2...', 3, GETUTCDATE());
    
    INSERT INTO students (Id, FirstName, LastName, AvtUrl, DateOfBirth, StudentCode, Campus)
    VALUES (@Student2Id, 'Thi B', 'Tran', 'https://example.com/avatar/student2.jpg', 
            CAST('2004-05-20' AS DateOnly), 'SV002', 'Ho Chi Minh');
    
    INSERT INTO user_roles (UserId, RoleName)
    VALUES (@Student2UserId, 'Student');
END

-- Student 3: Pham Van C
DECLARE @Student3UserId UNIQUEIDENTIFIER = NEWID();
DECLARE @Student3Id UNIQUEIDENTIFIER = @Student3UserId;

IF NOT EXISTS (SELECT 1 FROM users WHERE Email = 'phamvanc@fapanese.com')
BEGIN
    INSERT INTO users (Id, Email, PasswordHash, [Status], created_at)
    VALUES (@Student3UserId, 'phamvanc@fapanese.com', '$2a$11$student3...', 3, GETUTCDATE());
    
    INSERT INTO students (Id, FirstName, LastName, AvtUrl, DateOfBirth, StudentCode, Campus)
    VALUES (@Student3Id, 'Van C', 'Pham', 'https://example.com/avatar/student3.jpg', 
            CAST('2003-09-12' AS DateOnly), 'SV003', 'Da Nang');
    
    INSERT INTO user_roles (UserId, RoleName)
    VALUES (@Student3UserId, 'Student');
END

-- Student 4: Le Thi D
DECLARE @Student4UserId UNIQUEIDENTIFIER = NEWID();
DECLARE @Student4Id UNIQUEIDENTIFIER = @Student4UserId;

IF NOT EXISTS (SELECT 1 FROM users WHERE Email = 'lethid@fapanese.com')
BEGIN
    INSERT INTO users (Id, Email, PasswordHash, [Status], created_at)
    VALUES (@Student4UserId, 'lethid@fapanese.com', '$2a$11$student4...', 3, GETUTCDATE());
    
    INSERT INTO students (Id, FirstName, LastName, AvtUrl, DateOfBirth, StudentCode, Campus)
    VALUES (@Student4Id, 'Thi D', 'Le', 'https://example.com/avatar/student4.jpg', 
            CAST('2005-03-08' AS DateOnly), 'SV004', 'Hanoi');
    
    INSERT INTO user_roles (UserId, RoleName)
    VALUES (@Student4UserId, 'Student');
END

-- Student 5: Hoang Van E
DECLARE @Student5UserId UNIQUEIDENTIFIER = NEWID();
DECLARE @Student5Id UNIQUEIDENTIFIER = @Student5UserId;

IF NOT EXISTS (SELECT 1 FROM users WHERE Email = 'hoangvane@fapanese.com')
BEGIN
    INSERT INTO users (Id, Email, PasswordHash, [Status], created_at)
    VALUES (@Student5UserId, 'hoangvane@fapanese.com', '$2a$11$student5...', 3, GETUTCDATE());
    
    INSERT INTO students (Id, FirstName, LastName, AvtUrl, DateOfBirth, StudentCode, Campus)
    VALUES (@Student5Id, 'Van E', 'Hoang', 'https://example.com/avatar/student5.jpg', 
            CAST('2004-11-25' AS DateOnly), 'SV005', 'Ho Chi Minh');
    
    INSERT INTO user_roles (UserId, RoleName)
    VALUES (@Student5UserId, 'Student');
END

-- STEP 6: INSERT CLASS COURSES
-- =================================================================
IF NOT EXISTS (SELECT 1 FROM class_course WHERE class_name = 'Class N5-001')
INSERT INTO class_course (class_name, semester, course_id, lecturer_id)
VALUES 
('Class N5-001', 'Spring 2024', @CourseN5Id, @Lecturer1Id),
('Class N5-002', 'Spring 2024', @CourseN5Id, @Lecturer2Id),
('Class N4-001', 'Spring 2024', @CourseN4Id, @Lecturer1Id),
('Class N3-001', 'Summer 2024', @CourseN3Id, @Lecturer3Id);

-- Get ClassCourse IDs for later use
DECLARE @ClassN5001Id BIGINT = (SELECT TOP 1 Id FROM class_course WHERE class_name = 'Class N5-001');
DECLARE @ClassN5002Id BIGINT = (SELECT TOP 1 Id FROM class_course WHERE class_name = 'Class N5-002');
DECLARE @ClassN4001Id BIGINT = (SELECT TOP 1 Id FROM class_course WHERE class_name = 'Class N4-001');

-- STEP 7: INSERT STUDENT CLASS ENROLLMENTS
-- =================================================================
IF NOT EXISTS (SELECT 1 FROM student_class WHERE StudentId = @Student1Id AND ClassCourseId = @ClassN5001Id)
INSERT INTO student_class (StudentId, ClassCourseId, enroll_date)
VALUES 
(@Student1Id, @ClassN5001Id, GETUTCDATE()),
(@Student2Id, @ClassN5001Id, GETUTCDATE()),
(@Student3Id, @ClassN5002Id, GETUTCDATE()),
(@Student4Id, @ClassN5002Id, GETUTCDATE()),
(@Student5Id, @ClassN4001Id, GETUTCDATE());

-- =================================================================
-- SUMMARY OF INSERTED DATA
-- =================================================================
-- Users: 1 Admin + 3 Lecturers + 5 Students = 9 total
-- Courses: 4 (N5, N4, N3, N2)
-- Classes: 4
-- Enrollments: 5 (students in classes)
-- =================================================================

-- VERIFICATION QUERIES
-- =================================================================
-- View all users
SELECT 'USERS' AS 'Table', Email, [Status], created_at FROM users;

-- View all lecturers
SELECT 'LECTURERS' AS 'Table', l.Id, l.FirstName, l.LastName, l.Expertise, u.Email FROM lecturers l JOIN users u ON l.Id = u.Id;

-- View all students
SELECT 'STUDENTS' AS 'Table', s.Id, s.FirstName, s.LastName, s.StudentCode, s.Campus, u.Email FROM students s JOIN users u ON s.Id = u.Id;

-- View all courses
SELECT 'COURSES' AS 'Table', Id, CourseName, [Level], Code FROM course;

-- View all classes
SELECT 'CLASSES' AS 'Table', cc.Id, cc.ClassName, cc.Semester, c.CourseName, l.FirstName + ' ' + l.LastName AS LecturerName FROM class_course cc JOIN course c ON cc.CourseId = c.Id JOIN lecturers l ON cc.LecturerId = l.Id;

-- View all student enrollments
SELECT 'ENROLLMENTS' AS 'Table', sc.StudentId, s.FirstName + ' ' + s.LastName AS StudentName, cc.ClassName, sc.enroll_date FROM student_class sc JOIN students s ON sc.StudentId = s.Id JOIN class_course cc ON sc.ClassCourseId = cc.Id;

-- View user roles
SELECT 'USER_ROLES' AS 'Table', ur.UserId, u.Email, ur.RoleName FROM user_roles ur JOIN users u ON ur.UserId = u.Id;
