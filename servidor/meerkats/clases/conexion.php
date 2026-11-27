<?php
class conexion
{
    private $host;
    private $user;
    private $pass;
    private $bd;
    private $con;

    public function __construct() {
        // Conexión local de XAMPP. Cambia estos datos si tu MySQL usa otra clave.
        $this->host = "localhost";
        $this->user = "root";
        $this->pass = "";
        $this->bd = "meerkats";
        try {
            $this->con = mysqli_connect($this->host, $this->user, $this->pass, $this->bd);
            if (!$this->con) throw new RuntimeException('No se pudo conectar a la base de datos.');
            $this->con->set_charset('utf8mb4');
        } catch (mysqli_sql_exception $error) {
            throw new RuntimeException('No se pudo conectar con MySQL.', (int)$error->getCode(), $error);
        }
    }

    private function identificarCampoDuplicado($mensaje) {
        $mensaje = strtolower($mensaje);

        $campos = [
            "tarjeta_circulacion",
            "matricula",
            "licencia",
            "tel_cli",
            "tel_rep",
            "correo"
        ];

        foreach ($campos as $campo) {
            if (strpos($mensaje, strtolower($campo)) !== false) {
                return $campo;
            }
        }

        return "duplicado";
    }

    public function consultaSimple($sql) {
        try {
            $resultado = mysqli_query($this->con, $sql);
        } catch (mysqli_sql_exception $e) {
            if ((int)$e->getCode() === 1062) {
                return $this->identificarCampoDuplicado($e->getMessage());
            }

            return false;
        }

        if ($resultado === true) {
            return true;
        }

        if (mysqli_errno($this->con) === 1062) {
            return $this->identificarCampoDuplicado(mysqli_error($this->con));
        }

        return false;
    }

    public function consultaRetorno($sql) {
        return mysqli_query($this->con, $sql);
    }

    public function getConexion() {
        return $this->con;
    }
}
?>
