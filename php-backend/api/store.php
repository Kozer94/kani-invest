<?php

require_once '../config/database.php';
require_once '../includes/functions.php';

$database = new Database();
$db = $database->getConnection();

$method = $_SERVER['REQUEST_METHOD'];

switch ($method) {
    case 'GET':
        // Get investment packages and digital assets
        _getStoreItems($db);
        break;
        
    case 'POST':
        // Purchase package or asset
        _makePurchase($db);
        break;
        
    default:
        sendError('Method not allowed', 405);
        break;
}

function _getStoreItems($db) {
    // Get investment packages
    $packagesQuery = "SELECT * FROM investment_packages ORDER BY price ASC";
    $stmt = $db->prepare($packagesQuery);
    $stmt->execute();
    $packages = $stmt->fetchAll(PDO::FETCH_ASSOC);
    
    // Get digital assets
    $assetsQuery = "SELECT * FROM digital_assets ORDER BY current_price ASC";
    $stmt = $db->prepare($assetsQuery);
    $stmt->execute();
    $assets = $stmt->fetchAll(PDO::FETCH_ASSOC);
    
    sendResponse(true, 'Store items retrieved successfully', [
        'packages' => $packages,
        'assets' => $assets
    ]);
}

function _makePurchase($db) {
    $token = getBearerToken();
    
    if (!$token) {
        sendError('Authorization token required', 401);
    }
    
    $tokenData = verifyToken($token);
    
    if (!$tokenData) {
        sendError('Invalid or expired token', 401);
    }
    
    $userId = $tokenData['user_id'];
    
    $data = json_decode(file_get_contents("php://input"));
    
    if (!validateRequired($data, ['type', 'item_id', 'amount'])) {
        sendError('Type, item ID, and amount are required');
    }
    
    $type = sanitizeInput($data->type);
    $itemId = sanitizeInput($data->item_id);
    $amount = sanitizeInput($data->amount);
    
    // Check user balance
    $userQuery = "SELECT balance FROM users WHERE id = :id";
    $stmt = $db->prepare($userQuery);
    $stmt->bindParam(":id", $userId);
    $stmt->execute();
    $user = $stmt->fetch(PDO::FETCH_ASSOC);
    
    if ($user['balance'] < $amount) {
        sendError('Insufficient balance');
    }
    
    try {
        $db->beginTransaction();
        
        if ($type === 'package') {
            // Handle investment package purchase
            $packageQuery = "SELECT * FROM investment_packages WHERE id = :id";
            $stmt = $db->prepare($packageQuery);
            $stmt->bindParam(":id", $itemId);
            $stmt->execute();
            $package = $stmt->fetch(PDO::FETCH_ASSOC);
            
            if (!$package) {
                sendError('Investment package not found');
            }
            
            // Calculate expected return
            $expectedReturn = $amount + ($amount * ($package['apr'] / 100) * ($package['duration_days'] / 365));
            $startDate = date('Y-m-d');
            $endDate = date('Y-m-d', strtotime($startDate . ' + ' . $package['duration_days'] . ' days'));
            
            // Create investment
            $investmentQuery = "INSERT INTO user_investments (user_id, package_id, amount, expected_return, start_date, end_date) VALUES (:user_id, :package_id, :amount, :expected_return, :start_date, :end_date)";
            $stmt = $db->prepare($investmentQuery);
            $stmt->bindParam(":user_id", $userId);
            $stmt->bindParam(":package_id", $itemId);
            $stmt->bindParam(":amount", $amount);
            $stmt->bindParam(":expected_return", $expectedReturn);
            $stmt->bindParam(":start_date", $startDate);
            $stmt->bindParam(":end_date", $endDate);
            $stmt->execute();
            
            $description = "Investment in {$package['name']}";
            
        } elseif ($type === 'asset') {
            // Handle digital asset purchase
            $assetQuery = "SELECT * FROM digital_assets WHERE id = :id";
            $stmt = $db->prepare($assetQuery);
            $stmt->bindParam(":id", $itemId);
            $stmt->execute();
            $asset = $stmt->fetch(PDO::FETCH_ASSOC);
            
            if (!$asset) {
                sendError('Digital asset not found');
            }
            
            $quantity = $amount / $asset['current_price'];
            
            // Create asset holding
            $assetHoldingQuery = "INSERT INTO user_assets (user_id, asset_id, quantity, purchase_price) VALUES (:user_id, :asset_id, :quantity, :purchase_price)";
            $stmt = $db->prepare($assetHoldingQuery);
            $stmt->bindParam(":user_id", $userId);
            $stmt->bindParam(":asset_id", $itemId);
            $stmt->bindParam(":quantity", $quantity);
            $stmt->bindParam(":purchase_price", $asset['current_price']);
            $stmt->execute();
            
            $description = "Purchase of {$quantity} {$asset['symbol']}";
            
        } else {
            sendError('Invalid purchase type');
        }
        
        // Deduct from user balance
        $updateBalanceQuery = "UPDATE users SET balance = balance - :amount WHERE id = :id";
        $stmt = $db->prepare($updateBalanceQuery);
        $stmt->bindParam(":amount", $amount);
        $stmt->bindParam(":id", $userId);
        $stmt->execute();
        
        // Record transaction
        $transactionQuery = "INSERT INTO transactions (user_id, transaction_type, amount, description) VALUES (:user_id, 'purchase', :amount, :description)";
        $stmt = $db->prepare($transactionQuery);
        $stmt->bindParam(":user_id", $userId);
        $stmt->bindParam(":amount", $amount);
        $stmt->bindParam(":description", $description);
        $stmt->execute();
        
        $db->commit();
        
        sendResponse(true, 'Purchase successful', [
            'description' => $description,
            'amount' => $amount
        ]);
        
    } catch (Exception $e) {
        $db->rollBack();
        sendError('Purchase failed: ' . $e->getMessage());
    }
}

?>
