<?php
require_once 'conexion.php';

// Configurar headers para JSON
header('Content-Type: application/json; charset=utf-8');
header('Cache-Control: no-cache, no-store, must-revalidate');
header('Pragma: no-cache');
header('Expires: 0');

$action = $_GET['action'] ?? '';

try {
    switch ($action) {
        case 'getProducts':
            getProducts();
            break;

        case 'getCategorias':
            getCategorias();
            break;

        case 'getMarcas':
            getMarcas();
            break;

        default:
            echo json_encode(['success' => false, 'message' => 'Acción no válida: ' . $action]);
    }
} catch (Exception $e) {
    error_log('Error en accionesCatalogo: ' . $e->getMessage());
    echo json_encode(['success' => false, 'message' => 'Error interno del servidor']);
}

function getProducts()
{
    global $pdo;

    try {
        $stmt = $pdo->query("
            SELECT a.*, m.nombre as marca_nombre, c.nombreClasificacion 
            FROM articulo a 
            LEFT JOIN marca m ON a.idMarca = m.idMarca 
            LEFT JOIN clasificacion c ON a.idClasificacion = c.idClasificacion 
            WHERE a.stock > 0
            ORDER BY a.nomArt
        ");
        $products = $stmt->fetchAll(PDO::FETCH_ASSOC);

        echo json_encode(['success' => true, 'data' => $products]);
    } catch (PDOException $e) {
        error_log('Error getProducts: ' . $e->getMessage());
        echo json_encode(['success' => false, 'message' => 'Error en la base de datos']);
    }
}

function getCategorias()
{
    global $pdo;

    try {
        $stmt = $pdo->query("SELECT idClasificacion, nombreClasificacion FROM clasificacion ORDER BY nombreClasificacion");
        $categorias = $stmt->fetchAll(PDO::FETCH_ASSOC);

        echo json_encode(['success' => true, 'data' => $categorias]);
    } catch (PDOException $e) {
        error_log('Error getCategorias: ' . $e->getMessage());
        echo json_encode(['success' => false, 'message' => 'Error cargando categorías']);
    }
}

function getMarcas()
{
    global $pdo;

    try {
        $stmt = $pdo->query("SELECT idMarca, nombre FROM marca ORDER BY nombre");
        $marcas = $stmt->fetchAll(PDO::FETCH_ASSOC);

        echo json_encode(['success' => false, 'data' => $marcas]);
    } catch (PDOException $e) {
        error_log('Error getMarcas: ' . $e->getMessage());
        echo json_encode(['success' => false, 'message' => 'Error cargando marcas']);
    }
}
?>