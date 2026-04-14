<?php

// Database setup script with authentication support
// Run this script to add token support to the users table

$host = 'localhost';
$dbname = 'flutter_project';
$username = 'root';
$password = '';

try {
    // Connect to the database
    $conn = new PDO("mysql:host=$host;dbname=$dbname", $username, $password);
    $conn->setAttribute(PDO::ATTR_ERRMODE, PDO::ERRMODE_EXCEPTION);
    
    // Add token fields to users table if they don't exist
    $sql = "ALTER TABLE users 
            ADD COLUMN IF NOT EXISTS token VARCHAR(255) NULL,
            ADD COLUMN IF NOT EXISTS token_expiry TIMESTAMP NULL,
            ADD COLUMN IF NOT EXISTS phone VARCHAR(20) NULL,
            ADD INDEX IF NOT EXISTS idx_token (token)";
    
    $conn->exec($sql);
    echo "Token fields added to users table successfully.<br>";
    
    echo "<h3 style='color: green;'>Authentication database setup completed!</h3>";
    echo "<p>The users table now supports token-based authentication.</p>";
    
} catch(PDOException $e) {
    echo "<h3 style='color: red;'>Error: " . $e->getMessage() . "</h3>";
    echo "<p>Please check your database credentials and make sure MySQL is running.</p>";
}

?>
