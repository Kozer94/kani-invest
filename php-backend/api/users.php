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

// Mock users data (in real app, this would come from database)
$mockUsers = [
    [
        'id' => 1,
        'name' => ' Ahmed Mohamed',
        'email' => 'ahmed@example.com',
        'created_at' => '2024-01-15 10:30:00'
    ],
    [
        'id' => 2,
        'name' => ' Fatima Al-Rashid',
        'email' => 'fatima@example.com',
        'created_at' => '2024-01-20 14:15:00'
    ],
    [
        'id' => 3,
        'name' => ' Omar Hassan',
        'email' => 'omar@example.com',
        'created_at' => '2024-02-01 09:45:00'
    ],
    [
        'id' => 4,
        'name' => ' Layla Abdullah',
        'email' => 'layla@example.com',
        'created_at' => '2024-02-10 16:20:00'
    ],
    [
        'id' => 5,
        'name' => ' Khalid Saud',
        'email' => 'khalid@example.com',
        'created_at' => '2024-02-15 11:00:00'
    ]
];

$method = $_SERVER['REQUEST_METHOD'];

switch ($method) {
    case 'GET':
        // Get all users
        sendResponse(true, 'Users retrieved successfully', ['users' => $mockUsers]);
        break;
        
    case 'POST':
        // Create new user
        $data = json_decode(file_get_contents("php://input"));
        
        if (!$data || !isset($data->name) || !isset($data->email) || !isset($data->password)) {
            sendError('Name, email, and password are required');
        }
        
        $name = trim($data->name);
        $email = trim($data->email);
        
        // Check if email already exists in mock data
        foreach ($mockUsers as $user) {
            if ($user['email'] === $email) {
                sendError('Email already exists');
            }
        }
        
        // Create new user (in real app, save to database)
        $newUser = [
            'id' => count($mockUsers) + 1,
            'name' => $name,
            'email' => $email,
            'created_at' => date('Y-m-d H:i:s')
        ];
        
        sendResponse(true, 'User created successfully', ['user' => $newUser]);
        break;
        
    case 'DELETE':
        // Delete user
        $data = json_decode(file_get_contents("php://input"));
        
        if (!$data || !isset($data->id)) {
            sendError('User ID is required');
        }
        
        $userId = (int)$data->id;
        
        // Check if user exists in mock data
        $userExists = false;
        foreach ($mockUsers as $user) {
            if ($user['id'] === $userId) {
                $userExists = true;
                break;
            }
        }
        
        if (!$userExists) {
            sendError('User not found');
        }
        
        // Delete user (in real app, delete from database)
        sendResponse(true, 'User deleted successfully');
        break;
        
    default:
        sendError('Method not allowed', 405);
        break;
}

// Helper function to send success response
function sendResponse($success, $message, $data = null) {
    $response = [
        'success' => $success,
        'message' => $message
    ];
    
    if ($data !== null) {
        $response['data'] = $data;
    }
    
    echo json_encode($response);
}

// Helper function to send error response
function sendError($message, $statusCode = 400) {
    http_response_code($statusCode);
    sendResponse(false, $message);
}

?>
