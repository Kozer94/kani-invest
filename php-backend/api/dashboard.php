<?php

// CORS headers
header("Access-Control-Allow-Origin: *");
header("Access-Control-Allow-Methods: GET, POST, OPTIONS");
header("Access-Control-Allow-Headers: Content-Type, Authorization, X-Requested-With");

// Handle preflight requests
if ($_SERVER['REQUEST_METHOD'] == 'OPTIONS') {
    exit;
}

// Mock data for dashboard (no database required)
header('Content-Type: application/json');

// Get dashboard statistics
$stats = [
    'total_users' => 1234,
    'total_orders' => 567,
    'total_revenue' => 12345,
    'total_products' => 89
];

// Recent activity
$activities = [
    ['title' => 'New user registration', 'time' => '2 hours ago'],
    ['title' => 'Order #1234 completed', 'time' => '3 hours ago'],
    ['title' => 'Product updated', 'time' => '5 hours ago'],
    ['title' => 'System maintenance', 'time' => '1 day ago']
];

$response = [
    'success' => true,
    'message' => 'Dashboard data retrieved successfully',
    'data' => [
        'stats' => $stats,
        'activities' => $activities
    ]
];

echo json_encode($response);

?>
