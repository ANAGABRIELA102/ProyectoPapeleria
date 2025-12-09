<?php
header('Content-Type: application/json');
session_start();

// Incluir conexión
require_once 'conexion.php';

// Obtener datos del POST (JSON)
$input = file_get_contents('php://input');
$data = json_decode($input, true);

// Solo aceptar método POST
if ($_SERVER['REQUEST_METHOD'] !== 'POST') {
    echo json_encode([
        'success' => false,
        'message' => 'Método no permitido'
    ]);
    exit;
}

$rol      = $data['rol']      ?? '';
$email    = $data['email']    ?? '';
$password = $data['password'] ?? '';

// Validar campos obligatorios
if (empty($rol) || empty($email) || empty($password)) {
    echo json_encode([
        'success' => false,
        'message' => 'Todos los campos son obligatorios'
    ]);
    exit;
}

try {
    // Consultar usuario en la base de datos
    $sql = "SELECT * FROM usuario WHERE correo = ? AND tipoUsuario = ? AND activo = 1";
    $stmt = $pdo->prepare($sql);
    $stmt->execute([$email, $rol]);
    $usuario = $stmt->fetch(PDO::FETCH_ASSOC);

    if (!$usuario) {
        echo json_encode([
            'success' => false,
            'message' => 'No existe una cuenta con ese correo y rol'
        ]);
        exit;
    }

    // Obtener contraseña almacenada
    // OJO: tu columna se llama 'contraseña' en la BD
    $passwordBD = $usuario['contraseña'];

    // Detectar si la contraseña almacenada parece un hash bcrypt
    $esHash = (strlen($passwordBD) === 60 && preg_match('/^\$2[ayb]\$.{56}$/', $passwordBD));

    $passwordCorrecta = false;

    if ($esHash) {
        // Contraseña hasheada (password_hash)
        $passwordCorrecta = password_verify($password, $passwordBD);
    } else {
        // Contraseña en texto plano (como la tienes actualmente)
        $passwordCorrecta = ($password === $passwordBD);
    }

    if (!$passwordCorrecta) {
        echo json_encode([
            'success' => false,
            'message' => 'Contraseña incorrecta'
        ]);
        exit;
    }

    // Login exitoso: guardar datos en sesión
    $_SESSION['usuario'] = [
        'id'        => $usuario['idUsuario'],
        'nombre'    => $usuario['nombreCompleto'],
        'email'     => $usuario['correo'],
        'rol'       => $usuario['tipoUsuario'],
        'direccion' => $usuario['direccion']
    ];

    // Determinar redirección según el rol
    $redirect = '';
    switch ($usuario['tipoUsuario']) {
        case 'Administrador':
            $redirect = 'src/logeo_admin.html';
            break;
        case 'Empleado':
            $redirect = 'src/logeo_empleado.html';
            break;
        case 'Cliente':
            $redirect = 'src/logeo_cliente.html';
            break;
        default:
            $redirect = 'ProyectoPapeleria/src/logeo_exito.html';
            break;
    }

    echo json_encode([
        'success' => true,
        'message' => 'Login exitoso',
        'redirect' => $redirect,
        'usuario' => [
            'nombre' => $usuario['nombreCompleto'],
            'rol'    => $usuario['tipoUsuario']
        ]
    ]);
    exit;

} catch (PDOException $e) {
    echo json_encode([
        'success' => false,
        'message' => 'Error en la consulta: ' . $e->getMessage()
    ]);
    exit;
}
