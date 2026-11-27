import 'package:flutter/material.dart';

import '../tema/tema.dart';
import 'logo.dart';

class Pie extends StatelessWidget {
  final void Function(int) navegar;
  const Pie({super.key, required this.navegar});
  @override
  Widget build(BuildContext context) => Container(
    width: double.infinity,
    color: azul,
    padding: const EdgeInsets.all(24),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Row(
          children: [
            Logo(tamano: 45),
            SizedBox(width: 12),
            Text(
              'Meerkats',
              style: TextStyle(
                color: Colors.white,
                fontSize: 24,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
        const SizedBox(height: 24),
        const Text(
          'Enlaces',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        for (int i = 0; i < 5; i++)
          TextButton(
            style: TextButton.styleFrom(foregroundColor: Colors.white),
            onPressed: () => navegar(i),
            child: Text(
              [
                'Inicio',
                'Quiénes somos',
                'Repartidores',
                'Comentarios',
                'Contacto',
              ][i],
            ),
          ),
        const SizedBox(height: 16),
        const Text(
          'Contacto',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        const Text(
          'Correo por confirmar\nTeléfono por confirmar\nLunes a viernes',
          style: TextStyle(color: Colors.white),
        ),
        const SizedBox(height: 20),
        const Text(
          'Servicios',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        const Text(
          'Consulta de repartidores\nSolicitudes de pedidos',
          style: TextStyle(color: Colors.white),
        ),
        const SizedBox(height: 20),
        const Text(
          '¿Necesitas ayuda?',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        TextButton(
          style: TextButton.styleFrom(foregroundColor: Colors.white),
          onPressed: () => navegar(4),
          child: const Text('Contacto'),
        ),
      ],
    ),
  );
}
