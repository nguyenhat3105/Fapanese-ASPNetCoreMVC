# Fapanese - Test Data Setup Instructions

## 📚 Documentation Files Created

I've created 4 comprehensive files to help you understand and test your database:

| File | Purpose |
|------|---------|
| **ENTITY_DIAGRAM.md** | Complete entity relationship diagram and schema documentation |
| **sql_test_data.sql** | Full SQL script with T-SQL variables for inserting test data |
| **sql_test_data_simplified.sql** | Simplified SQL script without variables (easier to understand) |
| **PASSWORD_HASHING_GUIDE.md** | Guide for generating BCrypt password hashes |

---

## 🚀 Quick Start Guide

### Step 1: Generate Password Hash

You need to generate BCrypt hashes for the test accounts. Choose one method:

#### Quick Method: Online Generator
1. Go to https://bcrypt-generator.com/
2. Enter password: `Test@123456`
3. Copy the generated hash

#### Using .NET CLI
```powershell
dotnet add package BCrypt.Net-Next
# Then use the instructions in PASSWORD_HASHING_GUIDE.md
```

#### Using Python
```bash
python -c "import bcrypt; print(bcrypt.hashpw(b'Test@123456', bcrypt.gensalt(rounds=11)).decode())"
```

### Step 2: Update SQL Script

Replace placeholder hashes in the SQL script with your actual BCrypt hash:

**Find this:**
```sql
'$2a$11$abc123...'
```

**Replace with your generated hash:**
```sql
'$2a$11$N9qo8uLOickgx2ZMRZoMyeIjZAgcg7b3XeKeUxWDeWjnPZtIW2dVi'
```

Use Find & Replace:
- **Find**: `$2a$11$abc123...`
- **Replace with**: Your generated hash

### Step 3: Execute SQL Script

#### Option A: Using SQL Server Management Studio
1. Open SQL Server Management Studio
2. Connect to your database
3. Open the SQL script file (`sql_test_data.sql` or `sql_test_data_simplified.sql`)
4. Execute (F5 or click Execute)

#### Option B: Using Azure Data Studio
1. Open Azure Data Studio
2. Connect to your database
3. Open the SQL script file
4. Execute

#### Option C: Using dotnet-cli
```bash
sqlcmd -S <server> -d <database> -U <username> -P <password> -i sql_test_data.sql
```

#### Option D: Using Visual Studio
1. Open Server Explorer (View → Server Explorer)
2. Right-click your database → New Query
3. Paste script content and execute

### Step 4: Verify Data Insertion

Run the verification queries at the bottom of the SQL script to confirm:

```sql
-- View all users
SELECT * FROM users;

-- View all students
SELECT s.*, u.Email FROM students s JOIN users u ON s.Id = u.Id;

-- View all lecturers
SELECT l.*, u.Email FROM lecturers l JOIN users u ON l.Id = u.Id;

-- View all classes
SELECT * FROM class_course;

-- View enrollments
SELECT * FROM student_class;
```

---

## 📋 Test Data Summary

### Users Created (9 Total)

#### Admin (1)
- Email: `admin@fapanese.com`
- Password: `Test@123456` (replace hash)
- Status: Active (3)

#### Lecturers (3)
| Email | Name | Expertise |
|-------|------|-----------|
| tanaka.yuki@fapanese.com | Yuki Tanaka | Japanese Grammar & Literature |
| suzuki.haruka@fapanese.com | Haruka Suzuki | Japanese Pronunciation & Speaking |
| yamamoto.takeshi@fapanese.com | Takeshi Yamamoto | Japanese Kanji & Writing |

#### Students (5)
| Email | Code | Campus | Name |
|-------|------|--------|------|
| nguyenvana@fapanese.com | SV001 | Hanoi | Van A Nguyen |
| tranthib@fapanese.com | SV002 | Ho Chi Minh | Thi B Tran |
| phamvanc@fapanese.com | SV003 | Da Nang | Van C Pham |
| lethid@fapanese.com | SV004 | Hanoi | Thi D Le |
| hoangvane@fapanese.com | SV005 | Ho Chi Minh | Van E Hoang |

### Courses Created (4)
| Code | Name | Level | Price | Duration |
|------|------|-------|-------|----------|
| JP-N5 | Beginner Japanese N5 | N5 | $49.99 | 12 weeks |
| JP-N4 | Elementary Japanese N4 | N4 | $59.99 | 12 weeks |
| JP-N3 | Intermediate Japanese N3 | N3 | $69.99 | 16 weeks |
| JP-N2 | Advanced Japanese N2 | N2 | $79.99 | 16 weeks |

### Classes Created (4)
| Class Name | Lecturer | Course | Semester |
|-----------|----------|--------|----------|
| Class N5-001 | Yuki Tanaka | JP-N5 | Spring 2024 |
| Class N5-002 | Haruka Suzuki | JP-N5 | Spring 2024 |
| Class N4-001 | Yuki Tanaka | JP-N4 | Spring 2024 |
| Class N3-001 | Takeshi Yamamoto | JP-N3 | Summer 2024 |

### Student Enrollments (5)
| Student | Student Code | Class | Course | Status |
|---------|--------------|-------|--------|--------|
| Van A Nguyen | SV001 | Class N5-001 | JP-N5 | Enrolled |
| Thi B Tran | SV002 | Class N5-001 | JP-N5 | Enrolled |
| Van C Pham | SV003 | Class N5-002 | JP-N5 | Enrolled |
| Thi D Le | SV004 | Class N5-002 | JP-N5 | Enrolled |
| Van E Hoang | SV005 | Class N4-001 | JP-N4 | Enrolled |

---

## 🔑 Key Relationships Established

After running the scripts, you'll have:

```
✓ 1 Admin user with Admin role
✓ 3 Lecturer users with Lecturer role
✓ 5 Student users with Student role
✓ 4 Courses with different JLPT levels
✓ 4 Classes taught by lecturers
✓ 5 Student enrollments in classes
✓ User-Role associations configured
```

---

## 🧪 Testing Your System

### Test Login Flow
1. **Admin Login**
   - Email: `admin@fapanese.com`
   - Password: `Test@123456`
   - Expected: Access admin dashboard

2. **Lecturer Login**
   - Email: `tanaka.yuki@fapanese.com`
   - Password: `Test@123456`
   - Expected: View their classes and students

3. **Student Login**
   - Email: `nguyenvana@fapanese.com`
   - Password: `Test@123456`
   - Expected: View enrolled classes and course materials

### Test Database Queries
```sql
-- Check user roles
SELECT u.Email, STRING_AGG(ur.RoleName, ', ') as Roles
FROM users u
LEFT JOIN user_roles ur ON u.Id = ur.UserId
GROUP BY u.Email;

-- Check student enrollments
SELECT s.StudentCode, s.FirstName, cc.ClassName, c.CourseName
FROM student_class sc
JOIN students s ON sc.StudentId = s.Id
JOIN class_course cc ON sc.ClassCourseId = cc.Id
JOIN course c ON cc.CourseId = c.Id;

-- Check lecturer classes
SELECT l.FirstName, l.LastName, cc.ClassName, c.CourseName
FROM class_course cc
JOIN lecturers l ON cc.LecturerId = l.Id
JOIN course c ON cc.CourseId = c.Id;
```

---

## ⚠️ Important Notes

1. **Password Hashes**: The SQL script contains placeholder BCrypt hashes. You MUST replace them with real hashes before using.

2. **Email Unique Constraint**: Each email must be unique. Don't insert duplicate emails.

3. **User Status Codes**:
   - `-1` = Rejected
   - `0` = Pending (email not verified)
   - `1` = Email verified
   - `2` = Awaiting approval (for lecturers)
   - `3` = Active (production status)

4. **Foreign Keys**: The script respects all foreign key relationships defined in your ApplicationDbContext.

5. **Composite Keys**:
   - `student_class`: (StudentId, ClassCourseId)
   - `student_course`: (StudentId, CourseId)
   - `class_material`: (ClassCourseId, MaterialId)

6. **One-to-One Relationships**:
   - User ↔ Lecturer (uses same GUID as Id)
   - User ↔ Student (uses same GUID as Id)

---

## 📊 Entity Diagram References

For detailed information about each entity, see **ENTITY_DIAGRAM.md**:

- **User Management**: User, Lecturer, Student, Role, Permission
- **Courses & Lessons**: Course, Lesson, LessonPart, LessonSubPart
- **Classes & Enrollment**: ClassCourse, StudentClass, StudentCourse
- **Content**: Grammar, GrammarDetail, Vocabulary, Question
- **Exams**: FinalExam, MiddleExam, SpeakingExam
- **Materials**: Material, ClassMaterial, MaterialSubmission
- **Progress**: Progress, Overview, OverviewPart

---

## 🔧 Troubleshooting

### Issue: "Violation of PRIMARY KEY constraint"
**Cause**: Duplicate data insert
**Solution**: Delete existing data first or use `DROP TABLE` and recreate

### Issue: "Violation of FOREIGN KEY constraint"
**Cause**: Referenced record doesn't exist (e.g., CourseId not found)
**Solution**: Ensure Course exists before inserting ClassCourse

### Issue: "Cannot insert duplicate key"
**Cause**: Trying to insert duplicate email or unique field
**Solution**: Check for existing data, use different email

### Issue: "Conversion failed"
**Cause**: Data type mismatch (e.g., string in GUID field)
**Solution**: Verify data types match the schema

### Issue: BCrypt hash gives "invalid" in app
**Cause**: Hash has special characters or formatting issue
**Solution**: Ensure proper escape in SQL (use single quotes consistently)

---

## 📞 Next Steps

1. ✅ Review **ENTITY_DIAGRAM.md** to understand the data model
2. ✅ Generate BCrypt hash using **PASSWORD_HASHING_GUIDE.md**
3. ✅ Update SQL script with your hash
4. ✅ Run SQL script in your database
5. ✅ Verify data using the verification queries
6. ✅ Test login with the credentials above
7. ✅ Run your application and verify functionality

---

## 📝 Additional Information

- **BCrypt Cost Factor**: Currently set to 11 (recommended for security)
- **Database Engine**: SQL Server 2016+
- **Entity Framework**: .NET 6+
- **Charset**: UTF-8 (supports Vietnamese characters)

For more details, refer to:
- [ENTITY_DIAGRAM.md](ENTITY_DIAGRAM.md) - Full schema documentation
- [PASSWORD_HASHING_GUIDE.md](PASSWORD_HASHING_GUIDE.md) - Password setup guide
- [sql_test_data_simplified.sql](sql_test_data_simplified.sql) - Simple SQL script
- [sql_test_data.sql](sql_test_data.sql) - Full T-SQL script with variables
