<?php
header('Content-Type: application/json');

// Incluir conexión
require_once 'conexion.php';

// Obtener datos del POST
$input = file_get_contents('php://input');
$data = json_decode($input, true);

if ($_SERVER['REQUEST_METHOD'] === 'POST') {
    $rol = $data['rol'] ?? '';
    $nombre = $data['nombre'] ?? '';
    $email = $data['email'] ?? '';
    $password = $data['password'] ?? '';
    $telefono = $data['telefono'] ?? '';

    // Datos de domicilio
    $calle = $data['calle'] ?? '';
    $numero = $data['numero'] ?? '';
    $colonia = $data['colonia'] ?? '';
    $ciudad = $data['ciudad'] ?? '';
    $estado = $data['estado'] ?? '';
    $cp = $data['cp'] ?? '';

    // Validar campos obligatorios
    if (empty($rol) || empty($nombre) || empty($email) || empty($password)) {
        echo json_encode([
            'success' => false,
            'message' => 'Nombre, email, contraseña y rol son obligatorios'
        ]);
        exit;
    }

    // Validaciones específicas por rol
    if ($rol === 'Cliente' && empty($telefono)) {
        echo json_encode([
            'success' => false,
            'message' => 'El número de teléfono es obligatorio para clientes'
        ]);
        exit;
    }

    if (
        ($rol === 'Administrador' || $rol === 'Empleado') &&
        (empty($calle) || empty($numero) || empty($colonia))
    ) {
        echo json_encode([
            'success' => false,
            'message' => 'La dirección completa es obligatoria para ' . $rol
        ]);
        exit;
    }

    try {
        // Iniciar transacción
        $pdo->beginTransaction();

        // Verificar si el email ya existe
        $sqlCheck = "SELECT idUsuario FROM usuario WHERE correo = ?";
        $stmtCheck = $pdo->prepare($sqlCheck);
        $stmtCheck->execute([$email]);

        if ($stmtCheck->fetch()) {
            $pdo->rollBack();
            echo json_encode([
                'success' => false,
                'message' => 'El correo electrónico ya está registrado'
            ]);
            exit;
        }

        // Encriptar contraseña
        $passwordHash = password_hash($password, PASSWORD_DEFAULT);

        // 1. INSERTAR EN TABLA USUARIO
        $sqlUsuario = "INSERT INTO usuario (
            nombreCompleto, 
            correo, 
            contraseña, 
            tipoUsuario,
            activo
        ) VALUES (?, ?, ?, ?, 1)";

        $stmtUsuario = $pdo->prepare($sqlUsuario);
        $stmtUsuario->execute([$nombre, $email, $passwordHash, $rol]);

        $idUsuario = $pdo->lastInsertId();

        // 2. INSERTAR EN TABLAS ESPECÍFICAS SEGÚN ROL
        if ($rol === 'Cliente') {
            // Insertar domicilio básico para cliente
            $sqlDomicilio = "INSERT INTO domicilio (calle, numero, colonia, ciudad, estado, cp) VALUES (?, ?, ?, ?, ?, ?)";
            $stmtDomicilio = $pdo->prepare($sqlDomicilio);
            $stmtDomicilio->execute(['Sin especificar', 'S/N', 'Sin especificar', 'Ciudad', 'Estado', '00000']);
            $idDomicilio = $pdo->lastInsertId();

            // Insertar en cliente
            $sqlCliente = "INSERT INTO cliente (idUsuario, telefono, idDomicilio) VALUES (?, ?, ?)";
            $stmtCliente = $pdo->prepare($sqlCliente);
            $stmtCliente->execute([$idUsuario, $telefono, $idDomicilio]);

        } elseif ($rol === 'Administrador' || $rol === 'Empleado') {
            // Insertar domicilio completo
            $sqlDomicilio = "INSERT INTO domicilio (calle, numero, colonia, ciudad, estado, cp) VALUES (?, ?, ?, ?, ?, ?)";
            $stmtDomicilio = $pdo->prepare($sqlDomicilio);
            $stmtDomicilio->execute([$calle, $numero, $colonia, $ciudad, $estado, $cp]);
            $idDomicilio = $pdo->lastInsertId();

            // Determinar cargo y sueldo según rol
            $idCargo = ($rol === 'Administrador') ? 4 : 2; // Ajusta según tu tabla cargo
            $sueldo = ($rol === 'Administrador') ? 15000.00 : 8000.00;

            // Insertar en empleado
            $sqlEmpleado = "INSERT INTO empleado (idUsuario, idDomicilio, idCargo, sueldo) VALUES (?, ?, ?, ?)";
            $stmtEmpleado = $pdo->prepare($sqlEmpleado);
            $stmtEmpleado->execute([$idUsuario, $idDomicilio, $idCargo, $sueldo]);

            // Si es administrador, insertar también en tabla administrador
            if ($rol === 'Administrador') {
                $sqlAdmin = "INSERT INTO administrador (idUsuario) VALUES (?)";
                $stmtAdmin = $pdo->prepare($sqlAdmin);
                $stmtAdmin->execute([$idUsuario]);
            }
        }

        // Confirmar transacción
        $pdo->commit();

        echo json_encode([
            'success' => true,
            'message' => 'Usuario registrado exitosamente como ' . $rol
        ]);

    } catch (PDOException $e) {
        // Revertir transacción en caso de error
        $pdo->rollBack();
        echo json_encode([
            'success' => false,
            'message' => 'Error al registrar usuario: ' . $e->getMessage()
        ]);
    }
} else {
    echo json_encode([
        'success' => false,
        'message' => 'Método no permitido'
    ]);
}
?>