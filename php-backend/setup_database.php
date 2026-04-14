<?php

// Database setup script for Flutter Project
// Run this script to create the database and required tables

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
    
    // Create users table
    $sql = "CREATE TABLE IF NOT EXISTS users (
        id INT AUTO_INCREMENT PRIMARY KEY,
        name VARCHAR(255) NOT NULL,
        email VARCHAR(255) UNIQUE NOT NULL,
        password VARCHAR(255) NOT NULL,
        created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
        updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
    ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci";
    
    $conn->exec($sql);
    echo "Users table created or already exists.<br>";
    
    // Create products table
    $sql = "CREATE TABLE IF NOT EXISTS products (
        id INT AUTO_INCREMENT PRIMARY KEY,
        name VARCHAR(255) NOT NULL,
        description TEXT,
        price DECIMAL(10,2) NOT NULL,
        image VARCHAR(255),
        stock_quantity INT DEFAULT 0,
        created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
        updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
    ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci";
    
    $conn->exec($sql);
    echo "Products table created or already exists.<br>";
    
    // Create orders table
    $sql = "CREATE TABLE IF NOT EXISTS orders (
        id INT AUTO_INCREMENT PRIMARY KEY,
        user_id INT NOT NULL,
        total_amount DECIMAL(10,2) NOT NULL,
        status ENUM('pending', 'processing', 'shipped', 'delivered', 'cancelled') DEFAULT 'pending',
        created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
        updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
        FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE
    ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci";
    
    $conn->exec($sql);
    echo "Orders table created or already exists.<br>";
    
    // Create order_items table
    $sql = "CREATE TABLE IF NOT EXISTS order_items (
        id INT AUTO_INCREMENT PRIMARY KEY,
        order_id INT NOT NULL,
        product_id INT NOT NULL,
        quantity INT NOT NULL,
        price DECIMAL(10,2) NOT NULL,
        FOREIGN KEY (order_id) REFERENCES orders(id) ON DELETE CASCADE,
        FOREIGN KEY (product_id) REFERENCES products(id) ON DELETE CASCADE
    ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci";
    
    $conn->exec($sql);
    echo "Order items table created or already exists.<br>";
    
    // Insert sample data
    $sql = "INSERT IGNORE INTO users (name, email, password) VALUES 
        ('Admin User', 'admin@example.com', '" . password_hash('admin123', PASSWORD_DEFAULT) . "'),
        ('John Doe', 'john@example.com', '" . password_hash('password123', PASSWORD_DEFAULT) . "'),
        ('Jane Smith', 'jane@example.com', '" . password_hash('password123', PASSWORD_DEFAULT) . "')";
    
    $conn->exec($sql);
    echo "Sample users inserted or already exist.<br>";
    
    $sql = "INSERT IGNORE INTO products (name, description, price, stock_quantity) VALUES 
        ('Flutter Course', 'Complete Flutter development course', 99.99, 100),
        ('PHP Backend Course', 'Learn PHP backend development', 79.99, 50),
        ('Mobile App Template', 'Premium mobile app template', 149.99, 25)";
    
    $conn->exec($sql);
    echo "Sample products inserted or already exist.<br>";
    
    echo "<h3 style='color: green;'>Database setup completed successfully!</h3>";
    echo "<p>You can now use the Flutter app and admin panel.</p>";
    echo "<p><strong>Admin Login:</strong> admin@example.com / admin123</p>";
    echo "<p><strong>Test User:</strong> john@example.com / password123</p>";
    
} catch(PDOException $e) {
    echo "<h3 style='color: red;'>Error: " . $e->getMessage() . "</h3>";
    echo "<p>Please check your database credentials and make sure MySQL is running.</p>";
}

?>
