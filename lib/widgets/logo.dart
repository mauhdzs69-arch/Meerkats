import 'package:flutter/material.dart';

class Logo extends StatelessWidget {
  final double tamano;

  const Logo({super.key, this.tamano = 80});

  @override
  Widget build(BuildContext context) => Image.asset(
    'assets/images/meerkats-simbolo.png',
    width: tamano,
    height: tamano,
    fit: BoxFit.contain,
    semanticLabel: 'Logo de Meerkats',
  );
}