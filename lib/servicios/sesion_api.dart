import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

class SesionApi {
  static const String baseUrl = 'http://10.0.2.2/meerkats/api';

  static String? _cookie;

  static Map<String, String> get cabeceras => {
    'Content-Type': 'application/json; charset=utf-8',
    'Accept': 'application/json',
    'Cookie': _cookie ?? '',
  };

  static Future<String> ingresar({
    required String usuario,
    required String contrasena,
  }) async {
    _cookie = null;

    late final http.Response respuesta;

    try {
      respuesta = await http
          .post(
            Uri.parse('$baseUrl/login.php'),
            headers: cabeceras,
            body: jsonEncode({
              'usuario': usuario.trim(),
              'contrasena': contrasena,
            }),
          )
          .timeout(const Duration(seconds: 15));
    } on TimeoutException {
      throw Exception('El servidor tardó demasiado. Intenta nuevamente.');
    } on http.ClientException {
      throw Exception(
        'No se pudo conectar con el servidor. Comprueba Laragon.',
      );
    }

    dynamic datos;

    try {
      datos = jsonDecode(utf8.decode(respuesta.bodyBytes));
    } on FormatException {
      throw Exception('El servidor devolvió una respuesta no válida.');
    }

    if (datos is! Map<String, dynamic>) {
      throw Exception('La respuesta del servidor no tiene el formato esperado.');
    }

    if (respuesta.statusCode != 200 || datos['ok'] != true) {
      final mensaje = datos['error'];

      throw Exception(
        mensaje is String ? mensaje : 'No se pudo iniciar sesión.',
      );
    }

    final nombre = datos['nombre'];

    if (nombre is! String || nombre.trim().isEmpty) {
      throw Exception('El servidor no devolvió el nombre del usuario.');
    }

    final cookies = respuesta.headers['set-cookie'] ?? '';
    final coincidencia = RegExp(
      r'(?:^|,\s*)MEERKATS_MOVIL=([^;,\s]+)',
    ).firstMatch(cookies);

    if (coincidencia == null) {
      throw Exception('No se recibió la sesión. Intenta nuevamente.');
    }

    _cookie = 'MEERKATS_MOVIL=${coincidencia.group(1)}';

    return nombre;
  }

  static Future<void> cerrarSesion() async {
  late final http.Response respuesta;

  try {
    respuesta = await http
        .post(
          Uri.parse('$baseUrl/logout.php'),
          headers: cabeceras,
        )
        .timeout(const Duration(seconds: 15));
  } on TimeoutException {
    throw Exception('No se confirmó el cierre. Intenta nuevamente.');
  } on http.ClientException {
    throw Exception('No se pudo conectar. Comprueba Laragon y reintenta.');
  }

  dynamic datos;

  try {
    datos = jsonDecode(utf8.decode(respuesta.bodyBytes));
  } on FormatException {
    throw Exception('El servidor devolvió una respuesta no válida.');
  }

  if (respuesta.statusCode != 200 ||
      datos is! Map<String, dynamic> ||
      datos['ok'] != true) {
    throw Exception('No se confirmó el cierre de sesión.');
  }

  limpiarSesionLocal();
}

  static void limpiarSesionLocal() {
    _cookie = null;
  }
}