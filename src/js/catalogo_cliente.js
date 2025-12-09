// Variables globales
let productos = [];
let productosFiltrados = [];
let favoritos = JSON.parse(localStorage.getItem('favoritos')) || [];
let categorias = [];
let marcas = [];
let productoSeleccionado = null;

// Inicializar cuando el documento esté listo
document.addEventListener('DOMContentLoaded', function () {
    console.log('Iniciando catálogo para clientes...');
    cargarProductos();
    cargarCategorias();
    cargarMarcas();
    inicializarEventos();
    actualizarContadorFavoritos();
    mostrarFavoritos();
});

// Inicializar eventos
function inicializarEventos() {
    // Búsqueda en tiempo real
    document.getElementById('searchInput').addEventListener('input', function (e) {
        filtrarProductos();
    });

    // Limpiar búsqueda
    document.getElementById('clearSearch').addEventListener('click', function () {
        document.getElementById('searchInput').value = '';
        filtrarProductos();
    });

    // Filtros
    document.getElementById('categoriaFilter').addEventListener('change', filtrarProductos);
    document.getElementById('marcaFilter').addEventListener('change', filtrarProductos);
    document.getElementById('ordenFilter').addEventListener('change', filtrarProductos);
}

// Cargar productos
async function cargarProductos() {
    try {
        const response = await fetch('php/accionesCatalogo.php?action=getProducts');
        const data = await response.json();

        if (data && data.success) {
            productos = data.data || [];
            productosFiltrados = [...productos];
            console.log('Productos cargados:', productos.length);
            mostrarProductos();
            actualizarInfoResultados();
        } else {
            mostrarMensaje('Error al cargar productos', 'error');
        }
    } catch (error) {
        console.error('Error cargando productos:', error);
        mostrarMensaje('Error de conexión', 'error');
    }
}

// Cargar categorías
async function cargarCategorias() {
    try {
        const response = await fetch('php/accionesCatalogo.php?action=getCategorias');
        const data = await response.json();

        if (data && data.success) {
            categorias = data.data || [];
            const select = document.getElementById('categoriaFilter');
            select.innerHTML = '<option value="">Todas las categorías</option>' +
                categorias.map(cat =>
                    `<option value="${cat.idClasificacion}">${escapeHtml(cat.nombreClasificacion)}</option>`
                ).join('');
        }
    } catch (error) {
        console.error('Error cargando categorías:', error);
    }
}

// Cargar marcas
async function cargarMarcas() {
    try {
        const response = await fetch('php/accionesCatalogo.php?action=getMarcas');
        const data = await response.json();

        if (data && data.success) {
            marcas = data.data || [];
            const select = document.getElementById('marcaFilter');
            select.innerHTML = '<option value="">Todas las marcas</option>' +
                marcas.map(marca =>
                    `<option value="${marca.idMarca}">${escapeHtml(marca.nombre)}</option>`
                ).join('');
        }
    } catch (error) {
        console.error('Error cargando marcas:', error);
    }
}

// Filtrar productos
function filtrarProductos() {
    const searchTerm = document.getElementById('searchInput').value.toLowerCase().trim();
    const categoria = document.getElementById('categoriaFilter').value;
    const marca = document.getElementById('marcaFilter').value;
    const orden = document.getElementById('ordenFilter').value;

    productosFiltrados = productos.filter(producto => {
        // Filtro por búsqueda
        const matchSearch = !searchTerm ||
            producto.nomArt.toLowerCase().includes(searchTerm) ||
            (producto.modelo && producto.modelo.toLowerCase().includes(searchTerm)) ||
            (producto.marca_nombre && producto.marca_nombre.toLowerCase().includes(searchTerm)) ||
            (producto.nombreClasificacion && producto.nombreClasificacion.toLowerCase().includes(searchTerm));

        // Filtro por categoría
        const matchCategoria = !categoria || producto.idClasificacion == categoria;

        // Filtro por marca
        const matchMarca = !marca || producto.idMarca == marca;

        return matchSearch && matchCategoria && matchMarca;
    });

    // Ordenar productos
    ordenarProductos(orden);

    mostrarProductos();
    actualizarInfoResultados();
}

// Ordenar productos
function ordenarProductos(orden) {
    switch (orden) {
        case 'precio-asc':
            productosFiltrados.sort((a, b) => (a.precioArticulo || 0) - (b.precioArticulo || 0));
            break;
        case 'precio-desc':
            productosFiltrados.sort((a, b) => (b.precioArticulo || 0) - (a.precioArticulo || 0));
            break;
        case 'popular':
            // Por ahora ordenamos por stock (podría ser por número de ventas)
            productosFiltrados.sort((a, b) => (b.stock || 0) - (a.stock || 0));
            break;
        default: // 'nombre'
            productosFiltrados.sort((a, b) => a.nomArt.localeCompare(b.nomArt));
    }
}

// Mostrar productos en el grid
function mostrarProductos() {
    const grid = document.getElementById('productsGrid');

    if (!grid) return;

    if (productosFiltrados.length === 0) {
        grid.innerHTML = `
            <div class="empty-favoritos">
                <div class="empty-icon">🔍</div>
                <h3>No se encontraron productos</h3>
                <p>Intenta con otros términos de búsqueda o filtros</p>
                <button class="btn-primary" onclick="limpiarFiltros()">
                    Limpiar Filtros
                </button>
            </div>
        `;
        return;
    }

    grid.innerHTML = productosFiltrados.map(producto => {
        const esFavorito = favoritos.some(fav => fav.idArticulo === producto.idArticulo);
        const stockClass = getStockClass(producto.stock);
        const icono = getProductIcon(producto.nombreClasificacion);

        return `
            <div class="product-card">
                <button class="favorite-btn ${esFavorito ? 'active' : ''}" 
                        onclick="toggleFavorito(${producto.idArticulo})">
                    ${esFavorito ? '❤️' : '🤍'}
                </button>
                
                <div class="product-icon">
                    ${icono}
                </div>
                
                <h3 class="product-name">${escapeHtml(producto.nomArt)}</h3>
                <div class="product-model">${escapeHtml(producto.modelo || 'Sin modelo específico')}</div>
                
                <div class="product-price">$${parseFloat(producto.precioArticulo || 0).toFixed(2)}</div>
                
                <div class="product-details-mini">
                    <div class="product-brand">
                        <span class="detail-label">Marca:</span>
                        <span class="detail-value">${escapeHtml(producto.marca_nombre || 'Genérica')}</span>
                    </div>
                    <div class="product-category">
                        <span class="detail-label">Categoría:</span>
                        <span class="detail-value">${escapeHtml(producto.nombreClasificacion || 'General')}</span>
                    </div>
                    <div class="product-stock ${stockClass}">
                        <span class="detail-label">Disponibilidad:</span>
                        <span class="detail-value">${getStockText(producto.stock)}</span>
                    </div>
                    <div class="product-unit">
                        <span class="detail-label">Unidad:</span>
                        <span class="detail-value">${escapeHtml(producto.unidad || 'Pieza')}</span>
                    </div>
                </div>
                
                <button class="view-details-btn" onclick="verDetallesProducto(${producto.idArticulo})">
                    📋 Ver Detalles Completos
                </button>
            </div>
        `;
    }).join('');
}

// Obtener icono según categoría
function getProductIcon(categoria) {
    const iconos = {
        'Escolar': '📚',
        'Oficina': '💼',
        'Arte': '🎨',
        'Escritura': '✏️',
        'Papel': '📄',
        'Electrónica': '💻',
        'Limpieza': '🧹',
        'General': '📦'
    };

    if (!categoria) return '📦';

    for (const [key, icono] of Object.entries(iconos)) {
        if (categoria.toLowerCase().includes(key.toLowerCase())) {
            return icono;
        }
    }

    return '📦';
}

// Clase para el stock
function getStockClass(stock) {
    if (stock > 10) return 'in-stock';
    if (stock > 0) return 'low-stock';
    return 'out-of-stock';
}

// Texto para el stock
function getStockText(stock) {
    if (stock > 10) return `✅ ${stock} unidades`;
    if (stock > 0) return `⚠️ ${stock} unidades (Stock bajo)`;
    return '❌ Agotado';
}

// Alternar favorito
function toggleFavorito(idProducto) {
    const producto = productos.find(p => p.idArticulo === idProducto);
    if (!producto) return;

    const index = favoritos.findIndex(fav => fav.idArticulo === idProducto);

    if (index === -1) {
        // Agregar a favoritos
        favoritos.push(producto);
        mostrarMensaje('✅ Producto agregado a favoritos', 'success');
    } else {
        // Quitar de favoritos
        favoritos.splice(index, 1);
        mostrarMensaje('ℹ️ Producto removido de favoritos', 'info');
    }

    // Guardar en localStorage
    localStorage.setItem('favoritos', JSON.stringify(favoritos));

    // Actualizar interfaz
    actualizarContadorFavoritos();
    mostrarProductos();

    // Si estamos en la sección de favoritos, actualizar
    if (document.getElementById('favoritosSection').classList.contains('active')) {
        mostrarFavoritos();
    }
}

// Actualizar contador de favoritos
function actualizarContadorFavoritos() {
    const countElement = document.getElementById('favoritosCount');
    const totalElement = document.getElementById('favoritosTotal');

    if (countElement) countElement.textContent = favoritos.length;
    if (totalElement) totalElement.textContent = favoritos.length;
}

// Mostrar productos favoritos
function mostrarFavoritos() {
    const grid = document.getElementById('favoritosGrid');

    if (!grid) return;

    if (favoritos.length === 0) {
        grid.innerHTML = `
            <div class="empty-favoritos">
                <div class="empty-icon">❤️</div>
                <h3>No tienes productos favoritos</h3>
                <p>Agrega productos a favoritos haciendo clic en el corazón</p>
                <button class="btn-primary" onclick="mostrarSeccion('catalogo')">
                    Explorar Catálogo
                </button>
            </div>
        `;
        return;
    }

    grid.innerHTML = favoritos.map(producto => {
        const stockClass = getStockClass(producto.stock);
        const icono = getProductIcon(producto.nombreClasificacion);

        return `
            <div class="product-card">
                <button class="favorite-btn active" 
                        onclick="toggleFavorito(${producto.idArticulo})">
                    ❤️
                </button>
                
                <div class="product-icon">
                    ${icono}
                </div>
                
                <h3 class="product-name">${escapeHtml(producto.nomArt)}</h3>
                <div class="product-model">${escapeHtml(producto.modelo || 'Sin modelo específico')}</div>
                
                <div class="product-price">$${parseFloat(producto.precioArticulo || 0).toFixed(2)}</div>
                
                <div class="product-details-mini">
                    <div class="product-brand">
                        <span class="detail-label">Marca:</span>
                        <span class="detail-value">${escapeHtml(producto.marca_nombre || 'Genérica')}</span>
                    </div>
                    <div class="product-category">
                        <span class="detail-label">Categoría:</span>
                        <span class="detail-value">${escapeHtml(producto.nombreClasificacion || 'General')}</span>
                    </div>
                    <div class="product-stock ${stockClass}">
                        <span class="detail-label">Disponibilidad:</span>
                        <span class="detail-value">${getStockText(producto.stock)}</span>
                    </div>
                    <div class="product-unit">
                        <span class="detail-label">Unidad:</span>
                        <span class="detail-value">${escapeHtml(producto.unidad || 'Pieza')}</span>
                    </div>
                </div>
                
                <button class="view-details-btn" onclick="verDetallesProducto(${producto.idArticulo})">
                    📋 Ver Detalles Completos
                </button>
            </div>
        `;
    }).join('');
}

// Ver detalles del producto
function verDetallesProducto(idProducto) {
    productoSeleccionado = productos.find(p => p.idArticulo === idProducto);
    if (!productoSeleccionado) return;

    const esFavorito = favoritos.some(fav => fav.idArticulo === idProducto);
    const icono = getProductIcon(productoSeleccionado.nombreClasificacion);

    // Llenar modal con información del producto
    document.getElementById('modalProductName').textContent = productoSeleccionado.nomArt;
    document.getElementById('modalProductPrice').textContent = `$${parseFloat(productoSeleccionado.precioArticulo || 0).toFixed(2)}`;
    document.getElementById('modalProductStock').textContent = getStockText(productoSeleccionado.stock);
    document.getElementById('modalProductStock').className = `product-stock-modal ${getStockClass(productoSeleccionado.stock)}`;
    document.getElementById('modalProductBrand').textContent = `Marca: ${productoSeleccionado.marca_nombre || 'Genérica'}`;
    document.getElementById('modalProductCategory').textContent = `Categoría: ${productoSeleccionado.nombreClasificacion || 'General'}`;
    document.getElementById('modalProductModel').textContent = `Modelo: ${productoSeleccionado.modelo || 'No especificado'}`;
    document.getElementById('modalProductUnit').textContent = `Unidad: ${productoSeleccionado.unidad || 'Pieza'}`;

    // Agregar icono al modal
    const modalHeader = document.querySelector('.modal-header');
    if (!modalHeader.querySelector('.modal-icon')) {
        const iconElement = document.createElement('div');
        iconElement.className = 'modal-icon';
        iconElement.innerHTML = icono;
        iconElement.style.fontSize = '2rem';
        iconElement.style.marginRight = '1rem';
        modalHeader.insertBefore(iconElement, modalHeader.querySelector('.modal-title'));
    } else {
        modalHeader.querySelector('.modal-icon').innerHTML = icono;
    }

    // Configurar botón de favoritos
    const favoriteBtn = document.getElementById('modalFavoriteBtn');
    favoriteBtn.innerHTML = esFavorito ?
        '❤️ Remover de Favoritos' :
        '🤍 Agregar a Favoritos';
    favoriteBtn.onclick = () => {
        toggleFavorito(idProducto);
        favoriteBtn.innerHTML = favoritos.some(fav => fav.idArticulo === idProducto) ?
            '❤️ Remover de Favoritos' : '🤍 Agregar a Favoritos';
    };

    // Mostrar modal
    document.getElementById('productModal').style.display = 'block';
}

// Cerrar modal
function cerrarModal() {
    document.getElementById('productModal').style.display = 'none';
    productoSeleccionado = null;
}

// Mostrar sección
function mostrarSeccion(seccion) {
    // Ocultar todas las secciones
    document.querySelectorAll('.content-section').forEach(section => {
        section.classList.remove('active');
    });

    // Remover active de todos los botones
    document.querySelectorAll('.nav-btn').forEach(btn => {
        btn.classList.remove('active');
    });

    // Mostrar sección seleccionada
    document.getElementById(seccion + 'Section').classList.add('active');

    // Activar botón correspondiente
    document.querySelector(`.nav-btn[onclick="mostrarSeccion('${seccion}')"]`).classList.add('active');

    // Si es la sección de favoritos, actualizar
    if (seccion === 'favoritos') {
        mostrarFavoritos();
    }
}

// Limpiar filtros
function limpiarFiltros() {
    document.getElementById('searchInput').value = '';
    document.getElementById('categoriaFilter').value = '';
    document.getElementById('marcaFilter').value = '';
    document.getElementById('ordenFilter').value = 'nombre';
    filtrarProductos();
}

// Actualizar información de resultados
function actualizarInfoResultados() {
    const countElement = document.getElementById('productsCount');
    if (countElement) {
        countElement.textContent = productosFiltrados.length;
    }
}

// Mostrar mensajes
function mostrarMensaje(mensaje, tipo) {
    const container = document.getElementById('messageContainer');

    container.innerHTML = `
        <div class="message ${tipo}">
            ${escapeHtml(mensaje)}
        </div>
    `;

    // Auto-ocultar después de 4 segundos
    setTimeout(() => {
        container.innerHTML = '';
    }, 4000);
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
    const modal = document.getElementById('productModal');
    if (modal && event.target === modal) {
        cerrarModal();
    }
}