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

        case 'getClientes':
            getClientes();
            break;

        case 'getTiposPago':
            getTiposPago();
            break;

        case 'procesarVenta':
            procesarVenta();
            break;

        default:
            echo json_encode(['success' => false, 'message' => 'Acción no válida: ' . $action]);
    }
} catch (Exception $e) {
    error_log('Error en accionesVentas: ' . $e->getMessage());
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

function getClientes()
{
    global $pdo;

    try {
        $stmt = $pdo->query("SELECT idCliente, nombre FROM cliente ORDER BY nombre");
        $clientes = $stmt->fetchAll(PDO::FETCH_ASSOC);

        echo json_encode(['success' => true, 'data' => $clientes]);
    } catch (PDOException $e) {
        error_log('Error getClientes: ' . $e->getMessage());
        echo json_encode(['success' => false, 'message' => 'Error cargando clientes']);
    }
}

function getTiposPago()
{
    global $pdo;

    try {
        $stmt = $pdo->query("SELECT idTipoPago, nombreTipo FROM tipopago ORDER BY nombreTipo");
        $tiposPago = $stmt->fetchAll(PDO::FETCH_ASSOC);

        echo json_encode(['success' => true, 'data' => $tiposPago]);
    } catch (PDOException $e) {
        error_log('Error getTiposPago: ' . $e->getMessage());
        echo json_encode(['success' => false, 'message' => 'Error cargando tipos de pago']);
    }
}

function procesarVenta()
{
    global $pdo;

    // Leer datos JSON del cuerpo de la petición
    $input = json_decode(file_get_contents('php://input'), true);

    if (!$input) {
        echo json_encode(['success' => false, 'message' => 'Datos no válidos']);
        return;
    }

    $idCliente = $input['idCliente'] ?? null;
    $idTipoPago = $input['idTipoPago'] ?? null;
    $referencia = $input['referencia'] ?? null;
    $productos = $input['productos'] ?? [];

    // Validaciones básicas
    if (!$idTipoPago) {
        echo json_encode(['success' => false, 'message' => 'Tipo de pago es requerido']);
        return;
    }

    if (empty($productos)) {
        echo json_encode(['success' => false, 'message' => 'No hay productos en la venta']);
        return;
    }

    // Obtener ID del empleado (por ahora usaremos un valor por defecto)
    $idEmp = 1; // Esto debería venir de la sesión del usuario logueado

    try {
        $pdo->beginTransaction();

        // Calcular total de la venta
        $totalVenta = 0;
        foreach ($productos as $producto) {
            $totalVenta += $producto['precio'] * $producto['cantidad'];
        }

        // 1. Insertar en tabla venta
        $stmtVenta = $pdo->prepare("
            INSERT INTO venta (totalVenta, idEmp, idCliente) 
            VALUES (?, ?, ?)
        ");
        $stmtVenta->execute([$totalVenta, $idEmp, $idCliente]);
        $idVenta = $pdo->lastInsertId();

        // 2. Insertar productos en ventaarticulo y actualizar stock
        foreach ($productos as $producto) {
            $idArticulo = $producto['idArticulo'];
            $cantidad = $producto['cantidad'];
            $precio = $producto['precio'];
            $importe = $precio * $cantidad;

            // Verificar stock disponible
            $stmtStock = $pdo->prepare("SELECT stock FROM articulo WHERE idArticulo = ?");
            $stmtStock->execute([$idArticulo]);
            $stockActual = $stmtStock->fetchColumn();

            if ($stockActual < $cantidad) {
                throw new Exception("Stock insuficiente para el producto ID: $idArticulo");
            }

            // Insertar en ventaarticulo
            $stmtDetalle = $pdo->prepare("
                INSERT INTO ventaarticulo (idVenta, idArticulo, cantidad, precio) 
                VALUES (?, ?, ?, ?)
            ");
            $stmtDetalle->execute([$idVenta, $idArticulo, $cantidad, $precio]);

            // Actualizar stock
            $stmtUpdateStock = $pdo->prepare("
                UPDATE articulo SET stock = stock - ? WHERE idArticulo = ?
            ");
            $stmtUpdateStock->execute([$cantidad, $idArticulo]);
        }

        // 3. Insertar en tabla pago
        $stmtPago = $pdo->prepare("
            INSERT INTO pago (idVenta, idTipoPago, monto, referencia) 
            VALUES (?, ?, ?, ?)
        ");
        $stmtPago->execute([$idVenta, $idTipoPago, $totalVenta, $referencia]);

        $pdo->commit();

        echo json_encode([
            'success' => true,
            'message' => 'Venta procesada correctamente',
            'idVenta' => $idVenta,
            'total' => $totalVenta
        ]);

    } catch (Exception $e) {
        $pdo->rollBack();
        error_log('Error procesarVenta: ' . $e->getMessage());
        echo json_encode(['success' => false, 'message' => 'Error al procesar venta: ' . $e->getMessage()]);
    }
}
?>