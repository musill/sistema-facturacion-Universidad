function cargarCategorias() {
    fetch('/api/cargar_categorias/') // Ajusta la ruta a la que carga las categorías
        .then(response => response.json())
        .then(data => {
            const searchCategory = document.getElementById('searchCategory');
            data.forEach(category => {
                const option = document.createElement('option');
                option.value = category.categoriaID; // Asegúrate de que este sea el campo correcto
                option.innerText = category.nombre; // Asumimos que hay un campo nombre en la categoría
                searchCategory.appendChild(option);
            });
        })
        .catch(error => console.error('Error al cargar categorías:', error)); // Manejo de errores
}

function cargarProductos() {
    fetch('/api/cargar_productos/') // Ajusta la ruta a la que carga los productos
        .then(response => response.json())
        .then(data => {
            const tableBody = document.getElementById("productTable").getElementsByTagName('tbody')[0];
            tableBody.innerHTML = ""; // Limpiar tabla antes de agregar nuevos productos
            data.forEach(product => {
                const row = tableBody.insertRow();
                row.insertCell(0).innerText = product.productoID; // ID del producto
                row.insertCell(1).innerText = product.nombre;
                row.insertCell(2).innerText = product.categoriaID.nombre; // Asumimos que hay una relación con la categoría
                row.insertCell(3).innerText = product.precio;
                row.insertCell(4).innerText = product.stock;

                // Cantidad
                const cantidadCell = row.insertCell(5);
                const cantidadInput = document.createElement("input");
                cantidadInput.type = "number";
                cantidadInput.value = 0; // Valor inicial
                cantidadInput.min = 0;
                cantidadInput.max = product.stock; // No puede ser mayor al stock
                cantidadCell.appendChild(cantidadInput);

                // Validación de cantidad
                cantidadInput.onchange = () => {
                    if (parseInt(cantidadInput.value) > product.stock) {
                        alert('No puede superar el stock disponible');
                        cantidadInput.value = product.stock; // Ajustar al stock máximo
                    }
                    if (parseInt(cantidadInput.value) < 0) {
                        cantidadInput.value = 0; // No permitir cantidades negativas
                    }
                };
            });
        })
        .catch(error => console.error('Error al cargar productos:', error)); // Manejo de errores
}

function buscarProductos() {
    const searchName = document.getElementById('searchName').value.toLowerCase();
    const searchCategory = document.getElementById('searchCategory').value;
    console.log(searchCategory)

    fetch('/api/cargar_productos/') // Ajusta la ruta a la que carga los productos
        .then(response => response.json())
        .then(data => {
            //console.log("Productos cargados:", data); // Imprimir los productos en consola
            const filteredProducts = data.filter(product => {
                const matchesName = product.nombre.toLowerCase().includes(searchName);
                const matchesCategory = searchCategory ? product.categoriaID.categoriaID == searchCategory : true; // Filtrar por ID de categoría si se seleccionó
                return matchesName && matchesCategory;
            });
            const tableBody = document.getElementById("productTable").getElementsByTagName('tbody')[0];
            tableBody.innerHTML = ""; // Limpiar tabla antes de agregar nuevos productos

            filteredProducts.forEach(product => {
                const row = tableBody.insertRow();
                row.insertCell(0).innerText = product.productoID; // ID del producto
                row.insertCell(1).innerText = product.nombre;
                row.insertCell(2).innerText = product.categoriaID.nombre;
                row.insertCell(3).innerText = product.precio;
                row.insertCell(4).innerText = product.stock;

                // Cantidad
                const cantidadCell = row.insertCell(5);
                const cantidadInput = document.createElement("input");
                cantidadInput.type = "number";
                cantidadInput.value = 0; // Valor inicial
                cantidadInput.min = 0;
                cantidadInput.max = product.stock; // No puede ser mayor al stock
                cantidadCell.appendChild(cantidadInput);

                // Validación de cantidad
                cantidadInput.onchange = () => {
                    if (parseInt(cantidadInput.value) > product.stock) {
                        alert('No puede superar el stock disponible');
                        cantidadInput.value = product.stock; // Ajustar al stock máximo
                    }
                    if (parseInt(cantidadInput.value) < 0) {
                        cantidadInput.value = 0; // No permitir cantidades negativas
                    }
                };
            });
        })
        .catch(error => console.error('Error al cargar productos:', error)); // Manejo de errores
    }

    function limpiarBusqueda() {
        // Restablece los campos de búsqueda sin limpiar la tabla
        document.getElementById('searchName').value = '';
        document.getElementById('searchCategory').value = '';
        cargarProductos();
        console.log("Búsqueda limpiada y tabla cargada con todos los productos."); // Confirmación en consola
    }


    document.addEventListener('DOMContentLoaded', () => {
        cargarCategorias(); // Carga las categorías al inicio
        cargarProductos(); // Carga todos los productos al inicio

        document.getElementById('searchButton').addEventListener('click', buscarProductos); 
        document.getElementById('clearButton').addEventListener('click', limpiarBusqueda); // Asigna el botón de limpiar búsqueda
        // Asignar evento para buscar
    });