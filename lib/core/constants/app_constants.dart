class AppConstants {
  // App Info
  static const String appName = 'Dinar Investment';
  static const String appVersion = '1.0.0';

  // API Endpoints
  static const String baseUrl = 'http://localhost/php-backend/api';
  static const String loginEndpoint = '$baseUrl/login.php';
  static const String registerEndpoint = '$baseUrl/register.php';
  static const String profileEndpoint = '$baseUrl/profile.php';
  static const String dashboardEndpoint = '$baseUrl/dashboard.php';
  static const String usersEndpoint = '$baseUrl/users.php';
  static const String productsEndpoint = '$baseUrl/products.php';
  static const String gamesEndpoint = '$baseUrl/games.php';
  static const String portfolioEndpoint = '$baseUrl/portfolio.php';
  static const String storeEndpoint = '$baseUrl/store.php';
  static const String healthCheckEndpoint = '$baseUrl/health_check.php';

  // Storage Keys
  static const String tokenKey = 'auth_token';
  static const String userKey = 'user_data';
  static const String themeKey = 'theme_mode';
  static const String languageKey = 'language';

  // Default Values
  static const String defaultLanguage = 'ar';
  static const int requestTimeout = 30;
  static const int connectionTimeout = 15;

  // Pagination
  static const int defaultPageSize = 20;
  static const int maxPageSize = 100;

  // Cache Duration
  static const Duration defaultCacheDuration = Duration(hours: 1);
  static const Duration shortCacheDuration = Duration(minutes: 5);
  static const Duration longCacheDuration = Duration(days: 1);
}
