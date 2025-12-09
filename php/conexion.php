<?php
class Database
{
    private $host = 'localhost';
    private $dbname = 'eltriunfo';
    private $username = 'root';
    private $password = 'aorf2024';
    private $conn;

    public function __construct()
    {
        try {
            $this->conn = new PDO(
                "mysql:host={$this->host};dbname={$this->dbname};charset=utf8",
                $this->username,
                $this->password,
                [
                    PDO::ATTR_ERRMODE => PDO::ERRMODE_EXCEPTION,
                    PDO::ATTR_DEFAULT_FETCH_MODE => PDO::FETCH_ASSOC
                ]
            );
        } catch (PDOException $e) {
            // NO usar die() si lo vas a consumir con fetch/JSON
            http_response_code(500);
            echo json_encode([
                'success' => false,
                'message' => 'Error de conexión a la base de datos',
                'error'   => $e->getMessage()  // mientras depuras
            ]);
            exit;
        }
    }

    public function getConnection()
    {
        return $this->conn;
    }
}

$database = new Database();
$pdo = $database->getConnection();
