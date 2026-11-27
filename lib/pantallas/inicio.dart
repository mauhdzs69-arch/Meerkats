// Pantalla principal: controla el menú y la sesión de prueba.
import 'package:flutter/material.dart';

import '../tema/tema.dart';
import '../widgets/comunes.dart';
import '../widgets/logo.dart';
import '../widgets/pie.dart';
import 'informacion.dart';
import 'repartidores.dart';
import 'comentarios.dart';
import 'acceso.dart';
import 'solicitud.dart';

import '../servicios/sesion_api.dart';

class Inicio extends StatefulWidget {
  const Inicio({super.key});
  @override
  State<Inicio> createState() => _InicioState();
}

class _InicioState extends State<Inicio> {
  int seccion = 0;
  String? usuario;
  bool menuAbierto = false;
  bool cerrandoSesion = false;
  final desplazamiento = ScrollController();

  @override
  void dispose() {
    desplazamiento.dispose();
    super.dispose();
  }

  Future<void> salir() async {
  if (cerrandoSesion) return;

  setState(() => cerrandoSesion = true);

  try {
    await SesionApi.cerrarSesion();

    if (!mounted) return;

    setState(() {
      usuario = null;
      seccion = 0;
      menuAbierto = false;
    });

    aviso(context, 'Sesión cerrada.');
  } catch (error) {
    if (!mounted) return;

    aviso(
      context,
      error.toString().replaceFirst('Exception: ', ''),
    );
  } finally {
    if (mounted) {
      setState(() => cerrandoSesion = false);
    }
  }
}

  void navegar(int numero) {
    setState(() {
      seccion = numero;
      menuAbierto = false;
    });
    if (desplazamiento.hasClients) desplazamiento.jumpTo(0);
  }

  Future<bool> entrar() async {
    if (usuario != null) return true;
    final nombre = await Navigator.push<String>(
      context,
      MaterialPageRoute(builder: (_) => const Acceso()),
    );
    if (!mounted || nombre == null) return false;
    setState(() => usuario = nombre);
    return true;
  }

  Future<void> solicitar([String? repartidor]) async {
    if (!await entrar() || !mounted) return;
    await Navigator.push<void>(
      context,
      MaterialPageRoute(builder: (_) => Solicitud(repartidor: repartidor)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final titulos = [
      'Inicio',
      'Quiénes somos',
      'Repartidores',
      'Comentarios',
      'Contacto',
    ];
    final iconos = [
      Icons.home_outlined,
      Icons.groups_outlined,
      Icons.delivery_dining,
      Icons.chat_bubble_outline,
      Icons.phone_outlined,
    ];
    final paginas = <Widget>[
      Portada(verRepartidores: () => navegar(2), solicitar: () => solicitar()),
      const Nosotros(),
      Repartidores(alSolicitar: solicitar),
      const Comentarios(),
      Contacto(verRepartidores: () => navegar(2), solicitar: () => solicitar()),
    ];
    return Scaffold(
      appBar: AppBar(
        title: const Row(
          children: [
            Logo(tamano: 38),
            SizedBox(width: 10),
            Text('Meerkats', style: TextStyle(fontWeight: FontWeight.bold)),
          ],
        ),
        actions: [
          IconButton(
            tooltip: menuAbierto ? 'Cerrar menú' : 'Abrir menú',
            onPressed: () => setState(() => menuAbierto = !menuAbierto),
            icon: Icon(menuAbierto ? Icons.close : Icons.menu),
          ),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            if (usuario != null)
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 10,
                ),
                color: turquesa.withAlpha(20),
                child: Text('Hola, $usuario'),
              ),
            Expanded(
              child: SingleChildScrollView(
                controller: desplazamiento,
                child: Column(
                  children: [
                    if (menuAbierto)
                      Container(
                        color: azul,
                        child: Column(
                          children: [
                            for (int i = 0; i < titulos.length; i++)
                              Material(
                                color: azul,
                                child: ListTile(
                                  leading: Icon(iconos[i], color: Colors.white),
                                  title: Text(
                                    titulos[i],
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontWeight: seccion == i
                                          ? FontWeight.bold
                                          : FontWeight.normal,
                                    ),
                                  ),
                                  selected: seccion == i,
                                  selectedTileColor: turquesa,
                                  onTap: () => navegar(i),
                                ),
                              ),
                            Padding(
                              padding: const EdgeInsets.all(20),
                              child: SizedBox(
                                width: double.infinity,
                                child: FilledButton.icon(
                                        onPressed: cerrandoSesion
                                        ? null
                                        : () async {
                                           if (usuario == null) {
                                          setState(() => menuAbierto = false);
                                          await entrar();
                                          } else {
                                          await salir();
                                          }
                                          },
                                        icon: Icon(
                                          usuario == null ? Icons.login : Icons.logout,
                                           ),
                                         label: Text(
                                            cerrandoSesion
                                            ? 'Cerrando sesión...'
                                            : usuario == null
                                                ? 'Iniciar sesión'
                                                : 'Cerrar sesión',
                                      ),
                                    ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    paginas[seccion],
                    Pie(navegar: navegar),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class Portada extends StatelessWidget {
  final VoidCallback verRepartidores;
  final VoidCallback solicitar;
  const Portada({
    super.key,
    required this.verRepartidores,
    required this.solicitar,
  });
  @override
  Widget build(BuildContext context) => Contenido(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: 20),
        Text(
          'Tu mandado,\nen buenas manos.',
          style: Theme.of(context).textTheme.headlineLarge,
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 16),
        const Text(
          'Encuentra repartidores locales y solicita tu servicio de forma rápida y sencilla.',
        ),
        const SizedBox(height: 24),
        FilledButton.icon(
          onPressed: verRepartidores,
          icon: const Icon(Icons.delivery_dining),
          label: const Text('Ver repartidores'),
        ),
        const SizedBox(height: 12),
        OutlinedButton.icon(
          onPressed: solicitar,
          icon: const Icon(Icons.add_box_outlined),
          label: const Text('Solicitar servicio'),
        ),
        const Padding(
          padding: EdgeInsets.all(28),
          child: Column(
            children: [
              Logo(tamano: 160),
              Text(
                'Meerkats',
                style: TextStyle(
                  fontSize: 26,
                  fontWeight: FontWeight.bold,
                  color: azul,
                ),
              ),
            ],
          ),
        ),
        acceso(
          Icons.delivery_dining,
          'Repartidores locales',
          'Consulta sus datos y disponibilidad.',
        ),
        acceso(
          Icons.search,
          'Consulta rápida',
          'Revisa las opciones de servicio y sus precios.',
        ),
        acceso(
          Icons.inventory_2_outlined,
          'Solicitar servicio',
          'Envía tu solicitud y espera la confirmación.',
        ),
      ],
    ),
  );

  Widget acceso(IconData icono, String titulo, String texto) {
    return Tarjeta(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icono, color: turquesa, size: 32),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  titulo,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    color: azul,
                  ),
                ),
                Text(texto),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
