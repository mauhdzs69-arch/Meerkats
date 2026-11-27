// Muestra el último comentario mientras esta pantalla está abierta.
import 'package:flutter/material.dart';

import '../widgets/comunes.dart';

class Comentarios extends StatefulWidget {
  const Comentarios({super.key});
  @override
  State<Comentarios> createState() => _ComentariosState();
}

class _ComentariosState extends State<Comentarios> {
  final formulario = GlobalKey<FormState>();
  final nombre = TextEditingController();
  final comentario = TextEditingController();
  String? ultimoComentario;

  @override
  void dispose() {
    nombre.dispose();
    comentario.dispose();
    super.dispose();
  }

  void enviar() {
    if (!formulario.currentState!.validate()) return;
    setState(
      () =>
          ultimoComentario = '${nombre.text.trim()}: ${comentario.text.trim()}',
    );
    nombre.clear();
    comentario.clear();
    formulario.currentState!.reset();
    aviso(context, 'Comentario agregado en esta demostración');
  }

  @override
  Widget build(BuildContext context) => Contenido(
    child: Form(
      key: formulario,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Titulo('Comentarios'),
          const Text('Cuéntanos cómo podemos mejorar el servicio.'),
          const SizedBox(height: 24),
          TextFormField(
            controller: nombre,
            validator: obligatorio,
            maxLength: 60,
            decoration: const InputDecoration(labelText: 'Nombre'),
          ),
          const SizedBox(height: 16),
          TextFormField(
            controller: comentario,
            validator: obligatorio,
            maxLines: 4,
            maxLength: 300,
            decoration: const InputDecoration(
              labelText: 'Comentario',
              alignLabelWithHint: true,
            ),
          ),
          const SizedBox(height: 20),
          FilledButton.icon(
            onPressed: enviar,
            icon: const Icon(Icons.send_outlined),
            label: const Text('Enviar comentario'),
          ),
          const SizedBox(height: 24),
          if (ultimoComentario != null)
            Tarjeta(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Último comentario',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  Text(ultimoComentario!),
                ],
              ),
            ),
        ],
      ),
    ),
  );
}
