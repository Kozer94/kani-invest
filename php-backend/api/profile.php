<?php

require_once '../config/database.php';
require_once '../includes/functions.php';

$token = getBearerToken();

if (!$token) {
    sendError('Authorization token required', 401);
}

$tokenData = verifyToken($token);

if (!$tokenData) {
    sendError('Invalid or expired token', 401);
}

$database = new Database();
$db = $database->getConnection();

$userId = $tokenData['user_id'];

$query = "SELECT id, name, email, created_at FROM users WHERE id = :id";
$stmt = $db->prepare($query);
$stmt->bindParam(":id", $userId);
$stmt->execute();

$user = $stmt->fetch(PDO::FETCH_ASSOC);

if ($user) {
    sendResponse(true, 'Profile retrieved successfully', $user);
} else {
    sendError('User not found');
}

?>
