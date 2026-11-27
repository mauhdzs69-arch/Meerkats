<?php
// 1. Indicar que la respuesta será JSON (datos, no una página HTML).
header('Content-Type: application/json; charset=utf-8');
header('Cache-Control: no-store');
if ($_SERVER['REQUEST_METHOD'] !== 'GET') {
    header('Allow: GET');
    http_response_code(405);
    echo json_encode(['error' => 'Usa GET para consultar los catálogos.']);
    exit;
}

// 2. Conectar y consultar los dos catálogos públicos.
require_once __DIR__ . '/../clases/conexion.php';
try {
    $db = (new conexion())->getConexion();
    $tipos = $db->query('SELECT id_tipo, nombre_tipo FROM tipos_mandado ORDER BY nombre_tipo');
    $zonas = $db->query('SELECT id_zona, nombre_zona, precio_base FROM zonas ORDER BY nombre_zona');
    if (!$tipos || !$zonas) throw new RuntimeException('Consulta no disponible');

    // 3. Convertir los resultados en arreglos y enviarlos como JSON.
    echo json_encode([
        'tipos_mandado' => $tipos->fetch_all(MYSQLI_ASSOC),
        'zonas' => $zonas->fetch_all(MYSQLI_ASSOC)
    ], JSON_UNESCAPED_UNICODE);
} catch (Throwable $error) {
    http_response_code(500);
    echo json_encode(['error' => 'No se pudieron cargar los catálogos.']);
}
