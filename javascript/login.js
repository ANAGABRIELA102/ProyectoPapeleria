document.addEventListener('DOMContentLoaded', function () {
    // Elementos del DOM
    const loginContainer = document.getElementById('login-container');
    const registerContainer = document.getElementById('register-container');
    const goRegister = document.getElementById('go-register');
    const goLogin = document.getElementById('go-login');
    const btnBackLogin = document.getElementById('btn-back-login');
    const loginForm = document.getElementById('login-form');
    const registerForm = document.getElementById('register-form');
    const registerRole = document.getElementById('register-role');

    // Cambiar entre login y registro
    goRegister.addEventListener('click', function (e) {
        e.preventDefault();
        loginContainer.classList.add('hidden');
        registerContainer.classList.remove('hidden');
    });

    goLogin.addEventListener('click', function (e) {
        e.preventDefault();
        registerContainer.classList.add('hidden');
        loginContainer.classList.remove('hidden');
    });

    btnBackLogin.addEventListener('click', function () {
        registerContainer.classList.add('hidden');
        loginContainer.classList.remove('hidden');
    });

    // Mostrar/ocultar campos según rol en registro
    registerRole.addEventListener('change', function () {
        const role = this.value;
        const roleFields = document.querySelectorAll('.role-field');

        roleFields.forEach(field => {
            const allowedRoles = field.getAttribute('data-roles').split(',');
            if (allowedRoles.includes(role)) {
                field.style.display = 'block';
                // Hacer requeridos los campos dentro
                field.querySelectorAll('input').forEach(input => {
                    input.required = true;
                });
            } else {
                field.style.display = 'none';
                // Quitar requerido y limpiar campos
                field.querySelectorAll('input').forEach(input => {
                    input.required = false;
                    input.value = '';
                });
            }
        });
    });

    // Validación del formulario de LOGIN
    loginForm.addEventListener('submit', function (e) {
        e.preventDefault();

        const role = document.getElementById('login-role').value;
        const email = document.getElementById('login-email').value;
        const password = document.getElementById('login-password').value;

        if (!role || !email || !password) {
            showAlert('Por favor complete todos los campos', 'error');
            return;
        }

        // Validar credenciales con PHP
        validarLogin(role, email, password);
    });

    // Validación del formulario de REGISTRO
    registerForm.addEventListener('submit', function (e) {
        e.preventDefault();

        const role = document.getElementById('register-role').value;
        const name = document.getElementById('register-name').value;
        const email = document.getElementById('register-email').value;
        const password = document.getElementById('register-password').value;
        const telefono = document.getElementById('register-phone')?.value || '';

        // Datos de domicilio
        const calle = document.getElementById('register-calle')?.value || '';
        const numero = document.getElementById('register-numero')?.value || '';
        const colonia = document.getElementById('register-colonia')?.value || '';
        const ciudad = document.getElementById('register-ciudad')?.value || '';
        const estado = document.getElementById('register-estado')?.value || '';
        const cp = document.getElementById('register-cp')?.value || '';

        if (!role || !name || !email || !password) {
            showAlert('Por favor complete los campos obligatorios', 'error');
            return;
        }

        // Validaciones específicas por rol
        if (role === 'Cliente' && !telefono) {
            showAlert('El número de teléfono es requerido para clientes', 'error');
            return;
        }

        if ((role === 'Administrador' || role === 'Empleado') &&
            (!calle || !numero || !colonia)) {
            showAlert('La dirección completa es requerida para ' + role, 'error');
            return;
        }

        // Registrar usuario
        registrarUsuario(role, name, email, password, telefono, calle, numero, colonia, ciudad, estado, cp);
    });

    // Efectos de hover para botones
    const buttons = document.querySelectorAll('button');
    buttons.forEach(button => {
        button.addEventListener('mouseenter', function () {
            this.style.transform = 'translateY(-2px)';
            this.style.transition = 'transform 0.2s ease';
        });

        button.addEventListener('mouseleave', function () {
            this.style.transform = 'translateY(0)';
        });
    });

    // Limpiar formularios al cambiar entre login/registro
    goRegister.addEventListener('click', function () {
        loginForm.reset();
    });

    goLogin.addEventListener('click', function () {
        registerForm.reset();
        // Ocultar todos los campos de rol
        document.querySelectorAll('.role-field').forEach(field => {
            field.style.display = 'none';
            field.querySelectorAll('input').forEach(input => {
                input.required = false;
            });
        });
    });

    // Inicializar: ocultar campos específicos de rol al cargar
    document.querySelectorAll('.role-field').forEach(field => {
        field.style.display = 'none';
        field.querySelectorAll('input').forEach(input => {
            input.required = false;
        });
    });
});

// FUNCIÓN PARA VALIDAR LOGIN (INICIAR SESIÓN)
function validarLogin(role, email, password) {
    const data = {
        rol: role,
        email: email,
        password: password
    };

    console.log("Enviando datos de login:", data);

    // Mostrar loading
    const submitBtn = document.querySelector('#login-form button[type="submit"]');
    const originalText = submitBtn.textContent;
    submitBtn.textContent = 'Validando...';
    submitBtn.disabled = true;

    // Enviar datos a validarusuarios.php
    fetch('./php/validarusuarios.php', {
        method: 'POST',
        headers: {
            'Content-Type': 'application/json',
        },
        body: JSON.stringify(data)
    })
        .then(response => {
            console.log("Respuesta HTTP:", response.status);
            if (!response.ok) {
                throw new Error('Error HTTP: ' + response.status);
            }
            return response.json();
        })
        .then(data => {
            console.log("Respuesta del servidor:", data);

            if (data.success) {
                showAlert('¡Login exitoso! Bienvenido ' + data.usuario.nombre, 'success');

                // Redirigir según el rol después de 1 segundo
                setTimeout(() => {
                    if (data.redirect) {
                        window.location.href = data.redirect;
                    } else {
                        // Redirección por defecto según rol
                        let redirectUrl = 'ProyectoPapeleria/src/logeo_exito.html';
                        switch (data.usuario.rol) {
                            case 'Administrador':
                                redirectUrl = 'src/logeo_admin.html';
                                break;
                            case 'Empleado':
                                redirectUrl = 'src/registrar_ventas.html';
                                break;
                            case 'Cliente':
                                redirectUrl = 'src/logeo_cliente.html';
                                break;
                        }
                        window.location.href = redirectUrl;
                    }
                }, 1000);
            } else {
                // Mostrar mensaje de error específico
                let errorMessage = data.message || 'Error en el login';

                // Mensajes más amigables para el usuario
                if (data.message && data.message.includes('contraseña')) {
                    errorMessage = 'Contraseña incorrecta';
                } else if (data.message && data.message.includes('No existe')) {
                    errorMessage = 'No existe una cuenta con ese correo electrónico y tipo de usuario';
                } else if (data.message && data.message.includes('obligatorios')) {
                    errorMessage = 'Por favor complete todos los campos';
                }

                showAlert(errorMessage, 'error');
            }
        })
        .catch(error => {
            console.error('Error en fetch:', error);
            showAlert('Error de conexión con el servidor. Verifica que los archivos PHP estén en el servidor.', 'error');
        })
        .finally(() => {
            // Restaurar botón
            submitBtn.textContent = originalText;
            submitBtn.disabled = false;
        });
}

// FUNCIÓN PARA REGISTRAR USUARIO
function registrarUsuario(role, name, email, password, telefono, calle, numero, colonia, ciudad, estado, cp) {
    const data = {
        rol: role,
        nombre: name,
        email: email,
        password: password,
        telefono: telefono,
        calle: calle,
        numero: numero,
        colonia: colonia,
        ciudad: ciudad,
        estado: estado,
        cp: cp
    };

    console.log("Datos de registro:", data);

    // Mostrar loading
    const submitBtn = document.querySelector('#register-form button[type="submit"]');
    const originalText = submitBtn.textContent;
    submitBtn.textContent = 'Registrando...';
    submitBtn.disabled = true;

    // Enviar datos al PHP de registro
    fetch('./php/crearusuario.php', {
        method: 'POST',
        headers: {
            'Content-Type': 'application/json',
        },
        body: JSON.stringify(data)
    })
        .then(response => {
            if (!response.ok) {
                throw new Error('Error HTTP: ' + response.status);
            }
            return response.json();
        })
        .then(data => {
            if (data.success) {
                showAlert('¡Registro exitoso! ' + data.message + '\nAhora puedes iniciar sesión.', 'success');

                // Volver al login después del registro exitoso
                setTimeout(() => {
                    document.getElementById('register-container').classList.add('hidden');
                    document.getElementById('login-container').classList.remove('hidden');
                    document.getElementById('register-form').reset();

                    // Ocultar todos los campos específicos de rol
                    document.querySelectorAll('.role-field').forEach(field => {
                        field.style.display = 'none';
                        field.querySelectorAll('input').forEach(input => {
                            input.required = false;
                        });
                    });
                }, 2000);
            } else {
                showAlert('Error: ' + data.message, 'error');
            }
        })
        .catch(error => {
            console.error('Error en fetch:', error);
            showAlert('Error de conexión con el servidor durante el registro.', 'error');
        })
        .finally(() => {
            // Restaurar botón
            submitBtn.textContent = originalText;
            submitBtn.disabled = false;
        });
}

// FUNCIÓN PARA MOSTRAR ALERTAS PERSONALIZADAS
function showAlert(message, type = 'info') {
    // Remover alerta anterior si existe
    const existingAlert = document.querySelector('.custom-alert');
    if (existingAlert) {
        existingAlert.remove();
    }

    // Crear alerta
    const alert = document.createElement('div');
    alert.className = `custom-alert ${type}`;
    alert.textContent = message;

    // Estilos de la alerta
    alert.style.cssText = `
        position: fixed;
        top: 20px;
        right: 20px;
        padding: 15px 20px;
        border-radius: 8px;
        color: white;
        font-weight: bold;
        z-index: 10000;
        max-width: 400px;
        box-shadow: 0 4px 12px rgba(0,0,0,0.3);
        animation: slideIn 0.3s ease;
        font-family: Arial, sans-serif;
        font-size: 14px;
        line-height: 1.4;
    `;

    // Colores según el tipo
    const colors = {
        success: '#28a745',
        error: '#dc3545',
        info: '#17a2b8',
        warning: '#ffc107'
    };

    alert.style.backgroundColor = colors[type] || colors.info;

    // Agregar estilos de animación si no existen
    if (!document.querySelector('#alert-styles')) {
        const styles = document.createElement('style');
        styles.id = 'alert-styles';
        styles.textContent = `
            @keyframes slideIn {
                from { 
                    transform: translateX(100%); 
                    opacity: 0; 
                }
                to { 
                    transform: translateX(0); 
                    opacity: 1; 
                }
            }
            @keyframes slideOut {
                from { 
                    transform: translateX(0); 
                    opacity: 1; 
                }
                to { 
                    transform: translateX(100%); 
                    opacity: 0; 
                }
            }
            .custom-alert {
                animation: slideIn 0.3s ease;
            }
            .custom-alert.hiding {
                animation: slideOut 0.3s ease forwards;
            }
        `;
        document.head.appendChild(styles);
    }

    document.body.appendChild(alert);

    // Auto-remover después de 5 segundos
    setTimeout(() => {
        if (alert.parentNode) {
            alert.classList.add('hiding');
            setTimeout(() => {
                if (alert.parentNode) {
                    alert.remove();
                }
            }, 300);
        }
    }, 5000);
}

// Función para verificar si hay una sesión activa al cargar la página
function checkLoginStatus() {
    console.log('Página de login cargada - verificando estado');

    // Verificar si hay parámetros de error en la URL
    const urlParams = new URLSearchParams(window.location.search);
    const error = urlParams.get('error');
    if (error) {
        showAlert(decodeURIComponent(error), 'error');
    }
}

// Función para probar conexión rápida (para testing)
function testLogin(role, email, password) {
    // Esta función es útil para testing rápido
    document.getElementById('login-role').value = role;
    document.getElementById('login-email').value = email;
    document.getElementById('login-password').value = password;

    // Disparar el evento submit después de un breve delay
    setTimeout(() => {
        document.getElementById('login-form').dispatchEvent(new Event('submit'));
    }, 100);
}

// Inicializar cuando la página cargue
window.onload = function () {
    checkLoginStatus();

    // Efecto de fade in al cargar la página
    document.body.style.opacity = '0';
    document.body.style.transition = 'opacity 0.5s ease';

    setTimeout(() => {
        document.body.style.opacity = '1';
    }, 100);

};