<?php
// Pilih respons JSON untuk fetch, atau redirect browser untuk submit form biasa.
function api_response($statusCode, $payload, $fallbackLocation)
{
    $acceptHeader = $_SERVER["HTTP_ACCEPT"] ?? "";

    if (strpos($acceptHeader, "application/json") === false) {
        if ($statusCode >= 200 && $statusCode < 300 && isset($payload["redirect"])) {
            header("Location: " . $payload["redirect"]);
        } else {
            header("Location: " . $fallbackLocation);
        }
        exit;
    }

    json_response($statusCode, $payload);
}

// Kirim respons API dalam JSON dengan status HTTP, lalu hentikan proses endpoint.
function json_response($statusCode, $payload)
{
    http_response_code($statusCode);
    header("Content-Type: application/json; charset=utf-8");
    header("Cache-Control: no-store, no-cache, must-revalidate");
    header("X-Content-Type-Options: nosniff");
    echo json_encode($payload, JSON_UNESCAPED_UNICODE);
    exit;
}