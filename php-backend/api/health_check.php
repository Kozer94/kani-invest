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
    'message' => 'API is working correctly',
    'data' => [
        'timestamp' => date('Y-m-d H:i:s'),
        'version' => '1.0.0'
    ]
];

echo json_encode($response);

?>
