<?php
session_start();
// Si ya está logueado, redirigir directamente
if (isset($_SESSION['usuario'])) {
    $rol = $_SESSION['usuario']['rol'];
    switch ($rol) {
        case 'Administrador':
            header('Location: src/logeo_Admin.html');
            break;
        case 'Empleado':
            header('Location: src/registrar_ventas.html');
            break;
        case 'Cliente':
            header('Location: src/logeo_cliente.html');
            break;
        default:
            header('Location: src/logeo_exito.html');
    }
    exit;
}
?>
<!DOCTYPE html>
<html lang="es">

<head>
    <meta charset="UTF-8" />
    <meta name="viewport" content="width=device-width, initial-scale=1.0" />
    <title>Login - Papelería Triunfo</title>
    <link rel="stylesheet" href="css/loginStyle.css" />
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.5.0/css/all.min.css" />
</head>

<body>

    <!-- LOGIN -->
    <div class="container" id="login-container">
        <div class="logo-container">
            <img src="imagenes/logo.png" alt="Logo Papelería Triunfo" class="logo">
        </div>
        <h2>Iniciar Sesión</h2>
        <form id="login-form">
            <select id="login-role" required>
                <option value="">Ingresar como...</option>
                <option value="Administrador">Administrador</option>
                <option value="Empleado">Empleado</option>
                <option value="Cliente">Cliente</option>
            </select>

            <div class="input-group">
                <i class="fa fa-envelope"></i>
                <input type="email" id="login-email" placeholder="Correo electrónico" required />
            </div>

            <div class="input-group">
                <i class="fa fa-lock"></i>
                <input type="password" id="login-password" placeholder="Contraseña" required />
            </div>

            <label><input type="checkbox" id="remember-me"> Recordarme</label>
            <button type="submit">Entrar</button>
        </form>
        <div class="switch">
            ¿No tienes cuenta? <a href="#" id="go-register">Regístrate</a>
        </div>
    </div>

    <!-- REGISTRO -->
    <div class="container hidden" id="register-container">
        <div class="logo-container">
            <img src="imagenes/logo.png" alt="Logo Papelería Triunfo" class="logo">
        </div>
        <h2>Crear Cuenta</h2>

        <form id="register-form">
            <select id="register-role" required>
                <option value="">Registrarse como...</option>
                <option value="Administrador">Administrador</option>
                <option value="Empleado">Empleado</option>
                <option value="Cliente">Cliente</option>
            </select>

            <!-- Campos obligatorios para todos -->
            <div class="input-group">
                <i class="fa fa-user"></i>
                <input type="text" id="register-name" placeholder="Nombre completo" required />
            </div>

            <div class="input-group">
                <i class="fa fa-envelope"></i>
                <input type="email" id="register-email" placeholder="Correo electrónico" required />
            </div>

            <div class="input-group">
                <i class="fa fa-lock"></i>
                <input type="password" id="register-password" placeholder="Contraseña" required />
            </div>

            <!-- Dirección para Administrador y Empleado -->
            <div class="role-field" data-roles="Administrador,Empleado">
                <h4>Dirección</h4>
                <div class="input-group">
                    <i class="fa fa-road"></i>
                    <input type="text" id="register-calle" placeholder="Calle" />
                </div>
                <div class="input-group">
                    <i class="fa fa-hashtag"></i>
                    <input type="text" id="register-numero" placeholder="Número" />
                </div>
                <div class="input-group">
                    <i class="fa fa-map-marker"></i>
                    <input type="text" id="register-colonia" placeholder="Colonia" />
                </div>
                <div class="input-group">
                    <i class="fa fa-building"></i>
                    <input type="text" id="register-ciudad" placeholder="Ciudad" value="Ciudad" />
                </div>
                <div class="input-group">
                    <i class="fa fa-flag"></i>
                    <input type="text" id="register-estado" placeholder="Estado" value="Estado" />
                </div>
                <div class="input-group">
                    <i class="fa fa-envelope"></i>
                    <input type="text" id="register-cp" placeholder="Código Postal" />
                </div>
            </div>

            <!-- Teléfono solo para Cliente -->
            <div class="input-group role-field" data-roles="Cliente">
                <i class="fa fa-phone"></i>
                <input type="tel" id="register-phone" placeholder="Número de teléfono" />
            </div>

            <button id="register-submit" type="submit">Registrarse</button>
            <button id="btn-back-login" type="button" class="secondary">Volver</button>
        </form>

        <div class="switch">
            ¿Ya tienes cuenta? <a href="#" id="go-login">Inicia sesión</a>
        </div>
    </div>

    <script src="javascript/login.js"></script>
</body>

</html>