<?php

// Enhanced Database setup script for Portfolio & Earnings System
// Run this script to create the database and required tables for portfolio management

$host = 'localhost';
$dbname = 'flutter_project';
$username = 'root';
$password = '';

try {
    // Connect to MySQL without database name
    $conn = new PDO("mysql:host=$host", $username, $password);
    $conn->setAttribute(PDO::ATTR_ERRMODE, PDO::ERRMODE_EXCEPTION);
    
    // Create database if it doesn't exist
    $conn->exec("CREATE DATABASE IF NOT EXISTS `$dbname` CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci");
    echo "Database created or already exists.<br>";
    
    // Connect to the created database
    $conn = new PDO("mysql:host=$host;dbname=$dbname", $username, $password);
    $conn->setAttribute(PDO::ATTR_ERRMODE, PDO::ERRMODE_EXCEPTION);
    
    // Create users table (if not exists)
    $sql = "CREATE TABLE IF NOT EXISTS users (
        id INT AUTO_INCREMENT PRIMARY KEY,
        name VARCHAR(255) NOT NULL,
        email VARCHAR(255) UNIQUE NOT NULL,
        password VARCHAR(255) NOT NULL,
        phone VARCHAR(20),
        created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
        updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
    ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci";
    
    $conn->exec($sql);
    echo "Users table created or already exists.<br>";
    
    // Create investments table
    $sql = "CREATE TABLE IF NOT EXISTS investments (
        id INT AUTO_INCREMENT PRIMARY KEY,
        user_id INT NOT NULL,
        name VARCHAR(255) NOT NULL,
        category ENUM('stocks', 'bonds', 'real_estate', 'crypto', 'commodities', 'other') NOT NULL,
        initial_amount DECIMAL(15,2) NOT NULL,
        current_value DECIMAL(15,2) NOT NULL,
        purchase_date DATE NOT NULL,
        description TEXT,
        status ENUM('active', 'completed', 'paused') DEFAULT 'active',
        created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
        updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
        FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE,
        INDEX idx_user_id (user_id),
        INDEX idx_category (category),
        INDEX idx_status (status)
    ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci";
    
    $conn->exec($sql);
    echo "Investments table created successfully.<br>";
    
    // Create earnings_log table
    $sql = "CREATE TABLE IF NOT EXISTS earnings_log (
        id INT AUTO_INCREMENT PRIMARY KEY,
        investment_id INT NOT NULL,
        user_id INT NOT NULL,
        amount DECIMAL(15,2) NOT NULL,
        percentage_change DECIMAL(8,4) NOT NULL,
        log_date DATE NOT NULL,
        type ENUM('daily', 'monthly', 'quarterly', 'yearly', 'custom') DEFAULT 'daily',
        notes TEXT,
        created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
        FOREIGN KEY (investment_id) REFERENCES investments(id) ON DELETE CASCADE,
        FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE,
        INDEX idx_investment_id (investment_id),
        INDEX idx_user_id (user_id),
        INDEX idx_log_date (log_date),
        INDEX idx_type (type)
    ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci";
    
    $conn->exec($sql);
    echo "Earnings log table created successfully.<br>";
    
    // Create portfolio_snapshots table for historical portfolio values
    $sql = "CREATE TABLE IF NOT EXISTS portfolio_snapshots (
        id INT AUTO_INCREMENT PRIMARY KEY,
        user_id INT NOT NULL,
        total_value DECIMAL(15,2) NOT NULL,
        total_invested DECIMAL(15,2) NOT NULL,
        total_profit DECIMAL(15,2) NOT NULL,
        profit_percentage DECIMAL(8,4) NOT NULL,
        snapshot_date DATE NOT NULL,
        created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
        FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE,
        INDEX idx_user_id (user_id),
        INDEX idx_snapshot_date (snapshot_date),
        UNIQUE KEY unique_user_date (user_id, snapshot_date)
    ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci";
    
    $conn->exec($sql);
    echo "Portfolio snapshots table created successfully.<br>";
    
    // Insert sample users (if not exists)
    $sql = "INSERT IGNORE INTO users (name, email, password, phone) VALUES 
        ('أحمد محمد', 'ahmed@example.com', '" . password_hash('password123', PASSWORD_DEFAULT) . "', '+966501234567'),
        ('فاطمة العلي', 'fatima@example.com', '" . password_hash('password123', PASSWORD_DEFAULT) . "', '+966512345678'),
        ('محمد العبدالله', 'mohammed@example.com', '" . password_hash('password123', PASSWORD_DEFAULT) . "', '+966523456789')";
    
    $conn->exec($sql);
    echo "Sample users inserted or already exist.<br>";
    
    // Insert sample investments for testing
    $sql = "INSERT IGNORE INTO investments (user_id, name, category, initial_amount, current_value, purchase_date, description) VALUES 
        (1, 'استثمار في أسهم التكنولوجيا', 'stocks', 10000.00, 11500.00, '2024-01-15', 'محفظة متنوعة من أسهم الشركات التقنية الكبرى'),
        (1, 'صندوق استثمار عقاري', 'real_estate', 15000.00, 16200.00, '2024-02-01', 'استثمار في الصناديق العقارية التجارية'),
        (2, 'العملات الرقمية', 'crypto', 5000.00, 6200.00, '2024-01-20', 'محفظة عملات رقمية متنوعة'),
        (2, 'سندات حكومية', 'bonds', 8000.00, 8400.00, '2024-03-01', 'سندات حكومية طويلة الأجل'),
        (3, 'السلع الأساسية', 'commodities', 7000.00, 7350.00, '2024-02-15', 'استثمار في الذهب والنفط')";
    
    $conn->exec($sql);
    echo "Sample investments inserted or already exist.<br>";
    
    // Insert sample earnings log
    $sql = "INSERT IGNORE INTO earnings_log (investment_id, user_id, amount, percentage_change, log_date, type, notes) VALUES 
        (1, 1, 150.00, 1.5, '2024-04-12', 'daily', 'ارتفاع يومي في أسهم التكنولوجيا'),
        (2, 1, 200.00, 1.33, '2024-04-12', 'daily', 'ارتفاع في قيمة الصناديق العقارية'),
        (3, 2, 120.00, 2.4, '2024-04-12', 'daily', 'ارتفاع في قيمة العملات الرقمية'),
        (4, 2, 50.00, 0.63, '2024-04-12', 'daily', 'ارتفاع بسيط في السندات'),
        (5, 3, 75.00, 1.07, '2024-04-12', 'daily', 'ارتفاع في أسعار السلع')";
    
    $conn->exec($sql);
    echo "Sample earnings log inserted or already exist.<br>";
    
    // Create portfolio snapshot for today
    $today = date('Y-m-d');
    $sql = "INSERT IGNORE INTO portfolio_snapshots (user_id, total_value, total_invested, total_profit, profit_percentage, snapshot_date) 
    SELECT 
        i.user_id,
        SUM(i.current_value) as total_value,
        SUM(i.initial_amount) as total_invested,
        SUM(i.current_value - i.initial_amount) as total_profit,
        CASE 
            WHEN SUM(i.initial_amount) > 0 
            THEN (SUM(i.current_value - i.initial_amount) / SUM(i.initial_amount)) * 100 
            ELSE 0 
        END as profit_percentage,
        '$today' as snapshot_date
    FROM investments i 
    WHERE i.status = 'active'
    GROUP BY i.user_id";
    
    $conn->exec($sql);
    echo "Portfolio snapshot for today created or already exists.<br>";
    
    echo "<h3 style='color: green;'>Portfolio & Earnings Database setup completed successfully!</h3>";
    echo "<p>The following tables have been created:</p>";
    echo "<ul>";
    echo "<li>users - جدول المستخدمين</li>";
    echo "<li>investments - جدول الاستثمارات</li>";
    echo "<li>earnings_log - سجل الأرباح</li>";
    echo "<li>portfolio_snapshots - لقطات المحفظة التاريخية</li>";
    echo "</ul>";
    echo "<p><strong>Test Users:</strong></p>";
    echo "<ul>";
    echo "<li>أحمد محمد: ahmed@example.com / password123</li>";
    echo "<li>فاطمة العلي: fatima@example.com / password123</li>";
    echo "<li>محمد العبدالله: mohammed@example.com / password123</li>";
    echo "</ul>";
    
} catch(PDOException $e) {
    echo "<h3 style='color: red;'>Error: " . $e->getMessage() . "</h3>";
    echo "<p>Please check your database credentials and make sure MySQL is running.</p>";
}

?>
