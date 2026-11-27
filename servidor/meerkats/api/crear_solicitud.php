<?php
header('Content-Type: application/json; charset=utf-8');
header('Cache-Control: no-store');

function responder(int $codigo, array $datos): void {
    http_response_code($codigo);
    echo json_encode($datos, JSON_UNESCAPED_UNICODE);
    exit;
}

// Solo aceptar envíos de datos.
if ($_SERVER['REQUEST_METHOD'] !== 'POST') {
    header('Allow: POST');
    responder(405, ['error' => 'Usa POST para crear una solicitud.']);
}

// Comprobar la sesión antes de procesar la solicitud.
session_name('MEERKATS_MOVIL');

session_start([
    'use_strict_mode' => true,
    'use_only_cookies' => true,
    'cookie_httponly' => true,
    'cookie_samesite' => 'Lax',
    'cookie_path' => '/meerkats/api/',
    'cookie_secure' => !empty($_SERVER['HTTPS'])
        && $_SERVER['HTTPS'] !== 'off',
]);

if (!isset($_SESSION['usuario'])) {
    session_write_close();

    responder(401, [
        'error' => 'Debes iniciar sesión para enviar una solicitud.'
    ]);
}

// Caducar después de 30 minutos sin actividad.
$ultimaActividad = (int) ($_SESSION['ultima_actividad'] ?? 0);

if (time() - $ultimaActividad > 1800) {
    $_SESSION = [];
    session_destroy();

    responder(401, [
        'error' => 'Tu sesión venció. Cierra sesión y vuelve a ingresar.'
    ]);
}

$_SESSION['ultima_actividad'] = time();
session_write_close();

// Leer el JSON enviado por Flutter.
try {
    $datos = json_decode(
        file_get_contents('php://input'),
        true,
        512,
        JSON_THROW_ON_ERROR
    );
} catch (JsonException $error) {
    responder(400, ['error' => 'El contenido enviado no es JSON válido.']);
}

if (!is_array($datos)) {
    responder(400, ['error' => 'Debes enviar los datos de la solicitud.']);
}

// Comprobar los campos de texto y sus longitudes.
$limites = [
    'nombre_contacto' => [2, 254],
    'telefono_contacto' => [10, 10],
    'origen' => [1, 1000],
    'destino' => [1, 1000],
    'metodo_pago' => [1, 20]
];

foreach ($limites as $campo => [$minimo, $maximo]) {
    if (!isset($datos[$campo]) || !is_string($datos[$campo])) {
        responder(422, ['error' => "Falta o es inválido el campo: $campo."]);
    }

    $datos[$campo] = trim($datos[$campo]);
    $longitud = preg_match_all('/./us', $datos[$campo]);

    if ($longitud === false ||
        $longitud < $minimo ||
        $longitud > $maximo) {
        responder(422, ['error' => "Revisa la longitud del campo: $campo."]);
    }
}

if (!preg_match('/^[0-9]{10}$/', $datos['telefono_contacto'])) {
    responder(422, ['error' => 'El teléfono debe tener 10 dígitos.']);
}

if (!in_array(
    $datos['metodo_pago'],
    ['Efectivo', 'Transferencia'],
    true
)) {
    responder(422, ['error' => 'Método de pago inválido.']);
}

// Validar los identificadores.
$idTipo = filter_var(
    $datos['id_tipo'] ?? null,
    FILTER_VALIDATE_INT,
    ['options' => ['min_range' => 1]]
);

$idZona = filter_var(
    $datos['id_zona'] ?? null,
    FILTER_VALIDATE_INT,
    ['options' => ['min_range' => 1]]
);

if ($idTipo === false || $idZona === false) {
    responder(422, ['error' => 'Selecciona un tipo de mandado y una zona válidos.']);
}

// La ubicación es opcional, pero ambas coordenadas deben venir juntas.
$latitud = $datos['latitud_origen'] ?? null;
$longitud = $datos['longitud_origen'] ?? null;

if (($latitud === null) !== ($longitud === null)) {
    responder(422, [
        'error' => 'Debes enviar ambas coordenadas o ninguna.'
    ]);
}

if ($latitud !== null) {
    if (!is_numeric($latitud) || !is_numeric($longitud)) {
        responder(422, [
            'error' => 'Las coordenadas deben ser números.'
        ]);
    }

    $latitud = (float) $latitud;
    $longitud = (float) $longitud;

    if (!is_finite($latitud) || !is_finite($longitud) ||
        $latitud < -90 || $latitud > 90 ||
        $longitud < -180 || $longitud > 180) {
        responder(422, [
            'error' => 'Las coordenadas están fuera del rango válido.'
        ]);
    }
}

try {
    mysqli_report(MYSQLI_REPORT_ERROR | MYSQLI_REPORT_STRICT);
    require_once __DIR__ . '/../clases/conexion.php';

    $db = (new conexion())->getConexion();

    // Confirmar que el tipo y la zona existen.
    $consulta = $db->prepare(
        'SELECT
            EXISTS(SELECT 1 FROM tipos_mandado WHERE id_tipo = ?),
            EXISTS(SELECT 1 FROM zonas WHERE id_zona = ?)'
    );
    $consulta->bind_param('ii', $idTipo, $idZona);
    $consulta->execute();

    $existeTipo = 0;
    $existeZona = 0;

    $consulta->bind_result($existeTipo, $existeZona);
    $consulta->fetch();
    $consulta->close();

    if (!$existeTipo || !$existeZona) {
        responder(422, ['error' => 'El tipo de mandado o la zona no existen.']);
    }

    // Los valores se envían separados de la instrucción SQL.
        $consulta = $db->prepare(
        "INSERT INTO solicitudes (
            id_tipo,
            id_zona,
            nombre_contacto,
            telefono_contacto,
            origen,
            destino,
            metodo_pago,
            latitud_origen,
            longitud_origen,
            estado
        ) VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, 'Pendiente')"
    );

    $consulta->bind_param(
        'iisssssdd',
        $idTipo,
        $idZona,
        $datos['nombre_contacto'],
        $datos['telefono_contacto'],
        $datos['origen'],
        $datos['destino'],
        $datos['metodo_pago'],
        $latitud,
        $longitud
    );

    $consulta->execute();
    $folio = $db->insert_id;
    $consulta->close();

    responder(201, [
        'ok' => true,
        'id_envio' => $folio,
        'mensaje' => 'Solicitud guardada correctamente.'
    ]);
} catch (Throwable $error) {
    error_log('Error al crear solicitud: ' . $error->getMessage());

    responder(500, [
        'error' => 'No se pudo guardar la solicitud.'
    ]);
}