import 'package:flutter/material.dart';

import '../datos/datos_demo.dart';
import '../tema/tema.dart';
import '../widgets/comunes.dart';

class Repartidores extends StatelessWidget {
  final void Function(String) alSolicitar;
  const Repartidores({super.key, required this.alSolicitar});
  @override
  Widget build(BuildContext context) => Contenido(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Titulo('Repartidores'),
        const Text('Consulta las opciones disponibles y elige tu servicio.'),
        const SizedBox(height: 12),
        const Text(
          'Datos de ejemplo para el prototipo.',
          style: TextStyle(fontSize: 14),
        ),
        const SizedBox(height: 20),
        for (final repartidor in repartidores)
          Tarjeta(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Icon(Icons.delivery_dining, size: 76, color: azul),
                const SizedBox(height: 12),
                Text(
                  repartidor.nombre,
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const SizedBox(height: 8),
                Text(
                  repartidor.disponible ? 'Disponible' : 'Ocupado',
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    color: azul,
                  ),
                ),
                const SizedBox(height: 12),
                Text('Teléfono: ${repartidor.telefono}'),
                const Text('Precio base desde \$25 MXN'),
                const SizedBox(height: 16),
                FilledButton.icon(
                  onPressed: repartidor.disponible
                      ? () => alSolicitar(repartidor.nombre)
                      : null,
                  icon: const Icon(Icons.inventory_2_outlined),
                  label: Text(
                    repartidor.disponible
                        ? 'Solicitar servicio'
                        : 'No disponible',
                  ),
                ),
              ],
            ),
          ),
      ],
    ),
  );
}
