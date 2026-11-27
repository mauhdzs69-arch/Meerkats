<?php
header('Content-Type: application/json; charset=utf-8');
header('Cache-Control: no-store');

function responder(int $codigo, array $datos): void
{
    http_response_code($codigo);
    echo json_encode($datos, JSON_UNESCAPED_UNICODE);
    exit;
}

if ($_SERVER['REQUEST_METHOD'] !== 'POST') {
    header('Allow: POST');
    responder(405, ['error' => 'Usa POST para iniciar sesión.']);
}

try {
    $datos = json_decode(
        file_get_contents('php://input'),
        true,
        512,
        JSON_THROW_ON_ERROR
    );
} catch (JsonException $error) {
    responder(400, ['error' => 'Los datos enviados no son válidos.']);
}

if (
    !is_array($datos) ||
    !is_string($datos['usuario'] ?? null) ||
    !is_string($datos['contrasena'] ?? null)
) {
    responder(422, ['error' => 'Escribe el usuario y la contraseña.']);
}

$usuario = trim($datos['usuario']);
$contrasena = $datos['contrasena'];

if (
    $usuario === '' ||
    $contrasena === '' ||
    strlen($usuario) > 200 ||
    strlen($contrasena) > 1024
) {
    responder(422, ['error' => 'Revisa el usuario y la contraseña.']);
}

try {
    mysqli_report(MYSQLI_REPORT_ERROR | MYSQLI_REPORT_STRICT);
    require_once __DIR__ . '/../clases/conexion.php';

    $db = (new conexion())->getConexion();

    // Los datos del usuario se envían separados de la consulta.
    $consulta = $db->prepare(
        'SELECT `user`, `pass`, `nombre`
         FROM `usuarios`
         WHERE `user` = ?
         LIMIT 1'
    );

    $consulta->bind_param('s', $usuario);
    $consulta->execute();

    $cuenta = $consulta->get_result()->fetch_assoc();
    $consulta->close();

    if (
        !$cuenta ||
        !password_verify($contrasena, $cuenta['pass'])
    ) {
        responder(401, [
            'error' => 'Usuario o contraseña incorrectos.'
        ]);
    }

    // Sesión independiente para la app móvil.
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

    session_regenerate_id(true);

    $_SESSION = [
        'usuario' => $cuenta['user'],
        'nombre' => $cuenta['nombre'],
        'ultima_actividad' => time(),
    ];

    responder(200, [
        'ok' => true,
        'usuario' => $cuenta['user'],
        'nombre' => $cuenta['nombre'],
    ]);
} catch (Throwable $error) {
    error_log('Error de acceso móvil: ' . $error->getMessage());

    responder(500, [
        'error' => 'No se pudo iniciar sesión. Intenta nuevamente.'
    ]);
}