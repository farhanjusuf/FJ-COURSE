<?php
if (session_status() !== PHP_SESSION_ACTIVE) {
    session_set_cookie_params([
        "httponly" => true,
        "secure" => isset($_SERVER["HTTPS"]) && $_SERVER["HTTPS"] !== "off",
        "samesite" => "Lax",
    ]);
    session_start();
}

if (!isset($_SESSION["csrf_token"])) {
    $_SESSION["csrf_token"] = bin2hex(random_bytes(32));
}

if (isset($_GET["api"])) {
    require __DIR__ . "/konesi/json_response.php";

    $api = $_GET["api"];
    if (!is_string($api)) {
        json_response(404, ["success" => false, "message" => "Endpoint tidak ditemukan."]);
    }

    if ($api === "profile-photo") {
        $photoUserId = $_GET["user_id"] ?? "";
        if (
            ($_SERVER["REQUEST_METHOD"] ?? "") !== "GET"
            || !isset($_SESSION["user_id"])
            || !in_array($_SESSION["role"] ?? "", ["student", "admin"], true)
            || !is_string($photoUserId)
            || !preg_match('/^[1-9]\d*$/', $photoUserId)
        ) {
            json_response(403, ["success" => false, "message" => "Akses foto profil tidak diizinkan."]);
        }

        try {
            require __DIR__ . "/konesi/koneksi.php";
        } catch (RuntimeException $error) {
            json_response(503, ["success" => false, "message" => "Foto profil belum dapat dimuat."]);
        }

        $requestedUserId = (int) $photoUserId;
        if (
            ($_SESSION["role"] ?? "") === "student"
            && $requestedUserId !== (int) $_SESSION["user_id"]
        ) {
            json_response(403, ["success" => false, "message" => "Akses foto profil tidak diizinkan."]);
        }

        $photoStmt = mysqli_prepare(
            $conn,
            "SELECT role, profile_photo FROM users WHERE id = ? LIMIT 1"
        );
        if (
            $photoStmt === false
            || !mysqli_stmt_bind_param($photoStmt, "i", $requestedUserId)
            || !mysqli_stmt_execute($photoStmt)
            || !mysqli_stmt_bind_result($photoStmt, $photoRole, $photoFileName)
        ) {
            error_log("Profile photo lookup failed: " . mysqli_error($conn));
            json_response(500, ["success" => false, "message" => "Foto profil gagal dimuat."]);
        }
        $photoFound = mysqli_stmt_fetch($photoStmt);
        mysqli_stmt_close($photoStmt);
        if (!$photoFound || $photoRole !== "student") {
            json_response(404, ["success" => false, "message" => "Foto profil tidak ditemukan."]);
        }

        require_once __DIR__ . "/konesi/profile_photos.php";
        $photoPath = profile_photo_path($photoFileName);
        if ($photoPath === null) {
            json_response(404, ["success" => false, "message" => "Foto profil belum tersedia."]);
        }
        $photoInfo = @getimagesize($photoPath);
        $fileInfo = finfo_open(FILEINFO_MIME_TYPE);
        $photoMimeType = $fileInfo === false ? false : finfo_file($fileInfo, $photoPath);
        if ($fileInfo !== false) {
            finfo_close($fileInfo);
        }
        if (
            $photoInfo === false
            || !in_array($photoMimeType, ["image/jpeg", "image/png", "image/webp"], true)
            || $photoInfo["mime"] !== $photoMimeType
        ) {
            error_log("Stored profile photo failed image validation for user " . $requestedUserId);
            json_response(500, ["success" => false, "message" => "Foto profil tidak dapat ditampilkan."]);
        }
        $photoContents = @file_get_contents($photoPath);
        if ($photoContents === false) {
            error_log("Unable to read profile photo for user " . $requestedUserId);
            json_response(500, ["success" => false, "message" => "Foto profil gagal dimuat."]);
        }
        mysqli_close($conn);
        header("Content-Type: " . $photoMimeType);
        header("Content-Length: " . strlen($photoContents));
        header("Cache-Control: private, no-store");
        header("X-Content-Type-Options: nosniff");
        header('Content-Disposition: inline; filename="profile-photo"');
        echo $photoContents;
        exit;
    }

    if (in_array($api, ["learning", "progress", "profile", "lesson-complete", "start-assessment", "finish-assessment", "answer"], true)) {
        $method = $_SERVER["REQUEST_METHOD"] ?? "";
        $methodAllowed = $api === "profile"
            ? in_array($method, ["GET", "POST"], true)
            : $method === (in_array($api, ["learning", "progress"], true) ? "GET" : "POST");
        if (
            !$methodAllowed
            || !isset($_SESSION["user_id"])
            || ($_SESSION["role"] ?? "") !== "student"
        ) {
            json_response(403, ["success" => false, "message" => "Akses tidak diizinkan."]);
        }

        if ($method === "POST") {
            $submittedToken = $_POST["csrf_token"] ?? "";
            if (!is_string($submittedToken) || !hash_equals($_SESSION["csrf_token"], $submittedToken)) {
                json_response(403, ["success" => false, "message" => "Sesi form tidak valid. Muat ulang halaman lalu coba lagi."]);
            }
        }

        try {
            require __DIR__ . "/konesi/koneksi.php";
        } catch (RuntimeException $error) {
            $message = $api === "profile"
                ? "Profil belum dapat dimuat."
                : "Materi belajar belum dapat dimuat.";
            json_response(503, ["success" => false, "message" => $message]);
        }

        $studentId = (int) $_SESSION["user_id"];
        require_once __DIR__ . "/konesi/assessment.php";

        if ($api === "profile") {
            if ($_SERVER["REQUEST_METHOD"] === "GET") {
                $profileStmt = mysqli_prepare(
                    $conn,
                    "SELECT u.username, u.birth_date, u.profile_photo,
                            p.name AS province_name, r.name AS regency_name, d.name AS district_name
                     FROM users u
                     LEFT JOIN regions_provinces p ON p.id = u.province_id
                     LEFT JOIN regions_regencies r ON r.id = u.regency_id
                     LEFT JOIN regions_districts d ON d.id = u.district_id
                     WHERE u.id = ? AND u.role = 'student'
                     LIMIT 1"
                );
                if (
                    $profileStmt === false
                    || !mysqli_stmt_bind_param($profileStmt, "i", $studentId)
                    || !mysqli_stmt_execute($profileStmt)
                    || !mysqli_stmt_bind_result(
                        $profileStmt,
                        $profileUsername,
                        $profileBirthDate,
                        $profilePhoto,
                        $profileProvince,
                        $profileRegency,
                        $profileDistrict
                    )
                ) {
                    error_log("Student profile lookup failed: " . mysqli_error($conn));
                    json_response(500, ["success" => false, "message" => "Profil gagal dimuat."]);
                }
                if (!mysqli_stmt_fetch($profileStmt)) {
                    mysqli_stmt_close($profileStmt);
                    json_response(404, ["success" => false, "message" => "Profil pelajar tidak ditemukan."]);
                }
                mysqli_stmt_close($profileStmt);

                $profilePhotoUrl = "index.php?api=profile-photo&user_id=" . $studentId;
                json_response(200, [
                    "success" => true,
                    "profile" => [
                        "username" => $profileUsername,
                        "birth_date" => $profileBirthDate,
                        "province" => $profileProvince,
                        "regency" => $profileRegency,
                        "district" => $profileDistrict,
                        "has_photo" => $profilePhoto !== null,
                        "photo_url" => $profilePhoto === null ? null : $profilePhotoUrl,
                    ],
                ]);
            }

            require_once __DIR__ . "/konesi/profile_photos.php";
            try {
                $newPhoto = profile_store_uploaded_photo($_FILES["profile_photo"] ?? []);
            } catch (InvalidArgumentException $error) {
                json_response(422, ["success" => false, "message" => $error->getMessage()]);
            } catch (RuntimeException $error) {
                error_log("Student profile photo upload failed: " . $error->getMessage());
                json_response(500, ["success" => false, "message" => $error->getMessage()]);
            }

            $currentPhotoStmt = mysqli_prepare(
                $conn,
                "SELECT profile_photo FROM users WHERE id = ? AND role = 'student' LIMIT 1"
            );
            if (
                $currentPhotoStmt === false
                || !mysqli_stmt_bind_param($currentPhotoStmt, "i", $studentId)
                || !mysqli_stmt_execute($currentPhotoStmt)
                || !mysqli_stmt_bind_result($currentPhotoStmt, $currentPhoto)
            ) {
                profile_delete_photo($newPhoto);
                error_log("Current profile photo lookup failed: " . mysqli_error($conn));
                json_response(500, ["success" => false, "message" => "Foto profil belum dapat diperbarui."]);
            }
            if (!mysqli_stmt_fetch($currentPhotoStmt)) {
                mysqli_stmt_close($currentPhotoStmt);
                profile_delete_photo($newPhoto);
                json_response(404, ["success" => false, "message" => "Profil pelajar tidak ditemukan."]);
            }
            mysqli_stmt_close($currentPhotoStmt);

            $updatePhotoStmt = mysqli_prepare(
                $conn,
                "UPDATE users SET profile_photo = ? WHERE id = ? AND role = 'student'"
            );
            if (
                $updatePhotoStmt === false
                || !mysqli_stmt_bind_param($updatePhotoStmt, "si", $newPhoto, $studentId)
                || !mysqli_stmt_execute($updatePhotoStmt)
            ) {
                if ($updatePhotoStmt !== false) {
                    error_log("Updating student profile photo failed: " . mysqli_stmt_error($updatePhotoStmt));
                    mysqli_stmt_close($updatePhotoStmt);
                } else {
                    error_log("Updating student profile photo failed: " . mysqli_error($conn));
                }
                profile_delete_photo($newPhoto);
                json_response(500, ["success" => false, "message" => "Foto profil belum dapat diperbarui."]);
            }
            mysqli_stmt_close($updatePhotoStmt);
            profile_delete_photo($currentPhoto);

            json_response(200, [
                "success" => true,
                "message" => "Foto profil berhasil diperbarui.",
                "photo_url" => "index.php?api=profile-photo&user_id=" . $studentId . "&v=" . bin2hex(random_bytes(6)),
            ]);
        }

        if ($api === "progress") {
            $progressStmt = mysqli_prepare(
                $conn,
                "SELECT s.slug, s.code, s.name,
                        (SELECT COUNT(*)
                         FROM utbk_topics t
                         WHERE t.subtest_id = s.id) AS topic_count,
                        (SELECT COUNT(*)
                         FROM utbk_topics t
                         INNER JOIN student_topic_progress p ON p.topic_id = t.id
                         WHERE t.subtest_id = s.id
                           AND p.user_id = ?
                           AND p.lesson_completed_at IS NOT NULL) AS completed_topic_count,
                        (SELECT COUNT(*)
                         FROM utbk_questions q
                         INNER JOIN utbk_topics t ON t.id = q.topic_id
                         WHERE t.subtest_id = s.id AND q.assessment_type = 'practice') AS question_count,
                        (SELECT COUNT(*)
                         FROM utbk_questions q
                         INNER JOIN utbk_topics t ON t.id = q.topic_id
                         INNER JOIN student_question_progress p ON p.question_id = q.id
                         WHERE t.subtest_id = s.id AND q.assessment_type = 'practice' AND p.user_id = ?) AS answered_count,
                        (SELECT COALESCE(SUM(p.is_correct), 0)
                         FROM utbk_questions q
                         INNER JOIN utbk_topics t ON t.id = q.topic_id
                         INNER JOIN student_question_progress p ON p.question_id = q.id
                         WHERE t.subtest_id = s.id AND q.assessment_type = 'practice' AND p.user_id = ?) AS correct_count
                 FROM utbk_subtests s
                 ORDER BY FIELD(s.code, 'PU', 'PPU', 'PBM', 'PK', 'LBI', 'LBE', 'PM')"
            );
            if (
                $progressStmt === false
                || !mysqli_stmt_bind_param($progressStmt, "iii", $studentId, $studentId, $studentId)
                || !mysqli_stmt_execute($progressStmt)
                || !mysqli_stmt_bind_result(
                    $progressStmt,
                    $progressSlug,
                    $progressCode,
                    $progressName,
                    $progressTopicCount,
                    $progressCompletedTopicCount,
                    $progressQuestionCount,
                    $progressAnsweredCount,
                    $progressCorrectCount
                )
            ) {
                error_log("Student progress query failed: " . mysqli_error($conn));
                json_response(500, ["success" => false, "message" => "Progres belajar gagal dimuat."]);
            }

            $progress = [];
            while (mysqli_stmt_fetch($progressStmt)) {
                $progress[] = [
                    "slug" => $progressSlug,
                    "code" => $progressCode,
                    "name" => $progressName,
                    "topic_count" => (int) $progressTopicCount,
                    "completed_topic_count" => (int) $progressCompletedTopicCount,
                    "question_count" => (int) $progressQuestionCount,
                    "answered_count" => (int) $progressAnsweredCount,
                    "correct_count" => (int) $progressCorrectCount,
                ];
            }
            mysqli_stmt_close($progressStmt);
            json_response(200, ["success" => true, "progress" => $progress]);
        }

        if ($api === "learning") {
            $subtestSlug = $_GET["subtest"] ?? "pengetahuan-kuantitatif";
            if (!is_string($subtestSlug) || $subtestSlug === "") {
                json_response(422, ["success" => false, "message" => "Subtes yang dipilih tidak valid."]);
            }

            $catalogStmt = mysqli_prepare(
                $conn,
                "SELECT s.slug, s.code, s.name, s.test_group, s.official_question_count,
                        s.official_duration_minutes, s.description, COUNT(t.id) AS topic_count
                 FROM utbk_subtests s
                 LEFT JOIN utbk_topics t ON t.subtest_id = s.id
                 GROUP BY s.id, s.slug, s.code, s.name, s.test_group,
                          s.official_question_count, s.official_duration_minutes, s.description
                 ORDER BY FIELD(s.code, 'PU', 'PPU', 'PBM', 'PK', 'LBI', 'LBE', 'PM')"
            );
            if (
                $catalogStmt === false
                || !mysqli_stmt_execute($catalogStmt)
                || !mysqli_stmt_bind_result(
                    $catalogStmt,
                    $catalogSlug,
                    $catalogCode,
                    $catalogName,
                    $catalogGroup,
                    $catalogQuestionCount,
                    $catalogDuration,
                    $catalogDescription,
                    $catalogTopicCount
                )
            ) {
                error_log("Learning subtest catalog query failed: " . mysqli_error($conn));
                json_response(500, ["success" => false, "message" => "Daftar subtes gagal dimuat."]);
            }

            $subtests = [];
            $subtest = null;
            while (mysqli_stmt_fetch($catalogStmt)) {
                $catalogItem = [
                    "slug" => $catalogSlug,
                    "code" => $catalogCode,
                    "name" => $catalogName,
                    "test_group" => $catalogGroup,
                    "official_question_count" => (int) $catalogQuestionCount,
                    "official_duration_minutes" => (float) $catalogDuration,
                    "description" => $catalogDescription,
                    "topic_count" => (int) $catalogTopicCount,
                ];
                $subtests[] = $catalogItem;
                if ($catalogSlug === $subtestSlug) {
                    $subtest = $catalogItem;
                }
            }
            mysqli_stmt_close($catalogStmt);

            if ($subtest === null) {
                json_response(404, ["success" => false, "message" => "Subtes tidak ditemukan."]);
            }

            $stmt = mysqli_prepare(
                $conn,
                "SELECT t.id, t.slug, t.category_name, t.title, t.summary, t.review_status,
                        (SELECT p.lesson_completed_at
                         FROM student_topic_progress p
                         WHERE p.user_id = ? AND p.topic_id = t.id) AS lesson_completed_at,
                        (SELECT COUNT(*) FROM utbk_questions q WHERE q.topic_id = t.id AND q.assessment_type = 'practice') AS question_count,
                        (SELECT COUNT(*)
                         FROM utbk_questions q
                         INNER JOIN student_question_progress qp ON qp.question_id = q.id
                         WHERE q.topic_id = t.id AND q.assessment_type = 'practice' AND qp.user_id = ?) AS answered_count,
                        (SELECT COALESCE(SUM(qp.is_correct), 0)
                         FROM utbk_questions q
                         INNER JOIN student_question_progress qp ON qp.question_id = q.id
                         WHERE q.topic_id = t.id AND q.assessment_type = 'practice' AND qp.user_id = ?) AS correct_count
                 FROM utbk_topics t
                 INNER JOIN utbk_subtests s ON s.id = t.subtest_id
                 WHERE s.slug = ?
                 ORDER BY t.sort_order, t.id"
            );
            if (
                $stmt === false
                || !mysqli_stmt_bind_param($stmt, "iiis", $studentId, $studentId, $studentId, $subtestSlug)
                || !mysqli_stmt_execute($stmt)
                || !mysqli_stmt_bind_result(
                    $stmt,
                    $topicId,
                    $topicSlug,
                    $categoryName,
                    $topicTitle,
                    $topicSummary,
                    $reviewStatus,
                    $lessonCompletedAt,
                    $questionCount,
                    $answeredCount,
                    $correctCount
                )
            ) {
                error_log("Learning topics query failed: " . mysqli_error($conn));
                json_response(500, ["success" => false, "message" => "Daftar materi gagal dimuat."]);
            }

            $topics = [];
            while (mysqli_stmt_fetch($stmt)) {
                $topics[] = [
                    "id" => (int) $topicId,
                    "slug" => $topicSlug,
                    "category_name" => $categoryName,
                    "title" => $topicTitle,
                    "summary" => $topicSummary,
                    "review_status" => $reviewStatus,
                    "lesson_completed" => $lessonCompletedAt !== null,
                    "question_count" => (int) $questionCount,
                    "answered_count" => (int) $answeredCount,
                    "correct_count" => (int) $answeredCount >= (int) $questionCount
                        ? (int) $correctCount
                        : null,
                ];
            }
            mysqli_stmt_close($stmt);

            if ($topics === []) {
                json_response(200, [
                    "success" => true,
                    "subtests" => $subtests,
                    "subtest" => $subtest,
                    "topics" => [],
                    "topic" => null,
                    "sections" => [],
                    "questions" => [],
                    "tryout_available" => false,
                ]);
            }

            $topic = $topics[0];
            $topic["question_count"] = 10;
            $topic["answered_count"] = 0;
            $topic["correct_count"] = null;
            $topics[0] = $topic;
            $practiceAttempt = null;
            $practiceProgress = [
                "question_count" => 10,
                "answered_count" => 0,
                "correct_count" => 0,
                "complete" => false,
            ];
            $questions = [];
            $tryoutAttempt = null;
            $tryoutProgress = null;
            $tryoutQuestions = [];

            if ($topic["lesson_completed"]) {
                try {
                    $practiceAttempt = assessment_get_latest_attempt($conn, $studentId, $topic["id"], "practice");
                    if ($practiceAttempt === null) {
                        $attemptId = assessment_start_attempt($conn, $studentId, $topic["id"], "practice", 10);
                        if ($attemptId === null) {
                            json_response(503, ["success" => false, "message" => "Bank latihan belum memiliki cukup soal untuk membuat paket 10 soal."]);
                        }
                        $practiceAttempt = assessment_get_latest_attempt($conn, $studentId, $topic["id"], "practice");
                    }
                    $practiceProgress = assessment_get_progress($conn, $practiceAttempt["id"]);
                    $practiceProgress["complete"] = $practiceAttempt["status"] === "completed";
                    $questions = assessment_fetch_questions(
                        $conn,
                        $studentId,
                        $practiceAttempt["id"],
                        "practice",
                        $practiceProgress["complete"]
                    );

                    $tryoutCountStmt = mysqli_prepare(
                        $conn,
                        "SELECT s.official_question_count,
                                (SELECT COUNT(*) FROM utbk_questions q
                                 WHERE q.topic_id = t.id AND q.assessment_type = 'tryout')
                         FROM utbk_topics t
                         INNER JOIN utbk_subtests s ON s.id = t.subtest_id
                         WHERE t.id = ?"
                    );
                    if (
                        $tryoutCountStmt === false
                        || !mysqli_stmt_bind_param($tryoutCountStmt, "i", $topic["id"])
                        || !mysqli_stmt_execute($tryoutCountStmt)
                        || !mysqli_stmt_bind_result($tryoutCountStmt, $officialTryoutCount, $tryoutPoolCount)
                        || !mysqli_stmt_fetch($tryoutCountStmt)
                    ) {
                        error_log("Tryout question pool lookup failed: " . mysqli_error($conn));
                        json_response(500, ["success" => false, "message" => "Bank soal tryout gagal diperiksa."]);
                    }
                    mysqli_stmt_close($tryoutCountStmt);
                    $tryoutAvailable = (int) $tryoutPoolCount >= (int) $officialTryoutCount;

                    $tryoutAttempt = assessment_get_latest_attempt($conn, $studentId, $topic["id"], "tryout");
                    if ($tryoutAvailable && $tryoutAttempt !== null) {
                        $tryoutProgress = assessment_get_progress($conn, $tryoutAttempt["id"]);
                        $tryoutProgress["complete"] = $tryoutAttempt["status"] === "completed";
                        if (!$tryoutProgress["complete"]) {
                            unset($tryoutProgress["correct_count"]);
                        }
                        $tryoutQuestions = assessment_fetch_questions(
                            $conn,
                            $studentId,
                            $tryoutAttempt["id"],
                            "tryout",
                            $tryoutProgress["complete"]
                        );
                    }
                } catch (RuntimeException $error) {
                    json_response(500, ["success" => false, "message" => $error->getMessage()]);
                }
            } else {
                $tryoutAvailable = false;
            }

            $discussionAvailable = $practiceAttempt !== null && $practiceProgress["complete"];
            if (!$practiceProgress["complete"]) {
                unset($practiceProgress["correct_count"]);
            }
            if ($practiceAttempt !== null) {
                $topic["question_count"] = $practiceProgress["question_count"];
                $topic["answered_count"] = $practiceProgress["answered_count"];
                $topic["correct_count"] = $discussionAvailable ? $practiceProgress["correct_count"] : null;
                $topics[0] = $topic;
            }
            $sectionStmt = mysqli_prepare(
                $conn,
                "SELECT heading, body
                 FROM utbk_lesson_sections
                 WHERE topic_id = ?
                 ORDER BY sort_order, id"
            );
            if (
                $sectionStmt === false
                || !mysqli_stmt_bind_param($sectionStmt, "i", $topic["id"])
                || !mysqli_stmt_execute($sectionStmt)
                || !mysqli_stmt_bind_result($sectionStmt, $sectionHeading, $sectionBody)
            ) {
                error_log("Learning lesson sections query failed: " . mysqli_error($conn));
                json_response(500, ["success" => false, "message" => "Isi materi gagal dimuat."]);
            }
            $sections = [];
            while (mysqli_stmt_fetch($sectionStmt)) {
                $sections[] = ["heading" => $sectionHeading, "body" => $sectionBody];
            }
            mysqli_stmt_close($sectionStmt);

            json_response(200, [
                "success" => true,
                "subtests" => $subtests,
                "subtest" => $subtest,
                "topics" => $topics,
                "topic" => $topic,
                "sections" => $sections,
                "questions" => $questions,
                "assessment" => [
                    "id" => $practiceAttempt["id"] ?? null,
                    "type" => "practice",
                    "complete" => $discussionAvailable,
                    "progress" => $practiceProgress,
                ],
                "tryout" => [
                    "available" => $tryoutAvailable,
                    "attempt" => $tryoutAttempt === null ? null : [
                        "id" => $tryoutAttempt["id"],
                        "type" => "tryout",
                        "started_at" => $tryoutAttempt["started_at"],
                        "remaining_seconds" => max(
                            0,
                            (int) ceil(
                                ((float) $subtest["official_duration_minutes"] * 60)
                                - $tryoutAttempt["elapsed_seconds"]
                            )
                        ),
                        "complete" => $tryoutProgress["complete"] ?? false,
                        "progress" => $tryoutProgress,
                        "questions" => $tryoutQuestions,
                    ],
                    "question_count" => $officialTryoutCount ?? 0,
                    "duration_minutes" => $subtest["official_duration_minutes"],
                ],
                "tryout_available" => $tryoutAvailable,
            ]);
        }

        $subtestSlug = $_POST["subtest_slug"] ?? "";
        $topicSlug = $_POST["topic_slug"] ?? "";
        if (
            !is_string($subtestSlug)
            || $subtestSlug === ""
            || !is_string($topicSlug)
            || $topicSlug === ""
        ) {
            json_response(422, ["success" => false, "message" => "Topik yang dipilih tidak valid."]);
        }

        $topicStmt = mysqli_prepare(
            $conn,
            "SELECT t.id
             FROM utbk_topics t
             INNER JOIN utbk_subtests s ON s.id = t.subtest_id
             WHERE t.slug = ? AND s.slug = ?"
        );
        if (
            $topicStmt === false
            || !mysqli_stmt_bind_param($topicStmt, "ss", $topicSlug, $subtestSlug)
            || !mysqli_stmt_execute($topicStmt)
            || !mysqli_stmt_bind_result($topicStmt, $topicId)
        ) {
            error_log("Learning topic lookup failed: " . mysqli_error($conn));
            json_response(500, ["success" => false, "message" => "Topik belajar gagal diperiksa."]);
        }
        if (!mysqli_stmt_fetch($topicStmt)) {
            mysqli_stmt_close($topicStmt);
            json_response(404, ["success" => false, "message" => "Topik belajar tidak ditemukan."]);
        }
        mysqli_stmt_close($topicStmt);
        $topicId = (int) $topicId;

        $progressStmt = mysqli_prepare(
            $conn,
            "SELECT lesson_completed_at
             FROM student_topic_progress
             WHERE user_id = ? AND topic_id = ?"
        );
        if (
            $progressStmt === false
            || !mysqli_stmt_bind_param($progressStmt, "ii", $studentId, $topicId)
            || !mysqli_stmt_execute($progressStmt)
            || !mysqli_stmt_bind_result($progressStmt, $lessonCompletedAt)
        ) {
            error_log("Learning progress lookup failed: " . mysqli_error($conn));
            json_response(500, ["success" => false, "message" => "Progres belajar gagal diperiksa."]);
        }
        $hasCompletedLesson = mysqli_stmt_fetch($progressStmt) && $lessonCompletedAt !== null;
        mysqli_stmt_close($progressStmt);

        if ($api === "lesson-complete") {
            if (!$hasCompletedLesson) {
                $saveLessonStmt = mysqli_prepare(
                    $conn,
                    "INSERT INTO student_topic_progress (user_id, topic_id, lesson_completed_at)
                     VALUES (?, ?, NOW())
                     ON DUPLICATE KEY UPDATE lesson_completed_at = COALESCE(lesson_completed_at, VALUES(lesson_completed_at))"
                );
                if (
                    $saveLessonStmt === false
                    || !mysqli_stmt_bind_param($saveLessonStmt, "ii", $studentId, $topicId)
                    || !mysqli_stmt_execute($saveLessonStmt)
                ) {
                    error_log("Saving lesson progress failed: " . mysqli_error($conn));
                    json_response(500, ["success" => false, "message" => "Progres materi gagal disimpan."]);
                }
                mysqli_stmt_close($saveLessonStmt);
            }
            json_response(200, ["success" => true, "message" => "Materi ditandai selesai. Latihan soal sekarang terbuka."]);
        }

        if ($api === "start-assessment") {
            if (!$hasCompletedLesson) {
                json_response(409, ["success" => false, "message" => "Selesaikan materi sebelum memulai penilaian."]);
            }
            $assessmentType = $_POST["assessment_type"] ?? "";
            if (!is_string($assessmentType) || !in_array($assessmentType, ["practice", "tryout"], true)) {
                json_response(422, ["success" => false, "message" => "Jenis penilaian tidak valid."]);
            }

            $questionCount = 10;
            if ($assessmentType === "tryout") {
                try {
                    $latestPracticeAttempt = assessment_get_latest_attempt($conn, $studentId, $topicId, "practice");
                } catch (RuntimeException $error) {
                    json_response(500, ["success" => false, "message" => $error->getMessage()]);
                }
                if ($latestPracticeAttempt === null || $latestPracticeAttempt["status"] !== "completed") {
                    json_response(409, ["success" => false, "message" => "Selesaikan satu paket latihan sebelum memulai tryout."]);
                }
                $tryoutInfoStmt = mysqli_prepare(
                    $conn,
                    "SELECT s.official_question_count,
                            (SELECT COUNT(*) FROM utbk_questions q
                             WHERE q.topic_id = t.id AND q.assessment_type = 'tryout')
                     FROM utbk_topics t
                     INNER JOIN utbk_subtests s ON s.id = t.subtest_id
                     WHERE t.id = ?"
                );
                if (
                    $tryoutInfoStmt === false
                    || !mysqli_stmt_bind_param($tryoutInfoStmt, "i", $topicId)
                    || !mysqli_stmt_execute($tryoutInfoStmt)
                    || !mysqli_stmt_bind_result($tryoutInfoStmt, $questionCount, $tryoutPoolCount)
                    || !mysqli_stmt_fetch($tryoutInfoStmt)
                ) {
                    error_log("Tryout start lookup failed: " . mysqli_error($conn));
                    json_response(500, ["success" => false, "message" => "Tryout gagal diperiksa."]);
                }
                mysqli_stmt_close($tryoutInfoStmt);
                if ((int) $tryoutPoolCount < (int) $questionCount) {
                    json_response(409, ["success" => false, "message" => "Bank tryout belum memiliki cukup soal untuk format subtes ini."]);
                }
                $questionCount = (int) $questionCount;
            }

            try {
                $attemptId = assessment_start_attempt(
                    $conn,
                    $studentId,
                    $topicId,
                    $assessmentType,
                    $questionCount
                );
            } catch (RuntimeException $error) {
                json_response(500, ["success" => false, "message" => $error->getMessage()]);
            }
            if ($attemptId === null) {
                json_response(409, ["success" => false, "message" => "Bank soal belum cukup untuk membuat paket baru."]);
            }
            json_response(200, [
                "success" => true,
                "attempt_id" => $attemptId,
                "assessment_type" => $assessmentType,
            ]);
        }

        if ($api === "finish-assessment") {
            if (!$hasCompletedLesson) {
                json_response(409, ["success" => false, "message" => "Selesaikan materi sebelum menyelesaikan tryout."]);
            }
            $attemptId = filter_var($_POST["attempt_id"] ?? null, FILTER_VALIDATE_INT);
            if ($attemptId === false || $attemptId === null || $attemptId < 1) {
                json_response(422, ["success" => false, "message" => "Sesi tryout tidak valid."]);
            }
            $finishStmt = mysqli_prepare(
                $conn,
                "UPDATE student_assessment_attempts
                 SET status = 'completed', completed_at = COALESCE(completed_at, NOW())
                 WHERE id = ? AND user_id = ? AND topic_id = ?
                   AND assessment_type = 'tryout' AND status = 'active'"
            );
            if (
                $finishStmt === false
                || !mysqli_stmt_bind_param($finishStmt, "iii", $attemptId, $studentId, $topicId)
                || !mysqli_stmt_execute($finishStmt)
            ) {
                error_log("Finishing tryout failed: " . mysqli_error($conn));
                json_response(500, ["success" => false, "message" => "Tryout gagal dituntaskan."]);
            }
            mysqli_stmt_close($finishStmt);
            json_response(200, ["success" => true, "message" => "Waktu tryout selesai. Jawaban dan pembahasan tersedia."]);
        }

        if (!$hasCompletedLesson) {
            json_response(409, ["success" => false, "message" => "Selesaikan materi sebelum mengerjakan latihan."]);
        }

        $questionId = filter_var($_POST["question_id"] ?? null, FILTER_VALIDATE_INT);
        $attemptId = filter_var($_POST["attempt_id"] ?? null, FILTER_VALIDATE_INT);
        $assessmentType = $_POST["assessment_type"] ?? "";
        $selectedOption = $_POST["selected_option"] ?? "";
        if (
            $questionId === false
            || $questionId === null
            || $questionId < 1
            || $attemptId === false
            || $attemptId === null
            || $attemptId < 1
            || !is_string($assessmentType)
            || !in_array($assessmentType, ["practice", "tryout"], true)
            || !is_string($selectedOption)
            || !in_array($selectedOption, ["A", "B", "C", "D"], true)
        ) {
            json_response(422, ["success" => false, "message" => "Jawaban latihan tidak valid."]);
        }

        $answerStmt = mysqli_prepare(
            $conn,
            "SELECT q.correct_option, TIMESTAMPDIFF(SECOND, a.started_at, NOW()),
                    s.official_duration_minutes
             FROM student_assessment_attempts a
             INNER JOIN student_assessment_attempt_questions aq ON aq.attempt_id = a.id
             INNER JOIN utbk_questions q ON q.id = aq.question_id
             INNER JOIN utbk_topics t ON t.id = a.topic_id
             INNER JOIN utbk_subtests s ON s.id = t.subtest_id
             WHERE a.id = ? AND a.user_id = ? AND a.topic_id = ?
               AND a.assessment_type = ? AND a.status = 'active'
               AND q.id = ?"
        );
        if (
            $answerStmt === false
            || !mysqli_stmt_bind_param($answerStmt, "iiisi", $attemptId, $studentId, $topicId, $assessmentType, $questionId)
            || !mysqli_stmt_execute($answerStmt)
            || !mysqli_stmt_bind_result($answerStmt, $correctOption, $elapsedSeconds, $assessmentDurationMinutes)
        ) {
            error_log("Learning answer lookup failed: " . mysqli_error($conn));
            json_response(500, ["success" => false, "message" => "Soal gagal diperiksa."]);
        }
        if (!mysqli_stmt_fetch($answerStmt)) {
            mysqli_stmt_close($answerStmt);
            json_response(409, ["success" => false, "message" => "Soal bukan bagian dari sesi aktif ini."]);
        }
        mysqli_stmt_close($answerStmt);

        if (
            $assessmentType === "tryout"
            && (int) $elapsedSeconds >= ((float) $assessmentDurationMinutes * 60)
        ) {
            $expireStmt = mysqli_prepare(
                $conn,
                "UPDATE student_assessment_attempts
                 SET status = 'completed', completed_at = COALESCE(completed_at, NOW())
                 WHERE id = ? AND user_id = ? AND status = 'active'"
            );
            if (
                $expireStmt === false
                || !mysqli_stmt_bind_param($expireStmt, "ii", $attemptId, $studentId)
                || !mysqli_stmt_execute($expireStmt)
            ) {
                error_log("Expiring tryout attempt failed: " . mysqli_error($conn));
                json_response(500, ["success" => false, "message" => "Waktu tryout berakhir, tetapi sesi gagal disimpan."]);
            }
            mysqli_stmt_close($expireStmt);
            json_response(409, ["success" => false, "message" => "Waktu tryout telah habis. Jawaban tidak dapat diubah."]);
        }

        $isCorrect = $selectedOption === $correctOption ? 1 : 0;
        $saveAttemptAnswerStmt = mysqli_prepare(
            $conn,
            "UPDATE student_assessment_attempt_questions
             SET selected_option = ?, is_correct = ?, answered_at = NOW()
             WHERE attempt_id = ? AND question_id = ?"
        );
        if (
            $saveAttemptAnswerStmt === false
            || !mysqli_stmt_bind_param($saveAttemptAnswerStmt, "siii", $selectedOption, $isCorrect, $attemptId, $questionId)
            || !mysqli_stmt_execute($saveAttemptAnswerStmt)
        ) {
            error_log("Saving assessment answer failed: " . mysqli_error($conn));
            json_response(500, ["success" => false, "message" => "Jawaban gagal disimpan."]);
        }
        mysqli_stmt_close($saveAttemptAnswerStmt);

        if ($assessmentType === "practice") {
            $saveAnswerStmt = mysqli_prepare(
                $conn,
                "INSERT INTO student_question_progress
                    (user_id, question_id, selected_option, is_correct, attempts)
                 VALUES (?, ?, ?, ?, 1)
                 ON DUPLICATE KEY UPDATE
                    selected_option = VALUES(selected_option),
                    is_correct = VALUES(is_correct),
                    attempts = attempts + 1,
                    updated_at = CURRENT_TIMESTAMP"
            );
            if (
                $saveAnswerStmt === false
                || !mysqli_stmt_bind_param($saveAnswerStmt, "iisi", $studentId, $questionId, $selectedOption, $isCorrect)
                || !mysqli_stmt_execute($saveAnswerStmt)
            ) {
                error_log("Saving learning answer failed: " . mysqli_error($conn));
                json_response(500, ["success" => false, "message" => "Jawaban gagal disimpan."]);
            }
            mysqli_stmt_close($saveAnswerStmt);
        }

        try {
            $progress = assessment_get_progress($conn, $attemptId);
        } catch (RuntimeException $error) {
            json_response(500, ["success" => false, "message" => $error->getMessage()]);
        }
        if (!$progress["complete"]) {
            unset($progress["correct_count"]);
        }

        json_response(200, [
            "success" => true,
            "progress" => $progress,
            "assessment_type" => $assessmentType,
        ]);
    }

    if ($api === "feedback") {
        if (
            $_SERVER["REQUEST_METHOD"] !== "POST"
            || !isset($_SESSION["user_id"])
            || ($_SESSION["role"] ?? "") !== "student"
        ) {
            json_response(403, ["success" => false, "message" => "Akses tidak diizinkan."]);
        }
        $submittedToken = $_POST["csrf_token"] ?? "";
        if (!is_string($submittedToken) || !hash_equals($_SESSION["csrf_token"], $submittedToken)) {
            json_response(403, ["success" => false, "message" => "Sesi form tidak valid. Muat ulang halaman lalu coba lagi."]);
        }
        $message = $_POST["message"] ?? "";
        if (!is_string($message)) {
            json_response(422, ["success" => false, "message" => "Masukan tidak valid."]);
        }
        $message = trim($message);
        $messageLength = preg_match_all('/./us', $message);
        if ($message === "" || $messageLength === false || $messageLength > 2000) {
            json_response(422, ["success" => false, "message" => "Masukan wajib diisi dan maksimal 2000 karakter."]);
        }
        try {
            require __DIR__ . "/konesi/koneksi.php";
        } catch (RuntimeException $error) {
            json_response(503, ["success" => false, "message" => "Masukan belum dapat dikirim. Silakan coba lagi."]);
        }
        $stmt = mysqli_prepare($conn, "INSERT INTO feedback (user_id, message) VALUES (?, ?)");
        if ($stmt === false) {
            error_log(mysqli_error($conn));
            json_response(500, ["success" => false, "message" => "Masukan belum dapat dikirim. Silakan coba lagi."]);
        }
        $userId = (int) $_SESSION["user_id"];
        if (!mysqli_stmt_bind_param($stmt, "is", $userId, $message) || !mysqli_stmt_execute($stmt)) {
            error_log(mysqli_stmt_error($stmt));
            mysqli_stmt_close($stmt);
            json_response(500, ["success" => false, "message" => "Masukan belum dapat dikirim. Silakan coba lagi."]);
        }
        mysqli_stmt_close($stmt);
        json_response(201, ["success" => true, "message" => "Terima kasih, masukan Anda sudah dikirim."]);
    }

    if ($api === "dashboard") {
        if (
            $_SERVER["REQUEST_METHOD"] !== "GET"
            || !isset($_SESSION["user_id"])
            || ($_SESSION["role"] ?? "") !== "admin"
        ) {
            json_response(403, ["success" => false, "message" => "Akses tidak diizinkan."]);
        }
        try {
            require __DIR__ . "/konesi/koneksi.php";
        } catch (RuntimeException $error) {
            json_response(503, ["success" => false, "message" => "Data dashboard belum dapat dimuat."]);
        }
        $users = [];
        $userQuery = mysqli_query(
            $conn,
            "SELECT u.id, u.username, u.role, u.birth_date, u.profile_photo,
                    p.name AS province_name, r.name AS regency_name, d.name AS district_name
             FROM users u
             LEFT JOIN regions_provinces p ON p.id = u.province_id
             LEFT JOIN regions_regencies r ON r.id = u.regency_id
             LEFT JOIN regions_districts d ON d.id = u.district_id
             ORDER BY u.id DESC"
        );
        if ($userQuery === false) {
            error_log(mysqli_error($conn));
            json_response(500, ["success" => false, "message" => "Data pengguna gagal dimuat."]);
        }
        while ($user = mysqli_fetch_assoc($userQuery)) {
            $user["has_profile_photo"] = $user["profile_photo"] !== null;
            unset($user["profile_photo"]);
            $users[] = $user;
        }
        $feedback = [];
        $feedbackQuery = mysqli_query(
            $conn,
            "SELECT f.id, f.message, f.created_at, u.username
             FROM feedback f
             LEFT JOIN users u ON u.id = f.user_id
             ORDER BY f.created_at DESC, f.id DESC"
        );
        if ($feedbackQuery === false) {
            error_log(mysqli_error($conn));
            json_response(500, ["success" => false, "message" => "Data masukan gagal dimuat."]);
        }
        while ($item = mysqli_fetch_assoc($feedbackQuery)) {
            $feedback[] = $item;
        }
        $counts = ["users" => count($users), "students" => 0, "admins" => 0, "feedback" => count($feedback)];
        foreach ($users as $user) {
            if ($user["role"] === "admin") {
                $counts["admins"]++;
            } else {
                $counts["students"]++;
            }
        }

        $learningTotalsQuery = mysqli_query(
            $conn,
            "SELECT
                (SELECT COUNT(*) FROM utbk_topics) AS topic_count,
                (SELECT COUNT(*) FROM utbk_questions WHERE assessment_type = 'practice') AS practice_question_count"
        );
        if ($learningTotalsQuery === false) {
            error_log(mysqli_error($conn));
            json_response(500, ["success" => false, "message" => "Statistik progres pelajar gagal dimuat."]);
        }
        $learningTotals = mysqli_fetch_assoc($learningTotalsQuery);
        $totalTopicCount = (int) $learningTotals["topic_count"];
        $totalPracticeQuestionCount = (int) $learningTotals["practice_question_count"];

        $studentProgressQuery = mysqli_query(
            $conn,
            "SELECT u.id, u.username,
                    (SELECT COUNT(*)
                     FROM student_topic_progress p
                     WHERE p.user_id = u.id AND p.lesson_completed_at IS NOT NULL) AS completed_topic_count,
                    (SELECT COUNT(*)
                     FROM student_question_progress qp
                     INNER JOIN utbk_questions q ON q.id = qp.question_id
                     WHERE qp.user_id = u.id AND q.assessment_type = 'practice') AS answered_question_count,
                    (SELECT COALESCE(SUM(qp.is_correct), 0)
                     FROM student_question_progress qp
                     INNER JOIN utbk_questions q ON q.id = qp.question_id
                     WHERE qp.user_id = u.id AND q.assessment_type = 'practice') AS correct_answer_count,
                    (SELECT COUNT(*)
                     FROM student_assessment_attempts a
                     WHERE a.user_id = u.id) AS assessment_attempt_count,
                    NULLIF(
                        GREATEST(
                            COALESCE((SELECT MAX(p.lesson_completed_at) FROM student_topic_progress p
                                      WHERE p.user_id = u.id), '1000-01-01 00:00:00'),
                            COALESCE((SELECT MAX(qp.updated_at) FROM student_question_progress qp
                                      WHERE qp.user_id = u.id), '1000-01-01 00:00:00'),
                            COALESCE((SELECT MAX(COALESCE(a.completed_at, a.started_at))
                                      FROM student_assessment_attempts a WHERE a.user_id = u.id),
                                     '1000-01-01 00:00:00')
                        ),
                        '1000-01-01 00:00:00'
                    ) AS last_activity
             FROM users u
             WHERE u.role = 'student'
             ORDER BY u.username"
        );
        if ($studentProgressQuery === false) {
            error_log(mysqli_error($conn));
            json_response(500, ["success" => false, "message" => "Statistik progres pelajar gagal dimuat."]);
        }

        $studentProgress = [];
        $activeStudentCount = 0;
        $completedTopicTotal = 0;
        $answeredQuestionTotal = 0;
        $correctAnswerTotal = 0;
        while ($student = mysqli_fetch_assoc($studentProgressQuery)) {
            $completedTopics = (int) $student["completed_topic_count"];
            $answeredQuestions = (int) $student["answered_question_count"];
            $correctAnswers = (int) $student["correct_answer_count"];
            $assessmentAttempts = (int) $student["assessment_attempt_count"];
            $completedTopicTotal += $completedTopics;
            $answeredQuestionTotal += $answeredQuestions;
            $correctAnswerTotal += $correctAnswers;
            $isActive = $completedTopics > 0 || $answeredQuestions > 0 || $assessmentAttempts > 0;
            if ($isActive) {
                $activeStudentCount++;
            }
            $studentProgress[] = [
                "username" => $student["username"],
                "active" => $isActive,
                "completed_topic_count" => $completedTopics,
                "topic_count" => $totalTopicCount,
                "lesson_progress" => $totalTopicCount > 0
                    ? (int) round($completedTopics / $totalTopicCount * 100)
                    : 0,
                "answered_question_count" => $answeredQuestions,
                "practice_question_count" => $totalPracticeQuestionCount,
                "practice_accuracy" => $answeredQuestions > 0
                    ? (int) round($correctAnswers / $answeredQuestions * 100)
                    : null,
                "last_activity" => $student["last_activity"],
            ];
        }
        mysqli_free_result($studentProgressQuery);

        $subtestProgressQuery = mysqli_query(
            $conn,
            "SELECT s.code, s.name, COUNT(DISTINCT t.id) AS topic_count,
                    COUNT(p.lesson_completed_at) AS completed_topic_count
             FROM utbk_subtests s
             LEFT JOIN utbk_topics t ON t.subtest_id = s.id
             LEFT JOIN student_topic_progress p
                    ON p.topic_id = t.id AND p.lesson_completed_at IS NOT NULL
             GROUP BY s.id, s.code, s.name
             ORDER BY FIELD(s.code, 'PU', 'PPU', 'PBM', 'PK', 'LBI', 'LBE', 'PM')"
        );
        if ($subtestProgressQuery === false) {
            error_log(mysqli_error($conn));
            json_response(500, ["success" => false, "message" => "Grafik progres subtes gagal dimuat."]);
        }
        $subtestProgress = [];
        while ($subtest = mysqli_fetch_assoc($subtestProgressQuery)) {
            $subtestTopicCount = (int) $subtest["topic_count"];
            $averageProgress = $counts["students"] > 0 && $subtestTopicCount > 0
                ? (int) round(
                    (int) $subtest["completed_topic_count"]
                    / ($counts["students"] * $subtestTopicCount)
                    * 100
                )
                : 0;
            $subtestProgress[] = [
                "code" => $subtest["code"],
                "name" => $subtest["name"],
                "progress" => $averageProgress,
            ];
        }
        mysqli_free_result($subtestProgressQuery);

        $learning = [
            "active_students" => $activeStudentCount,
            "average_lesson_progress" => $counts["students"] > 0 && $totalTopicCount > 0
                ? (int) round($completedTopicTotal / ($counts["students"] * $totalTopicCount) * 100)
                : 0,
            "practice_accuracy" => $answeredQuestionTotal > 0
                ? (int) round($correctAnswerTotal / $answeredQuestionTotal * 100)
                : 0,
            "correct_answers" => $correctAnswerTotal,
            "incorrect_answers" => $answeredQuestionTotal - $correctAnswerTotal,
            "answered_questions" => $answeredQuestionTotal,
            "practice_question_count" => $totalPracticeQuestionCount,
            "subtests" => $subtestProgress,
            "students" => $studentProgress,
        ];
        json_response(
            200,
            ["success" => true, "counts" => $counts, "learning" => $learning, "users" => $users, "feedback" => $feedback]
        );
    }

    if ($api !== "regions" || $_SERVER["REQUEST_METHOD"] !== "GET") {
        json_response(404, ["success" => false, "message" => "Endpoint tidak ditemukan."]);
    }

    $type = $_GET["type"] ?? "";
    $parentId = $_GET["parent_id"] ?? "";
    try {
        require __DIR__ . "/konesi/koneksi.php";
    } catch (RuntimeException $error) {
        json_response(503, ["success" => false, "message" => "Data wilayah belum tersedia."]);
    }

    if ($type === "provinces") {
        $stmt = mysqli_prepare($conn, "SELECT id, name FROM regions_provinces ORDER BY name");
    } elseif ($type === "regencies" && is_string($parentId) && preg_match('/^\d{2}$/', $parentId)) {
        $stmt = mysqli_prepare($conn, "SELECT id, name FROM regions_regencies WHERE province_id = ? ORDER BY name");
        if ($stmt !== false) {
            mysqli_stmt_bind_param($stmt, "s", $parentId);
        }
    } elseif ($type === "districts" && is_string($parentId) && preg_match('/^\d{2}\.\d{2}$/', $parentId)) {
        $stmt = mysqli_prepare($conn, "SELECT id, name FROM regions_districts WHERE regency_id = ? ORDER BY name");
        if ($stmt !== false) {
            mysqli_stmt_bind_param($stmt, "s", $parentId);
        }
    } else {
        json_response(400, ["success" => false, "message" => "Permintaan data wilayah tidak valid."]);
    }

    if ($stmt === false || !mysqli_stmt_execute($stmt) || !mysqli_stmt_bind_result($stmt, $regionId, $regionName)) {
        error_log("Region query failed: " . mysqli_error($conn));
        json_response(503, ["success" => false, "message" => "Data wilayah gagal dimuat."]);
    }

    $regions = [];
    while (mysqli_stmt_fetch($stmt)) {
        $regions[] = ["id" => $regionId, "name" => $regionName];
    }
    mysqli_stmt_close($stmt);
    json_response(200, ["success" => true, "data" => $regions]);
}

$page = $_GET["page"] ?? "login";
if (!is_string($page) || !in_array($page, ["login", "register", "home", "learning", "feedback", "profile"], true)) {
    http_response_code(404);
    exit("Halaman tidak ditemukan.");
}

if (
    isset($_SESSION["user_id"])
    && in_array($page, ["login", "register"], true)
) {
    header("Location: index.php?page=home");
    exit;
}

if (
    isset($_SESSION["user_id"])
    && ($_SESSION["role"] ?? "") === "admin"
    && $page !== "home"
) {
    header("Location: index.php?page=home");
    exit;
}

if (!isset($_SESSION["user_id"]) && in_array($page, ["learning", "feedback", "profile"], true)) {
    header("Location: index.php");
    exit;
}

$values = [
    "ROOT_PATH" => "",
    "CSRF_TOKEN" => $_SESSION["csrf_token"],
    "ERROR_HIDDEN" => "hidden",
    "ERROR" => "",
    "STATUS_MESSAGE" => "",
    "USERNAME" => $_SESSION["username"] ?? "",
    "USERNAME_INITIAL" => strtoupper(
        function_exists("mb_substr")
            ? mb_substr((string) ($_SESSION["username"] ?? "P"), 0, 1, "UTF-8")
            : substr((string) ($_SESSION["username"] ?? "P"), 0, 1)
    ),
    "ROLE" => $_SESSION["role"] ?? "",
    "PAGE_TITLE" => "FJ Website",
    "MIN_BIRTH_DATE" => date("Y-m-d", strtotime("-100 years")),
    "MAX_BIRTH_DATE" => date("Y-m-d"),
];

if ($page === "home") {
    if (!isset($_SESSION["user_id"])) {
        header("Location: index.php");
        exit;
    }
    $page = ($_SESSION["role"] ?? "") === "admin" ? "admin" : "student-home";
} elseif (in_array($page, ["learning", "feedback"], true)) {
    $page = "student-" . $page;
} elseif ($page === "profile") {
    $page = "student-profile";
    $values["PAGE_TITLE"] = "Profil | FJ Course";
} elseif ($page === "login") {
    $messages = [
        "invalid" => "Nama pengguna atau password salah. Silakan coba lagi.",
        "error" => "Login belum dapat diproses. Silakan coba lagi.",
    ];
    $errorKey = $_GET["error"] ?? "";
    $values["ERROR"] = is_string($errorKey) ? ($messages[$errorKey] ?? "") : "";
    $values["ERROR_HIDDEN"] = $values["ERROR"] === "" ? "hidden" : "";
    $values["STATUS_MESSAGE"] = ($_GET["logged_out"] ?? "") === "1"
        ? "Anda sudah logout."
        : "";
    $values["PAGE_TITLE"] = "Login | FJ Website";
} else {
    $messages = [
        "username" => "Nama wajib diisi dan maksimal 100 karakter.",
        "password" => "Password harus terdiri dari minimal 8 karakter.",
        "confirmation" => "Konfirmasi password tidak sama.",
        "duplicate" => "Nama tersebut sudah digunakan. Silakan pilih nama lain.",
        "birthdate" => "Tanggal lahir tidak valid.",
        "region" => "Pilih kombinasi wilayah yang valid.",
        "error" => "Akun belum dapat dibuat. Silakan coba lagi.",
    ];
    $errorKey = $_GET["error"] ?? "";
    $values["ERROR"] = is_string($errorKey) ? ($messages[$errorKey] ?? "") : "";
    $values["ERROR_HIDDEN"] = $values["ERROR"] === "" ? "hidden" : "";
    $values["PAGE_TITLE"] = "Registrasi";
}

$source = file_get_contents(__DIR__ . "/fjclientserver.html");
if ($source === false) {
    error_log("Unable to read fjclientserver.html.");
    http_response_code(500);
    exit("Halaman tidak dapat ditampilkan. Silakan coba lagi.");
}

if (
    !preg_match("~<head>(.*?)</head>~is", $source, $head)
    || !preg_match(
        '~<template\s+id="' . preg_quote($page, "~") . '"\s*>(.*?)</template>~is',
        $source,
        $template
    )
) {
    error_log("Page template not found: " . $page);
    http_response_code(500);
    exit("Halaman tidak dapat ditampilkan. Silakan coba lagi.");
}

 $replacements = [];
foreach ($values as $key => $value) {
    $replacements["{{" . $key . "}}"] = htmlspecialchars(
        (string) $value,
        ENT_QUOTES | ENT_SUBSTITUTE,
        "UTF-8"
    );
}

header("Content-Type: text/html; charset=utf-8");
header("Cache-Control: no-store, no-cache, must-revalidate");
header("X-Content-Type-Options: nosniff");
echo "<!DOCTYPE html>\n<html lang=\"id\">\n<head>\n"
    . strtr($head[1], $replacements)
    . "\n</head>\n<body>\n"
    . strtr($template[1], $replacements)
    . "\n</body>\n</html>";