<?php
// Endpoint API untuk validasi data dan pembuatan akun baru.
if (session_status() !== PHP_SESSION_ACTIVE) {
    session_set_cookie_params([
        "httponly" => true,
        "secure" => isset($_SERVER["HTTPS"]) && $_SERVER["HTTPS"] !== "off",
        "samesite" => "Lax",
    ]);
    session_start();
}
require __DIR__ . "/json_response.php";

// Endpoint API hanya menerima pengiriman form dengan metode POST.
if ($_SERVER["REQUEST_METHOD"] !== "POST") {
    api_response(405, ["success" => false, "message" => "Metode permintaan tidak didukung."], "../index.php?page=register&error=error");
}

$sessionToken = $_SESSION["csrf_token"] ?? "";
$submittedToken = $_POST["csrf_token"] ?? "";
// Pastikan permintaan pendaftaran membawa token dari session form yang benar.
if ($sessionToken === "" || !hash_equals($sessionToken, $submittedToken)) {
    api_response(403, ["success" => false, "message" => "Sesi form tidak valid. Muat ulang halaman lalu coba lagi."], "../index.php?page=register&error=error");
}

$username = trim($_POST["username"] ?? "");
$password = $_POST["password"] ?? "";
$passwordConfirmation = $_POST["password_confirmation"] ?? "";
$birthDate = $_POST["birth_date"] ?? "";
$role = $_POST["role"] ?? "student";
$provinceId = $_POST["province_id"] ?? "";
$regencyId = $_POST["regency_id"] ?? "";
$districtId = $_POST["district_id"] ?? "";

if ($role !== "student" || strcasecmp($username, "FJadmin") === 0) {
    api_response(403, ["success" => false, "message" => "Registrasi hanya tersedia untuk pelajar."], "../index.php?page=register&error=error");
}
if (
    !is_string($provinceId)
    || !preg_match('/^\d{2}$/', $provinceId)
    || !is_string($regencyId)
    || !preg_match('/^\d{2}\.\d{2}$/', $regencyId)
    || !is_string($districtId)
    || !preg_match('/^\d{2}\.\d{2}\.\d{2}$/', $districtId)
) {
    api_response(422, ["success" => false, "message" => "Pilih provinsi, kabupaten/kota, dan kecamatan."], "../index.php?page=register&error=region");
}

$usernameLength = preg_match_all('/./us', $username);
if ($username === "" || $usernameLength === false || $usernameLength > 100) {
    api_response(422, ["success" => false, "message" => "Nama wajib diisi dan maksimal 100 karakter."], "../index.php?page=register&error=username");
}
if (strlen($password) < 8) {
    api_response(422, ["success" => false, "message" => "Password harus terdiri dari minimal 8 karakter."], "../index.php?page=register&error=password");
}
if ($password !== $passwordConfirmation) {
    api_response(422, ["success" => false, "message" => "Konfirmasi password tidak sama."], "../index.php?page=register&error=confirmation");
}
if (!preg_match('/^\d{4}-\d{2}-\d{2}$/', $birthDate)) {
    api_response(422, ["success" => false, "message" => "Tanggal lahir tidak valid."], "../index.php?page=register&error=birthdate");
}
$birthDateValue = DateTimeImmutable::createFromFormat("!Y-m-d", $birthDate);
$birthDateErrors = DateTimeImmutable::getLastErrors();
if (
    $birthDateValue === false
    || ($birthDateErrors !== false && ($birthDateErrors["warning_count"] > 0 || $birthDateErrors["error_count"] > 0))
    || $birthDateValue > new DateTimeImmutable("today")
    || $birthDateValue < (new DateTimeImmutable("today"))->modify("-100 years")
) {
    api_response(422, ["success" => false, "message" => "Tanggal lahir tidak valid atau terlalu lama."], "../index.php?page=register&error=birthdate");
}

try {
    require __DIR__ . "/koneksi.php";
} catch (RuntimeException $error) {
    api_response(500, ["success" => false, "message" => "Akun belum dapat dibuat. Silakan coba lagi."], "../index.php?page=register&error=error");
}

$regionStmt = mysqli_prepare(
    $conn,
    "SELECT d.id
     FROM regions_districts d
     INNER JOIN regions_regencies r ON r.id = d.regency_id
     WHERE d.id = ? AND r.id = ? AND r.province_id = ?
     LIMIT 1"
);
if (
    $regionStmt === false
    || !mysqli_stmt_bind_param($regionStmt, "sss", $districtId, $regencyId, $provinceId)
    || !mysqli_stmt_execute($regionStmt)
) {
    if ($regionStmt !== false) {
        error_log(mysqli_stmt_error($regionStmt));
        mysqli_stmt_close($regionStmt);
    } else {
        error_log(mysqli_error($conn));
    }
    api_response(500, ["success" => false, "message" => "Data wilayah gagal diverifikasi."], "../index.php?page=register&error=error");
}
mysqli_stmt_store_result($regionStmt);
$validRegion = mysqli_stmt_num_rows($regionStmt) === 1;
mysqli_stmt_close($regionStmt);
if (!$validRegion) {
    api_response(422, ["success" => false, "message" => "Kombinasi wilayah tidak valid."], "../index.php?page=register&error=region");
}

// Simpan hash password agar password asli tidak tersimpan di database.
$passwordHash = password_hash($password, PASSWORD_DEFAULT);
$stmt = mysqli_prepare(
    $conn,
    "INSERT INTO users (username, password_hash, role, birth_date, province_id, regency_id, district_id)
     VALUES (?, ?, 'student', ?, ?, ?, ?)"
);
if ($stmt === false) {
    error_log(mysqli_error($conn));
    api_response(500, ["success" => false, "message" => "Akun belum dapat dibuat. Silakan coba lagi."], "../index.php?page=register&error=error");
}

if (
    !mysqli_stmt_bind_param($stmt, "ssssss", $username, $passwordHash, $birthDate, $provinceId, $regencyId, $districtId)
    || !mysqli_stmt_execute($stmt)
) {
    if (mysqli_errno($conn) === 1062) {
        mysqli_stmt_close($stmt);
        api_response(409, ["success" => false, "message" => "Nama tersebut sudah digunakan. Silakan pilih nama lain."], "../index.php?page=register&error=duplicate");
    }

    error_log(mysqli_error($conn));
    mysqli_stmt_close($stmt);
    api_response(500, ["success" => false, "message" => "Akun belum dapat dibuat. Silakan coba lagi."], "../index.php?page=register&error=error");
}

session_regenerate_id(true);
// Login otomatis setelah akun berhasil dibuat.
$_SESSION["user_id"] = mysqli_insert_id($conn);
$_SESSION["username"] = $username;
$_SESSION["role"] = "student";
$_SESSION["csrf_token"] = bin2hex(random_bytes(32));
mysqli_stmt_close($stmt);

api_response(201, [
    "success" => true,
    "message" => "Akun berhasil dibuat.",
    "redirect" => "../index.php?page=home",
], "../index.php?page=register&error=error");