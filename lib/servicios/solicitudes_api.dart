import 'dart:convert';
import 'package:http/http.dart' as http;

import 'sesion_api.dart';

class SolicitudesApi {
  static final Uri _url = Uri.parse(
    'http://10.0.2.2/meerkats/api/crear_solicitud.php',
  );

  static Future<int> crearSolicitud({
    required int idTipo,
    required int idZona,
    required String nombre,
    required String telefono,
    required String origen,
    required String destino,
    required String metodoPago,
    double? latitudOrigen,
    double? longitudOrigen,

  }) async {
    final respuesta = await http.post(
      _url,
      headers: SesionApi.cabeceras,
      body: jsonEncode({
        'id_tipo': idTipo,
        'id_zona': idZona,
        'nombre_contacto': nombre.trim(),
        'telefono_contacto': telefono.trim(),
        'origen': origen.trim(),
        'destino': destino.trim(),
        'metodo_pago': metodoPago,
        'latitud_origen': latitudOrigen,
        'longitud_origen': longitudOrigen,
      }),
    ).timeout(const Duration(seconds: 15));

    final dynamic datos;

    try {
      datos = jsonDecode(utf8.decode(respuesta.bodyBytes));
    } on FormatException {
      throw const FormatException(
        'El servidor devolvió una respuesta inesperada.',
      );
    }

    if (datos is! Map<String, dynamic>) {
      throw const FormatException(
        'El servidor devolvió una respuesta inesperada.',
      );
    }

    if (respuesta.statusCode != 201 || datos['ok'] != true) {
      final mensaje = datos['error'];

      throw Exception(
        mensaje is String
            ? mensaje
            : 'No se pudo confirmar el guardado de la solicitud.',
      );
    }

    final folio = int.tryParse(datos['id_envio'].toString());

    if (folio == null || folio <= 0) {
      throw const FormatException(
        'El servidor no devolvió un folio válido.',
      );
    }

    return folio;
  }
}