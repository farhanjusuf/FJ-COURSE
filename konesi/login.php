<?php
// Endpoint API login: memeriksa kredensial dan membuat session bila cocok.
if (session_status() !== PHP_SESSION_ACTIVE) {
    session_set_cookie_params([
        "httponly" => true,
        "secure" => isset($_SERVER["HTTPS"]) && $_SERVER["HTTPS"] !== "off",
        "samesite" => "Lax",
    ]);
    session_start();
}
require __DIR__ . "/json_response.php";

// Endpoint ini hanya menerima data form dengan metode POST.
if ($_SERVER["REQUEST_METHOD"] !== "POST") {
    api_response(405, ["success" => false, "message" => "Metode permintaan tidak didukung."], "../index.php?error=error");
}

$sessionToken = $_SESSION["csrf_token"] ?? "";
$submittedToken = $_POST["csrf_token"] ?? "";
// Tolak permintaan yang tidak berasal dari form login pada session ini.
if ($sessionToken === "" || !hash_equals($sessionToken, $submittedToken)) {
    api_response(403, ["success" => false, "message" => "Sesi form tidak valid. Muat ulang halaman lalu coba lagi."], "../index.php?error=error");
}

try {
    require __DIR__ . "/koneksi.php";
} catch (RuntimeException $error) {
    api_response(500, ["success" => false, "message" => "Login belum dapat diproses. Silakan coba lagi."], "../index.php?error=error");
}

$username = trim($_POST["username"] ?? "");
$password = $_POST["password"] ?? "";
$role = $_POST["role"] ?? "student";
if (!in_array($role, ["student", "admin"], true)) {
    api_response(422, ["success" => false, "message" => "Jenis akun tidak valid."], "../index.php?error=error");
}

if ($username === "" || $password === "") {
    api_response(422, ["success" => false, "message" => "Nama dan password wajib diisi."], "../index.php?error=error");
}

$stmt = mysqli_prepare(
    $conn,
    "SELECT id, username, password_hash, role FROM users WHERE username = ? AND role = ?"
);
if ($stmt === false) {
    error_log(mysqli_error($conn));
    api_response(500, ["success" => false, "message" => "Login belum dapat diproses. Silakan coba lagi."], "../index.php?error=error");
}

if (!mysqli_stmt_bind_param($stmt, "ss", $username, $role)) {
    error_log(mysqli_stmt_error($stmt));
    mysqli_stmt_close($stmt);
    api_response(500, ["success" => false, "message" => "Login belum dapat diproses. Silakan coba lagi."], "../index.php?error=error");
}
if (
    !mysqli_stmt_execute($stmt)
    || !mysqli_stmt_store_result($stmt)
    || !mysqli_stmt_bind_result($stmt, $userId, $storedUsername, $storedHash, $storedRole)
) {
    error_log(mysqli_stmt_error($stmt));
    mysqli_stmt_close($stmt);
    api_response(500, ["success" => false, "message" => "Login belum dapat diproses. Silakan coba lagi."], "../index.php?error=error");
}

// Password yang diketik diverifikasi terhadap hash yang tersimpan, bukan dibandingkan sebagai teks biasa.
if (mysqli_stmt_fetch($stmt) && password_verify($password, $storedHash)) {
    mysqli_stmt_close($stmt);
    // Ganti ID session setelah login untuk mengurangi risiko session fixation.
    session_regenerate_id(true);
    $_SESSION["user_id"] = $userId;
    $_SESSION["username"] = $storedUsername;
    $_SESSION["role"] = $storedRole;
    $_SESSION["csrf_token"] = bin2hex(random_bytes(32));

    api_response(200, [
        "success" => true,
        "message" => "Login berhasil.",
        "redirect" => "../index.php?page=home",
    ], "../index.php?error=error");
}

mysqli_stmt_close($stmt);
api_response(401, ["success" => false, "message" => "Nama pengguna atau password salah. Silakan coba lagi."], "../index.php?error=invalid");