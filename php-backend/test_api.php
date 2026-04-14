<?php
// API Testing Script
header("Content-Type: text/html; charset=UTF-8");

echo "<h1>API Endpoints Testing</h1>";
echo "<p>This script will test all API endpoints to ensure they work correctly.</p>";

// Test Health Check
echo "<h2>1. Health Check Test</h2>";
$health_url = "http://localhost/php-backend/api/health_check.php";
$health_response = file_get_contents($health_url);
echo "<p><strong>Request:</strong> GET $health_url</p>";
echo "<p><strong>Response:</strong></p>";
echo "<pre style='background: #f5f5f5; padding: 10px; border-radius: 5px;'>" . htmlspecialchars($health_response) . "</pre>";

// Test Login with admin credentials
echo "<h2>2. Login Test (Admin User)</h2>";
$login_url = "http://localhost/php-backend/api/login.php";
$login_data = json_encode([
    'email' => 'admin@example.com',
    'password' => 'admin123'
]);

$context = stream_context_create([
    'http' => [
        'method' => 'POST',
        'header' => 'Content-Type: application/json',
        'content' => $login_data
    ]
]);

$login_response = file_get_contents($login_url, false, $context);
echo "<p><strong>Request:</strong> POST $login_url</p>";
echo "<p><strong>Data:</strong> admin@example.com / admin123</p>";
echo "<p><strong>Response:</strong></p>";
echo "<pre style='background: #f5f5f5; padding: 10px; border-radius: 5px;'>" . htmlspecialchars($login_response) . "</pre>";

// Parse login response to get token
$login_data_response = json_decode($login_response, true);
$token = null;
if ($login_data_response && $login_data_response['success']) {
    $token = $login_data_response['data']['token'];
    echo "<p style='color: green;'>JWT Token Generated Successfully!</p>";
} else {
    echo "<p style='color: red;'>Login Failed - Check database setup</p>";
}

// Test Users API
echo "<h2>3. Users API Test</h2>";
$users_url = "http://localhost/php-backend/api/users.php";
$users_response = file_get_contents($users_url);
echo "<p><strong>Request:</strong> GET $users_url</p>";
echo "<p><strong>Response:</strong></p>";
echo "<pre style='background: #f5f5f5; padding: 10px; border-radius: 5px;'>" . htmlspecialchars($users_response) . "</pre>";

// Test Dashboard API
echo "<h2>4. Dashboard API Test</h2>";
$dashboard_url = "http://localhost/php-backend/api/dashboard.php";
$dashboard_response = file_get_contents($dashboard_url);
echo "<p><strong>Request:</strong> GET $dashboard_url</p>";
echo "<p><strong>Response:</strong></p>";
echo "<pre style='background: #f5f5f5; padding: 10px; border-radius: 5px;'>" . htmlspecialchars($dashboard_response) . "</pre>";

// Test Registration
echo "<h2>5. Registration Test</h2>";
$register_url = "http://localhost/php-backend/api/register.php";
$register_data = json_encode([
    'name' => 'Test User',
    'email' => 'test' . time() . '@example.com',
    'password' => 'test123'
]);

$register_context = stream_context_create([
    'http' => [
        'method' => 'POST',
        'header' => 'Content-Type: application/json',
        'content' => $register_data
    ]
]);

$register_response = file_get_contents($register_url, false, $register_context);
echo "<p><strong>Request:</strong> POST $register_url</p>";
echo "<p><strong>Data:</strong> New test user registration</p>";
echo "<p><strong>Response:</strong></p>";
echo "<pre style='background: #f5f5f5; padding: 10px; border-radius: 5px;'>" . htmlspecialchars($register_response) . "</pre>";

echo "<hr>";
echo "<h2>Summary & Next Steps</h2>";
echo "<div style='background: #e3f2fd; padding: 15px; border-radius: 8px; margin: 20px 0;'>";
echo "<h3>If all tests pass:</h3>";
echo "<ol>";
echo "<li>Admin Panel: <a href='admin/'>http://localhost/php-backend/admin/</a></li>";
echo "<li>Login with: admin@example.com / admin123</li>";
echo "<li>Run Flutter app and test connection</li>";
echo "</ol>";
echo "</div>";

echo "<div style='background: #fff3e0; padding: 15px; border-radius: 8px; margin: 20px 0;'>";
echo "<h3>If tests fail:</h3>";
echo "<ol>";
echo "<li>Check Apache and MySQL are running</li>";
echo "<li>Run <a href='setup_database.php'>database setup</a></li>";
echo "<li>Verify database credentials in config/database.php</li>";
echo "<li>Check PHP error logs</li>";
echo "</ol>";
echo "</div>";

// Test cURL availability
echo "<h3>System Check:</h3>";
if (function_exists('curl_init')) {
    echo "<p style='color: green;'>cURL Extension: Available</p>";
} else {
    echo "<p style='color: orange;'>cURL Extension: Not Available (file_get_contents used)</p>";
}

echo "<p>Current Server: " . $_SERVER['SERVER_NAME'] . "</p>";
echo "<p>Document Root: " . $_SERVER['DOCUMENT_ROOT'] . "</p>";
echo "<p>PHP Backend Path: " . __DIR__ . "</p>";
?>
