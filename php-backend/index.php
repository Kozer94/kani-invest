<?php

// CORS headers
header("Access-Control-Allow-Origin: *");
header("Access-Control-Allow-Methods: GET, POST, OPTIONS");
header("Access-Control-Allow-Headers: Content-Type, Authorization, X-Requested-With");

// Handle preflight requests
if ($_SERVER['REQUEST_METHOD'] == 'OPTIONS') {
    exit;
}

header('Content-Type: application/json');

$response = [
    'success' => true,
    'message' => 'PHP Backend API Server is running',
    'endpoints' => [
        'GET /api/health_check.php' => 'Health check endpoint',
        'GET /api/dashboard.php' => 'Dashboard data endpoint',
        'GET /api/users.php' => 'Users endpoint',
        'POST /api/login.php' => 'Login endpoint',
        'POST /api/register.php' => 'Registration endpoint'
    ],
    'timestamp' => date('Y-m-d H:i:s')
];

echo json_encode($response);

?>
