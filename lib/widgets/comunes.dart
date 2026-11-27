import 'package:flutter/material.dart';

import '../tema/tema.dart';

class Contenido extends StatelessWidget {
  final Widget child;
  const Contenido({super.key, required this.child});
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.all(20),
    child: Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 700),
        child: child,
      ),
    ),
  );
}

class Tarjeta extends StatelessWidget {
  final Widget child;
  const Tarjeta({super.key, required this.child});
  @override
  Widget build(BuildContext context) => Container(
    width: double.infinity,
    margin: const EdgeInsets.only(bottom: 16),
    padding: const EdgeInsets.all(20),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(18),
      border: Border.all(color: azul.withAlpha(35)),
    ),
    child: child,
  );
}

class Titulo extends StatelessWidget {
  final String texto;
  const Titulo(this.texto, {super.key});
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 16),
    child: Text(texto, style: Theme.of(context).textTheme.headlineSmall),
  );
}

void aviso(BuildContext context, String texto) {
  ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(texto)));
}

String? obligatorio(String? valor) {
  if (valor == null || valor.trim().isEmpty) return 'Completa este campo';
  return null;
}

String? validarTelefono(String? valor) {
  if (!RegExp(r'^\d{10}$').hasMatch(valor?.trim() ?? '')) {
    return 'Escribe un teléfono de 10 números';
  }
  return null;
}
