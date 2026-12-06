<?php
// Read database credentials from the server environment, never from source code.
$dbHost = getenv("DB_HOST");
$dbUsername = getenv("DB_USER");
$dbPassword = getenv("DB_PASSWORD");
$database = getenv("DB_NAME");
$dbPortValue = getenv("DB_PORT");
$dbPortValue = $dbPortValue === false || $dbPortValue === "" ? "3306" : $dbPortValue;

if (
    $dbHost === false
    || trim($dbHost) === ""
    || $dbUsername === false
    || trim($dbUsername) === ""
    || $dbPassword === false
    || $dbPassword === ""
    || $database === false
    || trim($database) === ""
    || !is_string($dbPortValue)
    || !preg_match('/^\d{1,5}$/', $dbPortValue)
    || (int) $dbPortValue < 1
    || (int) $dbPortValue > 65535
) {
    error_log("Database configuration is incomplete or invalid.");
    throw new RuntimeException("Database configuration is incomplete or invalid.");
}
$dbPort = (int) $dbPortValue;

// Keep connection failures explicit without logging credentials or exposing them to visitors.
mysqli_report(MYSQLI_REPORT_OFF);
$conn = mysqli_connect($dbHost, $dbUsername, $dbPassword, $database, $dbPort);
if ($conn === false) {
    error_log("Database connection failed: " . mysqli_connect_error());
    throw new RuntimeException("Database connection failed.");
}

if (!mysqli_set_charset($conn, "utf8mb4")) {
    error_log("Database charset setup failed: " . mysqli_error($conn));
    mysqli_close($conn);
    throw new RuntimeException("Database charset setup failed.");
}
?>