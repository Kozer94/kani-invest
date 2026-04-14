# Backend Setup Guide

## Step 1: Start Your Local Server

### For XAMPP Users:
1. Open XAMPP Control Panel
2. Start **Apache** and **MySQL** services
3. Ensure both services show green status

### For WampServer Users:
1. Start WampServer
2. Ensure icon is green (all services running)
3. Left-click icon > MySQL > MySQL Console

### For MAMP Users:
1. Start MAMP
2. Ensure Apache and MySQL are running
3. Note the port numbers (usually 8888)

## Step 2: Run Database Setup

Access the enhanced setup script through your browser:
```
http://localhost/php-backend/setup_database_enhanced.php
```

Or if using different port:
```
http://localhost:8888/php-backend/setup_database_enhanced.php
```

The script will:
- Auto-detect your MySQL configuration
- Create the database and tables
- Insert sample data
- Update configuration files

## Step 3: Test API Endpoints

After database setup, test the API:
```
http://localhost/php-backend/test_api.php
```

This will test:
- Health check endpoint
- Login functionality
- User management
- Dashboard data

## Step 4: Access Admin Panel

Navigate to:
```
http://localhost/php-backend/admin/
```

Login with:
- **Email**: admin@example.com
- **Password**: admin123

## Step 5: Test with Postman

### Health Check
```
GET http://localhost/php-backend/api/health_check.php
```

### Login
```
POST http://localhost/php-backend/api/login.php
Content-Type: application/json

{
    "email": "admin@example.com",
    "password": "admin123"
}
```

### Get Users
```
GET http://localhost/php-backend/api/users.php
```

### Dashboard Data
```
GET http://localhost/php-backend/api/dashboard.php
```

## Step 6: Configure Flutter App

Update the API base URL in `lib/services/api_service.dart`:

```dart
String _baseUrl = 'http://localhost:8000/api';  // If using port 8000
// or
String _baseUrl = 'http://localhost:8888/api';  // If using port 8888
// or
String _baseUrl = 'http://localhost/api';       // Default port 80
```

## Troubleshooting

### "No connection could be made" Error:
1. Ensure MySQL service is running
2. Check if port 3306 is blocked by firewall
3. Verify MySQL credentials
4. Try running setup script in browser (not command line)

### "Access Denied" Error:
1. Check MySQL username/password
2. Ensure user has database creation privileges
3. Try different MySQL configurations

### "404 Not Found" Error:
1. Ensure web server is pointing to correct directory
2. Check if .htaccess is blocking access
3. Verify file permissions

### "CORS" Error in Flutter:
1. Check CORS headers in API responses
2. Ensure API URLs are correct
3. Test with browser first

## File Structure Check

Ensure your files are organized as:
```
php-backend/
|-- api/
|   |-- login.php
|   |-- register.php
|   |-- users.php
|   |-- dashboard.php
|   |-- health_check.php
|-- admin/
|   |-- index.php
|   |-- admin.js
|-- config/
|   |-- database.php
|-- includes/
|   |-- functions.php
|-- setup_database_enhanced.php
|-- test_api.php
|-- test_server.php
```

## Next Steps After Setup

1. **Test Flutter App**: Run `flutter run` and test login
2. **Admin Panel**: Add/edit users through web interface
3. **API Development**: Add more endpoints as needed
4. **Security**: Update JWT secret key in production
5. **Deployment**: Configure for production server

## Quick Commands

### Check PHP Version:
```bash
php -v
```

### Check MySQL Status:
```bash
# Windows
net start mysql

# Linux/Mac
sudo systemctl status mysql
```

### Test Database Connection:
```bash
mysql -u root -p
```

### Restart Services:
```bash
# XAMPP: Use Control Panel
# WampServer: Use system tray menu
# MAMP: Use MAMP application
```
