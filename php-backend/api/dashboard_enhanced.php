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

// Get user data
$query = "SELECT balance, level, xp, daily_streak, kyc_status, kyc_level FROM users WHERE id = :id";
$stmt = $db->prepare($query);
$stmt->bindParam(":id", $userId);
$stmt->execute();
$user = $stmt->fetch(PDO::FETCH_ASSOC);

if (!$user) {
    sendError('User not found');
}

// Get portfolio summary
$portfolioQuery = "SELECT 
    COUNT(*) as total_investments,
    SUM(amount) as total_invested,
    SUM(expected_return) as total_expected_return,
    SUM(profit_earned) as total_profit
    FROM user_investments 
    WHERE user_id = :id AND status = 'active'";
$stmt = $db->prepare($portfolioQuery);
$stmt->bindParam(":id", $userId);
$stmt->execute();
$portfolio = $stmt->fetch(PDO::FETCH_ASSOC);

// Get user assets
$assetsQuery = "SELECT 
    COUNT(*) as total_assets,
    SUM(ua.quantity * da.current_price) as total_value
    FROM user_assets ua
    JOIN digital_assets da ON ua.asset_id = da.id
    WHERE ua.user_id = :id";
$stmt = $db->prepare($assetsQuery);
$stmt->bindParam(":id", $userId);
$stmt->execute();
$assets = $stmt->fetch(PDO::FETCH_ASSOC);

// Get recent transactions
$transactionsQuery = "SELECT 
    transaction_type,
    amount,
    description,
    created_at
    FROM transactions 
    WHERE user_id = :id 
    ORDER BY created_at DESC 
    LIMIT 5";
$stmt = $db->prepare($transactionsQuery);
$stmt->bindParam(":id", $userId);
$stmt->execute();
$transactions = $stmt->fetchAll(PDO::FETCH_ASSOC);

// Calculate total balance
$totalBalance = $user['balance'] + ($assets['total_value'] ?? 0) + ($portfolio['total_expected_return'] ?? 0);

// Calculate profit metrics
$todayProfit = rand(100, 500); // Mock data
$weekProfit = rand(2000, 5000); // Mock data
$monthProfit = rand(5000, 15000); // Mock data

sendResponse(true, 'Dashboard data retrieved successfully', [
    'user' => [
        'balance' => $user['balance'],
        'level' => $user['level'],
        'xp' => $user['xp'],
        'daily_streak' => $user['daily_streak'],
        'kyc_status' => $user['kyc_status'],
        'kyc_level' => $user['kyc_level']
    ],
    'portfolio' => [
        'total_value' => $totalBalance,
        'total_invested' => $portfolio['total_invested'] ?? 0,
        'total_profit' => $portfolio['total_profit'] ?? 0,
        'total_assets' => $assets['total_value'] ?? 0,
        'total_investments' => $portfolio['total_investments'] ?? 0
    ],
    'profits' => [
        'today' => $todayProfit,
        'week' => $weekProfit,
        'month' => $monthProfit,
        'total' => $monthProfit + ($portfolio['total_profit'] ?? 0)
    ],
    'transactions' => $transactions,
    'stats' => [
        'total_users' => 1234,
        'total_orders' => 567,
        'total_products' => 89,
        'total_revenue' => 12345
    ]
]);

?>
