# Installation Guide

## Quick Start

### 1. Prerequisites
- Flutter SDK (latest version)
- PHP 7.4 or higher
- MySQL/MariaDB
- Web server (Apache/NginX)
- Git

### 2. Clone and Setup
```bash
git clone <repository-url>
cd flutter-project
```

### 3. Database Setup
1. Create MySQL database named `flutter_project`
2. Import database or run setup script:
   ```bash
   cd php-backend
   php setup_database.php
   ```

### 4. Backend Configuration
1. Configure web server to point to `php-backend/`
2. Update database credentials in `php-backend/config/database.php`
3. Set file permissions:
   ```bash
   chmod 755 php-backend/
   chmod 644 php-backend/*.php
   ```

### 5. Flutter App Setup
```bash
flutter pub get
flutter run
```

### 6. Access Points
- **Flutter App**: Run on mobile device/emulator
- **Admin Panel**: http://localhost/php-backend/admin/
- **API Base**: http://localhost/php-backend/api/

## Default Credentials
- **Admin**: admin@example.com / admin123
- **Test User**: john@example.com / password123

## Troubleshooting

### Database Issues
- Ensure MySQL service is running
- Check database credentials
- Verify database exists

### Flutter Issues
- Run `flutter doctor` to check setup
- Clean with `flutter clean`
- Update dependencies with `flutter pub get`

### Backend Issues
- Check PHP error logs
- Verify web server configuration
- Ensure proper file permissions
