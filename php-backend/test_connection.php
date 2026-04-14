<?php
header("Content-Type: application/json; charset=UTF-8");

try {
    require_once 'config/database.php';
    $database = new Database();
    $db = $database->getConnection();
    
    // Test if users table exists
    $stmt = $db->query("SHOW TABLES LIKE 'users'");
    $tableExists = $stmt->rowCount() > 0;
    
    // Test if there are users
    $users = [];
    if ($tableExists) {
        $stmt = $db->query("SELECT COUNT(*) as count FROM users");
        $count = $stmt->fetch(PDO::FETCH_ASSOC)['count'];
        $users['count'] = (int)$count;
        
        if ($count > 0) {
            $stmt = $db->query("SELECT id, name, email FROM users LIMIT 3");
            $users['sample'] = $stmt->fetchAll(PDO::FETCH_ASSOC);
        }
    }
    
    echo json_encode([
        'success' => true,
        'database_connected' => true,
        'users_table_exists' => $tableExists,
        'users' => $users
    ]);
    
} catch (Exception $e) {
    http_response_code(500);
    echo json_encode([
        'success' => false,
        'error' => $e->getMessage()
    ]);
}
?>
