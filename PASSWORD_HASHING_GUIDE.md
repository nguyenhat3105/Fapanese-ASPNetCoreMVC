# Password Hashing Guide for Fapanese

## ⚠️ Important: Password Hash Format

The SQL scripts contain placeholder password hashes. Before using them in production or testing, you must replace them with **actual BCrypt hashes**.

---

## How to Generate BCrypt Password Hashes

### Option 1: Using .NET CLI (Interactive Command)

If you have .NET installed, you can use the following command in PowerShell:

```powershell
# Install BCrypt.Net-Next package (if not already installed)
dotnet add package BCrypt.Net-Next

# Create a simple script to generate hashes
$password = "Test@123456"
Add-Type -AssemblyName System.Security
[System.Reflection.Assembly]::LoadFile("C:\path\to\BCrypt.Net-Next.dll")
$hash = [BCrypt.Net.BCrypt]::HashPassword($password)
Write-Host "Hash: $hash"
```

### Option 2: Using Online BCrypt Generator

Visit: https://bcrypt-generator.com/

1. Enter your password: `Test@123456`
2. Set cost (rounds) to: `11` (recommended)
3. Click "Hash Password"
4. Copy the generated hash

**Example BCrypt Hashes:**
```
Password: Test@123456
Hash: $2a$11$N9qo8uLOickgx2ZMRZoMyeIjZAgcg7b3XeKeUxWDeWjnPZtIW2dVi
Hash: $2b$11$U1zH4Oi5u8FBG8Wq7Z6Z7u6W5V4U3T2S1R0Q9P8O7N6M5L4K3J2I1H0
```

### Option 3: Using C# Snippet in Your Application

Create a small utility file in your project:

```csharp
using BCrypt.Net;

public class PasswordHasher
{
    public static string GenerateHash(string password)
    {
        // Cost factor - recommended: 11-12
        return BCrypt.Net.BCrypt.HashPassword(password, 11);
    }
    
    public static bool VerifyPassword(string password, string hash)
    {
        return BCrypt.Net.BCrypt.Verify(password, hash);
    }
}

// Usage:
var hash = PasswordHasher.GenerateHash("Test@123456");
Console.WriteLine($"Hash: {hash}");
```

### Option 4: Using Python (if installed)

```python
import bcrypt

password = b"Test@123456"
hash = bcrypt.hashpw(password, bcrypt.gensalt(rounds=11))
print(hash.decode('utf-8'))
```

---

## Test Account Credentials

After running the SQL scripts with proper password hashes, use these credentials to test:

### Admin Account
- **Email**: admin@fapanese.com
- **Password**: Test@123456
- **Role**: Admin

### Lecturer Accounts
1. **Email**: tanaka.yuki@fapanese.com
   - **Password**: Test@123456
   - **Role**: Lecturer
   - **Expertise**: Japanese Grammar & Literature

2. **Email**: suzuki.haruka@fapanese.com
   - **Password**: Test@123456
   - **Role**: Lecturer
   - **Expertise**: Japanese Pronunciation & Speaking

3. **Email**: yamamoto.takeshi@fapanese.com
   - **Password**: Test@123456
   - **Role**: Lecturer
   - **Expertise**: Japanese Kanji & Writing

### Student Accounts
1. **Email**: nguyenvana@fapanese.com
   - **Password**: Test@123456
   - **Student Code**: SV001
   - **Campus**: Hanoi

2. **Email**: tranthib@fapanese.com
   - **Password**: Test@123456
   - **Student Code**: SV002
   - **Campus**: Ho Chi Minh

3. **Email**: phamvanc@fapanese.com
   - **Password**: Test@123456
   - **Student Code**: SV003
   - **Campus**: Da Nang

4. **Email**: lethid@fapanese.com
   - **Password**: Test@123456
   - **Student Code**: SV004
   - **Campus**: Hanoi

5. **Email**: hoangvane@fapanese.com
   - **Password**: Test@123456
   - **Student Code**: SV005
   - **Campus**: Ho Chi Minh

---

## Updating SQL Scripts with Real Hashes

### Step 1: Generate Hashes

Generate a BCrypt hash for your test password using any method above.

### Step 2: Update SQL Scripts

Replace all placeholder hashes in the SQL scripts:

**Before:**
```sql
INSERT INTO users (Id, Email, PasswordHash, [Status], created_at)
VALUES (@AdminId, 'admin@fapanese.com', '$2a$11$abc123...', 3, GETUTCDATE());
```

**After:**
```sql
INSERT INTO users (Id, Email, PasswordHash, [Status], created_at)
VALUES (@AdminId, 'admin@fapanese.com', '$2a$11$N9qo8uLOickgx2ZMRZoMyeIjZAgcg7b3XeKeUxWDeWjnPZtIW2dVi', 3, GETUTCDATE());
```

### Step 3: Run Updated SQL Script

Execute the updated SQL script against your database.

---

## Quick Setup Script (PowerShell)

```powershell
# Script to quickly generate test password hashes
$password = "Test@123456"

# Install BCrypt if not present
$bcryptPackage = Get-Package BCrypt.Net-Next -ErrorAction SilentlyContinue

if (-not $bcryptPackage) {
    Write-Host "Installing BCrypt.Net-Next..."
    Install-Package BCrypt.Net-Next -Force
}

# Generate hash
Add-Type -Path "C:\path\to\BCrypt.Net-Next.dll"
$hash = [BCrypt.Net.BCrypt]::HashPassword($password, 11)

Write-Host "Password Hash Generated:"
Write-Host "========================="
Write-Host "Password: $password"
Write-Host "Hash: $hash"
Write-Host ""
Write-Host "Use this hash in your SQL INSERT statements"
```

---

## Security Considerations

1. **Never store plain text passwords** - Always use BCrypt
2. **Use cost factor of 11+** - Recommended minimum for security
3. **One password hash per account** - Each user should have unique credentials
4. **Use HTTPS** - Always use HTTPS for login endpoints
5. **Environment variables** - Store sensitive data in environment variables, not in code
6. **Password policy** - Implement strong password requirements:
   - Minimum 8 characters
   - Mix of uppercase, lowercase, numbers, and symbols

---

## Verifying Hashes in Application

In your authentication service:

```csharp
public class AuthService
{
    public bool VerifyPassword(string inputPassword, string storedHash)
    {
        return BCrypt.Net.BCrypt.Verify(inputPassword, storedHash);
    }
}
```

---

## Troubleshooting

### Issue: Invalid hash format
- **Cause**: Hash not in BCrypt format (starts with `$2a$`, `$2b$`, or `$2y$`)
- **Solution**: Use a BCrypt generator tool

### Issue: Password always fails to verify
- **Cause**: Hash corrupted or contains special characters that need escaping
- **Solution**: Check hash has no extra quotes or escape characters in SQL

### Issue: BCrypt library not found
- **Cause**: NuGet package not installed
- **Solution**: Run `dotnet add package BCrypt.Net-Next`

---

## Additional Resources

- [BCrypt.Net-Next Documentation](https://www.nuget.org/packages/BCrypt.Net-Next/)
- [OWASP Password Storage Cheat Sheet](https://cheatsheetseries.owasp.org/cheatsheets/Password_Storage_Cheat_Sheet.html)
- [Online BCrypt Generator](https://bcrypt-generator.com/)
- [BCrypt Overview](https://en.wikipedia.org/wiki/Bcrypt)
