<?php

// Prevent any HTML output and ensure clean JSON response
ob_start();
error_reporting(E_ALL);
ini_set('display_errors', 0);
ini_set('log_errors', 1);
header("Content-Type: application/json; charset=UTF-8");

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

// Fixed: Convert JSON to associative array
$data = json_decode(file_get_contents("php://input"), true);

if (!validateRequired($data, ['email', 'password'])) {
    sendError('Email and password are required');
}

$email = sanitizeInput($data['email']);
$password = sanitizeInput($data['password']);

$query = "SELECT id, name, email, password FROM users WHERE email = :email";
$stmt = $db->prepare($query);
$stmt->bindParam(":email", $email);
$stmt->execute();

$user = $stmt->fetch(PDO::FETCH_ASSOC);

if ($user && password_verify($password, $user['password'])) {
    $token = generateToken($user['id']);
    
    unset($user['password']);
    
    sendResponse(true, 'Login successful', [
        'token' => $token,
        'user' => $user
    ]);
} else {
    sendError('Invalid email or password', 401);
}

?>
