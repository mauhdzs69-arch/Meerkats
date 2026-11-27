<?php
header('Content-Type: application/json; charset=utf-8');
header('Cache-Control: no-store');

if ($_SERVER['REQUEST_METHOD'] !== 'POST') {
    header('Allow: POST');
    http_response_code(405);

    echo json_encode([
        'error' => 'Usa POST para cerrar sesión.'
    ], JSON_UNESCAPED_UNICODE);
    exit;
}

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

// Eliminar los datos de la sesión.
$_SESSION = [];

// Indicar al cliente que elimine la cookie.
$configuracion = session_get_cookie_params();

setcookie(session_name(), '', [
    'expires' => time() - 3600,
    'path' => $configuracion['path'],
    'domain' => $configuracion['domain'],
    'secure' => $configuracion['secure'],
    'httponly' => $configuracion['httponly'],
    'samesite' => $configuracion['samesite'],
]);

session_destroy();

echo json_encode([
    'ok' => true,
    'mensaje' => 'Sesión cerrada.'
], JSON_UNESCAPED_UNICODE);