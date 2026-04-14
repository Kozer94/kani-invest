# Authentication Flow Test Guide

## Prerequisites
1. PHP backend server running on localhost
2. MySQL database named 'flutter_project' with users table
3. Flutter app running on emulator/device

## Database Setup
Run this SQL query to create the users table:

```sql
CREATE TABLE IF NOT EXISTS users (
    id INT AUTO_INCREMENT PRIMARY KEY,
    name VARCHAR(255) NOT NULL,
    email VARCHAR(255) UNIQUE NOT NULL,
    password VARCHAR(255) NOT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);
```

## Testing Steps

### 1. Registration Test
- Open Flutter app
- Click "Don't have an account? Register" (will show placeholder for now)
- Use Postman/curl to test registration:

```bash
curl -X POST http://localhost/php-backend/api/register.php \
  -H "Content-Type: application/json" \
  -d '{"name":"Test User","email":"test@example.com","password":"password123"}'
```

Expected response:
```json
{
  "success": true,
  "message": "Registration successful",
  "data": {
    "token": "eyJ...",
    "user": {
      "id": 1,
      "name": "Test User",
      "email": "test@example.com"
    }
  }
}
```

### 2. Login Test
- Use the registered credentials to login via the app
- Or test with curl:

```bash
curl -X POST http://localhost/php-backend/api/login.php \
  -H "Content-Type: application/json" \
  -d '{"email":"test@example.com","password":"password123"}'
```

Expected response:
```json
{
  "success": true,
  "message": "Login successful",
  "data": {
    "token": "eyJ...",
    "user": {
      "id": 1,
      "name": "Test User",
      "email": "test@example.com"
    }
  }
}
```

### 3. Auto-Login Test
- Close and reopen the app
- Should automatically redirect to dashboard if token is valid
- Should show loading screen with "جاري التحقق من الجلسة..." during check

### 4. Token Validation Test
- Access protected endpoints with valid token:

```bash
curl -X GET http://localhost/php-backend/api/dashboard.php \
  -H "Authorization: Bearer YOUR_TOKEN_HERE"
```

### 5. Logout Test
- Logout from the app
- Token should be removed from secure storage
- Next app open should show login screen

## Security Features Implemented
✅ JWT Token generation with 24-hour expiry
✅ Secure token storage using flutter_secure_storage
✅ Automatic token injection via AuthInterceptor
✅ Auto-login functionality
✅ Proper error handling and token cleanup
✅ Password hashing with PHP's password_hash()

## Files Modified/Created
- `lib/data/services/auth_interceptor.dart` (NEW)
- `lib/data/services/auth_service.dart` (UPDATED)
- `lib/data/repositories/auth_repository.dart` (UPDATED)
- `lib/providers/auth_provider.dart` (UPDATED)
- `lib/main.dart` (UPDATED)
- `lib/ui/screens/login_screen.dart` (UPDATED)
- `lib/data/services/api_service.dart` (UPDATED)

## Next Steps
1. Create registration screen UI
2. Add password reset functionality
3. Implement token refresh mechanism
4. Add biometric authentication option
