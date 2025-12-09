// Variables globales
let productos = [];
let marcas = [];
let clasificaciones = [];
let productosFiltrados = [];

// Inicializar cuando el documento esté listo
document.addEventListener('DOMContentLoaded', function () {
    console.log('Iniciando sistema de actualización de productos...');
    cargarProductos();
    cargarMarcas();
    cargarClasificaciones();

    // Inicializar barra de búsqueda
    inicializarBusqueda();
});

// Función simplificada para hacer peticiones
async function hacerPeticion(url) {
    try {
        const response = await fetch(url);
        if (!response.ok) {
            throw new Error(`Error: ${response.status}`);
        }
        return await response.json();
    } catch (error) {
        console.error('Error en petición:', error);
        throw error;
    }
}

// Cargar productos desde la base de datos
async function cargarProductos() {
    try {
        mostrarMensaje('Cargando productos...', 'success');
        const data = await hacerPeticion('php/accionesProductos.php?action=getProducts');

        if (data && data.success) {
            productos = data.data || [];
            productosFiltrados = [...productos];
            console.log('Productos cargados:', productos.length);
            mostrarProductos();
            mostrarMensaje(`Se cargaron ${productos.length} productos`, 'success');
        } else {
            const errorMsg = data ? data.message : 'Error desconocido';
            mostrarMensaje('Error al cargar productos: ' + errorMsg, 'error');
        }
    } catch (error) {
        console.error('Error cargando productos:', error);
        mostrarMensaje('Error de conexión al cargar productos', 'error');
    }
}

// Cargar marcas
async function cargarMarcas() {
    try {
        const data = await hacerPeticion('php/accionesProductos.php?action=getMarcas');

        if (data && data.success) {
            marcas = data.data || [];
            console.log('Marcas cargadas:', marcas.length);
        }
    } catch (error) {
        console.error('Error cargando marcas:', error);
    }
}

// Cargar clasificaciones
async function cargarClasificaciones() {
    try {
        const data = await hacerPeticion('php/accionesProductos.php?action=getClasificaciones');

        if (data && data.success) {
            clasificaciones = data.data || [];
            console.log('Clasificaciones cargadas:', clasificaciones.length);
        }
    } catch (error) {
        console.error('Error cargando clasificaciones:', error);
    }
}

// Inicializar funcionalidad de búsqueda
function inicializarBusqueda() {
    const searchInput = document.getElementById('searchInput');
    const clearSearch = document.getElementById('clearSearch');

    if (searchInput) {
        searchInput.addEventListener('input', function (e) {
            const termino = e.target.value.trim();
            // Mostrar/ocultar botón de limpiar
            if (clearSearch) {
                clearSearch.style.display = termino ? 'flex' : 'none';
            }
            filtrarProductos(termino);
        });

        searchInput.addEventListener('keypress', function (e) {
            if (e.key === 'Enter') {
                e.preventDefault();
                buscarProductos();
            }
        });
    }

    if (clearSearch) {
        clearSearch.addEventListener('click', function () {
            document.getElementById('searchInput').value = '';
            this.style.display = 'none';
            filtrarProductos('');
        });
    }
}

// Filtrar productos por nombre
function filtrarProductos(terminoBusqueda) {
    const termino = terminoBusqueda.toLowerCase().trim();

    if (termino === '') {
        productosFiltrados = [...productos];
    } else {
        productosFiltrados = productos.filter(producto =>
            producto.nomArt.toLowerCase().includes(termino) ||
            (producto.modelo && producto.modelo.toLowerCase().includes(termino)) ||
            (producto.marca_nombre && producto.marca_nombre.toLowerCase().includes(termino)) ||
            (producto.nombreClasificacion && producto.nombreClasificacion.toLowerCase().includes(termino))
        );
    }

    mostrarProductos();
    actualizarContadorResultados(termino);
}

// Actualizar contador de resultados
function actualizarContadorResultados(termino = '') {
    const resultCount = document.getElementById('resultCount');

    if (resultCount) {
        if (termino === '') {
            resultCount.textContent = `Mostrando ${productosFiltrados.length} de ${productos.length} productos`;
        } else {
            resultCount.textContent = `${productosFiltrados.length} resultado(s) de ${productos.length} para "${termino}"`;
        }
    }
}

// Mostrar productos en el grid
function mostrarProductos() {
    const grid = document.getElementById('productsGrid');

    if (!grid) {
        console.error('No se encontró el elemento productsGrid');
        return;
    }

    if (productosFiltrados.length === 0) {
        const searchInput = document.getElementById('searchInput');
        const termino = searchInput ? searchInput.value.trim() : '';

        if (termino === '') {
            grid.innerHTML = '<div class="loading">No hay productos disponibles</div>';
        } else {
            grid.innerHTML = `
                <div class="no-results">
                    <h3>No se encontraron productos</h3>
                    <p>No hay resultados para "${termino}"</p>
                    <button class="clear-search-btn" onclick="document.getElementById('searchInput').value = ''; document.getElementById('clearSearch').style.display = 'none'; filtrarProductos('');">
                        Mostrar todos los productos
                    </button>
                </div>
            `;
        }
        return;
    }

    grid.innerHTML = productosFiltrados.map(producto => `
        <div class="product-card">
            <div class="product-header">
                <h3 class="product-name">${escapeHtml(producto.nomArt)}</h3>
                <span class="product-model">${escapeHtml(producto.modelo || 'Sin modelo')}</span>
            </div>
            <div class="product-details">
                <div class="product-price">$${parseFloat(producto.precioArticulo || 0).toFixed(2)}</div>
                <div class="product-stock">Stock: ${producto.stock || 0}</div>
                <div class="product-unit">Unidad: ${escapeHtml(producto.unidad || 'N/A')}</div>
                ${producto.marca_nombre ? `<div class="product-brand">Marca: ${escapeHtml(producto.marca_nombre)}</div>` : ''}
                ${producto.nombreClasificacion ? `<div class="product-category">Categoría: ${escapeHtml(producto.nombreClasificacion)}</div>` : ''}
            </div>
            <button class="update-btn" onclick="abrirModalEditar(${producto.idArticulo})">
                Actualizar Producto
            </button>
        </div>
    `).join('');

    actualizarContadorResultados();
}

// Abrir modal para editar producto
function abrirModalEditar(idProducto) {
    const producto = productos.find(p => p.idArticulo == idProducto);

    if (!producto) {
        mostrarMensaje('Producto no encontrado', 'error');
        return;
    }

    try {
        // Llenar el formulario con los datos del producto
        document.getElementById('editProductId').value = producto.idArticulo;
        document.getElementById('editNombre').value = producto.nomArt || '';
        document.getElementById('editModelo').value = producto.modelo || '';
        document.getElementById('editPrecio').value = producto.precioArticulo || 0;
        document.getElementById('editStock').value = producto.stock || 0;
        document.getElementById('editUnidad').value = producto.unidad || '';

        // Llenar select de marcas
        const selectMarca = document.getElementById('editMarca');
        if (selectMarca && marcas.length > 0) {
            selectMarca.innerHTML = '<option value="">Seleccionar marca</option>' +
                marcas.map(marca => `
                    <option value="${marca.idMarca}" ${marca.idMarca == producto.idMarca ? 'selected' : ''}>
                        ${escapeHtml(marca.nombre || '')}
                    </option>
                `).join('');
        }

        // Llenar select de clasificaciones
        const selectClasificacion = document.getElementById('editClasificacion');
        if (selectClasificacion && clasificaciones.length > 0) {
            selectClasificacion.innerHTML = '<option value="">Seleccionar clasificación</option>' +
                clasificaciones.map(clas => `
                    <option value="${clas.idClasificacion}" ${clas.idClasificacion == producto.idClasificacion ? 'selected' : ''}>
                        ${escapeHtml(clas.nombreClasificacion || '')}
                    </option>
                `).join('');
        }

        // Mostrar modal
        document.getElementById('editModal').style.display = 'block';
    } catch (error) {
        console.error('Error al abrir modal:', error);
        mostrarMensaje('Error al cargar el formulario de edición', 'error');
    }
}

// Cerrar modal
function closeModal() {
    document.getElementById('editModal').style.display = 'none';
}

// Manejar envío del formulario de edición
document.getElementById('editProductForm').addEventListener('submit', async function (e) {
    e.preventDefault();

    const idProducto = document.getElementById('editProductId').value;
    if (!idProducto) {
        mostrarMensaje('ID de producto no válido', 'error');
        return;
    }

    const formData = new FormData(this);

    try {
        const response = await fetch(`php/accionesProductos.php?action=updateProduct&id=${idProducto}`, {
            method: 'POST',
            body: formData
        });

        const data = await response.json();

        if (data && data.success) {
            mostrarMensaje('Producto actualizado correctamente', 'success');
            closeModal();
            await cargarProductos(); // Recargar la lista
        } else {
            const errorMsg = data ? data.message : 'Error desconocido';
            mostrarMensaje('Error al actualizar: ' + errorMsg, 'error');
        }
    } catch (error) {
        console.error('Error al actualizar producto:', error);
        mostrarMensaje('Error de conexión al actualizar', 'error');
    }
});

// Función para buscar productos (puede ser llamada desde el HTML)
function buscarProductos() {
    const searchInput = document.getElementById('searchInput');
    if (searchInput) {
        filtrarProductos(searchInput.value);
    }
}

// Volver al menú
function volverAlMenu() {
    window.location.href = './registrar_ventas.html';
}

// Mostrar mensajes
function mostrarMensaje(mensaje, tipo) {
    const container = document.getElementById('messageContainer');
    if (!container) {
        console.error('No se encontró el contenedor de mensajes');
        return;
    }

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
    const modal = document.getElementById('editModal');
    if (modal && event.target === modal) {
        closeModal();
    }
}