<?php

function profile_photo_directory(): string
{
    return __DIR__ . DIRECTORY_SEPARATOR . "profile-photos";
}

function profile_photo_path(?string $fileName): ?string
{
    if ($fileName === null || !preg_match('/^[a-f0-9]{32}\.(jpg|png|webp)$/', $fileName)) {
        return null;
    }

    $directory = realpath(profile_photo_directory());
    $path = realpath(profile_photo_directory() . DIRECTORY_SEPARATOR . $fileName);
    if (
        $directory === false
        || $path === false
        || !is_file($path)
        || strpos($path, $directory . DIRECTORY_SEPARATOR) !== 0
    ) {
        return null;
    }

    return $path;
}

function profile_store_uploaded_photo(array $upload): string
{
    $uploadError = $upload["error"] ?? UPLOAD_ERR_NO_FILE;
    if (!is_int($uploadError)) {
        throw new InvalidArgumentException("Data foto tidak valid.");
    }
    if ($uploadError !== UPLOAD_ERR_OK) {
        $messages = [
            UPLOAD_ERR_INI_SIZE => "Ukuran foto melebihi batas server.",
            UPLOAD_ERR_FORM_SIZE => "Ukuran foto terlalu besar.",
            UPLOAD_ERR_PARTIAL => "Foto tidak terkirim secara lengkap. Coba lagi.",
            UPLOAD_ERR_NO_FILE => "Pilih foto profil terlebih dahulu.",
            UPLOAD_ERR_NO_TMP_DIR => "Folder sementara server tidak tersedia.",
            UPLOAD_ERR_CANT_WRITE => "Foto tidak dapat disimpan oleh server.",
            UPLOAD_ERR_EXTENSION => "Pengiriman foto dihentikan oleh server.",
        ];
        $message = $messages[$uploadError] ?? "Foto gagal diunggah. Coba lagi.";
        if (in_array($uploadError, [UPLOAD_ERR_NO_TMP_DIR, UPLOAD_ERR_CANT_WRITE, UPLOAD_ERR_EXTENSION], true)) {
            throw new RuntimeException($message);
        }
        throw new InvalidArgumentException($message);
    }

    $temporaryPath = $upload["tmp_name"] ?? "";
    $fileSize = $upload["size"] ?? 0;
    if (
        !is_string($temporaryPath)
        || !is_uploaded_file($temporaryPath)
        || !is_int($fileSize)
        || $fileSize < 1
        || $fileSize > 2 * 1024 * 1024
    ) {
        throw new InvalidArgumentException("Foto harus berukuran maksimal 2 MB.");
    }

    $imageInfo = @getimagesize($temporaryPath);
    $fileInfo = finfo_open(FILEINFO_MIME_TYPE);
    if ($imageInfo === false || $fileInfo === false) {
        if ($fileInfo !== false) {
            finfo_close($fileInfo);
        }
        throw new InvalidArgumentException("File yang dipilih bukan foto yang valid.");
    }
    $mimeType = finfo_file($fileInfo, $temporaryPath);
    finfo_close($fileInfo);

    $allowedImages = [
        "image/jpeg" => ["extension" => "jpg", "type" => IMAGETYPE_JPEG],
        "image/png" => ["extension" => "png", "type" => IMAGETYPE_PNG],
        "image/webp" => ["extension" => "webp", "type" => IMAGETYPE_WEBP],
    ];
    if (
        !is_string($mimeType)
        || !isset($allowedImages[$mimeType])
        || $imageInfo[2] !== $allowedImages[$mimeType]["type"]
        || $imageInfo[0] > 6000
        || $imageInfo[1] > 6000
        || $imageInfo[0] * $imageInfo[1] > 16000000
    ) {
        throw new InvalidArgumentException("Gunakan foto JPEG, PNG, atau WebP dengan dimensi maksimal 6000 × 6000 piksel.");
    }

    $directory = profile_photo_directory();
    if (!is_dir($directory) && !@mkdir($directory, 0750) && !is_dir($directory)) {
        error_log("Unable to create the profile photo directory.");
        throw new RuntimeException("Folder foto profil tidak dapat disiapkan.");
    }

    $fileName = bin2hex(random_bytes(16)) . "." . $allowedImages[$mimeType]["extension"];
    $destination = $directory . DIRECTORY_SEPARATOR . $fileName;
    if (!@move_uploaded_file($temporaryPath, $destination)) {
        error_log("Unable to move an uploaded profile photo into storage.");
        throw new RuntimeException("Foto profil gagal disimpan.");
    }

    return $fileName;
}

function profile_delete_photo(?string $fileName): void
{
    $path = profile_photo_path($fileName);
    if ($path !== null && !unlink($path)) {
        error_log("Unable to remove replaced profile photo: " . basename($path));
    }
}
