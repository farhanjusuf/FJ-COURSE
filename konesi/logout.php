<?php
// Endpoint API logout: memvalidasi permintaan lalu menghapus session pengguna.
if (session_status() !== PHP_SESSION_ACTIVE) {
    session_set_cookie_params([
        "httponly" => true,
        "secure" => isset($_SERVER["HTTPS"]) && $_SERVER["HTTPS"] !== "off",
        "samesite" => "Lax",
    ]);
    session_start();
}
require __DIR__ . "/json_response.php";

// Logout mengubah status session, jadi hanya boleh dilakukan melalui POST.
if ($_SERVER["REQUEST_METHOD"] !== "POST") {
    api_response(405, ["success" => false, "message" => "Metode permintaan tidak didukung."], "../index.php?page=home");
}

$sessionToken = $_SESSION["csrf_token"] ?? "";
$submittedToken = $_POST["csrf_token"] ?? "";

// Token CSRF mencegah situs lain memaksa browser melakukan logout.
if ($sessionToken === "" || !hash_equals($sessionToken, $submittedToken)) {
    api_response(403, ["success" => false, "message" => "Permintaan logout tidak valid."], "../index.php?page=home");
}

$_SESSION = [];

// Hapus cookie session dari browser sebelum menghancurkan data session di server.
if (ini_get("session.use_cookies")) {
    $cookie = session_get_cookie_params();
    setcookie(session_name(), "", [
        "expires" => time() - 42000,
        "path" => $cookie["path"],
        "domain" => $cookie["domain"],
        "secure" => $cookie["secure"],
        "httponly" => $cookie["httponly"],
        "samesite" => $cookie["samesite"] ?? "Lax",
    ]);
}

session_destroy();
api_response(200, [
    "success" => true,
    "message" => "Anda sudah logout.",
    "redirect" => "../index.php?logged_out=1",
], "../index.php?logged_out=1");