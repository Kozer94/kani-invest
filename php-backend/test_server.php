<?php
// Test script to check server and database connection
echo "<h1>Server Test</h1>";
echo "<p>PHP Version: " . phpversion() . "</p>";
echo "<p>Server Time: " . date('Y-m-d H:i:s') . "</p>";

// Test database connection
try {
    require_once 'config/database.php';
    $database = new Database();
    $db = $database->getConnection();
    
    if ($db) {
        echo "<p style='color: green;'>Database Connection: SUCCESS</p>";
        
        // Test if database exists
        $db->exec("USE flutter_project");
        echo "<p style='color: green;'>Database 'flutter_project' exists</p>";
        
        // Test tables
        $tables = ['users', 'products', 'orders'];
        foreach ($tables as $table) {
            $result = $db->query("SHOW TABLES LIKE '$table'");
            if ($result->rowCount() > 0) {
                echo "<p style='color: green;'>Table '$table' exists</p>";
            } else {
                echo "<p style='color: orange;'>Table '$table' not found</p>";
            }
        }
    }
} catch (Exception $e) {
    echo "<p style='color: red;'>Database Connection Error: " . $e->getMessage() . "</p>";
}

echo "<hr>";
echo "<h2>Next Steps:</h2>";
echo "<ol>";
echo "<li><a href='setup_database.php'>Run Database Setup</a></li>";
echo "<li><a href='api/health_check.php'>Test API Health Check</a></li>";
echo "<li><a href='admin/'>Access Admin Panel</a></li>";
echo "</ol>";

// Test required extensions
echo "<h3>PHP Extensions Check:</h3>";
$required_extensions = ['pdo', 'pdo_mysql', 'json', 'mbstring'];
foreach ($required_extensions as $ext) {
    if (extension_loaded($ext)) {
        echo "<p style='color: green;'>Extension '$ext': LOADED</p>";
    } else {
        echo "<p style='color: red;'>Extension '$ext': MISSING</p>";
    }
}
?>
