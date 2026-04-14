# Flutter Project with PHP Backend

A complete Flutter mobile application with PHP web backend and admin panel.

## Project Structure

```
flutter-project/
|-- android/                 # Android configuration
|-- ios/                     # iOS configuration
|-- lib/                     # Flutter source code
|   |-- main.dart           # Main app entry point
|   |-- screens/            # App screens
|   |-- services/           # API services
|   |-- widgets/            # Custom widgets
|   |-- models/             # Data models
|-- assets/                 # App assets
|-- php-backend/            # PHP backend
|   |-- api/                # API endpoints
|   |-- admin/              # Web admin panel
|   |-- config/             # Configuration files
|   |-- includes/           # Helper functions
|-- pubspec.yaml           # Flutter dependencies
```

## Features

### Flutter App
- User authentication (login/register)
- Dashboard with statistics
- User profile management
- Settings page
- Responsive design
- Material Design UI

### PHP Backend
- RESTful API endpoints
- JWT authentication
- MySQL database integration
- User management
- Dashboard data

### Web Admin Panel
- Modern responsive interface
- User management
- Dashboard statistics
- CRUD operations
- Arabic RTL support

## Installation & Setup

### Prerequisites
- Flutter SDK
- PHP 7.4+
- MySQL/MariaDB
- Web server (Apache/NginX)
- Composer (optional)

### 1. Database Setup

1. Create a MySQL database
2. Run the setup script:
   ```bash
   cd php-backend
   php setup_database.php
   ```
   Or access via web browser: `http://localhost/php-backend/setup_database.php`

### 2. Backend Configuration

1. Update database credentials in `php-backend/config/database.php`
2. Ensure web server points to `php-backend/` directory
3. Set proper file permissions

### 3. Flutter App Setup

1. Install dependencies:
   ```bash
   flutter pub get
   ```

2. Run the app:
   ```bash
   flutter run
   ```

### 4. Admin Panel Access

Access the admin panel at: `http://localhost/php-backend/admin/`

Default login credentials:
- Email: `admin@example.com`
- Password: `admin123`

## API Endpoints

### Authentication
- `POST /api/login.php` - User login
- `POST /api/register.php` - User registration
- `GET /api/profile.php` - Get user profile (requires auth)

### Users
- `GET /api/users.php` - Get all users
- `POST /api/users.php` - Create new user
- `PUT /api/users.php` - Update user
- `DELETE /api/users.php` - Delete user

### Dashboard
- `GET /api/dashboard.php` - Get dashboard statistics
- `GET /api/health_check.php` - API health check

## Configuration

### Flutter App
Update API base URL in `lib/services/api_service.dart`:
```dart
String _baseUrl = 'http://your-domain.com/api';
```

### PHP Backend
Update database settings in `php-backend/config/database.php`:
```php
private $host = 'localhost';
private $db_name = 'flutter_project';
private $username = 'root';
private $password = '';
```

## Security Features

- Password hashing with PHP's `password_hash()`
- JWT token authentication
- SQL injection prevention with prepared statements
- XSS protection with input sanitization
- CORS headers for API access

## Development

### Running Locally

1. Start your web server with PHP support
2. Ensure MySQL is running
3. Run the Flutter app:
   ```bash
   flutter run
   ```

### Testing API Endpoints

You can test API endpoints using tools like Postman or curl:

```bash
curl -X POST http://localhost/api/login.php \
  -H "Content-Type: application/json" \
  -d '{"email":"admin@example.com","password":"admin123"}'
```

## Deployment

### Backend Deployment
1. Upload `php-backend/` to your web server
2. Update database credentials
3. Run `setup_database.php` to create tables
4. Ensure proper file permissions

### Flutter App Deployment
1. Build for production:
   ```bash
   flutter build apk --release
   flutter build ios --release
   ```
2. Upload to app stores

## Troubleshooting

### Common Issues

1. **Database Connection Error**
   - Check MySQL is running
   - Verify database credentials
   - Ensure database exists

2. **API Connection Failed**
   - Check web server is running
   - Verify API URLs are correct
   - Check CORS settings

3. **Flutter Build Errors**
   - Run `flutter clean` then `flutter pub get`
   - Check for missing dependencies

## Contributing

1. Fork the repository
2. Create a feature branch
3. Make your changes
4. Test thoroughly
5. Submit a pull request

## License

This project is open source and available under the MIT License.

## Support

For support and questions, please open an issue on the GitHub repository.
