/**
 * funciones.js
 * Sistema de Gestión de Pacientes - CCSS
 * Funciones JavaScript nativas del cliente
 */

/**
 * Muestra un cuadro de confirmación antes de eliminar un registro.
 * Se usa en el atributo onsubmit del formulario de eliminación.
 */
function confirmarEliminar(mensaje) {
    return confirm(mensaje || '¿Está seguro de que desea eliminar este registro? Esta acción no se puede deshacer.');
}

/**
 * Cierra automáticamente las alertas flash después de 5 segundos.
 */
document.addEventListener('DOMContentLoaded', function () {
    // Auto-cerrar alertas de éxito después de 5 segundos
    const alertas = document.querySelectorAll('.alerta-success, .alerta-info');
    alertas.forEach(function (alerta) {
        setTimeout(function () {
            alerta.style.transition = 'opacity 0.5s';
            alerta.style.opacity = '0';
            setTimeout(function () { alerta.remove(); }, 500);
        }, 5000);
    });

    // Marcar el enlace activo en el menú lateral
    const rutaActual = window.location.pathname;
    document.querySelectorAll('.nav-link').forEach(function (enlace) {
        if (enlace.getAttribute('href') === rutaActual) {
            enlace.classList.add('activo');
        }
    });

    // Validación básica de JSON en áreas de texto JSON
    document.querySelectorAll('.form-json').forEach(function (campo) {
        campo.addEventListener('blur', function () {
            const valor = this.value.trim();
            if (valor === '' || valor === '{}') return;
            try {
                JSON.parse(valor);
                this.style.borderColor = '#198754';
            } catch (e) {
                this.style.borderColor = '#dc3545';
                // No bloqueamos el envío, el servidor valida
            }
        });
    });
});
