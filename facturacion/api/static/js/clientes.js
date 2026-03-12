function buscarCliente() {
    const nombre = document.getElementById('nombreInput').value;
    const apellido = document.getElementById('apellidoInput').value;

    // Verifica que los campos no estén vacíos
    if (!nombre || !apellido) {
        alert("Por favor, complete ambos campos.");
        return;
    }

    fetch(`/api/buscar_cliente/?nombre1=${nombre}&apellido1=${apellido}`)
        .then(response => {
            if (!response.ok) {
                throw new Error('Network response was not ok');
            }
            return response.json();
        })
        .then(clientes => {
            const resultadosDiv = document.getElementById('resultadosBusqueda');
            resultadosDiv.innerHTML = '';

            if (clientes.length === 0) {
                resultadosDiv.innerHTML = '<p>No se encontraron clientes.</p>';
            } else {
                clientes.forEach(cliente => {
                    const clienteDiv = document.createElement('div');
                    clienteDiv.classList.add('cliente-item', 'p-2', 'border', 'mb-2');
                    clienteDiv.innerText = `${cliente.cedula} - ${cliente.nombre1} ${cliente.apellido1}`;

                    clienteDiv.onclick = () => {
                        seleccionarCliente(cliente);
                        $('#buscarClienteModal').modal('hide');
                    };

                    resultadosDiv.appendChild(clienteDiv);
                });
            }
        })
        .catch(error => console.error('Error en la búsqueda:', error));
}

function seleccionarCliente(cliente) {
    const clienteInfoDiv = document.getElementById('clienteInfo');
    clienteInfoDiv.innerHTML = `
        <p><strong>Cédula:</strong> ${cliente.cedula}</p>
        <p><strong>Nombre:</strong> ${cliente.nombre1} ${cliente.apellido1}</p>
        <p><strong>Email:</strong> ${cliente.email || 'No disponible'}</p>
        <p><strong>Teléfono:</strong> ${cliente.celular || 'No disponible'}</p>
    `;
}
