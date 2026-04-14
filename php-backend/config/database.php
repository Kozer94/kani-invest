<?php
// تأكد تماماً من عدم وجود أي سطر فارغ فوق علامة <?php

class Database {
    private $host = 'localhost';
    private $db_name = 'flutter_project'; // تأكد أن الاسم مطابق تماماً لما في phpMyAdmin
    private $username = 'root';
    private $password = ''; // اتركها فارغة إذا كنت تستخدم XAMPP
    public $conn;

    public function getConnection() {
        $this->conn = null;

        try {
            $this->conn = new PDO(
                "mysql:host=" . $this->host . ";dbname=" . $this->db_name,
                $this->username,
                $this->password
            );
            $this->conn->exec("set names utf8");
            $this->conn->setAttribute(PDO::ATTR_ERRMODE, PDO::ERRMODE_EXCEPTION);
        } catch(PDOException $exception) {
            // Prevent any HTML output, send clean JSON error
            ob_clean();
            header('Content-Type: application/json');
            http_response_code(500);
            echo json_encode([
                "success" => false,
                "message" => "Database connection error: " . $exception->getMessage()
            ]);
            exit();
        }

        return $this->conn;
    }
}
?>
