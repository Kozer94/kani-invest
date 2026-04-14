<?php

require_once '../config/database.php';
require_once '../includes/functions.php';

$database = new Database();
$db = $database->getConnection();

$token = getBearerToken();

if (!$token) {
    sendError('Authorization token required', 401);
}

$tokenData = verifyToken($token);

if (!$tokenData) {
    sendError('Invalid or expired token', 401);
}

$userId = $tokenData['user_id'];

$method = $_SERVER['REQUEST_METHOD'];

switch ($method) {
    case 'GET':
        // Get portfolio data
        _getPortfolio($db, $userId);
        break;
        
    case 'POST':
        // Add new investment
        _addInvestment($db, $userId);
        break;
        
    default:
        sendError('Method not allowed', 405);
        break;
}

function _getPortfolio($db, $userId) {
    // Get user investments
    $investmentsQuery = "SELECT 
        ui.id,
        ui.amount,
        ui.expected_return,
        ui.profit_earned,
        ui.start_date,
        ui.end_date,
        ui.status,
        ip.name as package_name,
        ip.apr,
        ip.duration_days
        FROM user_investments ui
        JOIN investment_packages ip ON ui.package_id = ip.id
        WHERE ui.user_id = :id
        ORDER BY ui.created_at DESC";
    $stmt = $db->prepare($investmentsQuery);
    $stmt->bindParam(":id", $userId);
    $stmt->execute();
    $investments = $stmt->fetchAll(PDO::FETCH_ASSOC);
    
    // Get user assets
    $assetsQuery = "SELECT 
        ua.id,
        ua.quantity,
        ua.purchase_price,
        ua.purchase_date,
        da.name as asset_name,
        da.symbol,
        da.current_price,
        da.asset_type
        FROM user_assets ua
        JOIN digital_assets da ON ua.asset_id = da.id
        WHERE ua.user_id = :id
        ORDER BY ua.created_at DESC";
    $stmt = $db->prepare($assetsQuery);
    $stmt->bindParam(":id", $userId);
    $stmt->execute();
    $assets = $stmt->fetchAll(PDO::FETCH_ASSOC);
    
    // Calculate portfolio summary
    $totalInvested = 0;
    $totalCurrentValue = 0;
    $totalProfit = 0;
    
    foreach ($investments as $investment) {
        $totalInvested += $investment['amount'];
        $totalCurrentValue += $investment['expected_return'];
        $totalProfit += $investment['profit_earned'];
    }
    
    foreach ($assets as $asset) {
        $totalInvested += $asset['purchase_price'] * $asset['quantity'];
        $totalCurrentValue += $asset['current_price'] * $asset['quantity'];
    }
    
    $totalAssetValue = 0;
    foreach ($assets as $asset) {
        $totalAssetValue += $asset['current_price'] * $asset['quantity'];
    }
    
    sendResponse(true, 'Portfolio retrieved successfully', [
        'investments' => $investments,
        'assets' => $assets,
        'summary' => [
            'total_invested' => $totalInvested,
            'total_current_value' => $totalCurrentValue,
            'total_profit' => $totalProfit,
            'total_asset_value' => $totalAssetValue,
            'return_percentage' => $totalInvested > 0 ? (($totalCurrentValue - $totalInvested) / $totalInvested) * 100 : 0
        ]
    ]);
}

function _addInvestment($db, $userId) {
    $data = json_decode(file_get_contents("php://input"));
    
    if (!validateRequired($data, ['package_id', 'amount'])) {
        sendError('Package ID and amount are required');
    }
    
    $packageId = sanitizeInput($data->package_id);
    $amount = sanitizeInput($data->amount);
    
    // Get package details
    $packageQuery = "SELECT * FROM investment_packages WHERE id = :id";
    $stmt = $db->prepare($packageQuery);
    $stmt->bindParam(":id", $packageId);
    $stmt->execute();
    $package = $stmt->fetch(PDO::FETCH_ASSOC);
    
    if (!$package) {
        sendError('Investment package not found');
    }
    
    // Check user balance
    $userQuery = "SELECT balance FROM users WHERE id = :id";
    $stmt = $db->prepare($userQuery);
    $stmt->bindParam(":id", $userId);
    $stmt->execute();
    $user = $stmt->fetch(PDO::FETCH_ASSOC);
    
    if ($user['balance'] < $amount) {
        sendError('Insufficient balance');
    }
    
    // Calculate expected return
    $expectedReturn = $amount + ($amount * ($package['apr'] / 100) * ($package['duration_days'] / 365));
    $startDate = date('Y-m-d');
    $endDate = date('Y-m-d', strtotime($startDate . ' + ' . $package['duration_days'] . ' days'));
    
    try {
        $db->beginTransaction();
        
        // Deduct from user balance
        $updateBalanceQuery = "UPDATE users SET balance = balance - :amount WHERE id = :id";
        $stmt = $db->prepare($updateBalanceQuery);
        $stmt->bindParam(":amount", $amount);
        $stmt->bindParam(":id", $userId);
        $stmt->execute();
        
        // Create investment
        $investmentQuery = "INSERT INTO user_investments (user_id, package_id, amount, expected_return, start_date, end_date) VALUES (:user_id, :package_id, :amount, :expected_return, :start_date, :end_date)";
        $stmt = $db->prepare($investmentQuery);
        $stmt->bindParam(":user_id", $userId);
        $stmt->bindParam(":package_id", $packageId);
        $stmt->bindParam(":amount", $amount);
        $stmt->bindParam(":expected_return", $expectedReturn);
        $stmt->bindParam(":start_date", $startDate);
        $stmt->bindParam(":end_date", $endDate);
        $stmt->execute();
        
        // Record transaction
        $transactionQuery = "INSERT INTO transactions (user_id, transaction_type, amount, description, reference_id) VALUES (:user_id, 'investment', :amount, :description, :reference_id)";
        $stmt = $db->prepare($transactionQuery);
        $stmt->bindParam(":user_id", $userId);
        $stmt->bindParam(":amount", $amount);
        $stmt->bindValue(":description", "Investment in {$package['name']}");
        $stmt->bindValue(":reference_id", $db->lastInsertId());
        $stmt->execute();
        
        $db->commit();
        
        sendResponse(true, 'Investment created successfully', [
            'investment_id' => $db->lastInsertId(),
            'expected_return' => $expectedReturn,
            'end_date' => $endDate
        ]);
        
    } catch (Exception $e) {
        $db->rollBack();
        sendError('Investment failed: ' . $e->getMessage());
    }
}

?>
