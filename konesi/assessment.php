<?php

function assessment_get_latest_attempt(mysqli $conn, int $userId, int $topicId, string $type): ?array
{
    $stmt = mysqli_prepare(
        $conn,
        "SELECT id, cycle_number, status, started_at, TIMESTAMPDIFF(SECOND, started_at, NOW())
         FROM student_assessment_attempts
         WHERE user_id = ? AND topic_id = ? AND assessment_type = ?
         ORDER BY id DESC
         LIMIT 1"
    );
    if (
        $stmt === false
        || !mysqli_stmt_bind_param($stmt, "iis", $userId, $topicId, $type)
        || !mysqli_stmt_execute($stmt)
        || !mysqli_stmt_bind_result($stmt, $attemptId, $cycleNumber, $status, $startedAt, $elapsedSeconds)
    ) {
        error_log("Assessment attempt lookup failed: " . mysqli_error($conn));
        throw new RuntimeException("Sesi soal gagal diperiksa.");
    }

    $attempt = null;
    if (mysqli_stmt_fetch($stmt)) {
        $attempt = [
            "id" => (int) $attemptId,
            "cycle_number" => (int) $cycleNumber,
            "status" => $status,
            "started_at" => $startedAt,
            "elapsed_seconds" => (int) $elapsedSeconds,
        ];
    }
    mysqli_stmt_close($stmt);
    return $attempt;
}

function assessment_start_attempt(
    mysqli $conn,
    int $userId,
    int $topicId,
    string $type,
    int $questionCount
): ?int {
    mysqli_begin_transaction($conn);

    $lockStmt = mysqli_prepare($conn, "SELECT id FROM utbk_topics WHERE id = ? FOR UPDATE");
    if (
        $lockStmt === false
        || !mysqli_stmt_bind_param($lockStmt, "i", $topicId)
        || !mysqli_stmt_execute($lockStmt)
        || !mysqli_stmt_bind_result($lockStmt, $lockedTopicId)
    ) {
        mysqli_rollback($conn);
        error_log("Assessment topic lock failed: " . mysqli_error($conn));
        throw new RuntimeException("Sesi soal gagal dimulai.");
    }
    if (!mysqli_stmt_fetch($lockStmt)) {
        mysqli_stmt_close($lockStmt);
        mysqli_rollback($conn);
        throw new RuntimeException("Topik soal tidak ditemukan.");
    }
    mysqli_stmt_close($lockStmt);

    try {
        $latestAttempt = assessment_get_latest_attempt($conn, $userId, $topicId, $type);
    } catch (RuntimeException $error) {
        mysqli_rollback($conn);
        throw $error;
    }
    if ($latestAttempt !== null && $latestAttempt["status"] === "active") {
        mysqli_commit($conn);
        return $latestAttempt["id"];
    }

    $poolStmt = mysqli_prepare(
        $conn,
        "SELECT COUNT(*) FROM utbk_questions
         WHERE topic_id = ? AND assessment_type = ?"
    );
    if (
        $poolStmt === false
        || !mysqli_stmt_bind_param($poolStmt, "is", $topicId, $type)
        || !mysqli_stmt_execute($poolStmt)
        || !mysqli_stmt_bind_result($poolStmt, $poolCount)
        || !mysqli_stmt_fetch($poolStmt)
    ) {
        mysqli_rollback($conn);
        error_log("Assessment question pool lookup failed: " . mysqli_error($conn));
        throw new RuntimeException("Bank soal gagal diperiksa.");
    }
    mysqli_stmt_close($poolStmt);

    if ((int) $poolCount < $questionCount) {
        mysqli_commit($conn);
        return null;
    }

    $cycleNumber = $latestAttempt === null ? 1 : $latestAttempt["cycle_number"];
    try {
        $candidateIds = assessment_get_candidate_ids(
            $conn,
            $userId,
            $topicId,
            $type,
            $cycleNumber,
            $questionCount
        );
        if (count($candidateIds) < $questionCount) {
            $cycleNumber++;
            $candidateIds = assessment_get_candidate_ids(
                $conn,
                $userId,
                $topicId,
                $type,
                $cycleNumber,
                $questionCount
            );
        }
    } catch (RuntimeException $error) {
        mysqli_rollback($conn);
        throw $error;
    }
    if (count($candidateIds) < $questionCount) {
        mysqli_commit($conn);
        return null;
    }

    $attemptStmt = mysqli_prepare(
        $conn,
        "INSERT INTO student_assessment_attempts
            (user_id, topic_id, assessment_type, cycle_number)
         VALUES (?, ?, ?, ?)"
    );
    if (
        $attemptStmt === false
        || !mysqli_stmt_bind_param($attemptStmt, "iisi", $userId, $topicId, $type, $cycleNumber)
        || !mysqli_stmt_execute($attemptStmt)
    ) {
        mysqli_rollback($conn);
        error_log("Creating assessment attempt failed: " . mysqli_error($conn));
        throw new RuntimeException("Sesi soal gagal dibuat.");
    }
    $attemptId = (int) mysqli_insert_id($conn);
    mysqli_stmt_close($attemptStmt);

    $itemStmt = mysqli_prepare(
        $conn,
        "INSERT INTO student_assessment_attempt_questions (attempt_id, question_id, position)
         VALUES (?, ?, ?)"
    );
    if ($itemStmt === false) {
        mysqli_rollback($conn);
        error_log("Preparing assessment assignment failed: " . mysqli_error($conn));
        throw new RuntimeException("Paket soal gagal disimpan.");
    }
    foreach ($candidateIds as $index => $questionId) {
        $position = $index + 1;
        if (
            !mysqli_stmt_bind_param($itemStmt, "iii", $attemptId, $questionId, $position)
            || !mysqli_stmt_execute($itemStmt)
        ) {
            mysqli_stmt_close($itemStmt);
            mysqli_rollback($conn);
            error_log("Saving assessment assignment failed: " . mysqli_error($conn));
            throw new RuntimeException("Paket soal gagal disimpan.");
        }
    }
    mysqli_stmt_close($itemStmt);
    mysqli_commit($conn);
    return $attemptId;
}

function assessment_get_candidate_ids(
    mysqli $conn,
    int $userId,
    int $topicId,
    string $type,
    int $cycleNumber,
    int $limit
): array {
    $stmt = mysqli_prepare(
        $conn,
        "SELECT q.id
         FROM utbk_questions q
         WHERE q.topic_id = ? AND q.assessment_type = ?
           AND NOT EXISTS (
               SELECT 1
               FROM student_assessment_attempt_questions aq
               INNER JOIN student_assessment_attempts a ON a.id = aq.attempt_id
               WHERE a.user_id = ? AND a.topic_id = ? AND a.assessment_type = ?
                 AND a.cycle_number = ? AND aq.question_id = q.id
           )
         ORDER BY RAND()
         LIMIT ?"
    );
    if (
        $stmt === false
        || !mysqli_stmt_bind_param($stmt, "isiisii", $topicId, $type, $userId, $topicId, $type, $cycleNumber, $limit)
        || !mysqli_stmt_execute($stmt)
        || !mysqli_stmt_bind_result($stmt, $questionId)
    ) {
        error_log("Assessment question selection failed: " . mysqli_error($conn));
        throw new RuntimeException("Soal acak gagal dipilih.");
    }

    $questionIds = [];
    while (mysqli_stmt_fetch($stmt)) {
        $questionIds[] = (int) $questionId;
    }
    mysqli_stmt_close($stmt);
    return $questionIds;
}

function assessment_get_progress(mysqli $conn, int $attemptId): array
{
    $stmt = mysqli_prepare(
        $conn,
        "SELECT COUNT(*), COUNT(selected_option), COALESCE(SUM(is_correct), 0)
         FROM student_assessment_attempt_questions
         WHERE attempt_id = ?"
    );
    if (
        $stmt === false
        || !mysqli_stmt_bind_param($stmt, "i", $attemptId)
        || !mysqli_stmt_execute($stmt)
        || !mysqli_stmt_bind_result($stmt, $questionCount, $answeredCount, $correctCount)
        || !mysqli_stmt_fetch($stmt)
    ) {
        error_log("Assessment progress lookup failed: " . mysqli_error($conn));
        throw new RuntimeException("Progres pengerjaan soal gagal dimuat.");
    }
    mysqli_stmt_close($stmt);

    $complete = (int) $questionCount > 0 && (int) $answeredCount >= (int) $questionCount;
    if ($complete) {
        $completeStmt = mysqli_prepare(
            $conn,
            "UPDATE student_assessment_attempts
             SET status = 'completed', completed_at = COALESCE(completed_at, NOW())
             WHERE id = ? AND status = 'active'"
        );
        if (
            $completeStmt === false
            || !mysqli_stmt_bind_param($completeStmt, "i", $attemptId)
            || !mysqli_stmt_execute($completeStmt)
        ) {
            error_log("Completing assessment attempt failed: " . mysqli_error($conn));
            throw new RuntimeException("Sesi soal gagal dituntaskan.");
        }
        mysqli_stmt_close($completeStmt);
    }

    return [
        "question_count" => (int) $questionCount,
        "answered_count" => (int) $answeredCount,
        "correct_count" => (int) $correctCount,
        "complete" => $complete,
    ];
}

function assessment_fetch_questions(
    mysqli $conn,
    int $userId,
    int $attemptId,
    string $type,
    bool $revealAnswers
): array {
    $stmt = mysqli_prepare(
        $conn,
        "SELECT q.id, aq.position, q.prompt,
                q.option_a, q.option_b, q.option_c, q.option_d,
                aq.selected_option, aq.is_correct,
                q.correct_option, q.explanation,
                COALESCE(p.attempts, 0)
         FROM student_assessment_attempt_questions aq
         INNER JOIN student_assessment_attempts a ON a.id = aq.attempt_id
         INNER JOIN utbk_questions q ON q.id = aq.question_id
         LEFT JOIN student_question_progress p
           ON p.question_id = q.id AND p.user_id = ?
         WHERE aq.attempt_id = ? AND a.assessment_type = ?
         ORDER BY aq.position"
    );
    if (
        $stmt === false
        || !mysqli_stmt_bind_param($stmt, "iis", $userId, $attemptId, $type)
        || !mysqli_stmt_execute($stmt)
        || !mysqli_stmt_bind_result(
            $stmt,
            $questionId,
            $position,
            $prompt,
            $optionA,
            $optionB,
            $optionC,
            $optionD,
            $selectedOption,
            $isCorrect,
            $correctOption,
            $explanation,
            $attempts
        )
    ) {
        error_log("Assessment questions query failed: " . mysqli_error($conn));
        throw new RuntimeException("Paket soal gagal dimuat.");
    }

    $questions = [];
    while (mysqli_stmt_fetch($stmt)) {
        $questions[] = [
            "id" => (int) $questionId,
            "position" => (int) $position,
            "prompt" => $prompt,
            "options" => [
                "A" => $optionA,
                "B" => $optionB,
                "C" => $optionC,
                "D" => $optionD,
            ],
            "selected_option" => $selectedOption,
            "is_correct" => $revealAnswers && $isCorrect !== null ? (bool) $isCorrect : null,
            "attempts" => (int) $attempts,
            "correct_option" => $revealAnswers ? $correctOption : null,
            "explanation" => $revealAnswers ? $explanation : null,
        ];
    }
    mysqli_stmt_close($stmt);
    return $questions;
}
