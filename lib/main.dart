// Punto de entrada de la aplicación.
import 'package:flutter/material.dart';

import 'pantallas/inicio.dart';
import 'tema/tema.dart';

void main() => runApp(const MeerkatsApp());

class MeerkatsApp extends StatelessWidget {
  const MeerkatsApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Meerkats',
      debugShowCheckedModeBanner: false,
      theme: crearTema(),
      home: const Inicio(),
    );
  }
}
