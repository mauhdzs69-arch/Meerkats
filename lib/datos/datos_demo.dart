// Datos locales de muestra. Al cerrar la app se reinician.
class Repartidor {
  final String nombre;
  final String telefono;
  final bool disponible;
  const Repartidor(this.nombre, this.telefono, this.disponible);
}

const repartidores = [
  Repartidor('Luis Pérez', '9191234567', true),
  Repartidor('Ana López', '9192345678', true),
  Repartidor('Carlos Ruiz', '9193456789', false),
];

const integrantes = [
  'Jorge Alberto Gómez Jiménez',
  'Alan Geovany Gómez Méndez',
  'Eduardo Mauricio Sánchez Hernández',
  'Maylin Alica Molina Sánchez',
  'Erasmo Avisai Nájera Morales',
];

const tipos = [
  'Compra de alimentos',
  'Entrega de paquete',
  'Compra de farmacia',
];
const zonas = {'Centro': 25.0, 'Zona norte': 35.0, 'Zona sur': 40.0};
