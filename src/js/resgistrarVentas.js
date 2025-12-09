// Variables globales
let productos = [];
let carrito = [];
let clienteActual = null;
let tiposPago = [];
let productoSeleccionado = null;

// Inicializar cuando el documento esté listo
document.addEventListener('DOMContentLoaded', function () {
    console.log('Iniciando sistema de ventas...');
    cargarProductos();
    cargarClientes();
    cargarTiposPago();
    inicializarEventos();
});

// Inicializar eventos
function inicializarEventos() {
    // Búsqueda en tiempo real
    document.getElementById('searchProduct').addEventListener('input', function (e) {
        filtrarProductos(e.target.value);
    });

    // Enter en búsqueda
    document.getElementById('searchProduct').addEventListener('keypress', function (e) {
        if (e.key === 'Enter') {
            e.preventDefault();
            buscarProductos();
        }
    });

    // Formulario de pago
    document.getElementById('paymentForm').addEventListener('submit', procesarVenta);
}

// Cargar productos
async function cargarProductos() {
    try {
        const response = await fetch('php/accionesVentas.php?action=getProducts');
        const data = await response.json();

        if (data && data.success) {
            productos = data.data || [];
            console.log('Productos cargados:', productos.length);
            // Limpiar resultados de búsqueda después de cargar
            limpiarBusqueda();
        } else {
            mostrarMensaje('Error al cargar productos', 'error');
        }
    } catch (error) {
        console.error('Error cargando productos:', error);
        mostrarMensaje('Error de conexión', 'error');
    }
}

// Cargar clientes
async function cargarClientes() {
    try {
        const response = await fetch('php/accionesVentas.php?action=getClientes');
        const data = await response.json();

        if (data && data.success) {
            const selectCliente = document.getElementById('cliente');
            selectCliente.innerHTML = '<option value="">Cliente general</option>' +
                data.data.map(cliente =>
                    `<option value="${cliente.idCliente}">${escapeHtml(cliente.nombre)}</option>`
                ).join('');
        }
    } catch (error) {
        console.error('Error cargando clientes:', error);
    }
}

// Cargar tipos de pago
async function cargarTiposPago() {
    try {
        const response = await fetch('php/accionesVentas.php?action=getTiposPago');
        const data = await response.json();

        if (data && data.success) {
            tiposPago = data.data || [];
            const selectTipoPago = document.getElementById('tipoPago');
            selectTipoPago.innerHTML = '<option value="">Seleccionar tipo de pago</option>' +
                tiposPago.map(tipo =>
                    `<option value="${tipo.idTipoPago}">${escapeHtml(tipo.nombreTipo)}</option>`
                ).join('');
        }
    } catch (error) {
        console.error('Error cargando tipos de pago:', error);
    }
}

// Limpiar búsqueda y resultados
function limpiarBusqueda() {
    const searchInput = document.getElementById('searchProduct');
    const resultsContainer = document.getElementById('searchResults');

    if (searchInput) {
        searchInput.value = '';
    }

    if (resultsContainer) {
        resultsContainer.innerHTML = '<div class="product-result">Ingresa un término de búsqueda para encontrar productos</div>';
    }
}

// Filtrar productos
function filtrarProductos(termino) {
    const terminoLower = termino.toLowerCase().trim();

    if (terminoLower === '') {
        mostrarResultadosBusqueda([]);
        return;
    }

    const resultados = productos.filter(producto =>
        producto.nomArt.toLowerCase().includes(terminoLower) ||
        (producto.modelo && producto.modelo.toLowerCase().includes(terminoLower)) ||
        (producto.marca_nombre && producto.marca_nombre.toLowerCase().includes(terminoLower))
    ).slice(0, 10); // Limitar a 10 resultados

    mostrarResultadosBusqueda(resultados);
}

// Mostrar resultados de búsqueda
function mostrarResultadosBusqueda(resultados) {
    const container = document.getElementById('searchResults');

    if (resultados.length === 0) {
        container.innerHTML = '<div class="product-result">No se encontraron productos</div>';
        return;
    }

    container.innerHTML = resultados.map(producto => `
        <div class="product-result">
            <div class="product-info">
                <h4>${escapeHtml(producto.nomArt)}</h4>
                <div class="product-details">
                    <span>Modelo: ${escapeHtml(producto.modelo || 'N/A')}</span>
                    <span>Marca: ${escapeHtml(producto.marca_nombre || 'N/A')}</span>
                    <span>Precio: $${parseFloat(producto.precioArticulo || 0).toFixed(2)}</span>
                    <span>Stock: ${producto.stock || 0}</span>
                </div>
            </div>
            <button class="add-product-btn" 
                    onclick="seleccionarProducto(${producto.idArticulo})"
                    ${(producto.stock || 0) <= 0 ? 'disabled' : ''}>
                Agregar
            </button>
        </div>
    `).join('');
}

// Seleccionar producto para agregar al carrito
function seleccionarProducto(idProducto) {
    productoSeleccionado = productos.find(p => p.idArticulo == idProducto);

    if (!productoSeleccionado) {
        mostrarMensaje('Producto no encontrado', 'error');
        return;
    }

    if ((productoSeleccionado.stock || 0) <= 0) {
        mostrarMensaje('Producto sin stock disponible', 'warning');
        return;
    }

    // Mostrar modal para seleccionar cantidad
    document.getElementById('productName').textContent = productoSeleccionado.nomArt;
    document.getElementById('quantityInput').value = 1;
    document.getElementById('quantityInput').max = productoSeleccionado.stock;
    document.getElementById('stockInfo').textContent = `Stock disponible: ${productoSeleccionado.stock}`;
    document.getElementById('quantityModal').style.display = 'block';
}

// Cerrar modal de cantidad
function cerrarModalCantidad() {
    document.getElementById('quantityModal').style.display = 'none';
    productoSeleccionado = null;
}

// Cambiar cantidad en modal
function cambiarCantidad(cambio) {
    const input = document.getElementById('quantityInput');
    let nuevaCantidad = parseInt(input.value) + cambio;

    if (nuevaCantidad < 1) nuevaCantidad = 1;
    if (nuevaCantidad > productoSeleccionado.stock) nuevaCantidad = productoSeleccionado.stock;

    input.value = nuevaCantidad;
}

// Agregar producto al carrito
function agregarAlCarrito() {
    const cantidad = parseInt(document.getElementById('quantityInput').value);

    if (!productoSeleccionado || cantidad <= 0) {
        mostrarMensaje('Cantidad no válida', 'error');
        return;
    }

    if (cantidad > productoSeleccionado.stock) {
        mostrarMensaje('No hay suficiente stock', 'error');
        return;
    }

    // Verificar si el producto ya está en el carrito
    const itemExistente = carrito.find(item => item.idArticulo === productoSeleccionado.idArticulo);

    if (itemExistente) {
        // Actualizar cantidad si ya existe
        itemExistente.cantidad += cantidad;
        if (itemExistente.cantidad > productoSeleccionado.stock) {
            itemExistente.cantidad = productoSeleccionado.stock;
            mostrarMensaje('Cantidad ajustada al stock disponible', 'warning');
        }
    } else {
        // Agregar nuevo item
        carrito.push({
            idArticulo: productoSeleccionado.idArticulo,
            nombre: productoSeleccionado.nomArt,
            precio: parseFloat(productoSeleccionado.precioArticulo),
            cantidad: cantidad,
            stock: productoSeleccionado.stock
        });
    }

    actualizarCarrito();
    cerrarModalCantidad();
    mostrarMensaje('Producto agregado al carrito', 'success');
}

// Actualizar carrito en la UI
function actualizarCarrito() {
    const container = document.getElementById('cartItems');
    const totalAmount = document.getElementById('totalAmount');

    if (carrito.length === 0) {
        container.innerHTML = '<div class="empty-cart">No hay productos en el carrito</div>';
        totalAmount.textContent = '$0.00';
        return;
    }

    let total = 0;

    container.innerHTML = carrito.map((item, index) => {
        const importe = item.precio * item.cantidad;
        total += importe;

        return `
            <div class="cart-item">
                <span class="item-name">${escapeHtml(item.nombre)}</span>
                <div class="quantity-controls">
                    <button class="quantity-btn" onclick="cambiarCantidadCarrito(${index}, -1)">-</button>
                    <input type="number" class="quantity-input" value="${item.cantidad}" 
                           min="1" max="${item.stock}" 
                           onchange="actualizarCantidadCarrito(${index}, this.value)">
                    <button class="quantity-btn" onclick="cambiarCantidadCarrito(${index}, 1)">+</button>
                </div>
                <span>$${item.precio.toFixed(2)}</span>
                <span>$${importe.toFixed(2)}</span>
                <button class="remove-btn" onclick="removerDelCarrito(${index})">Eliminar</button>
            </div>
        `;
    }).join('');

    totalAmount.textContent = `$${total.toFixed(2)}`;
}

// Cambiar cantidad en carrito
function cambiarCantidadCarrito(index, cambio) {
    const item = carrito[index];
    const nuevaCantidad = item.cantidad + cambio;

    if (nuevaCantidad < 1) return;
    if (nuevaCantidad > item.stock) {
        mostrarMensaje('No hay suficiente stock', 'warning');
        return;
    }

    item.cantidad = nuevaCantidad;
    actualizarCarrito();
}

// Actualizar cantidad desde input
function actualizarCantidadCarrito(index, nuevaCantidad) {
    const cantidad = parseInt(nuevaCantidad);
    const item = carrito[index];

    if (isNaN(cantidad) || cantidad < 1) {
        item.cantidad = 1;
    } else if (cantidad > item.stock) {
        item.cantidad = item.stock;
        mostrarMensaje('Cantidad ajustada al stock disponible', 'warning');
    } else {
        item.cantidad = cantidad;
    }

    actualizarCarrito();
}

// Remover item del carrito
function removerDelCarrito(index) {
    carrito.splice(index, 1);
    actualizarCarrito();
    mostrarMensaje('Producto removido del carrito', 'success');
}

// Limpiar carrito
function limpiarCarrito() {
    if (carrito.length === 0) return;

    if (confirm('¿Estás seguro de que quieres limpiar el carrito?')) {
        carrito = [];
        actualizarCarrito();
        mostrarMensaje('Carrito limpiado', 'success');
    }
}

// Procesar venta
async function procesarVenta(e) {
    e.preventDefault();

    if (carrito.length === 0) {
        mostrarMensaje('El carrito está vacío', 'error');
        return;
    }

    const idCliente = document.getElementById('cliente').value || null;
    const idTipoPago = document.getElementById('tipoPago').value;
    const referencia = document.getElementById('referencia').value.trim() || null;

    if (!idTipoPago) {
        mostrarMensaje('Selecciona un tipo de pago', 'error');
        return;
    }

    // Deshabilitar botón para evitar múltiples clics
    const btn = document.getElementById('processSaleBtn');
    btn.disabled = true;
    btn.textContent = 'Procesando...';

    try {
        const ventaData = {
            idCliente: idCliente,
            idTipoPago: parseInt(idTipoPago),
            referencia: referencia,
            productos: carrito
        };

        const response = await fetch('php/accionesVentas.php?action=procesarVenta', {
            method: 'POST',
            headers: {
                'Content-Type': 'application/json',
            },
            body: JSON.stringify(ventaData)
        });

        const data = await response.json();

        if (data && data.success) {
            mostrarMensaje('Venta procesada exitosamente', 'success');

            // Limpiar todo después de una venta exitosa
            limpiarTodoDespuesDeVenta();

        } else {
            const errorMsg = data ? data.message : 'Error desconocido';
            mostrarMensaje('Error al procesar venta: ' + errorMsg, 'error');
        }
    } catch (error) {
        console.error('Error procesando venta:', error);
        mostrarMensaje('Error de conexión al procesar venta', 'error');
    } finally {
        btn.disabled = false;
        btn.textContent = 'Procesar Venta';
    }
}

// Limpiar todo después de una venta exitosa
function limpiarTodoDespuesDeVenta() {
    // Limpiar carrito
    carrito = [];
    actualizarCarrito();

    // Limpiar formulario de pago
    document.getElementById('paymentForm').reset();

    // Limpiar búsqueda y resultados
    limpiarBusqueda();

    // Recargar productos para actualizar stocks
    cargarProductos();
}

// Función de búsqueda (puede ser llamada desde el botón)
function buscarProductos() {
    const termino = document.getElementById('searchProduct').value;
    filtrarProductos(termino);
}

// Volver al menú
function volverAlMenu() {
    if (carrito.length > 0) {
        if (!confirm('Tienes productos en el carrito. ¿Estás seguro de que quieres salir?')) {
            return;
        }
    }
    window.location.href = './actualizar_productos.html';
}

// Mostrar mensajes
function mostrarMensaje(mensaje, tipo) {
    const container = document.getElementById('messageContainer');

    container.innerHTML = `
        <div class="message ${tipo}">
            ${escapeHtml(mensaje)}
        </div>
    `;

    // Auto-ocultar después de 5 segundos
    setTimeout(() => {
        container.innerHTML = '';
    }, 5000);
}

// Utilidad para escapar HTML
function escapeHtml(unsafe) {
    if (unsafe === null || unsafe === undefined) return '';
    return unsafe
        .toString()
        .replace(/&/g, "&amp;")
        .replace(/</g, "&lt;")
        .replace(/>/g, "&gt;")
        .replace(/"/g, "&quot;")
        .replace(/'/g, "&#039;");
}

// Cerrar modal al hacer clic fuera
window.onclick = function (event) {
    const modal = document.getElementById('quantityModal');
    if (modal && event.target === modal) {
        cerrarModalCantidad();
    }
}