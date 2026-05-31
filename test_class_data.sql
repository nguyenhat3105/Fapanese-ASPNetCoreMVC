-- ============================================================
-- TEST DATA: Tài liệu & Bài tập cho lớp học JDP113
-- Chạy trực tiếp trên FapaneseDB
-- ============================================================
USE FapaneseDB;
GO

-- ── Lấy các ID cần dùng ──────────────────────────────────────
DECLARE @LecturerId   UNIQUEIDENTIFIER = (SELECT Id FROM users WHERE Email = 'nguyencongnhat3105@gmail.com');
DECLARE @StudentId1   UNIQUEIDENTIFIER = (SELECT Id FROM users WHERE Email = 'nhatnguyencong1234@gmail.com');
DECLARE @StudentId2   UNIQUEIDENTIFIER = (SELECT Id FROM users WHERE Email = 'nhatnguyencong12345@gmail.com');
DECLARE @ClassId      BIGINT           = (SELECT Id FROM class_course WHERE class_name = 'JDP113');
DECLARE @Now          DATETIME2        = GETDATE();

PRINT 'LecturerId : ' + CAST(@LecturerId AS NVARCHAR(50));
PRINT 'StudentId1 : ' + CAST(@StudentId1 AS NVARCHAR(50));
PRINT 'StudentId2 : ' + CAST(@StudentId2 AS NVARCHAR(50));
PRINT 'ClassId    : ' + CAST(@ClassId    AS NVARCHAR(20));
GO

-- ============================================================
-- 1. TÀI LIỆU (material)
--    type: 0 = RESOURCE (slide/tài liệu đọc)
--          1 = ASSIGNMENT (bài tập nộp bài)
--          2 = EXERCISE   (luyện tập, không cần nộp)
-- ============================================================
DECLARE @LecturerId UNIQUEIDENTIFIER = (SELECT Id FROM users WHERE Email = 'nguyencongnhat3105@gmail.com');
DECLARE @Now        DATETIME2        = GETDATE();

-- Slide bài giảng
INSERT INTO material (Title, Description, FileUrl, FileType, FileSize, CreatedAt, UpdatedAt, [type], lecturer_id)
VALUES
(N'Bài 1: Chữ Hiragana cơ bản',
 N'Slide tổng hợp 46 chữ Hiragana, cách viết và phát âm chuẩn',
 'https://res.cloudinary.com/demo/raw/upload/sample.pdf',
 'application/pdf', 1245184, @Now, @Now, 0, @LecturerId),

(N'Bài 2: Chữ Katakana cơ bản',
 N'Slide 46 chữ Katakana và các từ ngoại lai thông dụng',
 'https://res.cloudinary.com/demo/raw/upload/sample.pdf',
 'application/pdf', 980123, @Now, @Now, 0, @LecturerId),

(N'Giới thiệu ngữ pháp N5 - Cấu trúc câu cơ bản',
 N'Tổng hợp các mẫu câu N5: は、が、を、に、で、と, phủ định, nghi vấn',
 'https://res.cloudinary.com/demo/raw/upload/sample.pdf',
 'application/pdf', 2048000, @Now, @Now, 0, @LecturerId),

-- Bài tập (ASSIGNMENT) - sinh viên phải nộp bài
(N'Bài tập 1: Luyện viết Hiragana',
 N'Viết và phiên âm 46 chữ Hiragana, nộp file ảnh hoặc PDF',
 NULL, NULL, NULL, @Now, @Now, 1, @LecturerId),

(N'Kiểm tra giữa kỳ: Đọc hiểu Hiragana & Katakana',
 N'Đề kiểm tra 30 phút, làm bài trực tuyến và nộp file scan',
 NULL, NULL, NULL, @Now, @Now, 1, @LecturerId),

(N'Bài tập 2: Tự giới thiệu bằng tiếng Nhật',
 N'Viết đoạn văn tự giới thiệu 5–8 câu sử dụng các mẫu câu đã học',
 NULL, NULL, NULL, @Now, @Now, 1, @LecturerId),

-- Bài luyện tập (EXERCISE) - không cần nộp
(N'Luyện tập: Ghép âm Hiragana',
 N'Worksheet luyện ghép âm, tự chấm điểm',
 'https://res.cloudinary.com/demo/raw/upload/sample.pdf',
 'application/pdf', 512000, @Now, @Now, 2, @LecturerId),

(N'Ôn tập từ vựng tuần 1-4',
 N'Danh sách 120 từ vựng cần ghi nhớ kèm ví dụ câu',
 'https://res.cloudinary.com/demo/raw/upload/sample.pdf',
 'application/pdf', 768000, @Now, @Now, 2, @LecturerId);

PRINT 'Inserted ' + CAST(@@ROWCOUNT AS NVARCHAR) + ' materials';
GO

-- ============================================================
-- 2. GIAO TÀI LIỆU VÀO LỚP (class_material)
-- ============================================================
DECLARE @ClassId BIGINT = (SELECT Id FROM class_course WHERE class_name = 'JDP113');
DECLARE @Now     DATETIME2 = GETDATE();

-- Lấy ID các material vừa tạo (lấy 8 cái mới nhất theo CreatedAt)
; WITH NewMats AS (
    SELECT Id, Title, [type],
           ROW_NUMBER() OVER (ORDER BY Id DESC) AS rn
    FROM material
)
INSERT INTO class_material (class_course_id, material_id, AssignedAt, Deadline)
SELECT
    @ClassId,
    Id,
    @Now,
    CASE
        -- Bài tập có deadline
        WHEN [type] = 1 AND rn = 3 THEN DATEADD(DAY, 7,  @Now)   -- Bài tập 1
        WHEN [type] = 1 AND rn = 2 THEN DATEADD(DAY, 14, @Now)   -- Kiểm tra giữa kỳ
        WHEN [type] = 1 AND rn = 1 THEN DATEADD(DAY, 21, @Now)   -- Bài tập 2
        -- Tài liệu & luyện tập không có deadline
        ELSE NULL
    END
FROM NewMats
WHERE rn <= 8;

PRINT 'Assigned ' + CAST(@@ROWCOUNT AS NVARCHAR) + ' materials to class JDP113';
GO

-- ============================================================
-- 3. BÀI NỘP MẪU (material_submission) - để test tab Bài nộp
--    status: 0=PENDING, 1=SUBMITTED, 2=GRADED
-- ============================================================
DECLARE @ClassId    BIGINT           = (SELECT Id FROM class_course WHERE class_name = 'JDP113');
DECLARE @StudentId1 UNIQUEIDENTIFIER = (SELECT Id FROM users WHERE Email = 'nhatnguyencong1234@gmail.com');
DECLARE @StudentId2 UNIQUEIDENTIFIER = (SELECT Id FROM users WHERE Email = 'nhatnguyencong12345@gmail.com');

-- Lấy ID các bài tập ASSIGNMENT trong lớp
DECLARE @AssignIds TABLE (Id BIGINT, rn INT);
INSERT INTO @AssignIds
SELECT cm.material_id, ROW_NUMBER() OVER (ORDER BY cm.material_id)
FROM class_material cm
JOIN material m ON cm.material_id = m.Id
WHERE cm.class_course_id = @ClassId AND m.[type] = 1;

DECLARE @Assign1 BIGINT = (SELECT Id FROM @AssignIds WHERE rn = 1);
DECLARE @Assign2 BIGINT = (SELECT Id FROM @AssignIds WHERE rn = 2);
DECLARE @Assign3 BIGINT = (SELECT Id FROM @AssignIds WHERE rn = 3);

-- Sinh viên 1: Nộp bài tập 1 (đã chấm), nộp kiểm tra (chờ chấm)
INSERT INTO material_submission
    (student_id, material_id, class_course_id, SubmittedAt, FileUrl, FileType, SubmissionText, Score, Feedback, [status])
VALUES
-- BT1 - đã chấm điểm
(@StudentId1, @Assign1, @ClassId,
 DATEADD(DAY,-5,GETDATE()),
 'https://res.cloudinary.com/demo/raw/upload/sample.pdf', 'application/pdf',
 N'Em đã luyện viết 46 chữ Hiragana theo thứ tự a-i-u-e-o. File đính kèm gồm ảnh chụp bài viết tay.',
 8.5, N'Chữ viết khá đẹp, cần chú ý chữ ね và れ dễ nhầm. Tiếp tục cố gắng!', 2),

-- Giữa kỳ - đã nộp, chờ chấm
(@StudentId1, @Assign2, @ClassId,
 DATEADD(DAY,-1,GETDATE()),
 'https://res.cloudinary.com/demo/raw/upload/sample.pdf', 'application/pdf',
 N'Bài kiểm tra giữa kỳ của em. Em đã cố gắng hoàn thành đúng thời gian.',
 NULL, NULL, 1),

-- Sinh viên 2: Nộp BT1 (đã chấm điểm thấp), chưa nộp giữa kỳ
(@StudentId2, @Assign1, @ClassId,
 DATEADD(DAY,-6,GETDATE()),
 NULL, NULL,
 N'あいうえお　かきくけこ　さしすせそ　たちつてと　なにぬねの　はひふへほ　まみむめも　やゆよ　らりるれろ　わをん',
 6.0, N'Nội dung đúng nhưng thiếu bài viết tay. Lần sau nhớ đính kèm file ảnh. Điểm bị trừ do thiếu file.', 2);

PRINT 'Inserted ' + CAST(@@ROWCOUNT AS NVARCHAR) + ' submissions';
GO

-- ============================================================
-- 4. KIỂM TRA KẾT QUẢ
-- ============================================================
PRINT '=== TỔNG KẾT ===';

SELECT
    m.Id,
    m.Title,
    CASE m.[type] WHEN 0 THEN 'RESOURCE' WHEN 1 THEN 'ASSIGNMENT' WHEN 2 THEN 'EXERCISE' END AS [Type],
    cm.Deadline,
    COUNT(ms.Id) AS Submissions
FROM material m
JOIN class_material cm ON cm.material_id = m.Id
JOIN class_course cc   ON cm.class_course_id = cc.Id AND cc.class_name = 'JDP113'
LEFT JOIN material_submission ms ON ms.material_id = m.Id AND ms.class_course_id = cc.Id
GROUP BY m.Id, m.Title, m.[type], cm.Deadline
ORDER BY m.[type], m.Id;

SELECT
    u.Email AS Student,
    m.Title AS Material,
    ms.Score,
    CASE ms.[status] WHEN 0 THEN 'PENDING' WHEN 1 THEN 'SUBMITTED' WHEN 2 THEN 'GRADED' END AS [Status]
FROM material_submission ms
JOIN users u    ON u.Id = ms.student_id
JOIN material m ON m.Id = ms.material_id
ORDER BY ms.student_id, ms.material_id;
GO
