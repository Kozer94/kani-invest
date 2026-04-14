<?php

require_once '../config/database.php';
require_once '../includes/functions.php';

$database = new Database();
$db = $database->getConnection();

$method = $_SERVER['REQUEST_METHOD'];

switch ($method) {
    case 'GET':
        // Get available games and user game data
        _getGamesData($db);
        break;
        
    case 'POST':
        // Play a game
        _playGame($db);
        break;
        
    default:
        sendError('Method not allowed', 405);
        break;
}

function _getGamesData($db) {
    $token = getBearerToken();
    
    if (!$token) {
        sendError('Authorization token required', 401);
    }
    
    $tokenData = verifyToken($token);
    
    if (!$tokenData) {
        sendError('Invalid or expired token', 401);
    }
    
    $userId = $tokenData['user_id'];
    
    // Get available games
    $gamesQuery = "SELECT * FROM games WHERE is_active = 1 ORDER BY cost_to_play ASC";
    $stmt = $db->prepare($gamesQuery);
    $stmt->execute();
    $games = $stmt->fetchAll(PDO::FETCH_ASSOC);
    
    // Get user game stats
    $userStatsQuery = "SELECT 
        COUNT(*) as total_games_played,
        SUM(amount_won) as total_winnings,
        SUM(xp_earned) as total_xp,
        COUNT(DISTINCT game_id) as unique_games_played
        FROM game_sessions 
        WHERE user_id = :id";
    $stmt = $db->prepare($userStatsQuery);
    $stmt->bindParam(":id", $userId);
    $stmt->execute();
    $userStats = $stmt->fetch(PDO::FETCH_ASSOC);
    
    // Get recent game sessions
    $recentSessionsQuery = "SELECT 
        gs.amount_won,
        gs.xp_earned,
        gs.played_at,
        g.name as game_name
        FROM game_sessions gs
        JOIN games g ON gs.game_id = g.id
        WHERE gs.user_id = :id
        ORDER BY gs.played_at DESC
        LIMIT 10";
    $stmt = $db->prepare($recentSessionsQuery);
    $stmt->bindParam(":id", $userId);
    $stmt->execute();
    $recentSessions = $stmt->fetchAll(PDO::FETCH_ASSOC);
    
    sendResponse(true, 'Games data retrieved successfully', [
        'games' => $games,
        'user_stats' => $userStats,
        'recent_sessions' => $recentSessions
    ]);
}

function _playGame($db) {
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
    
    if (!validateRequired($data, ['game_id'])) {
        sendError('Game ID is required');
    }
    
    $gameId = sanitizeInput($data->game_id);
    
    // Get game details
    $gameQuery = "SELECT * FROM games WHERE id = :id AND is_active = 1";
    $stmt = $db->prepare($gameQuery);
    $stmt->bindParam(":id", $gameId);
    $stmt->execute();
    $game = $stmt->fetch(PDO::FETCH_ASSOC);
    
    if (!$game) {
        sendError('Game not found or inactive');
    }
    
    // Check user balance for game cost
    if ($game['cost_to_play'] > 0) {
        $userQuery = "SELECT balance FROM users WHERE id = :id";
        $stmt = $db->prepare($userQuery);
        $stmt->bindParam(":id", $userId);
        $stmt->execute();
        $user = $stmt->fetch(PDO::FETCH_ASSOC);
        
        if ($user['balance'] < $game['cost_to_play']) {
            sendError('Insufficient balance to play this game');
        }
    }
    
    try {
        $db->beginTransaction();
        
        // Deduct game cost if applicable
        if ($game['cost_to_play'] > 0) {
            $updateBalanceQuery = "UPDATE users SET balance = balance - :cost WHERE id = :id";
            $stmt = $db->prepare($updateBalanceQuery);
            $stmt->bindParam(":cost", $game['cost_to_play']);
            $stmt->bindParam(":id", $userId);
            $stmt->execute();
            
            // Record transaction
            $transactionQuery = "INSERT INTO transactions (user_id, transaction_type, amount, description) VALUES (:user_id, 'purchase', :amount, :description)";
            $stmt = $db->prepare($transactionQuery);
            $stmt->bindParam(":user_id", $userId);
            $stmt->bindParam(":amount", $game['cost_to_play']);
            $stmt->bindValue(":description", "Game play: {$game['name']}");
            $stmt->execute();
        }
        
        // Calculate game result (mock calculation)
        $baseReward = rand(10, 100);
        $difficultyMultiplier = $game['difficulty'] === 'Easy' ? 1 : ($game['difficulty'] === 'Medium' ? 1.5 : 2);
        $amountWon = $baseReward * $difficultyMultiplier;
        $xpEarned = rand(5, 25) * $difficultyMultiplier;
        
        // Add winnings to user balance
        if ($amountWon > 0) {
            $updateBalanceQuery = "UPDATE users SET balance = balance + :amount, xp = xp + :xp WHERE id = :id";
            $stmt = $db->prepare($updateBalanceQuery);
            $stmt->bindParam(":amount", $amountWon);
            $stmt->bindParam(":xp", $xpEarned);
            $stmt->bindParam(":id", $userId);
            $stmt->execute();
            
            // Record transaction
            $transactionQuery = "INSERT INTO transactions (user_id, transaction_type, amount, description) VALUES (:user_id, 'game_win', :amount, :description)";
            $stmt = $db->prepare($transactionQuery);
            $stmt->bindParam(":user_id", $userId);
            $stmt->bindParam(":amount", $amountWon);
            $stmt->bindValue(":description", "Game win: {$game['name']}");
            $stmt->execute();
        }
        
        // Record game session
        $sessionQuery = "INSERT INTO game_sessions (user_id, game_id, amount_won, xp_earned) VALUES (:user_id, :game_id, :amount_won, :xp_earned)";
        $stmt = $db->prepare($sessionQuery);
        $stmt->bindParam(":user_id", $userId);
        $stmt->bindParam(":game_id", $gameId);
        $stmt->bindParam(":amount_won", $amountWon);
        $stmt->bindParam(":xp_earned", $xpEarned);
        $stmt->execute();
        
        $db->commit();
        
        sendResponse(true, 'Game completed successfully', [
            'game_name' => $game['name'],
            'amount_won' => $amountWon,
            'xp_earned' => $xpEarned,
            'cost_to_play' => $game['cost_to_play']
        ]);
        
    } catch (Exception $e) {
        $db->rollBack();
        sendError('Game play failed: ' . $e->getMessage());
    }
}

?>
