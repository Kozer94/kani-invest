<?php

// CORS headers
header("Access-Control-Allow-Origin: *");
header("Access-Control-Allow-Methods: GET, POST, OPTIONS");
header("Access-Control-Allow-Headers: Content-Type, Authorization, X-Requested-With");

// Handle preflight requests
if ($_SERVER['REQUEST_METHOD'] == 'OPTIONS') {
    exit;
}

require_once '../config/database.php';
require_once '../includes/functions.php';

$database = new Database();
$db = $database->getConnection();

$data = json_decode(file_get_contents("php://input"));

if (!validateRequired($data, ['email', 'password', 'name'])) {
    sendError('Name, email, and password are required');
}

$name = sanitizeInput($data->name);
$email = sanitizeInput($data->email);
$password = sanitizeInput($data->password);

// Check if email already exists
$query = "SELECT id FROM users WHERE email = :email";
$stmt = $db->prepare($query);
$stmt->bindParam(":email", $email);
$stmt->execute();

if ($stmt->rowCount() > 0) {
    sendError('Email already exists');
}

// Hash password
$hashedPassword = password_hash($password, PASSWORD_DEFAULT);

// Insert new user
$query = "INSERT INTO users (name, email, password, created_at) VALUES (:name, :email, :password, NOW())";
$stmt = $db->prepare($query);
$stmt->bindParam(":name", $name);
$stmt->bindParam(":email", $email);
$stmt->bindParam(":password", $hashedPassword);

if ($stmt->execute()) {
    $userId = $db->lastInsertId();
    $token = generateToken($userId);
    
    sendResponse(true, 'Registration successful', [
        'token' => $token,
        'user' => [
            'id' => $userId,
            'name' => $name,
            'email' => $email
        ]
    ]);
} else {
    sendError('Registration failed');
}

?>
