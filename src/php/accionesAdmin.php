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

        case 'getMarcas':
            getMarcas();
            break;

        case 'getClasificaciones':
            getClasificaciones();
            break;

        case 'updateProduct':
            updateProduct();
            break;

        case 'createProduct':
            createProduct();
            break;

        case 'deleteProduct':
            deleteProduct();
            break;

        default:
            echo json_encode(['success' => false, 'message' => 'Acción no válida: ' . $action]);
    }
} catch (Exception $e) {
    error_log('Error en accionesAdmin: ' . $e->getMessage());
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
            ORDER BY a.nomArt
        ");
        $products = $stmt->fetchAll(PDO::FETCH_ASSOC);

        echo json_encode(['success' => true, 'data' => $products]);
    } catch (PDOException $e) {
        error_log('Error getProducts: ' . $e->getMessage());
        echo json_encode(['success' => false, 'message' => 'Error en la base de datos']);
    }
}

function getMarcas()
{
    global $pdo;

    try {
        $stmt = $pdo->query("SELECT idMarca, nombre FROM marca ORDER BY nombre");
        $marcas = $stmt->fetchAll(PDO::FETCH_ASSOC);

        echo json_encode(['success' => true, 'data' => $marcas]);
    } catch (PDOException $e) {
        error_log('Error getMarcas: ' . $e->getMessage());
        echo json_encode(['success' => false, 'message' => 'Error cargando marcas']);
    }
}

function getClasificaciones()
{
    global $pdo;

    try {
        $stmt = $pdo->query("SELECT idClasificacion, nombreClasificacion FROM clasificacion ORDER BY nombreClasificacion");
        $clasificaciones = $stmt->fetchAll(PDO::FETCH_ASSOC);

        echo json_encode(['success' => true, 'data' => $clasificaciones]);
    } catch (PDOException $e) {
        error_log('Error getClasificaciones: ' . $e->getMessage());
        echo json_encode(['success' => false, 'message' => 'Error cargando clasificaciones']);
    }
}

function updateProduct()
{
    global $pdo;

    $idArticulo = $_GET['id'] ?? 0;

    if (!$idArticulo) {
        echo json_encode(['success' => false, 'message' => 'ID de producto no válido']);
        return;
    }

    // Validar y obtener datos del formulario
    $nombre = trim($_POST['nombre'] ?? '');
    $modelo = trim($_POST['modelo'] ?? '');
    $precio = floatval($_POST['precio'] ?? 0);
    $stock = intval($_POST['stock'] ?? 0);
    $unidad = trim($_POST['unidad'] ?? '');
    $idMarca = intval($_POST['idMarca'] ?? 0);
    $idClasificacion = intval($_POST['idClasificacion'] ?? 0);

    // Validaciones básicas
    if (empty($nombre)) {
        echo json_encode(['success' => false, 'message' => 'El nombre es obligatorio']);
        return;
    }

    if ($precio < 0) {
        echo json_encode(['success' => false, 'message' => 'El precio no puede ser negativo']);
        return;
    }

    if ($stock < 0) {
        echo json_encode(['success' => false, 'message' => 'El stock no puede ser negativo']);
        return;
    }

    try {
        // Verificar si el producto existe
        $stmtCheck = $pdo->prepare("SELECT idArticulo FROM articulo WHERE idArticulo = ?");
        $stmtCheck->execute([$idArticulo]);

        if (!$stmtCheck->fetch()) {
            echo json_encode(['success' => false, 'message' => 'El producto no existe']);
            return;
        }

        // Actualizar producto
        $stmt = $pdo->prepare("
            UPDATE articulo 
            SET nomArt = ?, modelo = ?, precioArticulo = ?, stock = ?, unidad = ?, idMarca = ?, idClasificacion = ? 
            WHERE idArticulo = ?
        ");

        $success = $stmt->execute([
            $nombre,
            $modelo,
            $precio,
            $stock,
            $unidad,
            $idMarca,
            $idClasificacion,
            $idArticulo
        ]);

        if ($success && $stmt->rowCount() > 0) {
            echo json_encode(['success' => true, 'message' => 'Producto actualizado correctamente']);
        } else {
            echo json_encode(['success' => false, 'message' => 'No se pudo actualizar el producto']);
        }
    } catch (PDOException $e) {
        error_log('Error updateProduct: ' . $e->getMessage());
        echo json_encode(['success' => false, 'message' => 'Error en la base de datos: ' . $e->getMessage()]);
    }
}

function createProduct()
{
    global $pdo;

    // Validar y obtener datos del formulario
    $nombre = trim($_POST['nombre'] ?? '');
    $modelo = trim($_POST['modelo'] ?? '');
    $precio = floatval($_POST['precio'] ?? 0);
    $stock = intval($_POST['stock'] ?? 0);
    $unidad = trim($_POST['unidad'] ?? '');
    $idMarca = intval($_POST['idMarca'] ?? 0);
    $idClasificacion = intval($_POST['idClasificacion'] ?? 0);

    // Validaciones básicas
    if (empty($nombre)) {
        echo json_encode(['success' => false, 'message' => 'El nombre es obligatorio']);
        return;
    }

    if ($precio < 0) {
        echo json_encode(['success' => false, 'message' => 'El precio no puede ser negativo']);
        return;
    }

    if ($stock < 0) {
        echo json_encode(['success' => false, 'message' => 'El stock no puede ser negativo']);
        return;
    }

    if (empty($idMarca)) {
        echo json_encode(['success' => false, 'message' => 'La marca es obligatoria']);
        return;
    }

    if (empty($idClasificacion)) {
        echo json_encode(['success' => false, 'message' => 'La clasificación es obligatoria']);
        return;
    }

    try {
        // Verificar si ya existe un producto con el mismo nombre
        $stmtCheck = $pdo->prepare("SELECT idArticulo FROM articulo WHERE nomArt = ?");
        $stmtCheck->execute([$nombre]);

        if ($stmtCheck->fetch()) {
            echo json_encode(['success' => false, 'message' => 'Ya existe un producto con ese nombre']);
            return;
        }

        // Insertar nuevo producto
        $stmt = $pdo->prepare("
            INSERT INTO articulo (nomArt, modelo, precioArticulo, stock, unidad, idMarca, idClasificacion) 
            VALUES (?, ?, ?, ?, ?, ?, ?)
        ");

        $success = $stmt->execute([
            $nombre,
            $modelo,
            $precio,
            $stock,
            $unidad,
            $idMarca,
            $idClasificacion
        ]);

        if ($success) {
            $nuevoId = $pdo->lastInsertId();
            echo json_encode([
                'success' => true,
                'message' => 'Producto creado correctamente',
                'id' => $nuevoId
            ]);
        } else {
            echo json_encode(['success' => false, 'message' => 'No se pudo crear el producto']);
        }
    } catch (PDOException $e) {
        error_log('Error createProduct: ' . $e->getMessage());
        echo json_encode(['success' => false, 'message' => 'Error en la base de datos: ' . $e->getMessage()]);
    }
}

function deleteProduct()
{
    global $pdo;

    $idArticulo = $_GET['id'] ?? 0;

    if (!$idArticulo) {
        echo json_encode(['success' => false, 'message' => 'ID de producto no válido']);
        return;
    }

    try {
        // Verificar si el producto existe
        $stmtCheck = $pdo->prepare("SELECT idArticulo FROM articulo WHERE idArticulo = ?");
        $stmtCheck->execute([$idArticulo]);

        if (!$stmtCheck->fetch()) {
            echo json_encode(['success' => false, 'message' => 'El producto no existe']);
            return;
        }

        // Verificar si el producto tiene ventas asociadas
        $stmtVentas = $pdo->prepare("SELECT idVentaArticulo FROM ventaarticulo WHERE idArticulo = ? LIMIT 1");
        $stmtVentas->execute([$idArticulo]);

        if ($stmtVentas->fetch()) {
            echo json_encode(['success' => false, 'message' => 'No se puede eliminar el producto porque tiene ventas asociadas']);
            return;
        }

        // Eliminar producto
        $stmt = $pdo->prepare("DELETE FROM articulo WHERE idArticulo = ?");
        $success = $stmt->execute([$idArticulo]);

        if ($success && $stmt->rowCount() > 0) {
            echo json_encode(['success' => true, 'message' => 'Producto eliminado correctamente']);
        } else {
            echo json_encode(['success' => false, 'message' => 'No se pudo eliminar el producto']);
        }
    } catch (PDOException $e) {
        error_log('Error deleteProduct: ' . $e->getMessage());
        echo json_encode(['success' => false, 'message' => 'Error en la base de datos: ' . $e->getMessage()]);
    }
}
?>