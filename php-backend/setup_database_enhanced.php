<?php
// Enhanced Database Setup Script
// Supports multiple local server configurations

echo "<h1>Flutter Project - Database Setup</h1>";

// Test different MySQL configurations
$configs = [
    ['host' => 'localhost', 'username' => 'root', 'password' => ''],
    ['host' => '127.0.0.1', 'username' => 'root', 'password' => ''],
    ['host' => 'localhost', 'username' => 'root', 'password' => 'root'],
    ['host' => '127.0.0.1', 'username' => 'root', 'password' => 'root'],
    ['host' => 'localhost', 'username' => 'mysql', 'password' => 'mysql'],
];

$working_config = null;

foreach ($configs as $config) {
    echo "<p>Testing connection: {$config['host']} with user '{$config['username']}'...</p>";
    
    try {
        $conn = new PDO("mysql:host={$config['host']}", $config['username'], $config['password']);
        $conn->setAttribute(PDO::ATTR_ERRMODE, PDO::ERRMODE_EXCEPTION);
        
        echo "<p style='color: green;'>Connection successful!</p>";
        $working_config = $config;
        break;
        
    } catch(PDOException $e) {
        echo "<p style='color: orange;'>Failed: " . $e->getMessage() . "</p>";
    }
}

if (!$working_config) {
    echo "<h3 style='color: red;'>No working database configuration found!</h3>";
    echo "<div style='background: #fff3cd; padding: 15px; border-radius: 8px; margin: 20px 0;'>";
    echo "<h3>Please check:</h3>";
    echo "<ol>";
    echo "<li>MySQL/MariaDB service is running</li>";
    echo "<li>XAMPP/WampServer is started</li>";
    echo "<li>Default MySQL credentials are correct</li>";
    echo "<li>No firewall blocking port 3306</li>";
    echo "</ol>";
    echo "</div>";
    exit;
}

echo "<h3>Using configuration: {$working_config['host']} / {$working_config['username']}</h3>";

try {
    $conn = new PDO("mysql:host={$working_config['host']}", $working_config['username'], $working_config['password']);
    $conn->setAttribute(PDO::ATTR_ERRMODE, PDO::ERRMODE_EXCEPTION);
    
    // Create database
    $conn->exec("CREATE DATABASE IF NOT EXISTS `flutter_project` CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci");
    echo "<p style='color: green;'>Database 'flutter_project' created successfully!</p>";
    
    // Select database
    $conn->exec("USE `flutter_project`");
    
    // Create tables
    $tables = [
        "CREATE TABLE IF NOT EXISTS users (
            id INT AUTO_INCREMENT PRIMARY KEY,
            name VARCHAR(255) NOT NULL,
            email VARCHAR(255) UNIQUE NOT NULL,
            password VARCHAR(255) NOT NULL,
            balance DECIMAL(15,2) DEFAULT 0.00,
            kyc_status ENUM('pending', 'verified', 'rejected') DEFAULT 'pending',
            kyc_level ENUM('Basic', 'Advanced', 'Pro') DEFAULT 'Basic',
            level INT DEFAULT 1,
            xp INT DEFAULT 0,
            daily_streak INT DEFAULT 0,
            last_login DATE,
            created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
            updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
        ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci",
        
        "CREATE TABLE IF NOT EXISTS investment_packages (
            id INT AUTO_INCREMENT PRIMARY KEY,
            name VARCHAR(255) NOT NULL,
            description TEXT,
            price DECIMAL(10,2) NOT NULL,
            apr DECIMAL(5,2) NOT NULL,
            duration_days INT NOT NULL,
            bonus_amount DECIMAL(10,2) DEFAULT 0.00,
            is_popular BOOLEAN DEFAULT FALSE,
            category VARCHAR(100) DEFAULT 'investment',
            created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
            updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
        ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci",
        
        "CREATE TABLE IF NOT EXISTS user_investments (
            id INT AUTO_INCREMENT PRIMARY KEY,
            user_id INT NOT NULL,
            package_id INT NOT NULL,
            amount DECIMAL(10,2) NOT NULL,
            expected_return DECIMAL(10,2) NOT NULL,
            start_date DATE NOT NULL,
            end_date DATE NOT NULL,
            status ENUM('active', 'completed', 'cancelled') DEFAULT 'active',
            profit_earned DECIMAL(10,2) DEFAULT 0.00,
            created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
            updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
            FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE,
            FOREIGN KEY (package_id) REFERENCES investment_packages(id) ON DELETE CASCADE
        ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci",
        
        "CREATE TABLE IF NOT EXISTS digital_assets (
            id INT AUTO_INCREMENT PRIMARY KEY,
            name VARCHAR(255) NOT NULL,
            symbol VARCHAR(20) NOT NULL,
            current_price DECIMAL(15,2) NOT NULL,
            total_supply DECIMAL(20,8) NOT NULL,
            asset_type ENUM('crypto', 'gold', 'real_estate', 'stock') NOT NULL,
            description TEXT,
            created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
            updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
        ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci",
        
        "CREATE TABLE IF NOT EXISTS user_assets (
            id INT AUTO_INCREMENT PRIMARY KEY,
            user_id INT NOT NULL,
            asset_id INT NOT NULL,
            quantity DECIMAL(20,8) NOT NULL,
            purchase_price DECIMAL(15,2) NOT NULL,
            purchase_date TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
            created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
            updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
            FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE,
            FOREIGN KEY (asset_id) REFERENCES digital_assets(id) ON DELETE CASCADE
        ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci",
        
        "CREATE TABLE IF NOT EXISTS games (
            id INT AUTO_INCREMENT PRIMARY KEY,
            name VARCHAR(255) NOT NULL,
            description TEXT,
            cost_to_play DECIMAL(10,2) DEFAULT 0.00,
            reward_range VARCHAR(50) NOT NULL,
            difficulty ENUM('Easy', 'Medium', 'Hard') NOT NULL,
            icon VARCHAR(50),
            color VARCHAR(20),
            is_active BOOLEAN DEFAULT TRUE,
            created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
            updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
        ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci",
        
        "CREATE TABLE IF NOT EXISTS game_sessions (
            id INT AUTO_INCREMENT PRIMARY KEY,
            user_id INT NOT NULL,
            game_id INT NOT NULL,
            amount_won DECIMAL(10,2) DEFAULT 0.00,
            xp_earned INT DEFAULT 0,
            played_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
            FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE,
            FOREIGN KEY (game_id) REFERENCES games(id) ON DELETE CASCADE
        ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci",
        
        "CREATE TABLE IF NOT EXISTS challenges (
            id INT AUTO_INCREMENT PRIMARY KEY,
            title VARCHAR(255) NOT NULL,
            description TEXT NOT NULL,
            requirement TEXT NOT NULL,
            reward_xp INT DEFAULT 0,
            reward_dinar DECIMAL(10,2) DEFAULT 0.00,
            challenge_type ENUM('daily', 'weekly', 'monthly') NOT NULL,
            is_active BOOLEAN DEFAULT TRUE,
            created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
            updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
        ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci",
        
        "CREATE TABLE IF NOT EXISTS user_challenges (
            id INT AUTO_INCREMENT PRIMARY KEY,
            user_id INT NOT NULL,
            challenge_id INT NOT NULL,
            progress INT DEFAULT 0,
            target INT NOT NULL,
            status ENUM('active', 'completed', 'expired') DEFAULT 'active',
            started_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
            completed_at TIMESTAMP NULL,
            FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE,
            FOREIGN KEY (challenge_id) REFERENCES challenges(id) ON DELETE CASCADE
        ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci",
        
        "CREATE TABLE IF NOT EXISTS achievements (
            id INT AUTO_INCREMENT PRIMARY KEY,
            name VARCHAR(255) NOT NULL,
            description TEXT NOT NULL,
            icon VARCHAR(50),
            color VARCHAR(20),
            requirement TEXT NOT NULL,
            reward_xp INT DEFAULT 0,
            reward_dinar DECIMAL(10,2) DEFAULT 0.00,
            created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
        ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci",
        
        "CREATE TABLE IF NOT EXISTS user_achievements (
            id INT AUTO_INCREMENT PRIMARY KEY,
            user_id INT NOT NULL,
            achievement_id INT NOT NULL,
            unlocked_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
            FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE,
            FOREIGN KEY (achievement_id) REFERENCES achievements(id) ON DELETE CASCADE,
            UNIQUE KEY unique_user_achievement (user_id, achievement_id)
        ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci",
        
        "CREATE TABLE IF NOT EXISTS leaderboard (
            id INT AUTO_INCREMENT PRIMARY KEY,
            user_id INT NOT NULL,
            season INT NOT NULL,
            score INT DEFAULT 0,
            rank_position INT,
            previous_rank INT,
            created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
            updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
            FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE,
            UNIQUE KEY unique_user_season (user_id, season)
        ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci",
        
        "CREATE TABLE IF NOT EXISTS transactions (
            id INT AUTO_INCREMENT PRIMARY KEY,
            user_id INT NOT NULL,
            transaction_type ENUM('deposit', 'withdrawal', 'investment', 'profit', 'game_win', 'purchase') NOT NULL,
            amount DECIMAL(15,2) NOT NULL,
            description TEXT,
            reference_id INT,
            status ENUM('pending', 'completed', 'failed') DEFAULT 'completed',
            created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
            FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE
        ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci"
    ];
    
    foreach ($tables as $sql) {
        $conn->exec($sql);
        echo "<p style='color: green;'>Table created successfully!</p>";
    }
    
    // Insert sample data
    $sample_users = [
        ['name' => 'Admin User', 'email' => 'admin@example.com', 'password' => 'admin123', 'balance' => 10000.00],
        ['name' => 'John Doe', 'email' => 'john@example.com', 'password' => 'password123', 'balance' => 40000.00],
        ['name' => 'Jane Smith', 'email' => 'jane@example.com', 'password' => 'password123', 'balance' => 25000.00]
    ];
    
    foreach ($sample_users as $user) {
        $hashedPassword = password_hash($user['password'], PASSWORD_DEFAULT);
        $sql = "INSERT IGNORE INTO users (name, email, password, balance, kyc_status, level, xp, daily_streak) VALUES (:name, :email, :password, :balance, :kyc_status, :level, :xp, :daily_streak)";
        $stmt = $conn->prepare($sql);
        $stmt->bindParam(':name', $user['name']);
        $stmt->bindParam(':email', $user['email']);
        $stmt->bindParam(':password', $hashedPassword);
        $stmt->bindParam(':balance', $user['balance']);
        $stmt->bindValue(':kyc_status', 'verified');
        $stmt->bindValue(':level', 5);
        $stmt->bindValue(':xp', 1250);
        $stmt->bindValue(':daily_streak', 7);
        $stmt->execute();
    }
    echo "<p style='color: green;'>Sample users inserted!</p>";
    
    // Insert investment packages
    $sample_packages = [
        ['name' => 'Starter Package', 'description' => 'Perfect for beginners', 'price' => 1000, 'apr' => 12.00, 'duration_days' => 30, 'bonus_amount' => 50, 'is_popular' => false],
        ['name' => 'Growth Package', 'description' => 'Balanced growth investment', 'price' => 5000, 'apr' => 15.00, 'duration_days' => 60, 'bonus_amount' => 250, 'is_popular' => true],
        ['name' => 'Professional Package', 'description' => 'For serious investors', 'price' => 10000, 'apr' => 18.00, 'duration_days' => 90, 'bonus_amount' => 600, 'is_popular' => false],
        ['name' => 'Enterprise Package', 'description' => 'Maximum returns', 'price' => 25000, 'apr' => 22.00, 'duration_days' => 180, 'bonus_amount' => 2000, 'is_popular' => false],
        ['name' => 'Premium Investment Package', 'description' => 'Limited offer with bonus', 'price' => 25000, 'apr' => 25.00, 'duration_days' => 120, 'bonus_amount' => 500, 'is_popular' => false]
    ];
    
    foreach ($sample_packages as $package) {
        $sql = "INSERT IGNORE INTO investment_packages (name, description, price, apr, duration_days, bonus_amount, is_popular) VALUES (:name, :description, :price, :apr, :duration_days, :bonus_amount, :is_popular)";
        $stmt = $conn->prepare($sql);
        $stmt->bindParam(':name', $package['name']);
        $stmt->bindParam(':description', $package['description']);
        $stmt->bindParam(':price', $package['price']);
        $stmt->bindParam(':apr', $package['apr']);
        $stmt->bindParam(':duration_days', $package['duration_days']);
        $stmt->bindParam(':bonus_amount', $package['bonus_amount']);
        $stmt->bindParam(':is_popular', $package['is_popular']);
        $stmt->execute();
    }
    echo "<p style='color: green;'>Investment packages inserted!</p>";
    
    // Insert digital assets
    $sample_assets = [
        ['name' => 'Digital Gold Token', 'symbol' => 'DGOLD', 'current_price' => 500.00, 'total_supply' => 1000000, 'asset_type' => 'gold', 'description' => 'Gold-backed digital token'],
        ['name' => 'Bitcoin', 'symbol' => 'BTC', 'current_price' => 14000.00, 'total_supply' => 21000000, 'asset_type' => 'crypto', 'description' => 'Original cryptocurrency'],
        ['name' => 'Real Estate Token', 'symbol' => 'RET', 'current_price' => 150.00, 'total_supply' => 500000, 'asset_type' => 'real_estate', 'description' => 'Property-backed investment token'],
        ['name' => 'Stock Portfolio Token', 'symbol' => 'STOCK', 'current_price' => 70.00, 'total_supply' => 1000000, 'asset_type' => 'stock', 'description' => 'Diversified stock portfolio token']
    ];
    
    foreach ($sample_assets as $asset) {
        $sql = "INSERT IGNORE INTO digital_assets (name, symbol, current_price, total_supply, asset_type, description) VALUES (:name, :symbol, :current_price, :total_supply, :asset_type, :description)";
        $stmt = $conn->prepare($sql);
        $stmt->bindParam(':name', $asset['name']);
        $stmt->bindParam(':symbol', $asset['symbol']);
        $stmt->bindParam(':current_price', $asset['current_price']);
        $stmt->bindParam(':total_supply', $asset['total_supply']);
        $stmt->bindParam(':asset_type', $asset['asset_type']);
        $stmt->bindParam(':description', $asset['description']);
        $stmt->execute();
    }
    echo "<p style='color: green;'>Digital assets inserted!</p>";
    
    // Insert games
    $sample_games = [
        ['name' => 'Dinar Spin', 'description' => 'Spin the wheel to win Dinar', 'cost_to_play' => 10, 'reward_range' => 'Up to 500 Dinar', 'difficulty' => 'Easy', 'icon' => 'casino', 'color' => 'amber'],
        ['name' => 'Investment Quiz', 'description' => 'Test your financial knowledge', 'cost_to_play' => 0, 'reward_range' => '50-200 Dinar', 'difficulty' => 'Medium', 'icon' => 'quiz', 'color' => 'blue'],
        ['name' => 'Market Predictor', 'description' => 'Predict market movements', 'cost_to_play' => 25, 'reward_range' => '100-1000 Dinar', 'difficulty' => 'Hard', 'icon' => 'trending_up', 'color' => 'green'],
        ['name' => 'Daily Puzzle', 'description' => 'Solve daily investment puzzles', 'cost_to_play' => 0, 'reward_range' => '25-150 Dinar', 'difficulty' => 'Easy', 'icon' => 'extension', 'color' => 'purple']
    ];
    
    foreach ($sample_games as $game) {
        $sql = "INSERT IGNORE INTO games (name, description, cost_to_play, reward_range, difficulty, icon, color) VALUES (:name, :description, :cost_to_play, :reward_range, :difficulty, :icon, :color)";
        $stmt = $conn->prepare($sql);
        $stmt->bindParam(':name', $game['name']);
        $stmt->bindParam(':description', $game['description']);
        $stmt->bindParam(':cost_to_play', $game['cost_to_play']);
        $stmt->bindParam(':reward_range', $game['reward_range']);
        $stmt->bindParam(':difficulty', $game['difficulty']);
        $stmt->bindParam(':icon', $game['icon']);
        $stmt->bindParam(':color', $game['color']);
        $stmt->execute();
    }
    echo "<p style='color: green;'>Games inserted!</p>";
    
    // Insert challenges
    $sample_challenges = [
        ['title' => 'Weekly Investor', 'description' => 'Complete 5 investment transactions', 'requirement' => '5 investments', 'reward_xp' => 325, 'reward_dinar' => 200, 'challenge_type' => 'weekly'],
        ['title' => 'Game Master', 'description' => 'Play 10 different games', 'requirement' => '10 games', 'reward_xp' => 150, 'reward_dinar' => 100, 'challenge_type' => 'weekly'],
        ['title' => 'Streak Champion', 'description' => 'Maintain 7-day login streak', 'requirement' => '7 days', 'reward_xp' => 500, 'reward_dinar' => 300, 'challenge_type' => 'daily']
    ];
    
    foreach ($sample_challenges as $challenge) {
        $sql = "INSERT IGNORE INTO challenges (title, description, requirement, reward_xp, reward_dinar, challenge_type) VALUES (:title, :description, :requirement, :reward_xp, :reward_dinar, :challenge_type)";
        $stmt = $conn->prepare($sql);
        $stmt->bindParam(':title', $challenge['title']);
        $stmt->bindParam(':description', $challenge['description']);
        $stmt->bindParam(':requirement', $challenge['requirement']);
        $stmt->bindParam(':reward_xp', $challenge['reward_xp']);
        $stmt->bindParam(':reward_dinar', $challenge['reward_dinar']);
        $stmt->bindParam(':challenge_type', $challenge['challenge_type']);
        $stmt->execute();
    }
    echo "<p style='color: green;'>Challenges inserted!</p>";
    
    // Insert achievements
    $sample_achievements = [
        ['name' => 'First Win', 'description' => 'Win your first game', 'icon' => 'star', 'color' => 'amber', 'requirement' => '1 game win', 'reward_xp' => 50, 'reward_dinar' => 25],
        ['name' => '7-Day Streak', 'description' => 'Login for 7 consecutive days', 'icon' => 'local_fire_department', 'color' => 'red', 'requirement' => '7 day streak', 'reward_xp' => 100, 'reward_dinar' => 50],
        ['name' => 'Quiz Master', 'description' => 'Complete 10 quizzes correctly', 'icon' => 'school', 'color' => 'blue', 'requirement' => '10 quizzes', 'reward_xp' => 200, 'reward_dinar' => 100],
        ['name' => 'High Roller', 'description' => 'Spend 1000 Dinar on games', 'icon' => 'casino', 'color' => 'purple', 'requirement' => '1000 Dinar spent', 'reward_xp' => 300, 'reward_dinar' => 150],
        ['name' => 'Investment Pro', 'description' => 'Make 10 successful investments', 'icon' => 'trending_up', 'color' => 'green', 'requirement' => '10 investments', 'reward_xp' => 250, 'reward_dinar' => 125],
        ['name' => 'Champion', 'description' => 'Reach top 10 in leaderboard', 'icon' => 'emoji_events', 'color' => 'orange', 'requirement' => 'Top 10 rank', 'reward_xp' => 500, 'reward_dinar' => 250]
    ];
    
    foreach ($sample_achievements as $achievement) {
        $sql = "INSERT IGNORE INTO achievements (name, description, icon, color, requirement, reward_xp, reward_dinar) VALUES (:name, :description, :icon, :color, :requirement, :reward_xp, :reward_dinar)";
        $stmt = $conn->prepare($sql);
        $stmt->bindParam(':name', $achievement['name']);
        $stmt->bindParam(':description', $achievement['description']);
        $stmt->bindParam(':icon', $achievement['icon']);
        $stmt->bindParam(':color', $achievement['color']);
        $stmt->bindParam(':requirement', $achievement['requirement']);
        $stmt->bindParam(':reward_xp', $achievement['reward_xp']);
        $stmt->bindParam(':reward_dinar', $achievement['reward_dinar']);
        $stmt->execute();
    }
    echo "<p style='color: green;'>Achievements inserted!</p>";
    
    // Update database configuration file
    $config_content = "<?php\n\nclass Database {\n    private \$host = '{$working_config['host']}';\n    private \$db_name = 'flutter_project';\n    private \$username = '{$working_config['username']}';\n    private \$password = '{$working_config['password']}';\n    private \$conn;\n\n    public function getConnection() {\n        \$this->conn = null;\n\n        try {\n            \$this->conn = new PDO(\n                \"mysql:host=\" . \$this->host . \";dbname=\" . \$this->db_name,\n                \$this->username,\n                \$this->password\n            );\n            \$this->conn->exec(\"set names utf8\");\n            \$this->conn->setAttribute(PDO::ATTR_ERRMODE, PDO::ERRMODE_EXCEPTION);\n        } catch(PDOException \$exception) {\n            echo \"Connection error: \" . \$exception->getMessage();\n        }\n\n        return \$this->conn;\n    }\n}\n\n?>";
    
    file_put_contents('config/database.php', $config_content);
    echo "<p style='color: green;'>Database configuration updated!</p>";
    
    echo "<h3 style='color: green;'>Setup completed successfully!</h3>";
    echo "<div style='background: #d4edda; padding: 15px; border-radius: 8px; margin: 20px 0;'>";
    echo "<h4>Next Steps:</h4>";
    echo "<ol>";
    echo "<li><a href='test_api.php'>Test API Endpoints</a></li>";
    echo "<li><a href='admin/'>Access Admin Panel</a></li>";
    echo "<li><strong>Login Credentials:</strong><br>";
    echo "&nbsp;&nbsp;&nbsp;Admin: admin@example.com / admin123<br>";
    echo "&nbsp;&nbsp;&nbsp;User: john@example.com / password123</li>";
    echo "</ol>";
    echo "</div>";
    
} catch(PDOException $e) {
    echo "<h3 style='color: red;'>Setup Error: " . $e->getMessage() . "</h3>";
}
?>
