import 'package:flutter/material.dart';

import '../widgets/comunes.dart';
import '../widgets/logo.dart';
import '../tema/tema.dart';

import '../servicios/sesion_api.dart';

class Acceso extends StatefulWidget {
  const Acceso({super.key});
  @override
  State<Acceso> createState() => _AccesoState();
}

class _AccesoState extends State<Acceso> {
  final formulario = GlobalKey<FormState>();
  final usuario = TextEditingController();
  final contrasena = TextEditingController();

  bool ocultar = true;
  bool ingresando = false;

  @override
  void dispose() {
    usuario.dispose();
    contrasena.dispose();
    super.dispose();
  }

  Future<void> ingresar() async {
  if (ingresando || !formulario.currentState!.validate()) return;

  setState(() => ingresando = true);

  try {
    final nombre = await SesionApi.ingresar(
      usuario: usuario.text,
      contrasena: contrasena.text,
    );

    if (!mounted) return;
    Navigator.pop(context, nombre);
  } catch (error) {
    if (!mounted) return;

    final mensaje = error.toString().replaceFirst('Exception: ', '');
    aviso(context, mensaje);
  } finally {
    if (mounted) {
      setState(() => ingresando = false);
    }
  }
}

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Iniciar sesión')),
    body: SingleChildScrollView(
      child: Contenido(
        child: Form(
          key: formulario,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Tarjeta(
                child: Column(
                  children: [
                    Logo(tamano: 100),
                    SizedBox(height: 16),
                    Titulo('Bienvenido a Meerkats'),
                    ListTile(
                      leading: Icon(
                        Icons.check_circle_outline,
                        color: turquesa,
                      ),
                      title: Text('Consulta de repartidores'),
                    ),
                    ListTile(
                      leading: Icon(
                        Icons.check_circle_outline,
                        color: turquesa,
                      ),
                      title: Text('Solicitudes de pedidos'),
                    ),
                    ListTile(
                      leading: Icon(
                        Icons.check_circle_outline,
                        color: turquesa,
                      ),
                      title: Text('Acceso a tu cuenta'),
                    ),
                  ],
                ),
              ),
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Regresar al inicio'),
              ),
              const Titulo('Iniciar sesión'),
              const Text('Ingresa tus datos para continuar.'),
              const SizedBox(height: 24),
              TextFormField(
                controller: usuario,
                decoration: const InputDecoration(
                  labelText: 'Usuario',
                  prefixIcon: Icon(Icons.person_outline),
                ),
                validator: obligatorio,
                textInputAction: TextInputAction.next,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: contrasena,
                obscureText: ocultar,
                decoration: InputDecoration(
                  labelText: 'Contraseña',
                  prefixIcon: const Icon(Icons.lock_outline),
                  suffixIcon: IconButton(
                    tooltip: ocultar
                        ? 'Mostrar contraseña'
                        : 'Ocultar contraseña',
                    onPressed: () => setState(() => ocultar = !ocultar),
                    icon: Icon(
                      ocultar ? Icons.visibility : Icons.visibility_off,
                    ),
                  ),
                ),
                validator: obligatorio,
                onFieldSubmitted: (_) => ingresar(),
              ),
              const SizedBox(height: 24),

              FilledButton.icon(
                onPressed: ingresando ? null : ingresar,
                icon: const Icon(Icons.login),
                label: Text(ingresando ? 'Ingresando...' : 'Entrar'),
              ),

              const SizedBox(height: 16),
              
            ],
          ),
        ),
      ),
    ),
  );
}
