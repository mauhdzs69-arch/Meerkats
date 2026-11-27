// Formulario local con campos obligatorios y resumen del servicio.
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../servicios/catalogos_api.dart';
import '../widgets/comunes.dart';
import '../servicios/solicitudes_api.dart';
import 'dart:async';
import 'package:geolocator/geolocator.dart';

class Solicitud extends StatefulWidget {
  final String? repartidor;
  const Solicitud({super.key, this.repartidor});
  @override
  State<Solicitud> createState() => _SolicitudState();
}

class _SolicitudState extends State<Solicitud> {
  final formulario = GlobalKey<FormState>();
  final nombre = TextEditingController();
  final telefono = TextEditingController();
  final origen = TextEditingController();
  final destino = TextEditingController();

  String? tipo;
  String? zona;
  String pago = 'Efectivo';

  bool enviando = false;
  bool obteniendoUbicacion = false;
  double? latitudOrigen;
  double? longitudOrigen;

    List<String> tipos = [];
  Map<String, double> zonas = {};
  Map<String, int> idsTipos = {};
  Map<String, int> idsZonas = {};
  bool cargandoCatalogos = true;
  String? errorCatalogos;

  @override
  void initState() {
    super.initState();
    cargarCatalogos();
  }

  Future<void> cargarCatalogos() async {
    setState(() {
      cargandoCatalogos = true;
      errorCatalogos = null;
    });

    try {
      final datos = await CatalogosApi.obtenerCatalogos();
      
      final nuevosIdsTipos = <String, int>{};
      final nuevosIdsZonas = <String, int>{};

for (final dato in datos['tipos_mandado'] as List) {
  nuevosIdsTipos[dato['nombre_tipo'].toString()] =
      int.parse(dato['id_tipo'].toString());
}

for (final dato in datos['zonas'] as List) {
  nuevosIdsZonas[dato['nombre_zona'].toString()] =
      int.parse(dato['id_zona'].toString());
}
      final nuevosTipos = (datos['tipos_mandado'] as List)
          .map((dato) => dato['nombre_tipo'].toString())
          .toList();

      final nuevasZonas = <String, double>{};

      for (final dato in datos['zonas'] as List) {
        nuevasZonas[dato['nombre_zona'].toString()] =
            double.parse(dato['precio_base'].toString());
      }

      if (nuevosTipos.isEmpty || nuevasZonas.isEmpty) {
        throw const FormatException('Los catálogos están vacíos.');
      }

      if (!mounted) return;

      setState(() {
        tipos = nuevosTipos;
        zonas = nuevasZonas;
        idsTipos = nuevosIdsTipos;
        idsZonas = nuevosIdsZonas;
        cargandoCatalogos = false;
      });
    } catch (_) {
      if (!mounted) return;

      setState(() {
        cargandoCatalogos = false;
        errorCatalogos =
            'No pudimos cargar los catálogos. '
            'Comprueba que Laragon esté encendido e intenta de nuevo.';
      });
    }
  }

  @override
  void dispose() {
    nombre.dispose();
    telefono.dispose();
    origen.dispose();
    destino.dispose();
    super.dispose();
  }

  Future<void> usarMiUbicacion() async {
    if (obteniendoUbicacion || enviando) return;

    setState(() => obteniendoUbicacion = true);

    try {
      final activo = await Geolocator.isLocationServiceEnabled();

      if (!mounted) return;

      if (!activo) {
        aviso(context, 'Activa la ubicación en los ajustes del emulador.');
        return;
      }

      var permiso = await Geolocator.checkPermission();

      if (!mounted) return;

      if (permiso == LocationPermission.denied) {
        permiso = await Geolocator.requestPermission();
      }

      if (!mounted) return;

      if (permiso == LocationPermission.deniedForever) {
        aviso(
          context,
          'El permiso está bloqueado. Puedes habilitarlo en '
          'Ajustes > Aplicaciones > Meerkats > Permisos.',
        );
        return;
      }

      if (permiso != LocationPermission.whileInUse &&
          permiso != LocationPermission.always) {
        aviso(
          context,
          'No se autorizó la ubicación. Puedes escribir la dirección.',
        );
        return;
      }

      final posicion = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
          timeLimit: Duration(seconds: 20),
        ),
      );

      if (!mounted) return;

      setState(() {
        latitudOrigen = posicion.latitude;
        longitudOrigen = posicion.longitude;
      });

      aviso(context, 'Ubicación obtenida correctamente.');
    } on TimeoutException {
      if (!mounted) return;

      aviso(
        context,
        'No se recibió una ubicación a tiempo. '
        'Comprueba la ubicación simulada del emulador.',
      );
    } catch (_) {
      if (!mounted) return;

      aviso(
        context,
        'No se pudo obtener la ubicación. '
        'Puedes continuar escribiendo la dirección.',
      );
    } finally {
      if (mounted) {
        setState(() => obteniendoUbicacion = false);
      }
    }
  }

  Future<void> enviar() async {
    if (enviando) return;
    if (!formulario.currentState!.validate()) return;

    final idTipo = idsTipos[tipo];
    final idZona = idsZonas[zona];

    if (idTipo == null || idZona == null) {
      aviso(context, 'Selecciona un tipo de mandado y una zona.');
      return;
    }

    setState(() => enviando = true);

    late final int folio;

    try {
      
      folio = await SolicitudesApi.crearSolicitud(
        idTipo: idTipo,
        idZona: idZona,
        nombre: nombre.text,
        telefono: telefono.text,
        origen: origen.text,
        destino: destino.text,
        metodoPago: pago,
        latitudOrigen: latitudOrigen,
        longitudOrigen: longitudOrigen,
      );
    } catch (error) {
      if (!mounted) return;

      setState(() => enviando = false);

      await showDialog<void>(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text('No se confirmó el guardado'),
          content: Text(
            '${error.toString().replaceFirst('Exception: ', '')}\n\n'
            'Si se perdió la conexión o se agotó el tiempo de espera, '
            'revisa la base de datos antes de enviar otra vez '
            'para evitar duplicados.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Aceptar'),
            ),
          ],
        ),
      );

      return;
    }

    if (!mounted) return;

    await showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        title: const Text('Solicitud guardada'),
        content: Text(
          'Tu folio es: $folio\n\n'
          'Estado: Pendiente.\n'
          'La solicitud está pendiente de asignación; '
          'todavía no se ha notificado a un repartidor.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Aceptar'),
          ),
        ],
      ),
    );

    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Solicitar servicio')),
    body: cargandoCatalogos
    ? const Center(child: CircularProgressIndicator())
    : errorCatalogos != null
        ? Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    errorCatalogos!,
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 16),
                  FilledButton(
                    onPressed: cargarCatalogos,
                    child: const Text('Reintentar'),
                  ),
                ],
              ),
            ),
          )
        : SingleChildScrollView(

      child: Contenido(
        child: Form(
          key: formulario,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Titulo('Cuéntanos qué necesitas'),
              Text(
                widget.repartidor == null
                    ? 'Solicitud general: pendiente de asignación.'
                    : 'Repartidor elegido: ${widget.repartidor}',
              ),
              const SizedBox(height: 24),
              TextFormField(
                controller: nombre,
                validator: obligatorio,
                textInputAction: TextInputAction.next,
                decoration: const InputDecoration(labelText: 'Nombre'),
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: telefono,
                validator: validarTelefono,
                keyboardType: TextInputType.phone,
                maxLength: 10,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                decoration: const InputDecoration(labelText: 'Teléfono'),
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<String>(
                decoration: const InputDecoration(labelText: 'Tipo de mandado'),
                items: tipos
                    .map(
                      (dato) =>
                          DropdownMenuItem(value: dato, child: Text(dato)),
                    )
                    .toList(),
                validator: obligatorio,
                isExpanded: true,
                onChanged: (valor) => setState(() => tipo = valor),
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<String>(
                decoration: const InputDecoration(labelText: 'Zona de entrega'),
                items: zonas.keys
                    .map(
                      (dato) =>
                          DropdownMenuItem(value: dato, child: Text(dato)),
                    )
                    .toList(),
                validator: obligatorio,
                isExpanded: true,
                onChanged: (valor) => setState(() => zona = valor),
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: origen,
                validator: obligatorio,
                maxLines: 2,
                decoration: const InputDecoration(
                  labelText: 'Dirección de origen',
                ),
              ),
              const SizedBox(height: 8),
              
              TextButton.icon(
                onPressed: obteniendoUbicacion || enviando
                  ? null
                  : usarMiUbicacion,
                icon: const Icon(Icons.my_location),
                label: Text(
                  obteniendoUbicacion
                    ? 'Obteniendo ubicación…'
                    : 'Usar mi ubicación',
              ),
              ),
              if (latitudOrigen != null && longitudOrigen != null)
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Text(
                  'Ubicación de origen:\n'
                  'Latitud: ${latitudOrigen!.toStringAsFixed(7)}\n'
                  'Longitud: ${longitudOrigen!.toStringAsFixed(7)}',
              ),
      ),
              const SizedBox(height: 16),
              TextFormField(
                controller: destino,
                validator: obligatorio,
                maxLines: 2,
                decoration: const InputDecoration(
                  labelText: 'Dirección de entrega',
                ),
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<String>(
                initialValue: 'Efectivo',
                decoration: const InputDecoration(labelText: 'Método de pago'),
                items: const [
                  DropdownMenuItem(value: 'Efectivo', child: Text('Efectivo')),
                  DropdownMenuItem(
                    value: 'Transferencia',
                    child: Text('Transferencia'),
                  ),
                ],
                onChanged: (valor) => setState(() => pago = valor!),
              ),
              const SizedBox(height: 24),
              Tarjeta(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Titulo('Resumen de tu mandado'),
                    Text('Tipo: ${tipo ?? 'Sin seleccionar'}'),
                    Text('Zona: ${zona ?? 'Sin seleccionar'}'),
                    Text('Pago: $pago'),
                    Text(
                      zona == null
                          ? 'Precio base: sin seleccionar'
                          : 'Precio base: \$${zonas[zona]!.toStringAsFixed(2)} MXN',
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'El repartidor confirmará el costo final del servicio.',
                    ),
                  ],
                ),
              ),
              FilledButton.icon(
                onPressed: enviando ? null : enviar,
                icon: const Icon(Icons.send_outlined),
                label: Text(
                  enviando ? 'Enviando…' : 'Enviar solicitud',
  ),
),
            ],
          ),
        ),
      ),
    ),
  );
}
