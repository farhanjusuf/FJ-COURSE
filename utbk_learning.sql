-- After importing this curriculum seed, import utbk_question_pool.sql to enable randomized practice and tryout sets.
CREATE TABLE IF NOT EXISTS utbk_subtests (
    id SMALLINT UNSIGNED NOT NULL AUTO_INCREMENT,
    slug VARCHAR(50) NOT NULL,
    code VARCHAR(20) NOT NULL,
    name VARCHAR(120) NOT NULL,
    test_group VARCHAR(80) NOT NULL,
    official_question_count SMALLINT UNSIGNED NOT NULL,
    official_duration_minutes DECIMAL(5,2) NOT NULL,
    source_year SMALLINT UNSIGNED NOT NULL,
    source_url VARCHAR(255) NOT NULL,
    description TEXT NOT NULL,
    PRIMARY KEY (id),
    UNIQUE KEY uq_utbk_subtests_slug (slug)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS utbk_topics (
    id INT UNSIGNED NOT NULL AUTO_INCREMENT,
    subtest_id SMALLINT UNSIGNED NOT NULL,
    slug VARCHAR(80) NOT NULL,
    category_name VARCHAR(100) NOT NULL,
    title VARCHAR(160) NOT NULL,
    summary TEXT NOT NULL,
    sort_order SMALLINT UNSIGNED NOT NULL DEFAULT 0,
    review_status ENUM('draft', 'reviewed') NOT NULL DEFAULT 'draft',
    PRIMARY KEY (id),
    UNIQUE KEY uq_utbk_topics_slug (slug),
    KEY idx_utbk_topics_subtest_order (subtest_id, sort_order),
    CONSTRAINT fk_utbk_topics_subtest
        FOREIGN KEY (subtest_id) REFERENCES utbk_subtests (id)
        ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS utbk_lesson_sections (
    id INT UNSIGNED NOT NULL AUTO_INCREMENT,
    topic_id INT UNSIGNED NOT NULL,
    sort_order SMALLINT UNSIGNED NOT NULL,
    heading VARCHAR(160) NOT NULL,
    body TEXT NOT NULL,
    PRIMARY KEY (id),
    UNIQUE KEY uq_utbk_lesson_section_order (topic_id, sort_order),
    CONSTRAINT fk_utbk_lesson_sections_topic
        FOREIGN KEY (topic_id) REFERENCES utbk_topics (id)
        ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS utbk_questions (
    id INT UNSIGNED NOT NULL AUTO_INCREMENT,
    topic_id INT UNSIGNED NOT NULL,
    assessment_type ENUM('practice', 'tryout') NOT NULL DEFAULT 'practice',
    position SMALLINT UNSIGNED NOT NULL,
    prompt TEXT NOT NULL,
    option_a TEXT NOT NULL,
    option_b TEXT NOT NULL,
    option_c TEXT NOT NULL,
    option_d TEXT NOT NULL,
    correct_option CHAR(1) NOT NULL,
    explanation TEXT NOT NULL,
    difficulty ENUM('mudah', 'sedang', 'menantang') NOT NULL,
    PRIMARY KEY (id),
    UNIQUE KEY uq_utbk_question_position (topic_id, assessment_type, position),
    CONSTRAINT fk_utbk_questions_topic
        FOREIGN KEY (topic_id) REFERENCES utbk_topics (id)
        ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

SET @assessment_type_exists = (
    SELECT COUNT(*)
    FROM information_schema.COLUMNS
    WHERE TABLE_SCHEMA = DATABASE()
      AND TABLE_NAME = 'utbk_questions'
      AND COLUMN_NAME = 'assessment_type'
);
SET @assessment_migration = IF(
    @assessment_type_exists = 0,
    'ALTER TABLE utbk_questions ADD COLUMN assessment_type ENUM(''practice'', ''tryout'') NOT NULL DEFAULT ''practice'' AFTER topic_id',
    'SELECT 1'
);
PREPARE assessment_migration_stmt FROM @assessment_migration;
EXECUTE assessment_migration_stmt;
DEALLOCATE PREPARE assessment_migration_stmt;

SET @old_question_index_exists = (
    SELECT COUNT(*)
    FROM information_schema.STATISTICS
    WHERE TABLE_SCHEMA = DATABASE()
      AND TABLE_NAME = 'utbk_questions'
      AND INDEX_NAME = 'uq_utbk_question_position'
      AND SEQ_IN_INDEX = 2
      AND COLUMN_NAME = 'position'
);
SET @index_migration = IF(
    @old_question_index_exists > 0,
    'ALTER TABLE utbk_questions DROP INDEX uq_utbk_question_position, ADD UNIQUE KEY uq_utbk_question_position (topic_id, assessment_type, position)',
    'SELECT 1'
);
PREPARE question_index_migration_stmt FROM @index_migration;
EXECUTE question_index_migration_stmt;
DEALLOCATE PREPARE question_index_migration_stmt;

CREATE TABLE IF NOT EXISTS student_assessment_attempts (
    id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
    user_id INT NOT NULL,
    topic_id INT UNSIGNED NOT NULL,
    assessment_type ENUM('practice', 'tryout') NOT NULL,
    cycle_number INT UNSIGNED NOT NULL DEFAULT 1,
    status ENUM('active', 'completed') NOT NULL DEFAULT 'active',
    started_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    completed_at DATETIME DEFAULT NULL,
    PRIMARY KEY (id),
    KEY idx_assessment_attempt_lookup (user_id, topic_id, assessment_type, id),
    CONSTRAINT fk_assessment_attempt_user
        FOREIGN KEY (user_id) REFERENCES users (id)
        ON DELETE CASCADE,
    CONSTRAINT fk_assessment_attempt_topic
        FOREIGN KEY (topic_id) REFERENCES utbk_topics (id)
        ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS student_assessment_attempt_questions (
    attempt_id BIGINT UNSIGNED NOT NULL,
    question_id INT UNSIGNED NOT NULL,
    position SMALLINT UNSIGNED NOT NULL,
    selected_option CHAR(1) DEFAULT NULL,
    is_correct TINYINT(1) DEFAULT NULL,
    answered_at DATETIME DEFAULT NULL,
    PRIMARY KEY (attempt_id, position),
    UNIQUE KEY uq_assessment_attempt_question (attempt_id, question_id),
    CONSTRAINT fk_assessment_attempt_questions_attempt
        FOREIGN KEY (attempt_id) REFERENCES student_assessment_attempts (id)
        ON DELETE CASCADE,
    CONSTRAINT fk_assessment_attempt_questions_question
        FOREIGN KEY (question_id) REFERENCES utbk_questions (id)
        ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS student_topic_progress (
    user_id INT NOT NULL,
    topic_id INT UNSIGNED NOT NULL,
    lesson_completed_at DATETIME DEFAULT NULL,
    PRIMARY KEY (user_id, topic_id),
    CONSTRAINT fk_student_topic_progress_user
        FOREIGN KEY (user_id) REFERENCES users (id)
        ON DELETE CASCADE,
    CONSTRAINT fk_student_topic_progress_topic
        FOREIGN KEY (topic_id) REFERENCES utbk_topics (id)
        ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS student_question_progress (
    user_id INT NOT NULL,
    question_id INT UNSIGNED NOT NULL,
    selected_option CHAR(1) NOT NULL,
    is_correct TINYINT(1) NOT NULL,
    attempts INT UNSIGNED NOT NULL DEFAULT 1,
    updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    PRIMARY KEY (user_id, question_id),
    CONSTRAINT fk_student_question_progress_user
        FOREIGN KEY (user_id) REFERENCES users (id)
        ON DELETE CASCADE,
    CONSTRAINT fk_student_question_progress_question
        FOREIGN KEY (question_id) REFERENCES utbk_questions (id)
        ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

INSERT INTO utbk_subtests (
    slug, code, name, test_group, official_question_count,
    official_duration_minutes, source_year, source_url, description
) VALUES (
    'penalaran-umum',
    'PU',
    'Penalaran Umum',
    'Tes Potensi Skolastik',
    30,
    30.00,
    2026,
    'https://snpmb.id/fr/',
    'Mengukur penalaran induktif, deduktif, dan kuantitatif.'
), (
    'pengetahuan-pemahaman-umum',
    'PPU',
    'Pengetahuan dan Pemahaman Umum',
    'Tes Potensi Skolastik',
    20,
    15.00,
    2026,
    'https://snpmb.id/fr/',
    'Mengukur pemahaman leksikal dan analisis hubungan kata, frasa, serta kalimat dalam konteks bacaan.'
), (
    'pemahaman-bacaan-menulis',
    'PBM',
    'Pemahaman Bacaan dan Menulis',
    'Tes Potensi Skolastik',
    20,
    25.00,
    2026,
    'https://snpmb.id/fr/',
    'Mengukur kemampuan memilih, menata, dan memperbaiki gagasan berdasarkan bacaan.'
), (
    'pengetahuan-kuantitatif',
    'PK',
    'Pengetahuan Kuantitatif',
    'Tes Potensi Skolastik',
    20,
    20.00,
    2026,
    'https://snpmb.id/fr/',
    'Latihan matematika yang menekankan penalaran, pemahaman konsep, dan pemilihan strategi. Cakupan resmi meliputi bilangan, aljabar, geometri dan pengukuran, analisis data, serta peluang.'
), (
    'literasi-bahasa-indonesia',
    'LBI',
    'Literasi dalam Bahasa Indonesia',
    'Tes Literasi',
    30,
    42.50,
    2026,
    'https://snpmb.id/fr/',
    'Mengukur kemampuan menemukan, memahami, menilai, dan merefleksi informasi dalam teks berbahasa Indonesia.'
), (
    'literasi-bahasa-inggris',
    'LBE',
    'Literasi dalam Bahasa Inggris',
    'Tes Literasi',
    20,
    20.00,
    2026,
    'https://snpmb.id/fr/',
    'Mengukur kemampuan menemukan, memahami, menilai, dan merefleksi informasi dalam teks berbahasa Inggris.'
), (
    'penalaran-matematika',
    'PM',
    'Penalaran Matematika',
    'Tes Literasi',
    20,
    42.50,
    2026,
    'https://snpmb.id/fr/',
    'Mengukur kemampuan merumuskan, menggunakan, serta menafsirkan matematika dalam berbagai konteks.'
)
ON DUPLICATE KEY UPDATE
    id = LAST_INSERT_ID(id),
    code = VALUES(code),
    name = VALUES(name),
    test_group = VALUES(test_group),
    official_question_count = VALUES(official_question_count),
    official_duration_minutes = VALUES(official_duration_minutes),
    source_year = VALUES(source_year),
    source_url = VALUES(source_url),
    description = VALUES(description);

SET @pk_subtest_id = (
    SELECT id FROM utbk_subtests WHERE slug = 'pengetahuan-kuantitatif'
);

INSERT INTO utbk_topics (
    subtest_id, slug, category_name, title, summary, sort_order, review_status
) VALUES (
    @pk_subtest_id,
    'fungsi-dasar',
    'Aljabar',
    'Fungsi Dasar',
    'Materi terstruktur tentang fungsi sebagai pemetaan, notasi dan nilai fungsi, persamaan, grafik linear dan kuadrat, komposisi, serta batas domain.',
    1,
    'draft'
)
ON DUPLICATE KEY UPDATE
    id = LAST_INSERT_ID(id),
    subtest_id = VALUES(subtest_id),
    category_name = VALUES(category_name),
    title = VALUES(title),
    summary = VALUES(summary),
    sort_order = VALUES(sort_order),
    review_status = VALUES(review_status);

SET @fungsi_topic_id = LAST_INSERT_ID();

INSERT INTO utbk_lesson_sections (topic_id, sort_order, heading, body) VALUES
(
    @fungsi_topic_id,
    1,
    'Tujuan belajar',
    'Di akhir materi ini kamu dapat menjelaskan fungsi sebagai aturan input-output, membaca notasi f(x), menghitung nilai fungsi, menemukan input yang belum diketahui, membaca grafik fungsi linear dan kuadrat, menghitung komposisi, serta menentukan domain sederhana.\n\nSediakan kertas untuk mencatat input, proses, dan output. Jangan hanya menghafal rumus: periksa apa arti setiap angka dan bagaimana perubahan input memengaruhi output.'
),
(
    @fungsi_topic_id,
    2,
    'Memahami fungsi',
    'Bayangkan fungsi sebagai mesin: masukkan nilai x, ikuti aturan, lalu dapatkan satu output. Setiap input yang diperbolehkan hanya boleh memiliki satu output. Dua input berbeda boleh menghasilkan output yang sama.\n\nDomain adalah kumpulan input yang diperbolehkan. Kodomain adalah kumpulan output yang mungkin dituju, sedangkan range adalah output yang benar-benar dihasilkan. Contoh: jika f(x) = 2x + 1 dan domainnya {0, 1, 2}, maka outputnya {1, 3, 5}.\n\nPada diagram panah, setiap anggota domain harus memiliki tepat satu panah keluar. Pada grafik, satu nilai x tidak boleh berpasangan dengan dua nilai y; cara memeriksanya dikenal sebagai uji garis vertikal.\n\n[[visual:function-mapping]]'
),
(
    @fungsi_topic_id,
    3,
    'Membaca notasi dan menghitung nilai fungsi',
    'f(x) dibaca sebagai nilai fungsi f ketika inputnya x, bukan perkalian f dan x. Untuk mencari f(a), gantikan semua x dengan a dan gunakan tanda kurung jika inputnya negatif atau berupa bentuk aljabar.\n\nContoh: jika f(x) = x^2 - 3x + 2, maka f(4) = 4^2 - 3(4) + 2 = 16 - 12 + 2 = 6. Jika inputnya -2, hitung f(-2) = (-2)^2 - 3(-2) + 2 = 4 + 6 + 2 = 12.\n\nPeriksa urutan operasi: pangkat dikerjakan sebelum perkalian dan penjumlahan. Kesalahan umum adalah menulis (-2)^2 sebagai -4 atau hanya mengganti sebagian x.'
),
(
    @fungsi_topic_id,
    4,
    'Menentukan input yang belum diketahui',
    'Jika output diketahui dan input belum diketahui, ubah informasi itu menjadi persamaan. Tuliskan f(a) sesuai rumus, samakan dengan output yang diketahui, lalu lakukan operasi yang sama pada kedua ruas.\n\nContoh: f(x) = 4x - 7 dan f(a) = 13. Maka 4a - 7 = 13, 4a = 20, sehingga a = 5. Cek kembali: f(5) = 20 - 7 = 13.\n\nJika persamaan menghasilkan dua nilai, uji keduanya pada persamaan awal. Jangan membuang solusi sebelum memeriksa apakah input tersebut termasuk domain fungsi.'
),
(
    @fungsi_topic_id,
    5,
    'Membaca grafik fungsi linear',
    'Fungsi linear berbentuk f(x) = mx + b. Pada grafik, m adalah gradien: perubahan y ketika x bertambah satu satuan. Nilai b adalah titik potong sumbu-y, yaitu nilai fungsi saat x = 0.\n\nContoh f(x) = 2x + 1 memiliki gradien 2 dan memotong sumbu-y di (0, 1). Saat x naik 1, y naik 2. Untuk menggambar garis, tandai (0, 1), lalu gunakan pola naik 2 dan ke kanan 1. Titik lain seperti (1, 3) harus berada pada garis yang sama.\n\nGradien positif berarti garis naik dari kiri ke kanan; gradien negatif berarti garis turun. Jika gradien nol, grafiknya mendatar. Baca skala kedua sumbu sebelum membandingkan titik.\n\n[[visual:linear-function]]'
),
(
    @fungsi_topic_id,
    6,
    'Mengenali bentuk dan titik penting fungsi kuadrat',
    'Fungsi kuadrat berbentuk f(x) = ax^2 + bx + c dengan a tidak sama dengan nol. Grafiknya berupa parabola. Jika a positif, parabola terbuka ke atas; jika a negatif, parabola terbuka ke bawah.\n\nContoh f(x) = x^2 - 4x + 3 dapat difaktorkan menjadi (x - 1)(x - 3). Grafik memotong sumbu-x pada x = 1 dan x = 3. Sumbu simetrinya berada di tengah kedua akar, yaitu x = 2. Nilai di titik itu adalah f(2) = -1, sehingga puncaknya (2, -1).\n\nAkar memberi tahu kapan output bernilai nol; titik puncak menunjukkan nilai minimum atau maksimum. Grafik membantu melihat hubungan ketiganya tanpa harus menebak dari bentuk rumus.\n\n[[visual:quadratic-function]]'
),
(
    @fungsi_topic_id,
    7,
    'Menghitung komposisi fungsi',
    'Komposisi (f o g)(x) berarti f(g(x)): kerjakan fungsi yang di dalam terlebih dahulu. Nilai keluaran g menjadi masukan f.\n\nContoh: f(x) = 2x + 1 dan g(x) = x - 2. Maka (f o g)(5) = f(g(5)) = f(3) = 7. Sebaliknya, (g o f)(5) = g(11) = 9, jadi urutan fungsi penting dan hasilnya umumnya berbeda.\n\nUntuk bentuk aljabar, substitusikan seluruh ekspresi g(x) ke setiap x pada f(x), lalu sederhanakan. Gunakan tanda kurung agar operasi tidak tertukar.\n\n[[visual:function-composition]]'
),
(
    @fungsi_topic_id,
    8,
    'Menentukan domain fungsi',
    'Domain adalah semua input yang membuat setiap operasi pada fungsi terdefinisi. Untuk pecahan, penyebut tidak boleh nol. Untuk akar berpangkat genap, bagian di dalam akar harus bernilai nol atau lebih.\n\nContoh 1: h(x) = (x + 2)/(x - 5). Syarat x - 5 tidak sama dengan nol memberi x tidak sama dengan 5.\n\nContoh 2: k(x) = akar(x - 1). Syarat x - 1 >= 0 memberi x >= 1. Jika kedua jenis pembatas muncul, penuhi semua syarat sekaligus.\n\nTuliskan nilai yang dilarang pada garis bilangan. Lingkaran kosong berarti batas tidak ikut; titik penuh berarti batas ikut. Terakhir, uji satu nilai yang diperbolehkan ke rumus untuk memastikan perhitungannya masuk akal.\n\n[[visual:number-line]]'
)
ON DUPLICATE KEY UPDATE
    heading = VALUES(heading),
    body = VALUES(body);

-- Expanded lesson content updates the starter rows and adds further sections.
INSERT INTO utbk_topics (
    subtest_id, slug, category_name, title, summary, sort_order, review_status
) VALUES
(
    (SELECT id FROM utbk_subtests WHERE slug = 'penalaran-umum'),
    'dasar-penalaran-umum',
    'Penalaran',
    'Penalaran Induktif, Deduktif, dan Kuantitatif',
    'Materi penalaran induktif dan deduktif, hubungan kuantitatif, penalaran bersyarat, serta evaluasi klaim dan bukti.',
    1,
    'draft'
),
(
    (SELECT id FROM utbk_subtests WHERE slug = 'pengetahuan-pemahaman-umum'),
    'makna-kata-dan-konteks',
    'Pemahaman Umum',
    'Makna Kata dan Hubungan dalam Konteks',
    'Materi pemaknaan kata dalam konteks, nuansa, hubungan antarkalimat, informasi tersurat, inferensi, dan evaluasi pilihan.',
    1,
    'draft'
),
(
    (SELECT id FROM utbk_subtests WHERE slug = 'pemahaman-bacaan-menulis'),
    'gagasan-kalimat-efektif',
    'Membaca dan Menulis',
    'Memilih, Menata, dan Memperbaiki Gagasan',
    'Materi gagasan utama, organisasi paragraf, kohesi, kalimat efektif, pilihan kata, dan penyuntingan ejaan.',
    1,
    'draft'
),
(
    (SELECT id FROM utbk_subtests WHERE slug = 'literasi-bahasa-indonesia'),
    'membaca-kritis-indonesia',
    'Literasi',
    'Menemukan dan Menilai Informasi dalam Teks',
    'Materi strategi membaca teks, gagasan dan inferensi, evaluasi klaim, tujuan penulis, serta interpretasi data.',
    1,
    'draft'
),
(
    (SELECT id FROM utbk_subtests WHERE slug = 'literasi-bahasa-inggris'),
    'reading-inference-english',
    'Literacy',
    'Reading for Evidence and Inference',
    'A structured unit on main ideas, supporting details, evidence-based inference, context clues, cohesion, tone, and claims.',
    1,
    'draft'
),
(
    (SELECT id FROM utbk_subtests WHERE slug = 'penalaran-matematika'),
    'pemodelan-matematika',
    'Pemodelan',
    'Merumuskan dan Menafsirkan Masalah',
    'Materi pemodelan, rasio dan laju, hubungan linear, geometri, statistik, peluang, serta penafsiran hasil dalam konteks.',
    1,
    'draft'
)
ON DUPLICATE KEY UPDATE
    id = LAST_INSERT_ID(id),
    subtest_id = VALUES(subtest_id),
    category_name = VALUES(category_name),
    title = VALUES(title),
    summary = VALUES(summary),
    sort_order = VALUES(sort_order),
    review_status = VALUES(review_status);
SET @pu_topic_id = (SELECT id FROM utbk_topics WHERE slug = 'dasar-penalaran-umum');
SET @ppu_topic_id = (SELECT id FROM utbk_topics WHERE slug = 'makna-kata-dan-konteks');
SET @pbm_topic_id = (SELECT id FROM utbk_topics WHERE slug = 'gagasan-kalimat-efektif');
SET @lbi_topic_id = (SELECT id FROM utbk_topics WHERE slug = 'membaca-kritis-indonesia');
SET @lbe_topic_id = (SELECT id FROM utbk_topics WHERE slug = 'reading-inference-english');
SET @pm_topic_id = (SELECT id FROM utbk_topics WHERE slug = 'pemodelan-matematika');

INSERT INTO utbk_lesson_sections (topic_id, sort_order, heading, body) VALUES
(
    @pu_topic_id,
    1,
    'Tujuan belajar',
    'Pada unit ini kamu akan berlatih mengenali pola, menarik kesimpulan yang pasti mengikuti premis, membandingkan besaran, serta menilai apakah bukti cukup kuat untuk mendukung klaim.\n\nBiasakan memisahkan informasi yang diberikan, aturan yang boleh digunakan, dan kesimpulan yang diminta. Jangan menambah fakta yang tidak ada di soal.'
),
(
    @pu_topic_id,
    2,
    'Menemukan pola secara induktif',
    'Penalaran induktif menggunakan beberapa contoh untuk menyusun dugaan aturan. Pada urutan 2, 6, 12, 20, 30, selisihnya berturut-turut 4, 6, 8, 10. Jika pola selisih bertambah 2, selisih berikutnya 12 dan suku selanjutnya 42.\n\nSelalu uji aturan pada semua data, bukan hanya dua angka pertama. Pola yang cocok dengan contoh terbatas merupakan dugaan terbaik, bukan bukti bahwa tidak ada aturan lain yang mungkin.\n\n[[visual:sequence-pattern]]'
),
(
    @pu_topic_id,
    3,
    'Menarik kesimpulan secara deduktif',
    'Penalaran deduktif dimulai dari premis yang dianggap benar, lalu mengikuti aturan logika. Dari “Jika P, maka Q” dan “P”, kesimpulan “Q” sah. Bentuk lain yang sah adalah kontraposisi: dari “Jika P, maka Q” juga berlaku “Jika bukan Q, maka bukan P”.\n\nContoh: semua anggota yang terdaftar mendapat kartu. Rani terdaftar. Jadi Rani mendapat kartu. Kita tidak boleh membalik aturan itu menjadi “semua pemilik kartu pasti terdaftar” kecuali informasi tersebut juga diberikan.\n\n[[visual:logic-chain]]'
),
(
    @pu_topic_id,
    4,
    'Membandingkan besaran dan pola kuantitatif',
    'Pilih hubungan yang sesuai: selisih untuk perubahan tetap, rasio untuk perbandingan perkalian, laju untuk besaran per satuan, dan rata-rata untuk merangkum data. Samakan satuan sebelum membandingkan.\n\nContoh: resep untuk 4 porsi memakai 300 gram bahan. Untuk 10 porsi, faktor skalanya 10/4 = 2,5, sehingga dibutuhkan 300 x 2,5 = 750 gram jika takarannya berbanding lurus.\n\n[[visual:ratio-table]]'
),
(
    @pu_topic_id,
    5,
    'Memeriksa argumen dan asumsi',
    'Sebuah argumen memiliki klaim, bukti, dan penghubung alasan. Tanyakan apakah bukti relevan, apakah jumlah dan sumber datanya cukup, serta apakah ada asumsi tersembunyi.\n\nJika suatu kesimpulan hanya berlaku bila asumsi tertentu benar, sebutkan asumsi itu. Dua hal yang berubah bersamaan belum tentu memiliki hubungan sebab-akibat; mungkin ada faktor ketiga yang memengaruhi keduanya.\n\n[[visual:claim-evidence]]'
),
(
    @pu_topic_id,
    6,
    'Membaca hubungan bersyarat dan urutan',
    'Kata “semua”, “sebagian”, “hanya jika”, “sebelum”, dan “setelah” membatasi kesimpulan. Buat tabel kecil atau diagram panah untuk menjaga hubungan tetap jelas.\n\n“P hanya jika Q” berarti Q merupakan syarat perlu bagi P. “P jika Q” berarti Q cukup untuk menghasilkan P. Dalam soal urutan, gabungkan setiap batasan satu per satu dan tandai posisi yang sudah pasti sebelum mengisi sisanya.'
),
(
    @pu_topic_id,
    7,
    'Strategi memeriksa jawaban',
    'Tandai fakta dan batasan pada soal. Ubah informasi menjadi urutan, tabel, persamaan, atau diagram. Kerjakan satu hubungan pada satu waktu, lalu uji pilihan jawaban terhadap seluruh premis.\n\nWaspadai generalisasi dari sampel kecil, membalik implikasi, mencampur korelasi dengan sebab-akibat, dan pilihan yang menambahkan kata mutlak seperti “selalu” atau “pasti”.'
),
(
    @ppu_topic_id,
    1,
    'Tujuan belajar',
    'Di unit ini kamu akan menafsirkan kata dan ungkapan dalam konteks, mengenali hubungan antarkalimat, menemukan informasi tersurat, menyusun inferensi yang wajar, dan menilai pilihan jawaban berdasarkan bukti teks.\n\nMakna tidak ditentukan oleh satu kata saja. Baca kalimat lengkap dan gunakan hubungan gagasan di sekitarnya sebelum memilih jawaban.'
),
(
    @ppu_topic_id,
    2,
    'Menebak makna kata dari konteks',
    'Gunakan petunjuk berupa definisi, contoh, lawan kata, sebab-akibat, atau suasana kalimat. Baca bagian sebelum dan sesudah kata, lalu ganti kata itu dengan calon makna dan periksa apakah kalimat tetap logis.\n\nContoh: “Jalan menuju desa itu terjal; kendaraan harus bergerak perlahan saat menanjak.” Petunjuk menanjak membantu menunjukkan bahwa “terjal” berarti memiliki kemiringan tajam.\n\n[[visual:word-context]]'
),
(
    @ppu_topic_id,
    3,
    'Membedakan makna lugas, kias, dan nuansa',
    'Makna lugas menyebut arti langsung, sedangkan makna kias memakai gambaran untuk menyampaikan maksud lain. Konotasi adalah kesan tambahan yang melekat pada kata, misalnya “hemat” bernuansa positif sementara “pelit” bernuansa negatif.\n\nPeriksa siapa yang menggunakan kata, tujuan kalimat, dan nada paragraf. Jangan memilih arti kamus pertama jika konteks menunjukkan penggunaan kiasan atau sindiran.'
),
(
    @ppu_topic_id,
    4,
    'Mengenali hubungan kata dan kalimat',
    'Kata penghubung memberi petunjuk arah gagasan: “karena” menyatakan sebab, “akibatnya” menyatakan hasil, “namun” menandai pertentangan, “selain itu” menambah informasi, dan “meskipun” menyatakan konsesi.\n\nKata rujukan seperti “hal tersebut”, “mereka”, atau “ini” harus memiliki acuan yang jelas. Jika hubungan antarkalimat terasa janggal, cari penghubung yang hilang atau rujukan yang ambigu.'
),
(
    @ppu_topic_id,
    5,
    'Membedakan informasi tersurat dan inferensi',
    'Informasi tersurat dinyatakan langsung dan biasanya dapat ditemukan dengan memindai kata kunci. Inferensi menggabungkan petunjuk teks untuk memperoleh simpulan yang tidak ditulis secara langsung.\n\nTemukan kalimat bukti, catat apa yang benar-benar dinyatakan, lalu simpulkan hal paling terbatas yang mengikuti bukti itu. Pengetahuan umum boleh membantu memahami konteks, tetapi tidak boleh menggantikan bukti.\n\n[[visual:inference-ladder]]'
),
(
    @ppu_topic_id,
    6,
    'Memahami hubungan gagasan',
    'Paragraf dapat menjelaskan sebab-akibat, membandingkan dua hal, menyajikan masalah dan solusi, atau menyatakan pendapat beserta alasan. Perhatikan kalimat utama dan kata penghubung untuk mengetahui strukturnya.\n\nTopik biasanya berupa pokok bahasan, sedangkan gagasan utama menyatakan hal penting yang dikatakan penulis tentang topik itu.'
),
(
    @ppu_topic_id,
    7,
    'Menguji pilihan jawaban',
    'Pilih jawaban yang paling sesuai dengan konteks, bukan yang hanya mengandung kata serupa. Coret pilihan yang bertentangan dengan teks, terlalu luas, terlalu sempit, membalik sebab-akibat, atau memasukkan informasi baru.\n\nUntuk soal makna kata, uji calon arti dengan membaca ulang kalimat. Untuk simpulan, tunjukkan petunjuk teks yang mendukungnya. Jika pilihan memerlukan asumsi tambahan, biasanya itu bukan jawaban terbaik.'
),
(
    @pbm_topic_id,
    1,
    'Tujuan belajar',
    'Materi ini membantu kamu menentukan gagasan utama, menata paragraf secara logis, menjaga hubungan antarkalimat, memperbaiki kalimat tidak efektif, memilih diksi yang tepat, dan menyunting ejaan serta tanda baca.\n\nSaat menyunting, pertahankan maksud penulis. Perbaiki bagian yang mengganggu kejelasan, bukan sekadar mengganti kata agar terdengar berbeda.'
),
(
    @pbm_topic_id,
    2,
    'Menemukan gagasan utama dan pendukung',
    'Gagasan utama adalah pernyataan yang mengikat isi paragraf. Kalimat pendukung memberi alasan, contoh, data, atau penjelasan. Cobalah merangkum paragraf dalam satu kalimat tanpa membawa rincian kecil.\n\nKalimat yang menyimpang dari fokus perlu dipindahkan, dihapus, atau diberi penghubung yang menjelaskan kaitannya.\n\n[[visual:paragraph-map]]'
),
(
    @pbm_topic_id,
    3,
    'Menata urutan paragraf',
    'Pilih urutan berdasarkan hubungan gagasan. Pola umum-ke-khusus dimulai dari pernyataan utama lalu rincian. Pola kronologis mengikuti waktu. Pola sebab-akibat menjelaskan pemicu sebelum dampak. Pola perbandingan membahas aspek yang sama dari kedua hal.\n\nTanyakan informasi mana yang perlu diketahui lebih dahulu dan apakah setiap kalimat menyiapkan pembaca untuk kalimat berikutnya.'
),
(
    @pbm_topic_id,
    4,
    'Menjaga kohesi dan kepaduan',
    'Kohesi adalah pengikat bentuk bahasa; kepaduan adalah kelancaran hubungan makna. Gunakan kata rujukan dengan acuan jelas dan kata transisi sesuai hubungan yang dimaksud.\n\nGanti pengulangan dengan kata rujukan hanya jika pembaca tetap tahu siapa atau apa yang dimaksud. Periksa apakah “ini”, “tersebut”, atau “mereka” menunjuk pada kata benda yang tepat.'
),
(
    @pbm_topic_id,
    5,
    'Membentuk kalimat efektif',
    'Kalimat efektif menyampaikan satu gagasan dengan susunan yang jelas, hemat, dan logis. Pastikan subjek dan predikat mudah dikenali, kata kerja sesuai pelaku, dan keterangan tidak menimbulkan makna ganda.\n\nHilangkan pengulangan makna seperti “agar supaya”. Jangan menghapus kata yang diperlukan untuk menjaga hubungan sebab, syarat, atau pembatasan.'
),
(
    @pbm_topic_id,
    6,
    'Memilih diksi dan menjaga kesejajaran',
    'Pilih kata yang tepat makna dan sesuai ragam tulisan. Dalam daftar, gunakan bentuk yang sejajar, misalnya “membaca, mencatat, dan berdiskusi”, bukan mencampur kata kerja dengan kata benda.\n\nPerhatikan kata yang mirip tetapi berbeda makna, kata mubazir, serta istilah yang terlalu umum. Ketepatan diksi membantu pembaca memahami maksud tanpa menebak.'
),
(
    @pbm_topic_id,
    7,
    'Menyunting ejaan dan tanda baca',
    'Periksa bentuk kata baku, huruf kapital pada awal kalimat dan nama diri, serta tanda baca yang membatasi satuan gagasan. Koma dapat memisahkan unsur perincian atau anak kalimat tertentu, tetapi tidak diletakkan sembarang di antara subjek dan predikat.\n\nUrutan menyunting: periksa isi dan urutan gagasan, perbaiki struktur kalimat, cek pilihan kata, lalu periksa ejaan dan tanda baca. Bacalah ulang untuk memastikan perubahan tidak mengubah maksud.'
),
(
    @lbi_topic_id,
    1,
    'Tujuan belajar',
    'Pada unit literasi ini kamu akan menemukan informasi eksplisit, membedakan gagasan utama dan detail, membuat inferensi, menilai klaim serta bukti, mengenali tujuan dan nada penulis, dan membaca data sederhana di dalam teks.\n\nGunakan teks sebagai sumber utama jawaban. Pengetahuan dari luar dapat membantu memahami istilah, tetapi simpulan harus tetap sejalan dengan informasi yang disediakan.'
),
(
    @lbi_topic_id,
    2,
    'Menemukan informasi eksplisit',
    'Mulailah dari apa yang ditanyakan: tokoh, waktu, alasan, perbandingan, atau hasil. Pindai kata kunci dan sinonimnya, lalu baca kalimat di sekeliling bagian yang ditemukan agar konteks tidak terpotong.\n\nBedakan pernyataan utama dari contoh. Jika ditanya alasan, jangan memilih akibat; jika ditanya tujuan penulis, jangan menjawab detail yang hanya muncul dalam satu kalimat.'
),
(
    @lbi_topic_id,
    3,
    'Mengenali gagasan utama dan struktur teks',
    'Gagasan utama merangkum hal paling penting tentang topik. Detail, contoh, dan kutipan berfungsi mendukung atau menjelaskan gagasan itu. Perhatikan kalimat pembuka dan penutup, tetapi uji ringkasan dengan seluruh paragraf.\n\nTeks dapat bergerak dari masalah ke solusi, sebab ke akibat, perbandingan, atau urutan proses. Struktur membantu memperkirakan fungsi setiap bagian dan hubungan antarparagraf.'
),
(
    @lbi_topic_id,
    4,
    'Menyusun inferensi yang terukur',
    'Inferensi menggabungkan beberapa petunjuk teks untuk membuat simpulan yang tidak dinyatakan langsung. Pilih simpulan terkuat yang masih berada dalam batas bukti.\n\nJika teks menyatakan perpustakaan ramai pada akhir pekan dan jumlah peminjaman meningkat, simpulan yang wajar adalah kedua hal itu meningkat pada periode tersebut. Belum cukup bukti untuk menyatakan semua pengunjung datang untuk belajar kelompok.\n\n[[visual:inference-ladder]]'
),
(
    @lbi_topic_id,
    5,
    'Menilai klaim dan bukti',
    'Klaim adalah pernyataan yang ingin diyakinkan penulis kepada pembaca. Bukti dapat berupa data, hasil penelitian, contoh, atau kutipan. Nilai apakah bukti relevan, sumbernya jelas, cakupannya cukup, dan benar-benar mendukung klaim.\n\nKorelasi atau perubahan bersama tidak otomatis membuktikan sebab-akibat. Periksa kemungkinan faktor lain dan cocokkan luas klaim dengan ukuran sampel atau periode data.\n\n[[visual:claim-evidence]]'
),
(
    @lbi_topic_id,
    6,
    'Mengenali tujuan, sudut pandang, dan nada',
    'Tujuan teks dapat menjelaskan, melaporkan, membandingkan, mengajak, atau mengkritik. Sudut pandang menunjukkan posisi penulis; nada tercermin dari pilihan kata dan cara menyajikan informasi.\n\nPisahkan fakta yang dapat diperiksa dari opini atau penilaian. Waspadai kata emosional, generalisasi, dan kalimat yang menyiratkan sikap tanpa menyatakannya secara langsung.'
),
(
    @lbi_topic_id,
    7,
    'Membaca tabel dan data dalam bacaan',
    'Sebelum menyimpulkan dari grafik atau tabel, baca judul, satuan, label kategori, rentang waktu, dan skala sumbu. Bandingkan angka yang setara dan perhatikan apakah grafik dimulai dari nol atau menggunakan rentang yang dipotong.\n\nTulis dulu apa yang benar-benar ditunjukkan data, baru hubungkan dengan klaim teks. Data tidak otomatis menjelaskan penyebab.\n\n[[visual:data-chart]]'
),
(
    @lbe_topic_id,
    1,
    'Learning goals',
    'In this unit, you will identify explicit information, distinguish a main idea from supporting details, make evidence-based inferences, interpret vocabulary in context, follow references between sentences, and evaluate a writer’s purpose and claims.\n\nUse the passage as your main source. Outside knowledge may clarify a word, but it should not replace evidence from the text.'
),
(
    @lbe_topic_id,
    2,
    'Reading for the main idea and details',
    'Skim the passage to understand its topic and direction. Then read more closely for the point the writer makes about that topic. A main-idea answer covers the whole paragraph; an example or statistic is usually a supporting detail.\n\nAsk: “What do these sentences explain together?” Reject an answer that matches only one sentence or adds a conclusion the paragraph never develops.\n\n[[visual:paragraph-map-en]]'
),
(
    @lbe_topic_id,
    3,
    'Making an evidence-based inference',
    'An inference connects details in the passage to a conclusion that is not stated word for word. Find the relevant sentences, combine their clues, and choose the narrowest conclusion they support.\n\nA possible explanation is not automatically a justified inference. Reject choices that rely on personal assumptions, claim certainty without evidence, or extend a limited observation to every person or situation.\n\n[[visual:inference-ladder-en]]'
),
(
    @lbe_topic_id,
    4,
    'Using context to understand vocabulary',
    'Use a definition, example, contrast, cause-and-effect relation, or tone clue near an unfamiliar word. Substitute a possible meaning and reread the sentence. Keep the part of speech and grammar in mind.\n\nExample: “After weeks without rain, the soil became barren and few plants survived.” The survival clue suggests that “barren” means unable to support much plant growth.\n\n[[visual:word-context-en]]'
),
(
    @lbe_topic_id,
    5,
    'Following references and cohesion',
    'Pronouns and reference words such as “it”, “they”, “this”, and “those” point to ideas already mentioned. Identify the noun or idea each one replaces; if two candidates fit, use grammar and meaning to decide.\n\nTransitions signal relationships: “however” introduces contrast, “therefore” signals a result, and “for example” introduces support.'
),
(
    @lbe_topic_id,
    6,
    'Identifying purpose, tone, and point of view',
    'A writer may inform, explain, compare, persuade, or criticize. Purpose is the reason for writing; tone is the attitude conveyed through word choice and emphasis.\n\nLook for repeated evaluations, modal verbs, and emotionally loaded terms. Do not confuse the writer’s position with a view that the passage merely quotes or presents for comparison.'
),
(
    @lbe_topic_id,
    7,
    'Evaluating claims and passage data',
    'Separate what the passage reports from what it proves. Check who collected the evidence, how much data is shown, what time period it covers, and whether the conclusion is broader than the evidence.\n\nWhen reading a chart, inspect its title, labels, units, and scale before comparing values. A limited observation may suggest a pattern, but does not by itself establish a universal rule or a cause.\n\n[[visual:data-chart-en]]'
),
(
    @pm_topic_id,
    1,
    'Tujuan belajar',
    'Unit ini melatih kamu mengubah situasi menjadi model matematika, memilih strategi, menggunakan rasio dan persamaan, membaca data serta grafik, lalu menafsirkan hasil sesuai konteks.\n\nTulis besaran beserta satuannya. Angka tanpa makna konteks belum menjadi jawaban; pada akhir penyelesaian, jelaskan arti hasil tersebut.'
),
(
    @pm_topic_id,
    2,
    'Mengubah situasi menjadi model',
    'Model matematika adalah representasi sederhana dari situasi nyata. Tetapkan apa yang diketahui, apa yang ditanyakan, satuan setiap besaran, dan asumsi yang diperlukan. Pilih tabel, diagram, persamaan, atau grafik yang paling jelas menunjukkan hubungan.\n\nContoh: tarif perjalanan terdiri dari biaya awal Rp5.000 dan Rp2.000 per kilometer. Jika jarak d kilometer, biaya dapat dimodelkan dengan C = 5.000 + 2.000d.\n\n[[visual:model-cycle]]'
),
(
    @pm_topic_id,
    3,
    'Menggunakan rasio, laju, dan persen',
    'Rasio membandingkan dua besaran; laju membandingkan besaran dengan satuan berbeda, seperti kilometer per jam. Samakan satuan sebelum menghitung. Untuk persen, ubah p% menjadi p/100 dan tentukan nilai yang menjadi acuan.\n\nJika resep untuk 4 porsi memakai 300 gram bahan, kebutuhan untuk 10 porsi adalah 300 x 10/4 = 750 gram, dengan asumsi takaran berbanding lurus.\n\n[[visual:ratio-table]]'
),
(
    @pm_topic_id,
    4,
    'Membuat dan membaca hubungan linear',
    'Hubungan linear dapat ditulis y = mx + b. Gradien m menunjukkan perubahan y untuk setiap kenaikan satu unit x; b adalah nilai awal ketika x = 0.\n\nPada model biaya C = 5.000 + 2.000d, gradien 2.000 berarti biaya bertambah Rp2.000 per kilometer, sedangkan 5.000 adalah biaya awal. Gunakan dua titik untuk memeriksa apakah perubahan benar-benar tetap.\n\n[[visual:linear-function]]'
),
(
    @pm_topic_id,
    5,
    'Menggunakan geometri dan pengukuran',
    'Pilih rumus berdasarkan bentuk dan ukuran yang diketahui. Keliling mengukur panjang batas; luas mengukur daerah; volume mengukur ruang. Perhatikan apakah soal meminta satuan panjang, persegi, atau kubik.\n\nUntuk segitiga siku-siku, hubungan sisi memenuhi a^2 + b^2 = c^2 dengan c sebagai sisi miring. Pada gambar berskala, pertahankan perbandingan panjang dan jangan menganggap gambar selalu digambar tepat menurut ukuran.\n\n[[visual:geometry-triangle]]'
),
(
    @pm_topic_id,
    6,
    'Membaca dan merangkum data',
    'Rata-rata diperoleh dari jumlah seluruh nilai dibagi banyaknya nilai. Median adalah nilai tengah setelah data diurutkan; modus adalah nilai yang paling sering muncul. Ukuran yang tepat bergantung pada pertanyaan dan bentuk sebaran data.\n\nPada grafik, baca judul, satuan, kategori, dan skala terlebih dahulu. Periksa apakah nilai pencilan membuat rata-rata kurang mewakili data.\n\n[[visual:data-chart]]'
),
(
    @pm_topic_id,
    7,
    'Menalar peluang sederhana',
    'Untuk hasil yang sama mungkin, peluang kejadian adalah banyak hasil yang mendukung dibagi banyak seluruh hasil. Nilainya berada antara 0 dan 1; peluang 0 berarti mustahil dan 1 berarti pasti.\n\nUntuk kejadian saling lepas, peluang salah satu terjadi dapat dijumlahkan. Untuk kejadian independen, peluang keduanya terjadi dikalikan. Pastikan syarat tersebut memang sesuai situasi, bukan diasumsikan.'
),
(
    @pm_topic_id,
    8,
    'Menafsirkan hasil dan menguji model',
    'Kembalikan hasil perhitungan ke pertanyaan awal. Periksa satuan, besar-kecil nilai, batas praktis, dan apakah hasil perlu dibulatkan ke atas atau ke bawah.\n\nJika hasil berupa 3,6 kendaraan, konteks jumlah kendaraan mungkin mengharuskan pembulatan ke bilangan bulat yang sesuai. Nyatakan asumsi model dan tanyakan apakah perubahan harga, waktu, atau jumlah dapat mengubah kesimpulan.\n\n[[visual:model-cycle]]'
)
ON DUPLICATE KEY UPDATE
    heading = VALUES(heading),
    body = VALUES(body);

INSERT INTO utbk_questions (
    topic_id, position, prompt, option_a, option_b, option_c, option_d,
    correct_option, explanation, difficulty
) VALUES
(
    @fungsi_topic_id,
    1,
    'Diketahui f(x) = 2x + 5. Berapakah nilai f(3)?',
    '8',
    '10',
    '11',
    '13',
    'C',
    'Substitusikan x = 3: f(3) = 2(3) + 5 = 6 + 5 = 11.',
    'mudah'
),
(
    @fungsi_topic_id,
    2,
    'Diketahui f(x) = x² - 3x + 2. Berapakah nilai f(4)?',
    '4',
    '6',
    '8',
    '10',
    'B',
    'Substitusikan x = 4: f(4) = 4² - 3(4) + 2 = 16 - 12 + 2 = 6.',
    'sedang'
),
(
    @fungsi_topic_id,
    3,
    'Diketahui f(x) = 4x - 7 dan f(a) = 13. Nilai a adalah ...',
    '3',
    '4',
    '5',
    '6',
    'C',
    'Karena f(a) = 13, maka 4a - 7 = 13. Jadi 4a = 20 dan a = 5.',
    'sedang'
),
(
    @fungsi_topic_id,
    4,
    'Diketahui f(x) = 2x + 1 dan g(x) = x - 2. Nilai (f ∘ g)(5) adalah ...',
    '5',
    '7',
    '9',
    '11',
    'B',
    '(f ∘ g)(5) = f(g(5)). Pertama, g(5) = 5 - 2 = 3. Kemudian f(3) = 2(3) + 1 = 7.',
    'menantang'
),
(
    @fungsi_topic_id,
    5,
    'Domain fungsi h(x) = (x + 2)/(x - 5) adalah ...',
    'Semua bilangan real',
    'Semua bilangan real kecuali x = -2',
    'Semua bilangan real kecuali x = 2',
    'Semua bilangan real kecuali x = 5',
    'D',
    'Penyebut tidak boleh nol. Syarat x - 5 ≠ 0 menghasilkan x ≠ 5, sehingga semua bilangan real boleh digunakan kecuali 5.',
    'sedang'
),
(
    @fungsi_topic_id,
    6,
    'Diketahui f(x) = x² + 2x - 3. Nilai f(-3) adalah ...',
    '0',
    '3',
    '6',
    '12',
    'A',
    'Substitusikan x = -3: f(-3) = (-3)² + 2(-3) - 3 = 9 - 6 - 3 = 0.',
    'mudah'
),
(
    @fungsi_topic_id,
    7,
    'Diketahui f(x) = 3x - 1 dan g(x) = x + 4. Nilai (g ∘ f)(2) adalah ...',
    '6',
    '8',
    '9',
    '10',
    'C',
    '(g ∘ f)(2) = g(f(2)). Pertama, f(2) = 3(2) - 1 = 5. Kemudian g(5) = 5 + 4 = 9.',
    'sedang'
),
(
    @fungsi_topic_id,
    8,
    'Domain fungsi h(x) = (2x + 1)/(x² - 16) adalah ...',
    'Semua bilangan real kecuali x = 4',
    'Semua bilangan real kecuali x = -4 dan x = 4',
    'Semua bilangan real kecuali x = -4',
    'Semua bilangan real kecuali x = 16',
    'B',
    'Penyebut harus bukan nol. x² - 16 = (x - 4)(x + 4), sehingga penyebut nol saat x = 4 atau x = -4. Kedua nilai itu dikecualikan dari domain.',
    'sedang'
),
(
    @fungsi_topic_id,
    9,
    'Diketahui f(x) = x² - 4x + 7 dan f(a) = 12. Nilai a yang memenuhi adalah ...',
    '1 atau 5',
    '-1 atau 5',
    '-5 atau 1',
    '-1 atau 3',
    'B',
    'Bentuk persamaan a² - 4a + 7 = 12 menjadi a² - 4a - 5 = 0. Faktorkan: (a - 5)(a + 1) = 0, sehingga a = 5 atau a = -1.',
    'menantang'
),
(
    @fungsi_topic_id,
    10,
    'Diketahui f(x) = 2x + 1 dan g(x) = 3 - x. Bentuk (f ∘ g)(x) adalah ...',
    '7 - 2x',
    '5 - 2x',
    '2x + 7',
    '7x - 2',
    'A',
    '(f ∘ g)(x) = f(g(x)) = 2(3 - x) + 1 = 6 - 2x + 1 = 7 - 2x.',
    'menantang'
)
ON DUPLICATE KEY UPDATE
    prompt = VALUES(prompt),
    option_a = VALUES(option_a),
    option_b = VALUES(option_b),
    option_c = VALUES(option_c),
    option_d = VALUES(option_d),
    correct_option = VALUES(correct_option),
    explanation = VALUES(explanation),
    difficulty = VALUES(difficulty);

-- Additional original lesson sections mapped to the 2026 outline:
-- https://www.ruangguru.com/blog/kisi-kisi-utbk-snbt
SET @pu_topic_id = (SELECT id FROM utbk_topics WHERE slug = 'dasar-penalaran-umum');
SET @ppu_topic_id = (SELECT id FROM utbk_topics WHERE slug = 'makna-kata-dan-konteks');
SET @pbm_topic_id = (SELECT id FROM utbk_topics WHERE slug = 'gagasan-kalimat-efektif');
SET @pk_topic_id = (SELECT id FROM utbk_topics WHERE slug = 'fungsi-dasar');
SET @lbi_topic_id = (SELECT id FROM utbk_topics WHERE slug = 'membaca-kritis-indonesia');
SET @lbe_topic_id = (SELECT id FROM utbk_topics WHERE slug = 'reading-inference-english');
SET @pm_topic_id = (SELECT id FROM utbk_topics WHERE slug = 'pemodelan-matematika');

INSERT INTO utbk_lesson_sections (topic_id, sort_order, heading, body) VALUES
(
    @pu_topic_id,
    8,
    'Memeriksa kesesuaian pernyataan dengan informasi',
    'Bandingkan setiap pernyataan dengan fakta yang benar-benar tersedia. Tandai apakah pernyataan didukung, bertentangan, atau belum dapat dipastikan. Pernyataan yang terdengar masuk akal tetap tidak otomatis benar jika teks atau data tidak menyebutkannya.\n\nContoh: data menunjukkan 18 dari 24 peserta memilih bus. Pernyataan bahwa sebagian besar peserta memilih bus didukung data. Pernyataan bahwa semua peserta memilih bus bertentangan dengan data, sedangkan alasan mereka memilih bus belum diketahui.\n\nPeriksa kata pembatas seperti semua, sebagian, hanya, selalu, dan paling banyak. Satu kata kuantitas dapat mengubah kecocokan sebuah pernyataan.'
),
(
    @pu_topic_id,
    9,
    'Menganalisis sebab dan akibat',
    'Sebab-akibat menyatakan bahwa perubahan pada satu faktor berkontribusi pada perubahan faktor lain. Bedakan urutan waktu, hubungan bersama, dan bukti kausal: kejadian yang muncul lebih dahulu belum tentu menjadi penyebab.\n\nContoh: penjualan minuman dingin dan jumlah pengunjung kolam meningkat pada akhir pekan. Cuaca panas dapat menjadi faktor ketiga yang memengaruhi keduanya. Data itu belum cukup untuk menyatakan bahwa penjualan minuman menyebabkan kolam lebih ramai.\n\nUntuk menguji klaim sebab-akibat, cari mekanisme yang masuk akal, pembanding yang sebanding, rentang data yang cukup, dan faktor lain yang mungkin menjelaskan hasil.'
),
(
    @pu_topic_id,
    10,
    'Menentukan simpulan logis',
    'Simpulan logis harus mengikuti premis tanpa menambahkan informasi. Dari “semua anggota yang mendaftar mendapat nomor peserta” dan “Nadia sudah mendaftar”, dapat disimpulkan Nadia mendapat nomor peserta. Tidak dapat disimpulkan semua pemilik nomor peserta pasti mendaftar melalui jalur yang sama jika aturan tidak menyatakannya.\n\nUji pilihan dengan membuat contoh tandingan. Jika satu keadaan yang sesuai dengan premis membuat pilihan menjadi salah, pilihan itu bukan simpulan yang pasti.\n\n[[visual:logic-chain]]'
),
(
    @pu_topic_id,
    11,
    'Menyelesaikan penalaran analitik dan kuantitatif',
    'Untuk soal urutan, tempatkan batasan pasti lebih dahulu, lalu isi posisi yang tersisa. Untuk soal kuantitas, identifikasi operasi yang menghubungkan besaran: penjumlahan untuk gabungan, selisih untuk perubahan, perkalian untuk kelompok sama besar, atau pembagian untuk membagi rata.\n\nContoh: tiga paket berisi jumlah kartu yang sama. Jika jumlah seluruh kartu 27, setiap paket berisi 27 dibagi 3, yaitu 9 kartu. Periksa kembali satuan dan apakah operasi menjawab pertanyaan.\n\n[[visual:ratio-table]]'
),
(
    @ppu_topic_id,
    8,
    'Menentukan ide pokok dan makna wacana',
    'Topik adalah hal yang dibicarakan, sedangkan ide pokok menyatakan hal utama yang dijelaskan penulis tentang topik itu. Ringkas satu paragraf dengan kalimat yang mencakup gagasan utama, bukan sekadar menyalin contoh atau detail.\n\nMakna wacana terbentuk dari keseluruhan hubungan antarkalimat. Baca kalimat sebelum dan sesudah bagian yang ditanyakan, lalu tanyakan fungsi bagian itu: memperkenalkan pokok, memberi alasan, menunjukkan akibat, atau menyajikan contoh.\n\n[[visual:paragraph-map]]'
),
(
    @ppu_topic_id,
    9,
    'Memahami bentuk kata dan perubahan makna',
    'Imbuhan dapat mengubah bentuk dan fungsi kata. Awalan meN- umumnya membentuk kata kerja, sedangkan peN- dapat membentuk kata benda yang menyatakan pelaku atau alat; akhiran -an dapat membentuk benda atau hasil tindakan. Makna tepatnya tetap harus diperiksa dalam kalimat.\n\nPerhatikan juga kata dasar, kata berimbuhan, kata ulang, dan gabungan kata. Jika soal menanyakan bentuk kata yang sesuai, cek apakah bentuk itu cocok dengan posisi sintaksis dan makna yang dibutuhkan.\n\nJangan menyamakan kata yang hanya mirip bentuknya. Ganti kata tersebut dalam kalimat dan pastikan hubungan maknanya tetap tepat.'
),
(
    @ppu_topic_id,
    10,
    'Menggunakan sinonim secara kontekstual',
    'Sinonim memiliki makna yang berdekatan, tetapi belum tentu dapat saling menggantikan dalam semua kalimat. Periksa nuansa, tingkat formalitas, pasangan kata yang lazim, dan konteks bidang pembicaraan.\n\nContoh: “cermat” dan “teliti” sama-sama mengarah pada perhatian terhadap detail, tetapi pilihan terbaik ditentukan oleh kalimat. “Hemat” tidak selalu setara dengan “murah”, sebab yang satu menggambarkan cara menggunakan sumber daya dan yang lain menggambarkan harga.\n\nUji sinonim dengan memasukkan pilihan ke kalimat. Jika makna, nada, atau hubungan katanya berubah, pilihan itu bukan padanan yang tepat.'
),
(
    @ppu_topic_id,
    11,
    'Menilai kesesuaian wacana dan hubungan antarparagraf',
    'Kesesuaian wacana berarti pernyataan selaras dengan isi dan arah teks. Cocokkan pelaku, waktu, jumlah, sebab, serta batasan yang disebutkan. Waspadai pilihan yang hanya mengambil satu kata dari teks tetapi mengubah hubungan atau cakupan informasinya.\n\nHubungan antarparagraf dapat berupa penambahan, pertentangan, sebab-akibat, urutan, perbandingan, atau masalah-solusi. Perhatikan kata transisi dan gagasan pada awal serta akhir paragraf untuk menentukan fungsinya.\n\n[[visual:inference-ladder]]'
),
(
    @pbm_topic_id,
    8,
    'Memilih konjungsi berdasarkan hubungan gagasan',
    'Konjungsi harus menyatakan hubungan yang benar. “Karena” memperkenalkan sebab, “sehingga” memperkenalkan akibat, “tetapi” menyatakan pertentangan, “meskipun” menyatakan konsesi, dan “selain itu” menambahkan informasi.\n\nContoh: “Jalur ditutup karena terjadi longsor” menjelaskan alasan penutupan. Jika urutannya dibalik, “Jalur ditutup sehingga terjadi longsor” mengubah makna sebab-akibat dan menjadi tidak tepat.\n\nBaca kedua klausa secara terpisah, tentukan hubungannya, lalu pilih konjungsi. Jangan memilih hanya karena kata itu sering muncul dalam kalimat sejenis.'
),
(
    @pbm_topic_id,
    9,
    'Ejaan kata depan, imbuhan, dan tanda baca',
    'Periksa huruf kapital pada awal kalimat dan nama diri, penulisan kata depan di dan ke, serta imbuhan di- dan ke-. Kata depan ditulis terpisah, seperti “di halaman”; imbuhan ditulis serangkai, seperti “dibaca”.\n\nGunakan tanda koma untuk memisahkan unsur perincian atau anak kalimat pada susunan yang memerlukannya. Hindari memisahkan subjek dan predikat dengan koma tanpa alasan. Tanda titik mengakhiri kalimat berita, sedangkan tanda tanya digunakan untuk pertanyaan langsung.\n\nSetelah memperbaiki ejaan, baca ulang kalimat untuk memastikan tanda baca tidak mengubah maksud atau memutus hubungan gagasan.'
),
(
    @pbm_topic_id,
    10,
    'Memilih bentuk kata dan diksi yang baku',
    'Bentuk kata harus sesuai fungsi dalam kalimat. Periksa kata dasar dan imbuhannya, kesesuaian pelaku dengan kata kerja, serta apakah kata yang dipilih memiliki makna yang tepat. Gunakan bentuk baku dalam ragam formal dan hindari kata yang mubazir.\n\nPerhatikan kesejajaran dalam daftar: “mengamati, mencatat, dan membandingkan” memiliki bentuk yang sejajar. Jangan mencampurkan bentuk kata kerja dan kata benda jika daftar menuntut tindakan yang setara.\n\nDalam soal penyuntingan, pilih perbaikan sekecil mungkin yang membuat kalimat jelas dan tepat tanpa mengubah maksud penulis.'
),
(
    @pbm_topic_id,
    11,
    'Menyusun simpulan dan melengkapi wacana',
    'Simpulan merangkum gagasan yang didukung oleh seluruh bagian relevan, bukan memperkenalkan pendapat baru. Pilih pernyataan yang cukup umum untuk mencakup bukti, tetapi tidak lebih luas dari informasi teks.\n\nUntuk melengkapi paragraf, tentukan dahulu fungsi bagian yang hilang: gagasan utama, alasan, contoh, transisi, atau simpulan. Periksa kata rujukan dan konjungsi agar kalimat baru terhubung dengan kalimat sebelum dan sesudahnya.\n\n[[visual:paragraph-map]]'
),
(
    @pk_topic_id,
    9,
    'Bilangan dan operasi hitung',
    'Bilangan bulat, pecahan, desimal, persen, pangkat, dan akar merupakan bentuk berbeda untuk menyatakan kuantitas. Samakan bentuk atau satuan sebelum membandingkan. Pada bilangan negatif, bilangan yang lebih dekat ke nol bernilai lebih besar, misalnya -2 lebih besar daripada -5.\n\nIkuti urutan operasi: tanda kurung, pangkat atau akar, perkalian atau pembagian dari kiri ke kanan, lalu penjumlahan atau pengurangan. Contoh: 3 + 2 x 5 = 13, bukan 25, karena perkalian dikerjakan lebih dahulu.\n\nPersen dapat diubah menjadi pecahan per seratus atau desimal. Untuk menghitung 15% dari 240, hitung 0,15 x 240 = 36. Periksa hasil dengan perkiraan agar kesalahan hitung mudah ditemukan.\n\n[[visual:number-line]]'
),
(
    @pk_topic_id,
    10,
    'Bentuk aljabar, persamaan, dan pertidaksamaan',
    'Suku sejenis memiliki variabel dan pangkat yang sama, sehingga koefisiennya dapat dijumlahkan: 3x + 2x = 5x, tetapi 3x + 2 tidak dapat digabung. Gunakan sifat distributif, misalnya 2(x + 4) = 2x + 8.\n\nPersamaan diselesaikan dengan melakukan operasi yang sama pada kedua ruas. Contoh: 3x + 4 = 19 menghasilkan 3x = 15 dan x = 5. Substitusikan hasil ke persamaan awal untuk memeriksa.\n\nPada pertidaksamaan, arah tanda berbalik jika kedua ruas dikalikan atau dibagi bilangan negatif. Contoh: -2x < 6 setara dengan x > -3. Tampilkan himpunan penyelesaian pada garis bilangan bila diminta.'
),
(
    @pk_topic_id,
    11,
    'Geometri dan pengukuran',
    'Keliling adalah panjang batas bangun, luas adalah ukuran daerah, dan volume mengukur ruang. Untuk persegi panjang, luas = panjang x lebar; untuk segitiga, luas = 1/2 x alas x tinggi. Volume balok = panjang x lebar x tinggi.\n\nJumlah sudut dalam segitiga adalah 180 derajat. Pada segitiga siku-siku, kuadrat sisi miring sama dengan jumlah kuadrat kedua sisi lainnya. Perhatikan bahwa sisi miring selalu berhadapan dengan sudut siku-siku.\n\nUbah satuan secara konsisten sebelum menghitung. Jika panjang dinyatakan dalam meter dan lebar dalam sentimeter, samakan satuan terlebih dahulu agar hasil luas tidak keliru.\n\n[[visual:geometry-triangle]]'
),
(
    @pk_topic_id,
    12,
    'Statistika dan penyajian data',
    'Rata-rata diperoleh dari jumlah data dibagi banyaknya data. Median adalah nilai tengah setelah data diurutkan; modus adalah nilai yang paling sering muncul. Jangkauan adalah selisih nilai terbesar dan terkecil.\n\nPilih ukuran pemusatan sesuai bentuk data. Satu nilai ekstrem dapat menarik rata-rata, sementara median sering lebih mewakili data yang sangat menceng. Saat membaca diagram, cek judul, label, satuan, skala, dan apakah sumbu dimulai dari nol.\n\nJangan menyamakan perubahan bersamaan dengan sebab-akibat. Data deskriptif merangkum apa yang diamati, tetapi tidak selalu menjelaskan mengapa hal itu terjadi.\n\n[[visual:data-chart]]'
),
(
    @pk_topic_id,
    13,
    'Peluang dan kaidah pencacahan',
    'Jika semua hasil sama mungkin, peluang kejadian = banyak hasil yang mendukung dibagi banyak seluruh hasil. Untuk dua tahap yang saling bergantung, jumlah pilihan pada tahap berikutnya dapat berubah setelah hasil pertama diketahui.\n\nAturan perkalian menghitung pilihan berurutan: 3 baju dan 2 celana membentuk 3 x 2 = 6 pasangan pakaian. Permutasi memperhatikan urutan, sedangkan kombinasi dipakai ketika urutan tidak membedakan hasil.\n\nUntuk peluang tanpa pengembalian, sesuaikan jumlah objek setelah pengambilan pertama. Nyatakan ruang sampel dengan jelas agar pembilang dan penyebut mewakili kondisi yang sama.'
),
(
    @lbi_topic_id,
    8,
    'Membaca teks personal dan inspiratif',
    'Teks personal menceritakan pengalaman, pilihan, atau perubahan seseorang. Temukan situasi awal, tantangan, keputusan, dan hasilnya. Urutan peristiwa membantu menjelaskan mengapa tokoh bertindak dan bagaimana pengalamannya berubah.\n\nTeks inspiratif dapat memuat refleksi atau pelajaran, tetapi pembaca tetap perlu menunjuk bukti berupa tindakan, dialog, atau akibat yang mendukung tafsir tersebut. Jangan menyimpulkan sifat tokoh hanya dari satu kata tanpa melihat peristiwa keseluruhan.\n\nBedakan pengalaman tokoh dari komentar penulis. Simpulan yang baik menjelaskan pesan yang didukung cerita tanpa menganggap pengalaman satu tokoh berlaku bagi semua orang.'
),
(
    @lbi_topic_id,
    9,
    'Menafsirkan tema dan nilai dalam teks sastra',
    'Tema adalah gagasan besar yang berkembang melalui konflik, tindakan tokoh, latar, dan perubahan cerita. Tema tidak selalu sama dengan topik: cerita tentang perjalanan dapat mengembangkan tema keberanian atau tanggung jawab.\n\nNilai dalam teks dapat terlihat dari pilihan tokoh dan akibatnya, misalnya kerja sama, kepedulian, keadilan, atau ketekunan. Gunakan beberapa bagian cerita sebagai bukti, bukan hanya kalimat penutup.\n\n[[visual:story-arc]]'
),
(
    @lbi_topic_id,
    10,
    'Memahami proses dan sebab-akibat dalam teks eksplanatif',
    'Teks eksplanatif menjelaskan bagaimana atau mengapa suatu gejala terjadi. Kenali urutan proses, istilah penting, kondisi awal, perubahan, dan hasil. Kata seperti “mula-mula”, “kemudian”, dan “akibatnya” membantu menandai struktur.\n\nPisahkan sebab langsung dari kondisi pendukung. Jika teks menjelaskan beberapa tahap, jangan melewati satu tahap ketika menyimpulkan hasil. Periksa apakah hubungan itu dinyatakan oleh sumber atau hanya dugaan pembaca.\n\n[[visual:data-chart]]'
),
(
    @lbi_topic_id,
    11,
    'Mengevaluasi teks ulasan',
    'Ulasan membahas objek, ciri, kelebihan, kekurangan, dan penilaian. Uji apakah paparan ciri objek cukup untuk membuat pembaca mengenalinya; lalu cek apakah pujian atau kritik disertai alasan dan contoh yang relevan.\n\nOpini yang kuat tetap dibedakan dari fakta. Kalimat “produk ini paling baik” adalah penilaian, sedangkan data ketahanan atau perbandingan dapat menjadi bukti jika sumber dan ukurannya jelas.\n\nTentukan apakah ulasan seimbang dan apakah simpulan penulis sesuai dengan paparan sebelumnya. Jangan menganggap satu kelebihan membuktikan semua aspek objek unggul.'
),
(
    @lbi_topic_id,
    12,
    'Menguji pendirian dan bukti dalam teks argumentatif',
    'Pendirian adalah posisi yang dipertahankan penulis. Fakta, data, contoh, dan alasan digunakan untuk mendukungnya. Cocokkan setiap bukti dengan klaim yang dituju dan tanyakan apakah bukti cukup mewakili cakupan klaim.\n\nSimpulan meyakinkan mengikuti alasan tanpa lompatan. Data dari satu tempat atau waktu tidak otomatis berlaku untuk semua keadaan. Periksa sumber, ukuran sampel, pembanding, dan kemungkinan penjelasan lain.\n\n[[visual:claim-evidence]]'
),
(
    @lbe_topic_id,
    8,
    'Reading personal and inspirational texts',
    'Personal texts describe an experience, decision, or change in someone’s life. Track the situation, challenge, response, and outcome to understand why events matter to the narrator.\n\nAn inspirational message should be supported by actions or consequences in the passage. Do not assign a trait to a person based on one adjective when the rest of the story points elsewhere.\n\nSeparate the narrator’s experience from the writer’s reflection. Choose a lesson that the events support without turning one person’s experience into a rule for everyone.'
),
(
    @lbe_topic_id,
    9,
    'Interpreting themes and values in literary texts',
    'A theme is a broader idea developed through conflict, character choices, setting, and change. It is not simply the subject: a story about a journey may develop ideas about responsibility, courage, or belonging.\n\nSupport an interpretation with more than one detail. Notice what a character chooses, what follows, and whether the ending confirms or complicates the initial expectation.\n\n[[visual:inference-ladder-en]]'
),
(
    @lbe_topic_id,
    10,
    'Following processes and cause-and-effect explanations',
    'Explanatory texts show how or why a process occurs. Identify the initial condition, stages, important terms, and result. Sequence markers such as “first”, “next”, and “as a result” help reveal the structure.\n\nDistinguish a stated cause from a condition that merely occurs at the same time. If the passage presents several stages, keep each link in the chain when choosing a conclusion.\n\n[[visual:data-chart-en]]'
),
(
    @lbe_topic_id,
    11,
    'Evaluating reviews and judgments',
    'A review describes an object or work, explains its features, and evaluates strengths or weaknesses. Check whether the description is complete enough for the judgment and whether each opinion has a relevant reason or example.\n\nWords such as “excellent” or “disappointing” express evaluation, not objective proof by themselves. Compare the writer’s conclusion with the details and standards used in the review.\n\nAvoid choices that turn one strength into a claim that every aspect is superior.'
),
(
    @lbe_topic_id,
    12,
    'Assessing arguments, evidence, and convincing inferences',
    'An argumentative passage advances a position and supports it with reasons, facts, data, or examples. Identify the claim first, then connect each piece of evidence to the exact point it is meant to support.\n\nA convincing inference stays within the evidence. Check the source, sample, time period, comparison group, and possible alternative explanations before accepting a broad conclusion.\n\n[[visual:claim-evidence-en]]'
),
(
    @pm_topic_id,
    9,
    'Bilangan, himpunan, dan pola',
    'Nyatakan bilangan dalam bentuk yang memudahkan perbandingan: pecahan, desimal, persen, atau garis bilangan. Samakan penyebut untuk membandingkan pecahan dan ingat bahwa urutan bilangan negatif berlawanan dengan besar nilai mutlaknya.\n\nHimpunan mengumpulkan objek yang memenuhi syarat tertentu. Irisan memuat anggota yang sama pada dua himpunan; gabungan memuat anggota yang berada pada salah satu atau keduanya. Diagram sederhana dapat membantu menghitung anggota tanpa menghitung ganda.\n\nUntuk pola bilangan, periksa selisih atau rasio suku berurutan. Uji aturan pada seluruh suku yang diberikan sebelum menggunakannya untuk memprediksi suku berikutnya.\n\n[[visual:number-line]]'
),
(
    @pm_topic_id,
    10,
    'Membentuk model aljabar dan menyelesaikan persamaan',
    'Pilih variabel untuk besaran yang belum diketahui, lalu terjemahkan hubungan dalam konteks menjadi bentuk aljabar. “Tiga lebih banyak dari dua kali n” ditulis 2n + 3; tanda kurung menjaga operasi tetap jelas.\n\nSelesaikan persamaan dengan operasi setara pada kedua ruas. Untuk pertidaksamaan, balik tanda jika membagi atau mengalikan kedua ruas dengan bilangan negatif. Setelah memperoleh nilai, uji ke kondisi awal dan periksa apakah nilai itu masuk akal dalam konteks.\n\nModel fungsi menghubungkan input dengan output. Pada hubungan garis lurus y = mx + b, m menyatakan perubahan y per satu unit x dan b menyatakan nilai awal saat x = 0.'
),
(
    @pm_topic_id,
    11,
    'Menggunakan aritmetika sosial dan perbandingan',
    'Aritmetika sosial menerapkan persen dan rasio pada harga, diskon, pajak, keuntungan, serta biaya. Persentase selalu dihitung dari nilai acuan yang tepat. Diskon 20% dari Rp250.000 adalah Rp50.000, sehingga harga setelah diskon Rp200.000 sebelum biaya lain.\n\nPerbandingan senilai berubah dengan faktor yang sama; perbandingan berbalik nilai berubah dengan faktor kebalikan jika jumlah pekerjaan tetap. Tuliskan tabel rasio untuk menjaga pasangan besaran tidak tertukar.\n\nPeriksa satuan dan urutan transaksi. Pajak yang dikenakan setelah diskon menggunakan harga yang berbeda dari pajak sebelum diskon.\n\n[[visual:ratio-table]]'
),
(
    @pm_topic_id,
    12,
    'Menggunakan geometri dan pengukuran dalam konteks',
    'Garis, sudut, bangun datar, dan bangun ruang dapat dimodelkan dari ukuran pada soal. Sudut pada satu garis lurus berjumlah 180 derajat; jumlah sudut dalam segitiga juga 180 derajat. Gambar sketsa berlabel sebelum menggunakan rumus.\n\nKeliling mengukur batas, luas mengukur permukaan, dan volume mengukur ruang. Untuk bentuk gabungan, pecah menjadi bangun sederhana atau kurangi bagian yang tidak termasuk. Samakan satuan sebelum menghitung.\n\nPada gambar berskala dan kesebangunan, sisi yang bersesuaian memiliki rasio tetap. Jangan menyimpulkan panjang hanya dari tampilan gambar jika ukuran atau skala belum diberikan.\n\n[[visual:geometry-triangle]]'
),
(
    @pm_topic_id,
    13,
    'Membaca statistika deskriptif dan ketidakpastian data',
    'Rata-rata, median, modus, dan jangkauan menjawab pertanyaan berbeda tentang kumpulan data. Urutkan data untuk menentukan median dan bandingkan rata-rata dengan median untuk melihat apakah nilai ekstrem memengaruhi ringkasan.\n\nSebelum membaca diagram, periksa judul, satuan, skala, jumlah pengamatan, dan rentang waktu. Data sampel menggambarkan kelompok yang diamati; kualitas generalisasi bergantung pada cara sampel dipilih dan ukurannya.\n\nSimpulkan hanya pola yang terlihat. Diagram yang menunjukkan dua hal berubah bersamaan belum cukup untuk menetapkan bahwa satu hal menyebabkan yang lain.\n\n[[visual:data-chart]]'
),
(
    @pm_topic_id,
    14,
    'Menghitung kemungkinan dan peluang',
    'Aturan pencacahan membantu menghitung hasil tanpa mendaftar semuanya. Jika satu pilihan pertama dapat dibuat dengan 3 cara dan pilihan kedua dengan 4 cara, pasangan lengkapnya ada 3 x 4 = 12 cara.\n\nUrutan penting pada permutasi, misalnya memilih juara pertama dan kedua; urutan tidak penting pada kombinasi, misalnya memilih dua anggota tim. Tentukan dulu apakah susunan yang dibalik dianggap hasil berbeda.\n\nPeluang adalah proporsi hasil yang mendukung kejadian terhadap seluruh hasil yang mungkin jika semuanya sama mungkin. Untuk pengambilan tanpa pengembalian, perbarui jumlah objek setelah tahap pertama dan jangan menganggap kedua kejadian independen.'
)
ON DUPLICATE KEY UPDATE
    heading = VALUES(heading),
    body = VALUES(body);

-- Original starter lessons and practice questions based on the official skill areas.
SET @pu_subtest_id = (SELECT id FROM utbk_subtests WHERE slug = 'penalaran-umum');
INSERT INTO utbk_topics (
    subtest_id, slug, category_name, title, summary, sort_order, review_status
) VALUES (
    @pu_subtest_id,
    'dasar-penalaran-umum',
    'Penalaran',
    'Penalaran Induktif, Deduktif, dan Kuantitatif',
    'Materi penalaran induktif dan deduktif, hubungan kuantitatif, penalaran bersyarat, serta evaluasi klaim dan bukti.',
    1,
    'draft'
)
ON DUPLICATE KEY UPDATE
    id = LAST_INSERT_ID(id),
    subtest_id = VALUES(subtest_id),
    category_name = VALUES(category_name),
    title = VALUES(title),
    summary = VALUES(summary),
    sort_order = VALUES(sort_order),
    review_status = VALUES(review_status);
SET @pu_topic_id = LAST_INSERT_ID();

SET @ppu_subtest_id = (SELECT id FROM utbk_subtests WHERE slug = 'pengetahuan-pemahaman-umum');
INSERT INTO utbk_topics (
    subtest_id, slug, category_name, title, summary, sort_order, review_status
) VALUES (
    @ppu_subtest_id,
    'makna-kata-dan-konteks',
    'Pemahaman Umum',
    'Makna Kata dan Hubungan dalam Konteks',
    'Materi pemaknaan kata dalam konteks, nuansa, hubungan antarkalimat, informasi tersurat, inferensi, dan evaluasi pilihan.',
    1,
    'draft'
)
ON DUPLICATE KEY UPDATE
    id = LAST_INSERT_ID(id),
    subtest_id = VALUES(subtest_id),
    category_name = VALUES(category_name),
    title = VALUES(title),
    summary = VALUES(summary),
    sort_order = VALUES(sort_order),
    review_status = VALUES(review_status);
SET @ppu_topic_id = LAST_INSERT_ID();

SET @pbm_subtest_id = (SELECT id FROM utbk_subtests WHERE slug = 'pemahaman-bacaan-menulis');
INSERT INTO utbk_topics (
    subtest_id, slug, category_name, title, summary, sort_order, review_status
) VALUES (
    @pbm_subtest_id,
    'gagasan-kalimat-efektif',
    'Membaca dan Menulis',
    'Memilih, Menata, dan Memperbaiki Gagasan',
    'Materi gagasan utama, organisasi paragraf, kohesi, kalimat efektif, pilihan kata, dan penyuntingan ejaan.',
    1,
    'draft'
)
ON DUPLICATE KEY UPDATE
    id = LAST_INSERT_ID(id),
    subtest_id = VALUES(subtest_id),
    category_name = VALUES(category_name),
    title = VALUES(title),
    summary = VALUES(summary),
    sort_order = VALUES(sort_order),
    review_status = VALUES(review_status);
SET @pbm_topic_id = LAST_INSERT_ID();

SET @lbi_subtest_id = (SELECT id FROM utbk_subtests WHERE slug = 'literasi-bahasa-indonesia');
INSERT INTO utbk_topics (
    subtest_id, slug, category_name, title, summary, sort_order, review_status
) VALUES (
    @lbi_subtest_id,
    'membaca-kritis-indonesia',
    'Literasi',
    'Menemukan dan Menilai Informasi dalam Teks',
    'Materi strategi membaca teks, gagasan dan inferensi, evaluasi klaim, tujuan penulis, serta interpretasi data.',
    1,
    'draft'
)
ON DUPLICATE KEY UPDATE
    id = LAST_INSERT_ID(id),
    subtest_id = VALUES(subtest_id),
    category_name = VALUES(category_name),
    title = VALUES(title),
    summary = VALUES(summary),
    sort_order = VALUES(sort_order),
    review_status = VALUES(review_status);
SET @lbi_topic_id = LAST_INSERT_ID();

SET @lbe_subtest_id = (SELECT id FROM utbk_subtests WHERE slug = 'literasi-bahasa-inggris');
INSERT INTO utbk_topics (
    subtest_id, slug, category_name, title, summary, sort_order, review_status
) VALUES (
    @lbe_subtest_id,
    'reading-inference-english',
    'Literacy',
    'Reading for Evidence and Inference',
    'A structured unit on main ideas, supporting details, evidence-based inference, context clues, cohesion, tone, and claims.',
    1,
    'draft'
)
ON DUPLICATE KEY UPDATE
    id = LAST_INSERT_ID(id),
    subtest_id = VALUES(subtest_id),
    category_name = VALUES(category_name),
    title = VALUES(title),
    summary = VALUES(summary),
    sort_order = VALUES(sort_order),
    review_status = VALUES(review_status);
SET @lbe_topic_id = LAST_INSERT_ID();

SET @pm_subtest_id = (SELECT id FROM utbk_subtests WHERE slug = 'penalaran-matematika');
INSERT INTO utbk_topics (
    subtest_id, slug, category_name, title, summary, sort_order, review_status
) VALUES (
    @pm_subtest_id,
    'pemodelan-matematika',
    'Pemodelan',
    'Merumuskan dan Menafsirkan Masalah',
    'Materi pemodelan, rasio dan laju, hubungan linear, geometri, statistik, peluang, serta penafsiran hasil dalam konteks.',
    1,
    'draft'
)
ON DUPLICATE KEY UPDATE
    id = LAST_INSERT_ID(id),
    subtest_id = VALUES(subtest_id),
    category_name = VALUES(category_name),
    title = VALUES(title),
    summary = VALUES(summary),
    sort_order = VALUES(sort_order),
    review_status = VALUES(review_status);
SET @pm_topic_id = LAST_INSERT_ID();

INSERT INTO utbk_lesson_sections (topic_id, sort_order, heading, body) VALUES
(
    @pu_topic_id,
    1,
    'Penalaran induktif',
    'Penalaran induktif berangkat dari beberapa pengamatan untuk menyusun dugaan pola. Periksa perubahan antar data dan uji dugaan pada seluruh contoh. Pola yang cocok pada data terbatas tetap merupakan dugaan, bukan bukti bahwa aturan itu selalu berlaku.'
),
(
    @pu_topic_id,
    2,
    'Penalaran deduktif',
    'Penalaran deduktif menggunakan premis yang diberikan untuk memperoleh kesimpulan. Kesimpulan yang valid harus mengikuti premis, bukan sekadar terasa masuk akal. Pada pernyataan jika P maka Q, bentuk yang setara adalah jika bukan Q maka bukan P.'
),
(
    @pu_topic_id,
    3,
    'Penalaran kuantitatif',
    'Gunakan hubungan bilangan yang sesuai dengan informasi: selisih, rasio, laju, rata-rata, atau peluang. Tuliskan satuan dan besaran yang diketahui sebelum menghitung agar hasil dapat diperiksa kembali.'
),
(
    @pu_topic_id,
    4,
    'Memeriksa kekuatan kesimpulan',
    'Bedakan hubungan yang terlihat pada data dengan hubungan sebab-akibat. Sampel terbatas dapat mendukung simpulan tentang sampel tersebut, tetapi belum tentu mewakili semua keadaan. Hindari menambahkan asumsi yang tidak diberikan.'
),
(
    @ppu_topic_id,
    1,
    'Makna kata dari konteks',
    'Makna sebuah kata dapat berubah menurut konteks. Baca kalimat di sekitarnya, tentukan peran kata dalam gagasan, lalu pilih makna yang paling sesuai tanpa mengandalkan kemiripan bunyi.'
),
(
    @ppu_topic_id,
    2,
    'Hubungan antarkata dan gagasan',
    'Kata penghubung menandai hubungan seperti sebab, akibat, pertentangan, penambahan, atau syarat. Mengenali hubungan itu membantu pembaca memahami arah argumen dan hubungan antarkalimat.'
),
(
    @ppu_topic_id,
    3,
    'Informasi tersurat dan simpulan',
    'Informasi tersurat dinyatakan langsung. Simpulan perlu didukung oleh beberapa petunjuk dalam teks dan tidak boleh melampaui bukti yang tersedia.'
),
(
    @ppu_topic_id,
    4,
    'Menilai pilihan jawaban',
    'Bandingkan setiap pilihan dengan konteks. Waspadai pilihan yang terlalu mutlak, mengubah sebab menjadi akibat, atau memasukkan informasi yang tidak disebut maupun tidak dapat disimpulkan.'
),
(
    @pbm_topic_id,
    1,
    'Memilih gagasan',
    'Gagasan utama merangkum fokus paragraf, sedangkan gagasan pelengkap menjelaskan, memberi alasan, atau menyajikan contoh. Judul yang baik mewakili keseluruhan isi, bukan hanya satu rincian.'
),
(
    @pbm_topic_id,
    2,
    'Menata gagasan',
    'Susun informasi dengan urutan yang membantu pembaca: gagasan umum sebelum rincian, urutan waktu bila ada proses, dan kalimat penjelas setelah kalimat utama. Kata rujukan harus memiliki acuan yang jelas.'
),
(
    @pbm_topic_id,
    3,
    'Memperbaiki diksi dan kalimat',
    'Pilih kata sesuai makna dan ragam. Kalimat efektif menyampaikan satu hubungan gagasan dengan jelas, hemat, dan logis. Hapus pengulangan yang tidak menambah informasi.'
),
(
    @pbm_topic_id,
    4,
    'Menyunting ejaan dan tanda baca',
    'Periksa bentuk baku, kapitalisasi, tanda koma pada perincian, serta batas antarkalimat. Tanda baca harus mencerminkan struktur, bukan sekadar jeda saat membaca.'
),
(
    @lbi_topic_id,
    1,
    'Menemukan informasi',
    'Baca pertanyaan terlebih dahulu untuk mengenali informasi yang dicari. Setelah itu, temukan bagian teks yang relevan dan bedakan fakta utama dari contoh atau rincian pendukung.'
),
(
    @lbi_topic_id,
    2,
    'Menyusun inferensi',
    'Inferensi menghubungkan petunjuk dalam teks dengan pengetahuan umum yang wajar. Pilih simpulan yang paling kuat didukung teks, bukan simpulan yang hanya mungkin benar.'
),
(
    @lbi_topic_id,
    3,
    'Menilai bukti dan klaim',
    'Periksa apakah data benar-benar mendukung klaim, apakah ada faktor lain yang mungkin berpengaruh, dan apakah cakupan simpulan sesuai dengan cakupan data.'
),
(
    @lbi_topic_id,
    4,
    'Memahami tujuan dan nada',
    'Tujuan teks dapat berupa menjelaskan, membandingkan, mengajak, atau merefleksikan pengalaman. Perhatikan pilihan kata dan susunan informasi untuk mengenali nada penulis.'
),
(
    @lbe_topic_id,
    1,
    'Finding the main idea',
    'Read the whole paragraph before choosing its main idea. A strong answer covers the central point without focusing on only one example or adding a claim that the text does not make.'
),
(
    @lbe_topic_id,
    2,
    'Using evidence for inference',
    'An inference must be supported by details in the passage. Combine relevant clues, then reject choices that are too broad, too certain, or based on outside assumptions.'
),
(
    @lbe_topic_id,
    3,
    'Interpreting words in context',
    'Use nearby ideas, contrast words, and examples to infer the meaning of an unfamiliar word. Replace the word with a possible meaning and check whether the sentence still makes sense.'
),
(
    @lbe_topic_id,
    4,
    'Evaluating a claim',
    'Separate what the passage reports from what it proves. A limited observation can suggest a pattern, but it does not automatically establish a universal rule or a cause.'
),
(
    @pm_topic_id,
    1,
    'Merumuskan situasi',
    'Tentukan besaran yang diketahui, besaran yang ditanyakan, satuan, serta hubungan antarbesaran. Ubah informasi verbal menjadi tabel, diagram, rasio, atau persamaan yang relevan.'
),
(
    @pm_topic_id,
    2,
    'Menggunakan strategi',
    'Pilih operasi atau konsep berdasarkan hubungan dalam situasi, bukan sekadar kata kunci. Selesaikan perhitungan secara teratur dan pertahankan satuan pada setiap langkah.'
),
(
    @pm_topic_id,
    3,
    'Menafsirkan hasil',
    'Kembalikan hasil hitung ke konteks awal. Periksa apakah besarannya masuk akal, apakah perlu dibulatkan, dan apakah nilai itu menjawab pertanyaan yang diminta.'
),
(
    @pm_topic_id,
    4,
    'Mengevaluasi model',
    'Model menyederhanakan situasi nyata. Sebutkan asumsi yang digunakan dan periksa apakah perubahan asumsi dapat mengubah hasil. Hindari menyimpulkan lebih dari yang didukung data.'
)
ON DUPLICATE KEY UPDATE
    id = utbk_lesson_sections.id;

INSERT INTO utbk_questions (
    topic_id, position, prompt, option_a, option_b, option_c, option_d,
    correct_option, explanation, difficulty
) VALUES
(
    @pu_topic_id,
    1,
    'Perhatikan urutan 2, 6, 12, 20, 30, ... Jika pola selisih berlanjut, bilangan berikutnya adalah ...',
    '40',
    '41',
    '42',
    '44',
    'C',
    'Selisih berturut-turut adalah 4, 6, 8, dan 10. Selisih berikutnya 12, sehingga bilangan selanjutnya 30 + 12 = 42.',
    'mudah'
),
(
    @pu_topic_id,
    2,
    'Dalam pengamatan terbatas, 24 dari 30 tanaman di area teduh tumbuh baik, sedangkan 12 dari 30 tanaman di area terbuka tumbuh baik. Simpulan yang paling didukung adalah ...',
    'Naungan menjamin semua tanaman tumbuh baik.',
    'Pada sampel ini, proporsi tanaman yang tumbuh baik lebih tinggi di area teduh.',
    'Tanaman tidak dapat tumbuh tanpa naungan.',
    'Naungan terbukti menjadi satu-satunya penyebab perbedaan pertumbuhan.',
    'B',
    'Data menunjukkan perbedaan pada sampel yang diamati. Data itu belum mengendalikan faktor lain, sehingga tidak membuktikan bahwa naungan menjadi penyebab tunggal.',
    'sedang'
),
(
    @pu_topic_id,
    3,
    'Semua mentor dalam sebuah program harus mendaftar. Setiap peserta yang mendaftar menerima jadwal. Dita adalah mentor program itu. Kesimpulan yang pasti benar adalah ...',
    'Dita menyusun jadwal program.',
    'Semua penerima jadwal adalah mentor.',
    'Dita belum tentu mendaftar.',
    'Dita menerima jadwal.',
    'D',
    'Dita adalah mentor, maka ia mendaftar. Setiap peserta yang mendaftar menerima jadwal, sehingga Dita menerima jadwal.',
    'mudah'
),
(
    @pu_topic_id,
    4,
    'Jika hujan turun, lapangan menjadi basah. Pada pagi ini lapangan tidak basah. Berdasarkan pernyataan tersebut, kesimpulan yang sah adalah ...',
    'Hujan tidak turun pada pagi ini.',
    'Lapangan pasti tertutup atap.',
    'Lapangan akan basah pada siang hari.',
    'Hujan turun tetapi lapangan mengering.',
    'A',
    'Pernyataan jika hujan maka lapangan basah setara dengan jika lapangan tidak basah maka hujan tidak turun.',
    'sedang'
),
(
    @pu_topic_id,
    5,
    'Maya datang sebelum Nara, dan Nara datang sebelum Oki. Hubungan waktu yang pasti adalah ...',
    'Oki datang sebelum Maya.',
    'Nara datang setelah Oki.',
    'Maya datang sebelum Oki.',
    'Maya dan Oki datang bersamaan.',
    'C',
    'Jika Maya lebih dahulu daripada Nara dan Nara lebih dahulu daripada Oki, urutan tersebut menempatkan Maya sebelum Oki.',
    'mudah'
),
(
    @pu_topic_id,
    6,
    'Sebuah kelas menyiapkan 7 kantong. Setiap kantong berisi 4 buku catatan, lalu panitia menambahkan 3 buku di luar kantong. Jumlah seluruh buku adalah ...',
    '28',
    '31',
    '35',
    '40',
    'B',
    'Buku di dalam kantong berjumlah 7 × 4 = 28. Setelah ditambah 3 buku, jumlah seluruhnya 31.',
    'mudah'
),
(
    @pu_topic_id,
    7,
    'Setiap laporan yang disetujui mendapat kode arsip. Sebagian dokumen berkode arsip. Kesimpulan yang dapat dipastikan adalah ...',
    'Semua dokumen berkode pasti laporan yang disetujui.',
    'Semua laporan yang disetujui tidak berkode.',
    'Dokumen berkode belum tentu merupakan laporan yang disetujui.',
    'Tidak ada laporan yang disetujui.',
    'C',
    'Pernyataan hanya menjamin bahwa laporan yang disetujui mendapat kode. Dokumen lain juga mungkin berkode, sehingga asal semua dokumen berkode tidak dapat dipastikan.',
    'sedang'
),
(
    @pu_topic_id,
    8,
    'Perbandingan jumlah buku fiksi dan nonfiksi di sebuah rak adalah 3 : 5. Jika jumlah seluruh buku 64, jumlah buku fiksi adalah ...',
    '18',
    '21',
    '24',
    '40',
    'C',
    'Jumlah bagian adalah 3 + 5 = 8. Setiap bagian mewakili 64 ÷ 8 = 8 buku, jadi buku fiksi berjumlah 3 × 8 = 24.',
    'sedang'
),
(
    @pu_topic_id,
    9,
    'Rata-rata nilai lima kuis adalah 12. Empat nilai pertama adalah 12, 13, 9, dan 16. Nilai kuis kelima adalah ...',
    '8',
    '9',
    '10',
    '12',
    'C',
    'Jumlah lima nilai harus 5 × 12 = 60. Empat nilai pertama berjumlah 50, maka nilai kelima 60 - 50 = 10.',
    'sedang'
),
(
    @pu_topic_id,
    10,
    'Sebuah kotak berisi 3 bola merah, 2 bola biru, dan 1 bola hijau. Jika satu bola diambil secara acak, peluang bola yang terambil bukan biru adalah ...',
    '2/3',
    '1/3',
    '1/2',
    '5/6',
    'A',
    'Ada 6 bola seluruhnya dan 4 bola bukan biru. Peluangnya 4/6 = 2/3.',
    'sedang'
),
(
    @ppu_topic_id,
    1,
    'Sebuah laporan menyebutkan bahwa jalur pejalan kaki diperbaiki sebagai langkah mitigasi risiko kecelakaan. Makna kata mitigasi pada kalimat tersebut adalah ...',
    'Pencatatan kejadian setelah berlangsung.',
    'Upaya mengurangi dampak atau kemungkinan risiko.',
    'Pemindahan seluruh pejalan kaki ke lokasi lain.',
    'Pengukuran panjang jalur secara berkala.',
    'B',
    'Dalam konteks risiko kecelakaan, mitigasi berarti tindakan untuk mengurangi kemungkinan atau dampak risiko.',
    'mudah'
),
(
    @ppu_topic_id,
    2,
    'Sebuah layanan disebut inklusif karena menyediakan petunjuk suara, teks yang mudah dibaca, dan jalur tanpa tangga. Makna inklusif yang paling sesuai adalah ...',
    'Hanya tersedia bagi pengguna yang telah mendaftar.',
    'Mengutamakan satu cara penggunaan yang seragam.',
    'Dirancang agar dapat digunakan oleh orang dengan kebutuhan yang beragam.',
    'Dibatasi untuk kegiatan dalam ruangan.',
    'C',
    'Contoh fitur menunjukkan layanan dirancang untuk menjangkau pengguna dengan kebutuhan dan cara akses yang berbeda.',
    'mudah'
),
(
    @ppu_topic_id,
    3,
    'Kalimat: Kendati jumlah pengunjung meningkat, pengelola tetap membatasi kapasitas ruang. Kata kendati menyatakan hubungan ...',
    'Pertentangan atau konsesi.',
    'Sebab dan akibat.',
    'Pilihan atau alternatif.',
    'Urutan waktu.',
    'A',
    'Kendati memperkenalkan keadaan yang berlawanan dengan dugaan: pengunjung bertambah, tetapi kapasitas tetap dibatasi.',
    'mudah'
),
(
    @ppu_topic_id,
    4,
    'Kunjungan ke perpustakaan keliling sering menurun saat hujan. Setelah titik berhenti dipindahkan ke tempat beratap, jumlah pengunjung pada hari hujan meningkat. Simpulan paling hati-hati adalah ...',
    'Tempat beratap pasti menjadi satu-satunya penyebab kenaikan pengunjung.',
    'Perubahan titik berhenti berkaitan dengan kenaikan pengunjung pada hari hujan.',
    'Cuaca tidak memengaruhi jumlah pengunjung.',
    'Semua pengunjung hanya datang saat hujan.',
    'B',
    'Data mendukung adanya kaitan antara perubahan titik berhenti dan kenaikan kunjungan. Faktor lain belum diperiksa, sehingga sebab tunggal tidak dapat dipastikan.',
    'sedang'
),
(
    @ppu_topic_id,
    5,
    'Petugas melakukan pemeriksaan secara sporadis ketika jumlah kiriman meningkat. Makna sporadis pada konteks tersebut adalah ...',
    'Teratur dengan jadwal tetap.',
    'Menyeluruh pada setiap kiriman.',
    'Sesekali dan tidak selalu teratur.',
    'Serentak di semua lokasi.',
    'C',
    'Sporadis berarti terjadi sesekali atau tersebar dan tidak berlangsung dengan pola tetap.',
    'sedang'
),
(
    @ppu_topic_id,
    6,
    'Kalimat: Keputusan perbaikan disandarkan pada hasil pengukuran lapangan. Makna hubungan gagasan dalam kalimat itu adalah ...',
    'Hasil pengukuran menjadi dasar keputusan perbaikan.',
    'Keputusan perbaikan dilakukan sebelum pengukuran.',
    'Pengukuran lapangan menghentikan perbaikan.',
    'Perbaikan membuat hasil pengukuran tidak berlaku.',
    'A',
    'Disandarkan pada berarti didasarkan atau bertumpu pada sesuatu; hasil pengukuran menjadi dasar keputusan.',
    'sedang'
),
(
    @ppu_topic_id,
    7,
    'Bacaan menyatakan bahwa uji coba aplikasi melibatkan 18 orang dan hasilnya beragam. Penulis menambahkan bahwa pengujian lebih luas diperlukan sebelum menarik simpulan umum. Sikap penulis adalah ...',
    'Aplikasi pasti gagal untuk semua pengguna.',
    'Hasil uji coba sudah membuktikan aplikasi sempurna.',
    'Pendapat pengguna tidak berguna dalam evaluasi.',
    'Bukti awal tersedia, tetapi belum cukup untuk simpulan umum.',
    'D',
    'Penulis mengakui adanya hasil awal, tetapi menilai jumlah dan cakupan uji belum cukup untuk generalisasi.',
    'sedang'
),
(
    @ppu_topic_id,
    8,
    'Setelah beberapa kali gagal panen, kelompok tani menyesuaikan jadwal tanam dan kembali mencoba. Narasi itu menonjolkan resiliensi kelompok, yaitu kemampuan untuk ...',
    'Menghindari semua perubahan keadaan.',
    'Pulih dan beradaptasi setelah menghadapi kesulitan.',
    'Menjamin hasil panen selalu meningkat.',
    'Menghapus semua risiko dari kegiatan.',
    'B',
    'Resiliensi adalah kemampuan bertahan, pulih, dan menyesuaikan diri saat menghadapi kesulitan.',
    'sedang'
),
(
    @ppu_topic_id,
    9,
    'Kalimat: Tim mengadakan pelatihan pengomposan. Program tersebut diikuti warga dari tiga kelurahan. Acuan frasa Program tersebut adalah ...',
    'Tim.',
    'Tiga kelurahan.',
    'Pelatihan pengomposan.',
    'Warga.',
    'C',
    'Frasa Program tersebut merujuk pada kegiatan yang disebut tepat sebelumnya, yaitu pelatihan pengomposan.',
    'mudah'
),
(
    @ppu_topic_id,
    10,
    'Bacaan: Arsip digital memudahkan pencarian dokumen, tetapi proses pemindaian dan penamaan berkas harus konsisten. Tanpa tata nama yang jelas, pengguna justru kesulitan menemukan berkas. Gagasan utama bacaan adalah ...',
    'Semua dokumen sebaiknya disimpan dalam bentuk cetak.',
    'Arsip digital bermanfaat jika pengelolaannya konsisten.',
    'Pemindaian dokumen selalu memperlambat pencarian.',
    'Tata nama berkas tidak berhubungan dengan pencarian.',
    'B',
    'Bacaan menyampaikan manfaat arsip digital sekaligus syarat penting agar manfaat itu terasa, yaitu pemindaian dan tata nama yang konsisten.',
    'sedang'
),
(
    @pbm_topic_id,
    1,
    'Sebuah paragraf menjelaskan bahwa kebun warga menyediakan sayuran, menjadi tempat belajar, dan dikelola bergiliran oleh penduduk. Judul yang paling mewakili isi paragraf adalah ...',
    'Cara Menghitung Harga Sayuran',
    'Kebun Warga sebagai Ruang Pangan dan Belajar',
    'Masalah Sampah di Perkotaan',
    'Jadwal Libur Pengelola Kebun',
    'B',
    'Judul B mencakup dua fungsi utama yang disebutkan, yaitu penyediaan pangan dan kegiatan belajar.',
    'mudah'
),
(
    @pbm_topic_id,
    2,
    'Kalimat: Program pendampingan itu ... kemampuan peserta dalam mengelola keuangan. Kata yang paling tepat untuk melengkapi kalimat adalah ...',
    'meningkatkan',
    'melenyapkan',
    'memindahkan',
    'menyembunyikan',
    'A',
    'Meningkatkan sesuai dengan hubungan makna antara program pendampingan dan kemampuan yang ingin dikembangkan.',
    'mudah'
),
(
    @pbm_topic_id,
    3,
    'Pilih pelengkap yang paling logis: Meskipun akses internet di beberapa desa belum stabil, ...',
    'semua kegiatan belajar pasti berjalan tanpa hambatan.',
    'sebagian siswa memilih berhenti menggunakan bahan bacaan.',
    'sekolah menyediakan bahan belajar luring sebagai alternatif.',
    'koneksi internet menjadi semakin tidak diperlukan di dunia.',
    'C',
    'Kalimat C memberikan respons yang masuk akal terhadap kendala yang dinyatakan oleh anak kalimat meskipun.',
    'sedang'
),
(
    @pbm_topic_id,
    4,
    'Urutan kalimat yang paling padu adalah: (1) Setelah dingin, kompos diayak sebelum dibagikan. (2) Warga mengumpulkan daun kering dan sisa sayuran. (3) Bahan itu dicacah dan dimasukkan ke wadah tertutup. (4) Campuran kemudian dibiarkan terurai selama beberapa minggu.',
    '1-2-3-4',
    '2-3-4-1',
    '3-1-2-4',
    '4-2-1-3',
    'B',
    'Urutan dimulai dari mengumpulkan bahan, mengolahnya, menunggu proses penguraian, lalu mengayak kompos yang sudah dingin.',
    'sedang'
),
(
    @pbm_topic_id,
    5,
    'Penulisan tanda baca yang tepat untuk kalimat perincian adalah ...',
    'Bahan yang dibawa meliputi: benih, pot, dan pupuk.',
    'Bahan yang dibawa meliputi benih, pot dan, pupuk.',
    'Bahan yang dibawa meliputi benih pot, dan pupuk.',
    'Bahan yang dibawa meliputi benih, pot, dan pupuk.',
    'D',
    'Perincian yang terdiri atas tiga unsur dipisahkan dengan koma, termasuk koma sebelum dan.',
    'mudah'
),
(
    @pbm_topic_id,
    6,
    'Kalimat: Ruang baca dibuka hingga malam. Ruang baca menyediakan tempat belajar yang tenang. Penggabungan paling efektif adalah ...',
    'Ruang baca dibuka hingga malam, sehingga menyediakan tempat belajar yang tenang.',
    'Ruang baca dibuka hingga malam dan ruang baca menyediakan tempat belajar yang tenang sekali.',
    'Ruang baca dibuka hingga malam, karena tempat belajar yang tenang.',
    'Ruang baca hingga malam dibuka dan tempat belajar yang tenang menyediakan.',
    'A',
    'Pilihan A menggabungkan kedua informasi dengan hubungan yang jelas dan menghindari pengulangan subjek.',
    'sedang'
),
(
    @pbm_topic_id,
    7,
    'Kelompok kata yang seluruh bentuk bakunya tepat adalah ...',
    'resiko, aktifitas, praktek',
    'risiko, aktivitas, praktik',
    'resiko, aktivitas, praktek',
    'risiko, aktifitas, praktik',
    'B',
    'Bentuk baku yang tepat adalah risiko, aktivitas, dan praktik.',
    'mudah'
),
(
    @pbm_topic_id,
    8,
    'Kalimat yang paling hemat tanpa mengubah makna adalah ...',
    'Para peserta semuanya berkumpul bersama di aula.',
    'Semua para peserta berkumpul di aula bersama-sama.',
    'Para peserta berkumpul di aula.',
    'Para peserta berkumpul bersama-sama semuanya di aula.',
    'C',
    'Pilihan C menghapus penanda jamak dan kebersamaan yang berulang, tetapi mempertahankan informasi utama.',
    'mudah'
),
(
    @pbm_topic_id,
    9,
    'Kalimat yang tepat untuk ditempatkan setelah kalimat utama berikut adalah ... Kalimat utama: Penggunaan ulang air hujan dapat membantu menghemat air bersih di rumah.',
    'Beberapa keluarga menanam bunga berwarna cerah.',
    'Air hujan yang ditampung dapat digunakan untuk menyiram tanaman.',
    'Harga berbagai jenis tanaman berbeda-beda.',
    'Kegiatan olahraga biasanya dilakukan pada pagi hari.',
    'B',
    'Kalimat B menjelaskan contoh langsung penggunaan ulang air hujan dan mendukung gagasan utama.',
    'sedang'
),
(
    @pbm_topic_id,
    10,
    'Kalimat yang paling efektif dan jelas adalah ...',
    'Karena hujan deras sehingga pertandingan ditunda.',
    'Hujan deras menyebabkan pertandingan ditunda.',
    'Pertandingan ditunda dikarenakan oleh karena hujan deras.',
    'Hujan deras adalah merupakan alasan pertandingan ditunda.',
    'B',
    'Pilihan B menyatakan sebab dan akibat dengan struktur ringkas tanpa memakai penghubung yang berlebihan.',
    'sedang'
),
(
    @lbi_topic_id,
    1,
    'Teks: Pada dua ruas jalan yang diamati, suhu permukaan siang hari di bawah tajuk pohon tercatat lebih rendah daripada di area terbuka. Pengamatan dilakukan pada hari dan waktu yang sama. Simpulan yang paling tepat adalah ...',
    'Pohon merupakan satu-satunya faktor yang memengaruhi suhu kota.',
    'Semua jalan yang ditanami pohon pasti lebih sejuk sepanjang hari.',
    'Pada pengamatan tersebut, area di bawah tajuk memiliki suhu permukaan lebih rendah.',
    'Suhu udara dan suhu permukaan selalu memiliki nilai yang sama.',
    'C',
    'Teks hanya mendukung perbandingan pada lokasi dan waktu yang diamati, bukan klaim universal atau sebab tunggal.',
    'sedang'
),
(
    @lbi_topic_id,
    2,
    'Teks: Sebuah kelompok mengukur suhu permukaan pada dua ruas jalan pada waktu yang sama. Ruas dengan tajuk pohon yang lebih rapat menunjukkan suhu lebih rendah, tetapi jumlah kendaraan di kedua ruas tidak dicatat. Hal yang belum dapat dipastikan dari data itu adalah ...',
    'Ada perbedaan suhu yang tercatat pada kedua ruas.',
    'Kerapatan pohon mungkin berkaitan dengan suhu permukaan.',
    'Jumlah kendaraan tidak dicatat dalam pengamatan.',
    'Perbedaan suhu hanya disebabkan oleh kerapatan pohon.',
    'D',
    'Karena jumlah kendaraan dan faktor lain tidak dikendalikan, penyebab tunggal perbedaan suhu belum dapat dipastikan.',
    'menantang'
),
(
    @lbi_topic_id,
    3,
    'Teks: Sebuah perpustakaan lingkungan menambah jam buka pada sore hari. Dalam tiga bulan, kunjungan sore bertambah. Pada periode yang sama, sekolah di sekitar perpustakaan juga mulai mengadakan kegiatan membaca. Simpulan paling hati-hati adalah ...',
    'Penambahan jam buka mungkin berkontribusi pada kenaikan kunjungan, tetapi bukan satu-satunya kemungkinan.',
    'Kegiatan sekolah tidak mungkin memengaruhi kunjungan.',
    'Jam buka sore pasti menjadi penyebab seluruh kenaikan.',
    'Kunjungan pagi pasti menurun dengan jumlah yang sama.',
    'A',
    'Dua perubahan terjadi pada periode yang sama, sehingga kenaikan tidak dapat dikaitkan secara pasti hanya dengan jam buka.',
    'menantang'
),
(
    @lbi_topic_id,
    4,
    'Teks: Peneliti mengamati bahwa biji yang disimpan pada wadah kering lebih jarang berjamur dibandingkan biji pada wadah lembap. Kedua kelompok disimpan pada suhu yang sama. Gagasan utama teks adalah ...',
    'Suhu tidak pernah memengaruhi penyimpanan biji.',
    'Kelembapan wadah berkaitan dengan perbedaan jamur pada pengamatan tersebut.',
    'Semua biji harus disimpan di dalam lemari es.',
    'Jamur hanya tumbuh pada suhu yang tinggi.',
    'B',
    'Teks membandingkan wadah kering dan lembap pada suhu yang sama serta melaporkan perbedaan jamur yang teramati.',
    'sedang'
),
(
    @lbi_topic_id,
    5,
    'Teks: Sebuah kota menguji jalur bus baru selama dua bulan. Waktu perjalanan rata-rata turun pada jam sibuk, tetapi jumlah penumpang belum berubah. Pernyataan yang didukung teks adalah ...',
    'Jalur baru mengurangi rata-rata waktu perjalanan pada jam sibuk selama uji coba.',
    'Semua warga telah beralih menggunakan bus.',
    'Jalur baru menyebabkan jumlah penumpang meningkat.',
    'Waktu perjalanan turun pada setiap jam dan setiap hari.',
    'A',
    'Hanya penurunan waktu perjalanan rata-rata pada jam sibuk yang dilaporkan; jumlah penumpang disebut belum berubah.',
    'sedang'
),
(
    @lbi_topic_id,
    6,
    'Teks: Catatan panen menunjukkan hasil kebun sekolah meningkat setelah jadwal penyiraman diubah. Namun, pada bulan yang sama sekolah juga mengganti sebagian bibit. Informasi tambahan yang paling berguna untuk menilai penyebab kenaikan adalah ...',
    'Warna pot yang digunakan pada kebun.',
    'Jumlah siswa yang melewati kebun setiap hari.',
    'Perbandingan hasil dari petak dengan bibit sama tetapi jadwal penyiraman berbeda.',
    'Nama siswa yang membuat catatan panen.',
    'C',
    'Perbandingan dengan bibit yang sama membantu memisahkan pengaruh jadwal penyiraman dari perubahan bibit.',
    'menantang'
),
(
    @lbi_topic_id,
    7,
    'Teks: Nara menaruh payung kering di dekat pintu. Ketika hujan mulai reda, ia melihat seorang tetangga menunggu tanpa penutup kepala. Nara meraih payung itu dan berjalan keluar. Tindakan Nara paling mungkin menunjukkan ...',
    'Ia ingin menghindari tetangganya.',
    'Ia berniat menawarkan bantuan kepada tetangganya.',
    'Ia lupa membawa payungnya sendiri.',
    'Ia sedang mencari tempat untuk menyimpan payung.',
    'B',
    'Urutan tindakan Nara setelah melihat tetangga menunggu menunjukkan kemungkinan niat membantu.',
    'sedang'
),
(
    @lbi_topic_id,
    8,
    'Teks: Di halaman rumah, suara radio tua itu terdengar sayup, tetapi cukup untuk menemani ibu menyiram tanaman. Kata sayup paling dekat maknanya dengan ...',
    'keras dan berulang',
    'pelan dan kurang jelas',
    'cepat dan terputus-putus',
    'nyaring dan tajam',
    'B',
    'Dalam konteks bunyi radio yang masih terdengar tetapi tidak kuat, sayup berarti pelan atau samar.',
    'mudah'
),
(
    @lbi_topic_id,
    9,
    'Teks: Survei terhadap 80 siswa menemukan bahwa 52 siswa memilih membaca materi digital. Survei hanya dilakukan pada satu sekolah. Pernyataan yang paling tepat adalah ...',
    'Semua siswa di Indonesia lebih menyukai materi digital.',
    'Di sekolah yang disurvei, lebih dari separuh responden memilih materi digital.',
    'Materi digital selalu meningkatkan nilai siswa.',
    'Siswa yang tidak disurvei pasti memilih buku cetak.',
    'B',
    '52 dari 80 responden merupakan lebih dari separuh sampel. Hasil satu sekolah tidak cukup untuk menyimpulkan preferensi semua siswa.',
    'sedang'
),
(
    @lbi_topic_id,
    10,
    'Teks: Raka mengunjungi kembali stasiun kecil tempat ia dahulu menunggu ibunya pulang kerja. Bangkunya telah diganti, tetapi ia masih mengenali pohon ketapang di sudut peron. Nada kutipan tersebut paling tepat digambarkan sebagai ...',
    'marah dan menuduh',
    'tegang dan penuh ancaman',
    'nostalgis dan reflektif',
    'jenaka dan menyindir',
    'C',
    'Tokoh membandingkan perubahan tempat dengan kenangan masa lalu, sehingga suasananya bernada nostalgia dan refleksi.',
    'sedang'
),
(
    @lbe_topic_id,
    1,
    'Read the text: A school garden collected rainwater in two tanks. During a dry week, classes used the stored water for seedlings, while the regular supply was kept for drinking and cooking. What is the main idea?',
    'Rainwater storage can support a limited garden use during dry periods.',
    'The school stopped using its regular water supply.',
    'Seedlings need no water during a dry week.',
    'The two tanks provided enough water for every school activity.',
    'A',
    'The passage says stored rainwater was used for seedlings while the regular supply remained available for essential uses.',
    'mudah'
),
(
    @lbe_topic_id,
    2,
    'Read the text: In a small survey, students who planned their study time submitted more assignments on schedule. The survey recorded habits and deadlines, but it did not assign students to different study methods. Which conclusion is best supported?',
    'Planning time may be associated with timely submissions in this survey.',
    'Planning always causes every student to submit work on time.',
    'Students who do not plan never finish assignments.',
    'The survey proves that other factors have no effect.',
    'A',
    'The survey observes an association but does not control other factors or establish a universal cause.',
    'sedang'
),
(
    @lbe_topic_id,
    3,
    'Read the text: The path was narrow, so the volunteers moved the display tables against the wall. Visitors could then walk through without forming a queue. Why were the tables moved?',
    'To make the path easier for visitors to use.',
    'To prevent visitors from seeing the display.',
    'To make the room smaller.',
    'To keep the volunteers from entering the room.',
    'A',
    'Moving the tables against the wall created more walking space and helped visitors pass through.',
    'mudah'
),
(
    @lbe_topic_id,
    4,
    'Read the text: The report calls the first results preliminary. It notes that only two neighborhoods were observed and recommends collecting data for a full year. What does preliminary most nearly mean here?',
    'Final and impossible to change.',
    'Early and not yet conclusive.',
    'Unrelated to the investigation.',
    'Collected from every neighborhood.',
    'B',
    'The limited sample and recommendation for more data show that the results are early rather than conclusive.',
    'sedang'
),
(
    @lbe_topic_id,
    5,
    'Read the text: When the community library extended its evening hours, visits after work increased. The library also added a children reading corner during the same month. What can be inferred?',
    'The longer hours may have helped some people visit after work.',
    'The reading corner was the only reason visits increased.',
    'No one visited the library before the change.',
    'Every visitor came after work.',
    'A',
    'The timing supports the possibility that longer hours helped, but the passage does not isolate that change from the new reading corner.',
    'sedang'
),
(
    @lbe_topic_id,
    6,
    'Read the text: Lina packed a notebook before leaving for the field trip. On the bus, she wrote down the names of unfamiliar plants and later checked them with the guide. What does her action suggest?',
    'She wanted to record and verify what she observed.',
    'She planned to avoid speaking to the guide.',
    'She already knew every plant name.',
    'She forgot where the group was going.',
    'A',
    'Writing unfamiliar names and checking them with the guide indicate an effort to record observations accurately.',
    'mudah'
),
(
    @lbe_topic_id,
    7,
    'Read the text: The device uses a small solar panel to charge during daylight. On cloudy days, charging takes longer, so users are advised to keep it near a bright window. Which statement is supported?',
    'The device charges at the same speed in every condition.',
    'Cloudy weather can slow charging, and brighter light may help.',
    'The device cannot be charged indoors.',
    'The solar panel stores no energy.',
    'B',
    'The text directly states that charging takes longer on cloudy days and recommends a bright window.',
    'mudah'
),
(
    @lbe_topic_id,
    8,
    'Read the text: The old bridge looked fragile, yet its stone arches had carried travelers across the river for generations. In this context, fragile most nearly means ...',
    'likely to break or be damaged',
    'recently repaired',
    'easy to cross quickly',
    'made of smooth metal',
    'A',
    'Fragile describes something that appears delicate or easily damaged; the contrast is created by the bridge having lasted for generations.',
    'sedang'
),
(
    @lbe_topic_id,
    9,
    'Read the text: A town tested a new bicycle lane on one street for six weeks. More cyclists used that street during the test, but the report did not count cyclists on nearby streets. What information would best help evaluate the change?',
    'The color of the lane markings.',
    'Cyclist counts on nearby streets before and during the test.',
    'The number of shops on the street.',
    'The age of the town hall.',
    'B',
    'Counts from nearby streets could show whether cycling increased overall or mostly shifted from other routes.',
    'menantang'
),
(
    @lbe_topic_id,
    10,
    'Read the text: Maya reached the station early. She placed her ticket in the front pocket of her bag, then stayed beside the information board to check for a platform change. Why did she remain near the board?',
    'She wanted to confirm where to board.',
    'She had decided not to take the train.',
    'She was waiting for the station to close.',
    'She had lost her ticket.',
    'A',
    'Checking the information board helps her confirm the platform before boarding.',
    'mudah'
),
(
    @pm_topic_id,
    1,
    'Sebuah koperasi membeli 4 kg beras dengan harga Rp56.000. Jika harga per kilogram tetap, biaya untuk 7 kg adalah ...',
    'Rp84.000',
    'Rp91.000',
    'Rp98.000',
    'Rp112.000',
    'C',
    'Harga per kilogram adalah Rp56.000 ÷ 4 = Rp14.000. Untuk 7 kg biayanya 7 × Rp14.000 = Rp98.000.',
    'mudah'
),
(
    @pm_topic_id,
    2,
    'Pada peta berskala 1 : 25.000, jarak dua titik adalah 3,2 cm. Jarak sebenarnya adalah ...',
    '80 m',
    '320 m',
    '800 m',
    '8 km',
    'C',
    'Jarak sebenarnya 3,2 × 25.000 = 80.000 cm = 800 m.',
    'sedang'
),
(
    @pm_topic_id,
    3,
    'Sebuah bus menempuh 72 km dalam 1,5 jam waktu bergerak. Jika bus berhenti 30 menit selama perjalanan, laju rata-rata selama seluruh perjalanan adalah ...',
    '32 km/jam',
    '36 km/jam',
    '40 km/jam',
    '48 km/jam',
    'B',
    'Waktu seluruh perjalanan adalah 1,5 + 0,5 = 2 jam. Laju rata-rata seluruh perjalanan adalah 72 ÷ 2 = 36 km/jam.',
    'sedang'
),
(
    @pm_topic_id,
    4,
    'Sebuah sekolah memiliki anggaran Rp1.200.000. Sebanyak 25% digunakan untuk benih, lalu 30% dari sisa anggaran digunakan untuk kompos. Sisa anggaran setelah kedua pembelian adalah ...',
    'Rp540.000',
    'Rp600.000',
    'Rp630.000',
    'Rp900.000',
    'C',
    'Biaya benih 25% × Rp1.200.000 = Rp300.000, sehingga tersisa Rp900.000. Biaya kompos 30% × Rp900.000 = Rp270.000. Sisa akhir Rp630.000.',
    'menantang'
),
(
    @pm_topic_id,
    5,
    'Jumlah buku yang dipinjam sebuah kelas selama empat hari adalah 12, 15, 9, dan 16. Berapa buku yang perlu dipinjam pada hari kelima agar rata-rata lima hari menjadi 14 buku per hari?',
    '16',
    '18',
    '19',
    '20',
    'B',
    'Agar rata-rata 14, jumlah lima hari harus 5 × 14 = 70 buku. Empat hari pertama berjumlah 52, jadi hari kelima perlu 70 - 52 = 18 buku.',
    'sedang'
),
(
    @pm_topic_id,
    6,
    'Sebuah taman berukuran 8 m × 5 m memiliki jalur selebar 1 m di sepanjang sisi bagian dalam. Luas bagian tengah yang tersisa untuk ditanami adalah ...',
    '18 m²',
    '20 m²',
    '24 m²',
    '40 m²',
    'A',
    'Jalur selebar 1 m mengurangi panjang dan lebar bagian tengah sebanyak 2 m. Ukuran bagian tanam 6 m × 3 m, sehingga luasnya 18 m².',
    'sedang'
),
(
    @pm_topic_id,
    7,
    'Dalam sebuah kotak terdapat 5 kartu bernomor genap dan 3 kartu bernomor ganjil. Dua kartu diambil satu per satu tanpa pengembalian. Peluang kedua kartu bernomor ganjil adalah ...',
    '3/28',
    '3/16',
    '1/4',
    '3/8',
    'A',
    'Peluang kartu pertama ganjil adalah 3/8. Setelah satu kartu ganjil terambil, peluang kartu kedua ganjil adalah 2/7. Hasilnya (3/8) × (2/7) = 3/28.',
    'menantang'
),
(
    @pm_topic_id,
    8,
    'Biaya sewa sepeda terdiri atas biaya tetap Rp10.000 dan Rp4.000 untuk setiap jam. Jika seseorang membayar Rp34.000, lama pemakaian sepeda adalah ...',
    '4 jam',
    '5 jam',
    '6 jam',
    '8 jam',
    'C',
    'Model biaya adalah 10.000 + 4.000h = 34.000. Maka 4.000h = 24.000 dan h = 6 jam.',
    'sedang'
),
(
    @pm_topic_id,
    9,
    'Sebuah tangki berisi 120 liter air. Pompa menambah 15 liter per menit, sementara kebocoran mengurangi 3 liter per menit. Setelah 4 menit, isi tangki menjadi ...',
    '135 liter',
    '165 liter',
    '168 liter',
    '180 liter',
    'C',
    'Pertambahan bersih adalah 15 - 3 = 12 liter per menit. Dalam 4 menit, isi bertambah 48 liter menjadi 168 liter.',
    'sedang'
),
(
    @pm_topic_id,
    10,
    'Pada baki persegi panjang 60 cm × 40 cm, titik tanam dibuat setiap 10 cm sepanjang sisi dan mencakup kedua ujung sisi. Jika satu bibit ditempatkan pada setiap titik perpotongan, jumlah bibit adalah ...',
    '24',
    '28',
    '35',
    '42',
    'C',
    'Sepanjang sisi 60 cm terdapat 60 ÷ 10 + 1 = 7 titik. Sepanjang sisi 40 cm terdapat 40 ÷ 10 + 1 = 5 titik. Jumlah titik tanam 7 × 5 = 35.',
    'menantang'
)
ON DUPLICATE KEY UPDATE
    prompt = VALUES(prompt),
    option_a = VALUES(option_a),
    option_b = VALUES(option_b),
    option_c = VALUES(option_c),
    option_d = VALUES(option_d),
    correct_option = VALUES(correct_option),
    explanation = VALUES(explanation),
    difficulty = VALUES(difficulty);

-- Keep final curriculum labels after the legacy starter upserts above.
UPDATE utbk_topics
SET summary = 'Penalaran induktif melalui kesesuaian pernyataan dan sebab-akibat, penalaran deduktif melalui simpulan logis dan analitik, serta kuantitas dan aritmetika dasar.'
WHERE slug = 'dasar-penalaran-umum';

UPDATE utbk_topics
SET category_name = 'Pemahaman Umum',
    title = 'Makna Kata dan Pemahaman Wacana',
    summary = 'Memahami ide pokok, makna kata dan bentuk kata, sinonim, kesesuaian isi, serta hubungan antarparagraf.'
WHERE slug = 'makna-kata-dan-konteks';

UPDATE utbk_topics
SET category_name = 'Membaca dan Menulis',
    title = 'Menyusun dan Menyunting Wacana',
    summary = 'Mengembangkan gagasan, menjaga kepaduan, memakai kalimat efektif dan konjungsi, serta menyunting bentuk kata dan ejaan.'
WHERE slug = 'gagasan-kalimat-efektif';

UPDATE utbk_topics
SET category_name = 'Pengetahuan Kuantitatif',
    title = 'Bilangan, Aljabar, Geometri, Statistika, dan Peluang',
    summary = 'Materi matematika dasar meliputi bilangan, bentuk aljabar dan fungsi, geometri, pengukuran, statistika, serta peluang.'
WHERE slug = 'fungsi-dasar';

UPDATE utbk_topics
SET title = 'Memahami Ragam Teks dan Menilai Informasi',
    summary = 'Membaca teks personal, sastra, eksplanatif, ulasan, dan argumentatif melalui bukti, inferensi, tujuan, serta konteks.'
WHERE slug = 'membaca-kritis-indonesia';

UPDATE utbk_topics
SET title = 'Reading Across Text Types',
    summary = 'Practice reading personal, literary, explanatory, review, and argumentative texts through evidence, inference, purpose, and context.'
WHERE slug = 'reading-inference-english';

UPDATE utbk_topics
SET category_name = 'Penalaran Matematika',
    title = 'Matematika dalam Konteks: Bilangan hingga Peluang',
    summary = 'Memodelkan masalah menggunakan bilangan, himpunan, pola, aljabar, aritmetika sosial, geometri, data, pencacahan, dan peluang.'
WHERE slug = 'pemodelan-matematika';
