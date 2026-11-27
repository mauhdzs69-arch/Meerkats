import 'dart:convert';
import 'package:http/http.dart' as http;

class CatalogosApi {
  static final Uri _url = Uri.parse(
    'http://10.0.2.2/meerkats/api/catalogos.php',
  );

  static Future<Map<String, dynamic>> obtenerCatalogos() async {
    final respuesta = await http.get(
      _url,
      headers: {'Accept': 'application/json'},
    ).timeout(const Duration(seconds: 15));

    if (respuesta.statusCode != 200) {
      throw Exception(
        'No se pudieron cargar los catálogos '
        '(HTTP ${respuesta.statusCode}).',
      );
    }

    final datos = jsonDecode(
      utf8.decode(respuesta.bodyBytes),
    );

    if (datos is! Map<String, dynamic> ||
        datos['tipos_mandado'] is! List ||
        datos['zonas'] is! List) {
      throw const FormatException(
        'El servidor devolvió catálogos con un formato inesperado.',
      );
    }

    return datos;
  }
}