import 'package:flutter/material.dart';

import '../datos/datos_demo.dart';
import '../tema/tema.dart';
import '../widgets/comunes.dart';

class Nosotros extends StatelessWidget {
  const Nosotros({super.key});
  @override
  Widget build(BuildContext context) => Contenido(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Titulo('Quiénes somos'),
        const Text(
          'Conoce al equipo detrás de Meerkats',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 22,
            color: azul,
          ),
        ),
        const SizedBox(height: 12),
        const Text(
          'Somos un grupo de estudiantes que busca facilitar los mandados '
          'y conectar a las personas con repartidores locales de forma rápida y sencilla.',
        ),
        const SizedBox(height: 24),
        const Titulo('Nuestro equipo'),
        for (final nombre in integrantes)
          Tarjeta(
            child: Column(
              children: [
                const CircleAvatar(
                  radius: 34,
                  backgroundColor: fondo,
                  child: Icon(Icons.person_outline, size: 36, color: azul),
                ),
                const SizedBox(height: 12),
                Text(
                  nombre,
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                const Text('Desarrollo del proyecto'),
              ],
            ),
          ),
      ],
    ),
  );
}

class Contacto extends StatelessWidget {
  final VoidCallback verRepartidores;
  final VoidCallback solicitar;
  const Contacto({
    super.key,
    required this.verRepartidores,
    required this.solicitar,
  });
  @override
  Widget build(BuildContext context) => Contenido(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Titulo('Contáctanos'),
        const Text(
          'Consulta la información del servicio y prepara los datos de tu envío.',
        ),
        const SizedBox(height: 20),
        Tarjeta(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Titulo('Contacto de Meerkats'),
              const ListTile(
                contentPadding: EdgeInsets.zero,
                leading: Icon(Icons.email_outlined, color: azul),
                title: Text('Correo'),
                subtitle: Text('Por confirmar'),
              ),
              const ListTile(
                contentPadding: EdgeInsets.zero,
                leading: Icon(Icons.phone_outlined, color: azul),
                title: Text('Teléfono'),
                subtitle: Text('Por confirmar'),
              ),
              const ListTile(
                contentPadding: EdgeInsets.zero,
                leading: Icon(Icons.schedule, color: azul),
                title: Text('Horario'),
                subtitle: Text('Lunes a viernes'),
              ),
              const SizedBox(height: 12),
              FilledButton(
                onPressed: verRepartidores,
                child: const Text('Ver repartidores'),
              ),
              const SizedBox(height: 12),
              OutlinedButton(
                onPressed: solicitar,
                child: const Text('Solicitar servicio'),
              ),
            ],
          ),
        ),
        const Tarjeta(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Titulo('Información para clientes'),
              Text(
                '1. Datos del receptor',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              Text('Ten a la mano su nombre y teléfono.'),
              SizedBox(height: 16),
              Text(
                '2. Dirección del envío',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              Text('Escribe una dirección clara y agrega referencias.'),
              SizedBox(height: 16),
              Text(
                '3. Indicaciones',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              Text('Describe qué se debe recoger o entregar.'),
            ],
          ),
        ),
      ],
    ),
  );
}
