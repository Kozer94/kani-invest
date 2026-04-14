<?php

function sendResponse($success, $message, $data = null) {
    // Clear any buffered output to ensure clean JSON
    ob_clean();
    header('Content-Type: application/json');
    
    $response = [
        'success' => $success,
        'message' => $message
    ];
    
    if ($data !== null) {
        $response['data'] = $data;
    }
    
    echo json_encode($response);
    exit();
}

function sendError($message, $statusCode = 400) {
    http_response_code($statusCode);
    sendResponse(false, $message);
}

function validateRequired($data, $requiredFields) {
    // Ensure requiredFields is an array
    if (is_object($requiredFields)) {
        $requiredFields = (array)$requiredFields;
    }
    
    foreach ($requiredFields as $field) {
        if (is_array($data)) {
            $value = $data[$field] ?? null;
        } elseif (is_object($data)) {
            $value = $data->{$field} ?? null;
        } else {
            $value = null;
        }

        if ($value === null || $value === '' || (is_array($value) && empty($value))) {
            return false;
        }
    }
    return true;
}

function sanitizeInput($data) {
    if (is_array($data)) {
        return array_map('sanitizeInput', $data);
    }
    if (is_object($data)) {
        $clean = new stdClass();
        foreach ($data as $key => $value) {
            $clean->{$key} = sanitizeInput($value);
        }
        return $clean;
    }

    return htmlspecialchars(strip_tags(trim((string) $data)), ENT_QUOTES, 'UTF-8');
}

function generateToken($userId) {
    $header = json_encode(['typ' => 'JWT', 'alg' => 'HS256']);
    $payload = json_encode([
        'user_id' => $userId,
        'exp' => time() + (60 * 60 * 24) // 24 hours
    ]);
    
    $base64UrlHeader = str_replace(['+', '/', '='], ['-', '_', ''], base64_encode($header));
    $base64UrlPayload = str_replace(['+', '/', '='], ['-', '_', ''], base64_encode($payload));
    
    $signature = hash_hmac('sha256', $base64UrlHeader . "." . $base64UrlPayload, 'your-secret-key', true);
    $base64UrlSignature = str_replace(['+', '/', '='], ['-', '_', ''], base64_encode($signature));
    
    return $base64UrlHeader . "." . $base64UrlPayload . "." . $base64UrlSignature;
}

function verifyToken($token) {
    $parts = explode('.', $token);
    if (count($parts) != 3) {
        return false;
    }
    
    $header = base64_decode(str_replace(['-', '_'], ['+', '/'], $parts[0]));
    $payload = base64_decode(str_replace(['-', '_'], ['+', '/'], $parts[1]));
    $signature = $parts[2];
    
    $payloadData = json_decode($payload, true);
    if (!$payloadData || $payloadData['exp'] < time()) {
        return false;
    }
    
    return $payloadData;
}

function getBearerToken() {
    $headers = getallheaders();
    if (isset($headers['Authorization'])) {
        $authHeader = $headers['Authorization'];
        if (preg_match('/Bearer\s(\S+)/', $authHeader, $matches)) {
            return $matches[1];
        }
    }
    return null;
}

?>
