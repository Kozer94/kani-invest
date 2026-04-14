<?php
header("Content-Type: application/json; charset=UTF-8");
header("Access-Control-Allow-Origin: *");
header("Access-Control-Allow-Methods: GET, POST, OPTIONS");
header("Access-Control-Allow-Headers: Content-Type, Authorization");

// Handle preflight requests
if ($_SERVER['REQUEST_METHOD'] === 'OPTIONS') {
    exit(0);
}

require_once '../config/database.php';
require_once '../includes/functions.php';

// Verify JWT token
$token = getBearerToken();

if (!$token) {
    http_response_code(401);
    echo json_encode([
        'success' => false,
        'message' => 'غير مصرح بالوصول. يرجى تسجيل الدخول.'
    ]);
    exit;
}

$payload = verifyToken($token);

if (!$payload) {
    http_response_code(401);
    echo json_encode([
        'success' => false,
        'message' => 'انتهت صلاحية الجلسة. يرجى تسجيل الدخول مرة أخرى.'
    ]);
    exit;
}

try {
    // Database connection
    $database = new Database();
    $conn = $database->getConnection();
    
    // Get user from database
    $query = "SELECT id, name, email FROM users WHERE id = :user_id";
    $stmt = $conn->prepare($query);
    $stmt->bindParam(':user_id', $payload['user_id']);
    $stmt->execute();
    
    if ($stmt->rowCount() === 0) {
        http_response_code(401);
        echo json_encode([
            'success' => false,
            'message' => 'المستخدم غير موجود.'
        ]);
        exit;
    }
    
    $user = $stmt->fetch(PDO::FETCH_ASSOC);
    $userId = $user['id'];
    
    // Get user's investments
    $query = "SELECT 
                i.id,
                i.name,
                i.category,
                i.initial_amount,
                i.current_value,
                i.purchase_date,
                i.description,
                i.status,
                (i.current_value - i.initial_amount) as profit,
                CASE 
                    WHEN i.initial_amount > 0 
                    THEN ((i.current_value - i.initial_amount) / i.initial_amount) * 100 
                    ELSE 0 
                END as profit_percentage,
                DATEDIFF(CURDATE(), i.purchase_date) as days_invested
              FROM investments i 
              WHERE i.user_id = :user_id 
              ORDER BY i.created_at DESC";
    
    $stmt = $conn->prepare($query);
    $stmt->bindParam(':user_id', $userId);
    $stmt->execute();
    
    $investments = $stmt->fetchAll(PDO::FETCH_ASSOC);
    
    // Calculate portfolio totals
    $totalInvested = 0;
    $totalCurrentValue = 0;
    $totalProfit = 0;
    
    foreach ($investments as $investment) {
        $totalInvested += $investment['initial_amount'];
        $totalCurrentValue += $investment['current_value'];
        $totalProfit += $investment['profit'];
    }
    
    $profitPercentage = $totalInvested > 0 ? ($totalProfit / $totalInvested) * 100 : 0;
    
    // Get today's earnings
    $query = "SELECT 
                SUM(amount) as today_earnings,
                COUNT(*) as earnings_count
              FROM earnings_log 
              WHERE user_id = :user_id AND log_date = CURDATE()";
    
    $stmt = $conn->prepare($query);
    $stmt->bindParam(':user_id', $userId);
    $stmt->execute();
    
    $todayEarnings = $stmt->fetch(PDO::FETCH_ASSOC);
    
    // Get earnings history for the last 30 days
    $query = "SELECT 
                log_date,
                SUM(amount) as daily_earnings,
                COUNT(*) as transactions_count
              FROM earnings_log 
              WHERE user_id = :user_id 
                AND log_date >= DATE_SUB(CURDATE(), INTERVAL 30 DAY)
              GROUP BY log_date 
              ORDER BY log_date ASC";
    
    $stmt = $conn->prepare($query);
    $stmt->bindParam(':user_id', $userId);
    $stmt->execute();
    
    $earningsHistory = $stmt->fetchAll(PDO::FETCH_ASSOC);
    
    // Get portfolio snapshots for the last 7 days
    $query = "SELECT 
                snapshot_date,
                total_value,
                total_profit,
                profit_percentage
              FROM portfolio_snapshots 
              WHERE user_id = :user_id 
                AND snapshot_date >= DATE_SUB(CURDATE(), INTERVAL 7 DAY)
              ORDER BY snapshot_date ASC";
    
    $stmt = $conn->prepare($query);
    $stmt->bindParam(':user_id', $userId);
    $stmt->execute();
    
    $portfolioHistory = $stmt->fetchAll(PDO::FETCH_ASSOC);
    
    // Get investment distribution by category
    $query = "SELECT 
                category,
                COUNT(*) as count,
                SUM(current_value) as total_value,
                SUM(initial_amount) as total_invested,
                SUM(current_value - initial_amount) as total_profit
              FROM investments 
              WHERE user_id = :user_id AND status = 'active'
              GROUP BY category";
    
    $stmt = $conn->prepare($query);
    $stmt->bindParam(':user_id', $userId);
    $stmt->execute();
    
    $categoryDistribution = $stmt->fetchAll(PDO::FETCH_ASSOC);
    
    // Get recent earnings log
    $query = "SELECT 
                el.amount,
                el.percentage_change,
                el.log_date,
                el.type,
                el.notes,
                i.name as investment_name
              FROM earnings_log el
              JOIN investments i ON el.investment_id = i.id
              WHERE el.user_id = :user_id
              ORDER BY el.log_date DESC, el.created_at DESC
              LIMIT 10";
    
    $stmt = $conn->prepare($query);
    $stmt->bindParam(':user_id', $userId);
    $stmt->execute();
    
    $recentEarnings = $stmt->fetchAll(PDO::FETCH_ASSOC);
    
    // Prepare response
    $response = [
        'success' => true,
        'message' => 'تم جلب بيانات المحفظة بنجاح',
        'data' => [
            'user' => [
                'id' => $user['id'],
                'name' => $user['name'],
                'email' => $user['email']
            ],
            'summary' => [
                'total_invested' => round($totalInvested, 2),
                'current_value' => round($totalCurrentValue, 2),
                'total_profit' => round($totalProfit, 2),
                'profit_percentage' => round($profitPercentage, 2),
                'today_earnings' => round($todayEarnings['today_earnings'] ?? 0, 2),
                'active_investments' => count(array_filter($investments, fn($inv) => $inv['status'] === 'active')),
                'total_investments' => count($investments)
            ],
            'investments' => array_map(function($inv) {
                return [
                    'id' => $inv['id'],
                    'name' => $inv['name'],
                    'category' => $inv['category'],
                    'initial_amount' => round($inv['initial_amount'], 2),
                    'current_value' => round($inv['current_value'], 2),
                    'profit' => round($inv['profit'], 2),
                    'profit_percentage' => round($inv['profit_percentage'], 2),
                    'purchase_date' => $inv['purchase_date'],
                    'days_invested' => $inv['days_invested'],
                    'description' => $inv['description'],
                    'status' => $inv['status']
                ];
            }, $investments),
            'earnings_history' => array_map(function($earning) {
                return [
                    'date' => $earning['log_date'],
                    'amount' => round($earning['daily_earnings'], 2),
                    'transactions_count' => (int)$earning['transactions_count']
                ];
            }, $earningsHistory),
            'portfolio_history' => array_map(function($snapshot) {
                return [
                    'date' => $snapshot['snapshot_date'],
                    'total_value' => round($snapshot['total_value'], 2),
                    'total_profit' => round($snapshot['total_profit'], 2),
                    'profit_percentage' => round($snapshot['profit_percentage'], 2)
                ];
            }, $portfolioHistory),
            'category_distribution' => array_map(function($cat) {
                return [
                    'category' => $cat['category'],
                    'count' => (int)$cat['count'],
                    'total_value' => round($cat['total_value'], 2),
                    'total_invested' => round($cat['total_invested'], 2),
                    'total_profit' => round($cat['total_profit'], 2),
                    'profit_percentage' => $cat['total_invested'] > 0 ? 
                        round(($cat['total_profit'] / $cat['total_invested']) * 100, 2) : 0
                ];
            }, $categoryDistribution),
            'recent_earnings' => array_map(function($earning) {
                return [
                    'amount' => round($earning['amount'], 2),
                    'percentage_change' => round($earning['percentage_change'], 4),
                    'date' => $earning['log_date'],
                    'type' => $earning['type'],
                    'investment_name' => $earning['investment_name'],
                    'notes' => $earning['notes']
                ];
            }, $recentEarnings),
            'last_updated' => date('Y-m-d H:i:s')
        ]
    ];
    
    http_response_code(200);
    echo json_encode($response);
    
} catch(PDOException $e) {
    http_response_code(500);
    echo json_encode([
        'success' => false,
        'message' => 'خطأ في قاعدة البيانات: ' . $e->getMessage()
    ]);
} catch(Exception $e) {
    http_response_code(500);
    echo json_encode([
        'success' => false,
        'message' => 'خطأ في الخادم: ' . $e->getMessage()
    ]);
}
?>
