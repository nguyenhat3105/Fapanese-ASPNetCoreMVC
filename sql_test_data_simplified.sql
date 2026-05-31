-- =================================================================
-- SIMPLIFIED SQL SCRIPT - INSERT TEST DATA
-- =================================================================
-- This is a simplified version without T-SQL variables for easy testing
-- 
-- ⚠️ IMPORTANT: Replace password hashes with actual BCrypt hashes
-- Use any BCrypt tool or your application's auth service to generate hashes
-- For example: BCrypt.Net hash for password "Test@123456"
-- =================================================================

-- ========== STEP 1: INSERT ROLES ==========
INSERT INTO roles (RoleName, [Description]) VALUES ('Admin', 'Administrator role');
INSERT INTO roles (RoleName, [Description]) VALUES ('Lecturer', 'Lecturer role');
INSERT INTO roles (RoleName, [Description]) VALUES ('Student', 'Student role');

-- ========== STEP 2: INSERT ADMIN USER ==========
-- Password hash example (you need to replace with real BCrypt hash)
INSERT INTO users (Id, Email, PasswordHash, [Status], created_at)
VALUES (
    NEWID(),
    'admin@fapanese.com',
    '$2a$11$N9qo8uLOickgx2ZMRZoMyeIjZAgcg7b3XeKeUxWDeWjnPZtIW2dVi',  -- Replace with real hash
    3,
    GETUTCDATE()
);

-- ========== STEP 3: INSERT LECTURER USERS ==========

-- Lecturer 1: Tanaka Yuki
DECLARE @L1_UserId UNIQUEIDENTIFIER = NEWID();
INSERT INTO users (Id, Email, PasswordHash, [Status], created_at)
VALUES (@L1_UserId, 'tanaka.yuki@fapanese.com', '$2a$11$hash1placeholder', 3, GETUTCDATE());

INSERT INTO lecturers (Id, FirstName, LastName, Expertise, AvtUrl, Bio, DateOfBirth)
VALUES (
    @L1_UserId,
    'Yuki',
    'Tanaka',
    'Japanese Grammar & Literature',
    'https://example.com/avatar/tanaka.jpg',
    'Experienced Japanese language instructor with 15 years of experience',
    CAST('1985-05-15' AS DateOnly)
);

INSERT INTO user_roles (UserId, RoleName) VALUES (@L1_UserId, 'Lecturer');

-- Lecturer 2: Suzuki Haruka
DECLARE @L2_UserId UNIQUEIDENTIFIER = NEWID();
INSERT INTO users (Id, Email, PasswordHash, [Status], created_at)
VALUES (@L2_UserId, 'suzuki.haruka@fapanese.com', '$2a$11$hash2placeholder', 3, GETUTCDATE());

INSERT INTO lecturers (Id, FirstName, LastName, Expertise, AvtUrl, Bio, DateOfBirth)
VALUES (
    @L2_UserId,
    'Haruka',
    'Suzuki',
    'Japanese Pronunciation & Speaking',
    'https://example.com/avatar/suzuki.jpg',
    'Specialist in Japanese pronunciation and speaking skills',
    CAST('1990-08-22' AS DateOnly)
);

INSERT INTO user_roles (UserId, RoleName) VALUES (@L2_UserId, 'Lecturer');

-- Lecturer 3: Yamamoto Takeshi
DECLARE @L3_UserId UNIQUEIDENTIFIER = NEWID();
INSERT INTO users (Id, Email, PasswordHash, [Status], created_at)
VALUES (@L3_UserId, 'yamamoto.takeshi@fapanese.com', '$2a$11$hash3placeholder', 3, GETUTCDATE());

INSERT INTO lecturers (Id, FirstName, LastName, Expertise, AvtUrl, Bio, DateOfBirth)
VALUES (
    @L3_UserId,
    'Takeshi',
    'Yamamoto',
    'Japanese Kanji & Writing',
    'https://example.com/avatar/yamamoto.jpg',
    'Expert in Japanese writing system and kanji characters',
    CAST('1988-03-10' AS DateOnly)
);

INSERT INTO user_roles (UserId, RoleName) VALUES (@L3_UserId, 'Lecturer');

-- ========== STEP 4: INSERT COURSES ==========
INSERT INTO course (course_name, [description], imgUrl, price, [level], code, title, duration)
VALUES 
(
    'Beginner Japanese N5',
    'Learn basic Japanese - JLPT N5 level. Perfect for beginners starting their Japanese learning journey.',
    'https://example.com/img/n5.jpg',
    '49.99',
    'N5',
    'JP-N5',
    'Japanese for Beginners',
    '12 weeks'
);

INSERT INTO course (course_name, [description], imgUrl, price, [level], code, title, duration)
VALUES 
(
    'Elementary Japanese N4',
    'Elementary Japanese - JLPT N4 level. Build on basic knowledge with more complex grammar and vocabulary.',
    'https://example.com/img/n4.jpg',
    '59.99',
    'N4',
    'JP-N4',
    'Japanese Elementary',
    '12 weeks'
);

INSERT INTO course (course_name, [description], imgUrl, price, [level], code, title, duration)
VALUES 
(
    'Intermediate Japanese N3',
    'Intermediate Japanese - JLPT N3 level. Master more advanced grammar patterns and conversational skills.',
    'https://example.com/img/n3.jpg',
    '69.99',
    'N3',
    'JP-N3',
    'Japanese Intermediate',
    '16 weeks'
);

INSERT INTO course (course_name, [description], imgUrl, price, [level], code, title, duration)
VALUES 
(
    'Advanced Japanese N2',
    'Advanced Japanese - JLPT N2 level. Achieve fluency with complex discussions and professional communication.',
    'https://example.com/img/n2.jpg',
    '79.99',
    'N2',
    'JP-N2',
    'Japanese Advanced',
    '16 weeks'
);

-- ========== STEP 5: INSERT STUDENT USERS ==========

-- Student 1: Nguyen Van A
DECLARE @S1_UserId UNIQUEIDENTIFIER = NEWID();
INSERT INTO users (Id, Email, PasswordHash, [Status], created_at)
VALUES (@S1_UserId, 'nguyenvana@fapanese.com', '$2a$11$student1hash', 3, GETUTCDATE());

INSERT INTO students (Id, FirstName, LastName, AvtUrl, DateOfBirth, StudentCode, Campus)
VALUES (
    @S1_UserId,
    'Van A',
    'Nguyen',
    'https://example.com/avatar/student1.jpg',
    CAST('2005-01-15' AS DateOnly),
    'SV001',
    'Hanoi'
);

INSERT INTO user_roles (UserId, RoleName) VALUES (@S1_UserId, 'Student');

-- Student 2: Tran Thi B
DECLARE @S2_UserId UNIQUEIDENTIFIER = NEWID();
INSERT INTO users (Id, Email, PasswordHash, [Status], created_at)
VALUES (@S2_UserId, 'tranthib@fapanese.com', '$2a$11$student2hash', 3, GETUTCDATE());

INSERT INTO students (Id, FirstName, LastName, AvtUrl, DateOfBirth, StudentCode, Campus)
VALUES (
    @S2_UserId,
    'Thi B',
    'Tran',
    'https://example.com/avatar/student2.jpg',
    CAST('2004-05-20' AS DateOnly),
    'SV002',
    'Ho Chi Minh'
);

INSERT INTO user_roles (UserId, RoleName) VALUES (@S2_UserId, 'Student');

-- Student 3: Pham Van C
DECLARE @S3_UserId UNIQUEIDENTIFIER = NEWID();
INSERT INTO users (Id, Email, PasswordHash, [Status], created_at)
VALUES (@S3_UserId, 'phamvanc@fapanese.com', '$2a$11$student3hash', 3, GETUTCDATE());

INSERT INTO students (Id, FirstName, LastName, AvtUrl, DateOfBirth, StudentCode, Campus)
VALUES (
    @S3_UserId,
    'Van C',
    'Pham',
    'https://example.com/avatar/student3.jpg',
    CAST('2003-09-12' AS DateOnly),
    'SV003',
    'Da Nang'
);

INSERT INTO user_roles (UserId, RoleName) VALUES (@S3_UserId, 'Student');

-- Student 4: Le Thi D
DECLARE @S4_UserId UNIQUEIDENTIFIER = NEWID();
INSERT INTO users (Id, Email, PasswordHash, [Status], created_at)
VALUES (@S4_UserId, 'lethid@fapanese.com', '$2a$11$student4hash', 3, GETUTCDATE());

INSERT INTO students (Id, FirstName, LastName, AvtUrl, DateOfBirth, StudentCode, Campus)
VALUES (
    @S4_UserId,
    'Thi D',
    'Le',
    'https://example.com/avatar/student4.jpg',
    CAST('2005-03-08' AS DateOnly),
    'SV004',
    'Hanoi'
);

INSERT INTO user_roles (UserId, RoleName) VALUES (@S4_UserId, 'Student');

-- Student 5: Hoang Van E
DECLARE @S5_UserId UNIQUEIDENTIFIER = NEWID();
INSERT INTO users (Id, Email, PasswordHash, [Status], created_at)
VALUES (@S5_UserId, 'hoangvane@fapanese.com', '$2a$11$student5hash', 3, GETUTCDATE());

INSERT INTO students (Id, FirstName, LastName, AvtUrl, DateOfBirth, StudentCode, Campus)
VALUES (
    @S5_UserId,
    'Van E',
    'Hoang',
    'https://example.com/avatar/student5.jpg',
    CAST('2004-11-25' AS DateOnly),
    'SV005',
    'Ho Chi Minh'
);

INSERT INTO user_roles (UserId, RoleName) VALUES (@S5_UserId, 'Student');

-- ========== STEP 6: INSERT CLASS COURSES ==========
-- Get course IDs
DECLARE @CourseN5Id BIGINT = (SELECT TOP 1 Id FROM course WHERE Code = 'JP-N5');
DECLARE @CourseN4Id BIGINT = (SELECT TOP 1 Id FROM course WHERE Code = 'JP-N4');
DECLARE @CourseN3Id BIGINT = (SELECT TOP 1 Id FROM course WHERE Code = 'JP-N3');

INSERT INTO class_course (class_name, semester, course_id, lecturer_id)
VALUES 
('Class N5-001', 'Spring 2024', @CourseN5Id, @L1_UserId);

INSERT INTO class_course (class_name, semester, course_id, lecturer_id)
VALUES 
('Class N5-002', 'Spring 2024', @CourseN5Id, @L2_UserId);

INSERT INTO class_course (class_name, semester, course_id, lecturer_id)
VALUES 
('Class N4-001', 'Spring 2024', @CourseN4Id, @L1_UserId);

INSERT INTO class_course (class_name, semester, course_id, lecturer_id)
VALUES 
('Class N3-001', 'Summer 2024', @CourseN3Id, @L3_UserId);

-- ========== STEP 7: INSERT STUDENT ENROLLMENTS ==========
DECLARE @ClassN5001Id BIGINT = (SELECT TOP 1 Id FROM class_course WHERE class_name = 'Class N5-001');
DECLARE @ClassN5002Id BIGINT = (SELECT TOP 1 Id FROM class_course WHERE class_name = 'Class N5-002');
DECLARE @ClassN4001Id BIGINT = (SELECT TOP 1 Id FROM class_course WHERE class_name = 'Class N4-001');

-- Enroll students in Class N5-001
INSERT INTO student_class (StudentId, ClassCourseId, enroll_date)
VALUES (@S1_UserId, @ClassN5001Id, GETUTCDATE());

INSERT INTO student_class (StudentId, ClassCourseId, enroll_date)
VALUES (@S2_UserId, @ClassN5001Id, GETUTCDATE());

-- Enroll students in Class N5-002
INSERT INTO student_class (StudentId, ClassCourseId, enroll_date)
VALUES (@S3_UserId, @ClassN5002Id, GETUTCDATE());

INSERT INTO student_class (StudentId, ClassCourseId, enroll_date)
VALUES (@S4_UserId, @ClassN5002Id, GETUTCDATE());

-- Enroll student in Class N4-001
INSERT INTO student_class (StudentId, ClassCourseId, enroll_date)
VALUES (@S5_UserId, @ClassN4001Id, GETUTCDATE());

-- =================================================================
-- VERIFICATION QUERIES - Run these after insertion to verify data
-- =================================================================

-- View all users with their roles
SELECT 
    u.Id,
    u.Email,
    CASE 
        WHEN u.[Status] = -1 THEN 'Rejected'
        WHEN u.[Status] = 0 THEN 'Pending'
        WHEN u.[Status] = 1 THEN 'Email Verified'
        WHEN u.[Status] = 2 THEN 'Awaiting Approval'
        WHEN u.[Status] = 3 THEN 'Active'
        ELSE 'Unknown'
    END AS [Status],
    STRING_AGG(ur.RoleName, ', ') AS Roles,
    u.created_at
FROM users u
LEFT JOIN user_roles ur ON u.Id = ur.UserId
GROUP BY u.Id, u.Email, u.[Status], u.created_at
ORDER BY u.created_at DESC;

-- View all lecturers
SELECT 
    l.Id,
    l.FirstName,
    l.LastName,
    l.Expertise,
    u.Email,
    l.DateOfBirth
FROM lecturers l
JOIN users u ON l.Id = u.Id
ORDER BY l.LastName, l.FirstName;

-- View all students
SELECT 
    s.Id,
    s.StudentCode,
    s.FirstName,
    s.LastName,
    s.Campus,
    u.Email
FROM students s
JOIN users u ON s.Id = u.Id
ORDER BY s.StudentCode;

-- View all courses
SELECT 
    Id,
    CourseName,
    Code,
    [Level],
    Price,
    Duration
FROM course
ORDER BY Code;

-- View all classes with lecturer names
SELECT 
    cc.Id,
    cc.ClassName,
    cc.Semester,
    c.CourseName,
    l.FirstName + ' ' + l.LastName AS LecturerName,
    c.Code
FROM class_course cc
JOIN course c ON cc.CourseId = c.Id
JOIN lecturers l ON cc.LecturerId = l.Id
ORDER BY cc.Semester, cc.ClassName;

-- View all student enrollments
SELECT 
    s.StudentCode,
    s.FirstName + ' ' + s.LastName AS StudentName,
    cc.ClassName,
    c.CourseName,
    c.[Level],
    sc.enroll_date
FROM student_class sc
JOIN students s ON sc.StudentId = s.Id
JOIN class_course cc ON sc.ClassCourseId = cc.Id
JOIN course c ON cc.CourseId = c.Id
ORDER BY cc.ClassName, s.StudentCode;

-- Count statistics
SELECT 
    (SELECT COUNT(*) FROM users) AS TotalUsers,
    (SELECT COUNT(*) FROM lecturers) AS TotalLecturers,
    (SELECT COUNT(*) FROM students) AS TotalStudents,
    (SELECT COUNT(*) FROM course) AS TotalCourses,
    (SELECT COUNT(*) FROM class_course) AS TotalClasses,
    (SELECT COUNT(*) FROM student_class) AS TotalEnrollments;
