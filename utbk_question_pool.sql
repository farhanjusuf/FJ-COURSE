-- UTBK expanded question pools
SET @pu_topic_id = (SELECT id FROM utbk_topics WHERE slug = 'dasar-penalaran-umum');
SET @ppu_topic_id = (SELECT id FROM utbk_topics WHERE slug = 'makna-kata-dan-konteks');
SET @pbm_topic_id = (SELECT id FROM utbk_topics WHERE slug = 'gagasan-kalimat-efektif');
SET @fungsi_topic_id = (SELECT id FROM utbk_topics WHERE slug = 'fungsi-dasar');
SET @lbi_topic_id = (SELECT id FROM utbk_topics WHERE slug = 'membaca-kritis-indonesia');
SET @lbe_topic_id = (SELECT id FROM utbk_topics WHERE slug = 'reading-inference-english');
SET @pm_topic_id = (SELECT id FROM utbk_topics WHERE slug = 'pemodelan-matematika');

-- PU: practice pool
INSERT INTO utbk_questions (
    topic_id, assessment_type, position, prompt, option_a, option_b, option_c, option_d,
    correct_option, explanation, difficulty
) VALUES
(@pu_topic_id, 'practice', 11, 'Semua mesin B diuji. Beberapa mesin B adalah panas saat diuji. Kesimpulan paling tepat adalah ...', 'Semua mesin panas adalah mesin B.', 'Ada mesin B yang diuji dan panas.', 'Tidak ada mesin panas yang diuji.', 'Tidak ada mesin B yang dingin.', 'B', 'Premis secara langsung menyatakan ada mesin B yang panas saat diuji.', 'mudah'),
(@pu_topic_id, 'practice', 12, 'Urutan 3, 7, 15, 31, ... memenuhi aturan ×2 + 1. Suku berikutnya adalah ...', '63', '62', '60', '61', 'A', '31 × 2 + 1 = 63.', 'sedang'),
(@pu_topic_id, 'practice', 13, 'Jika hujan deras, jalan ditutup. Jalan tidak ditutup. Simpulan paling kuat adalah ...', 'Tidak hujan deras.', 'Tidak ada jalan lain.', 'Hujan pasti ringan.', 'Jalan selalu aman.', 'A', 'Jika akibat tidak terjadi, penyebab bersyarat itu tidak terjadi.', 'sedang'),
(@pu_topic_id, 'practice', 14, 'Data 70, 75, 80, 85. Jika ditambah satu nilai, rata-rata menjadi 78. Nilai tambahan adalah ...', '80', '78', '76', '82', 'A', 'Jumlah lama 310; lima nilai harus berjumlah 390, jadi nilai tambahan 80.', 'sedang'),
(@pu_topic_id, 'practice', 15, 'A lebih tua dari B, B lebih muda dari C, dan C lebih tua dari A. Urutan termuda sampai tertua adalah ...', 'B-A-C', 'C-A-B', 'A-B-C', 'B-C-A', 'A', 'B lebih muda dari A dan A lebih muda dari C.', 'menantang'),
(@pu_topic_id, 'practice', 16, 'Dari 8 peserta dipilih ketua dan wakil. Banyak susunan adalah ...', '56', '64', '28', '16', 'A', 'Urutan penting: 8 × 7 = 56.', 'sedang'),
(@pu_topic_id, 'practice', 17, 'Suatu harga Rp40.000 naik 20 persen menjadi ...', 'Rp48.000', 'Rp46.000', 'Rp50.000', 'Rp44.000', 'A', 'Kenaikan 20 persen adalah Rp8.000, sehingga harga menjadi Rp48.000.', 'mudah'),
(@pu_topic_id, 'practice', 18, 'Jika semua peserta membawa kartu dan Rani peserta, maka ...', 'Rani membawa kartu.', 'Rani tidak membawa kartu.', 'Ada kartu tanpa peserta.', 'Semua orang peserta.', 'A', 'Rani memenuhi syarat keanggotaan ''peserta'', sehingga membawa kartu.', 'mudah'),
(@pu_topic_id, 'practice', 19, 'Harga tiga buku Rp45.000. Lima buku dengan harga sama berharga ...', 'Rp75.000', 'Rp70.000', 'Rp80.000', 'Rp65.000', 'A', 'Satu buku Rp15.000; lima buku Rp75.000.', 'mudah'),
(@pu_topic_id, 'practice', 20, 'Empat orang duduk melingkar dengan rotasi dianggap sama. Banyak susunan adalah ...', '6', '24', '12', '8', 'A', 'Susunan melingkar 4 orang adalah (4-1)! = 3! = 6.', 'menantang')
ON DUPLICATE KEY UPDATE
    prompt = VALUES(prompt),
    option_a = VALUES(option_a),
    option_b = VALUES(option_b),
    option_c = VALUES(option_c),
    option_d = VALUES(option_d),
    correct_option = VALUES(correct_option),
    explanation = VALUES(explanation),
    difficulty = VALUES(difficulty);

-- PPU: practice pool
INSERT INTO utbk_questions (
    topic_id, assessment_type, position, prompt, option_a, option_b, option_c, option_d,
    correct_option, explanation, difficulty
) VALUES
(@ppu_topic_id, 'practice', 11, 'Dalam kalimat ''Ia bersikap arif dalam menanggapi kritik,'' kata arif bermakna ...', 'Bijaksana', 'Cepat marah', 'Canggung', 'Penuh keraguan', 'A', 'Konteks menanggapi kritik membutuhkan makna berhikmat dan bijaksana.', 'mudah'),
(@ppu_topic_id, 'practice', 12, 'Kata ''signifikan'' paling dekat maknanya dengan ...', 'Berarti', 'Sementara', 'Misterius', 'Biasa', 'A', 'Signifikan berarti penting atau memberi arti nyata.', 'mudah'),
(@ppu_topic_id, 'practice', 13, 'Ungkapan ''kebijakan itu menuai kritik tajam'' berarti kebijakan itu ...', 'Mendapat kritik tajam', 'Ditarik kembali', 'Membantu semua pihak', 'Terbit sebagai peraturan', 'A', 'Secara kiasan, menuai berarti menerima atau memperoleh tanggapan.', 'sedang'),
(@ppu_topic_id, 'practice', 14, 'Pasangan kata yang berlawanan makna adalah ...', 'Komprehensif—luas', 'Redundan—berlebihan', 'Elastis—lentur', 'Inklusif—eksklusif', 'D', 'Inklusif memasukkan, sedangkan eksklusif mengecualikan.', 'sedang'),
(@ppu_topic_id, 'practice', 15, 'Dalam ''warga memakai air hujan untuk menyiram tanaman,'' kata memakai berarti ...', 'Menggunakan', 'Mengeluarkan', 'Menjual', 'Menyimpan', 'A', 'Dalam konteks itu memakai berarti memanfaatkan air hujan.', 'mudah'),
(@ppu_topic_id, 'practice', 16, 'Sinonim paling tepat untuk ''adaptasi'' adalah ...', 'Peniruan', 'Penyesuaian', 'Pemutusan', 'Penolakan', 'B', 'Adaptasi adalah proses menyesuaikan diri atau menyesuaikan sesuatu.', 'mudah'),
(@ppu_topic_id, 'practice', 17, 'Kalimat ''Ia rendah hati meski ...'' dilengkapi frasa paling tepat ...', 'mencapai prestasi tertinggi', 'mendapat banyak teguran', 'menjadi bahan candaan', 'tidak diundang', 'A', 'Prestasi tinggi menjadi kontras yang menguatkan sikap rendah hati.', 'sedang'),
(@ppu_topic_id, 'practice', 18, 'Makna ''akumulasi'' dalam ''akumulasi biaya operasional'' adalah ...', 'Penghapusan', 'Penimbunan bertahap', 'Pemisahan', 'Pengurangan', 'B', 'Akumulasi adalah penambahan atau penumpukan secara bertahap.', 'mudah'),
(@ppu_topic_id, 'practice', 19, 'Frasa ''mata rantai pasokan'' merujuk pada ...', 'Rangkaian proses distribusi', 'Jarak antar gudang', 'Peta wilayah', 'Jumlah pelanggan', 'A', 'Frasa itu menggambarkan unsur yang saling terkait dalam proses pasokan.', 'sedang'),
(@ppu_topic_id, 'practice', 20, 'Kata ''substansial'' paling tepat menggambarkan ...', 'Perubahan sangat kecil', 'Perubahan besar dan berarti', 'Perubahan sementara', 'Perubahan acak', 'B', 'Substansial berarti menyangkut bagian penting atau cukup besar.', 'sedang')
ON DUPLICATE KEY UPDATE
    prompt = VALUES(prompt),
    option_a = VALUES(option_a),
    option_b = VALUES(option_b),
    option_c = VALUES(option_c),
    option_d = VALUES(option_d),
    correct_option = VALUES(correct_option),
    explanation = VALUES(explanation),
    difficulty = VALUES(difficulty);

-- PBM: practice pool
INSERT INTO utbk_questions (
    topic_id, assessment_type, position, prompt, option_a, option_b, option_c, option_d,
    correct_option, explanation, difficulty
) VALUES
(@pbm_topic_id, 'practice', 11, 'Pelengkap kalimat efektif yang paling tepat adalah: ''Penggunaan jadwal belajar yang teratur dapat ...''', 'meningkatkan konsistensi belajar', 'meningkatkan belajar konsisten', 'menjadikan belajar konsistensi', 'konsistensi yang belajar meningkat', 'A', 'Predikat meningkatkan berpasangan tepat dengan objek konsistensi belajar.', 'mudah'),
(@pbm_topic_id, 'practice', 12, 'Kata depan yang tepat melengkapi ''dipresentasikan ... seminar nasional'' adalah ...', 'di', 'ke', 'pada', 'dari', 'C', 'Untuk menyatakan acara, pilihan baku adalah ''pada seminar nasional''.', 'mudah'),
(@pbm_topic_id, 'practice', 13, 'Kalimat ''Para siswa-siswa menghadapi ujian'' seharusnya menjadi ...', 'Para siswa menghadapi ujian.', 'Para siswa-siswa siswa.', 'Siswa para menghadapi ujian.', 'Semua para siswa.', 'A', 'Para sudah menyatakan jamak, sehingga bentuk ulang tidak diperlukan.', 'mudah'),
(@pbm_topic_id, 'practice', 14, 'Urutan prosedur menanam yang tepat adalah: (1) Tanam bibit. (2) Siapkan media. (3) Siram rutin. (4) Isi pot.', '2-4-1-3', '1-2-3-4', '4-2-1-3', '3-1-2-4', 'A', 'Urutan logis: siapkan media, isi pot, tanam, lalu siram.', 'sedang'),
(@pbm_topic_id, 'practice', 15, 'Kalimat paling koheren adalah ...', 'Dia belajar keras; karenanya, nilainya meningkat.', 'Dia belajar keras, karenanya nilainya.', 'Karena dia belajar, hasil meningkat dia.', 'Nilainya meningkat dia belajar keras.', 'A', 'Kalimat A memiliki subjek, predikat, dan hubungan sebab-akibat yang jelas.', 'sedang'),
(@pbm_topic_id, 'practice', 16, 'Gagasan utama: warga mengolah sampah organik menjadi pupuk untuk kebun bersama. Kesimpulannya ...', 'Pengelolaan sampah mendukung pertanian warga.', 'Pupuk tidak perlu digunakan.', 'Sampah organik harus dibakar.', 'Kebun hanya milik petani.', 'A', 'Sampah diolah menjadi pupuk yang digunakan pada kebun, sehingga mendukung pertanian warga.', 'mudah'),
(@pbm_topic_id, 'practice', 17, 'Kalimat dengan ejaan tepat adalah ...', 'Kegiatan berlangsung pukul 08.00 sampai 10.00.', 'Kegiatan berlangsung jam 08.00 sampai dengan 10.00.', 'Kegiatan berlangsung pukul 8.00—10.00.', 'Kegiatan berlangsung pukul 08.00 hingga 10:00.', 'A', 'Penulisan pukul, angka waktu, dan rentang waktu pada pilihan A baku.', 'sedang'),
(@pbm_topic_id, 'practice', 18, 'Pengulangan ide diperbaiki dari ''Taman itu indah. Taman itu memiliki banyak pohon.'' menjadi ...', 'Taman itu indah karena memiliki banyak pohon.', 'Taman indah taman pohon.', 'Taman memiliki pohon yang indah taman.', 'Karena indah, pohon itu menjadi taman.', 'A', 'Pilihan A menggabungkan ide tanpa pengulangan subjek yang mubazir.', 'sedang'),
(@pbm_topic_id, 'practice', 19, 'Konjungsi tepat untuk ''Dana terbatas, ... proyek tetap dikerjakan bertahap'' adalah ...', 'tetapi', 'sebab', 'agar', 'sehingga', 'A', 'Tetapi menghubungkan keterbatasan dana dengan pelaksanaan yang tetap dilakukan.', 'mudah'),
(@pbm_topic_id, 'practice', 20, 'Pilih kalimat paling baku:', 'Ia memperbaiki sepeda yang rusak itu.', 'Ia memperbaiki sepeda itu yang rusak.', 'Sepeda rusak itu ia perbaiki sudah.', 'Perbaikan sepeda yang ia sudah rusak.', 'A', 'Susunan subjek-predikat-objek pada pilihan A jelas dan baku.', 'mudah')
ON DUPLICATE KEY UPDATE
    prompt = VALUES(prompt),
    option_a = VALUES(option_a),
    option_b = VALUES(option_b),
    option_c = VALUES(option_c),
    option_d = VALUES(option_d),
    correct_option = VALUES(correct_option),
    explanation = VALUES(explanation),
    difficulty = VALUES(difficulty);

-- PK: practice pool
INSERT INTO utbk_questions (
    topic_id, assessment_type, position, prompt, option_a, option_b, option_c, option_d,
    correct_option, explanation, difficulty
) VALUES
(@fungsi_topic_id, 'practice', 11, 'Jika f(x)=3x-4, nilai x yang memenuhi f(x)=14 adalah ...', '6', '5', '4', '7', 'A', '3x-4=14, maka 3x=18 dan x=6.', 'mudah'),
(@fungsi_topic_id, 'practice', 12, 'Grafik y=2x+3 memotong sumbu-y di ...', '(0,3)', '(3,0)', '(0,-3)', '(-3,0)', 'A', 'Pada sumbu-y, x=0, sehingga y=3.', 'mudah'),
(@fungsi_topic_id, 'practice', 13, 'Domain fungsi y=√(x-4) adalah ...', 'x≥4', 'x≤4', 'x≥-4', 'x>0', 'A', 'Isi akar tidak boleh negatif, sehingga x-4≥0 dan x≥4.', 'sedang'),
(@fungsi_topic_id, 'practice', 14, 'Jika f(x)=x+2 dan g(x)=x², maka (g∘f)(3)=...', '25', '16', '10', '36', 'A', 'f(3)=5, lalu g(5)=25.', 'sedang'),
(@fungsi_topic_id, 'practice', 15, 'Puncak fungsi f(x)=x²-6x+8 adalah ...', '(3,-1)', '(3,1)', '(-3,-1)', '(6,8)', 'A', 'Absis puncak adalah 6/2=3 dan ordinatnya adalah -1.', 'menantang'),
(@fungsi_topic_id, 'practice', 16, 'Fungsi f(x)=5 merupakan fungsi ...', 'Konstan', 'Linear naik', 'Linear turun', 'Kuadrat', 'A', 'Untuk setiap input, output selalu 5.', 'mudah'),
(@fungsi_topic_id, 'practice', 17, 'Jika f(x)=2x+1 dan g(x)=x-2, maka (f∘g)(5)=...', '7', '5', '9', '11', 'A', 'g(5)=3 dan f(3)=7.', 'sedang'),
(@fungsi_topic_id, 'practice', 18, 'Himpunan titik (1,2),(2,4),(3,6) mengikuti fungsi ...', 'y=2x', 'y=x+1', 'y=x²', 'y=3x-1', 'A', 'Setiap nilai y tepat dua kali nilai x.', 'mudah'),
(@fungsi_topic_id, 'practice', 19, 'Jika f(x)=x-5, maka f(f(8)) adalah ...', '-2', '3', '5', '8', 'A', 'f(8)=3, lalu f(3)=-2.', 'sedang'),
(@fungsi_topic_id, 'practice', 20, 'Domain f(x)=1/(x²-9) adalah ...', 'x≠±3', 'x≥3', 'Semua bilangan positif', 'x≠0', 'A', 'Penyebut nol ketika x=3 atau x=-3.', 'sedang')
ON DUPLICATE KEY UPDATE
    prompt = VALUES(prompt),
    option_a = VALUES(option_a),
    option_b = VALUES(option_b),
    option_c = VALUES(option_c),
    option_d = VALUES(option_d),
    correct_option = VALUES(correct_option),
    explanation = VALUES(explanation),
    difficulty = VALUES(difficulty);

-- LBI: practice pool
INSERT INTO utbk_questions (
    topic_id, assessment_type, position, prompt, option_a, option_b, option_c, option_d,
    correct_option, explanation, difficulty
) VALUES
(@lbi_topic_id, 'practice', 11, 'Teks: kota menyimpan hujan pada kolam retensi agar limpasan berkurang. Kesimpulan didukung teks adalah ...', 'Kolam menampung sebagian limpasan air.', 'Kolam menghapus banjir selamanya.', 'Kolam hanya berguna saat kemarau.', 'Kolam mengurangi curah hujan.', 'A', 'Teks menyatakan kolam menahan sebagian limpasan saat hujan.', 'mudah'),
(@lbi_topic_id, 'practice', 12, 'Kalimat ''Program itu gagal bukan karena kurang dana, melainkan karena perencanaan berubah'' menekankan ...', 'Kekurangan dana', 'Perubahan perencanaan', 'Keberhasilan program', 'Ketiadaan data', 'B', 'Frasa bukan...melainkan... menegaskan perencanaan sebagai penyebab.', 'sedang'),
(@lbi_topic_id, 'practice', 13, 'Bacaan menyebutkan korelasi, bukan sebab-akibat. Kesimpulan tepat adalah ...', 'Dua hal berubah bersama tanpa bukti sebab langsung', 'Satu hal pasti menyebabkan yang lain', 'Tidak ada hubungan sama sekali', 'Hubungannya selalu negatif', 'A', 'Korelasi hanya menunjukkan keterkaitan statistik, bukan sebab tunggal.', 'mudah'),
(@lbi_topic_id, 'practice', 14, 'Teks menyajikan kenaikan sampah tanpa data awal. Penilaian paling tepat adalah ...', 'Informasi kurang untuk menghitung besarnya perubahan', 'Pasti kenaikan dua kali lipat', 'Tidak ada sampah awal', 'Data awal tidak penting', 'A', 'Tanpa nilai awal, besarnya kenaikan mutlak atau relatif tidak dapat dihitung.', 'sedang'),
(@lbi_topic_id, 'practice', 15, 'Teks membandingkan dua program dalam kondisi serupa. Pernyataan paling mungkin adalah ...', 'Keduanya diuji dengan indikator setara', 'Kedua program tidak mempunyai tujuan', 'Data dipilih sepihak', 'Biaya dibuang', 'A', 'Perbandingan adil menggunakan kondisi dan indikator yang setara.', 'menantang'),
(@lbi_topic_id, 'practice', 16, 'Kata ''meski'' pada kalimat kontras memperkenalkan ...', 'Pernyataan berlawanan dengan klausa utama', 'Rangkaian sebab', 'Tujuan tindakan', 'Urutan waktu', 'A', 'Meski menandai konsesi atau kontras.', 'mudah'),
(@lbi_topic_id, 'practice', 17, 'Teks menyarankan kebiasaan membaca. Bukti paling kuat adalah ...', 'Uji menunjukkan peningkatan pemahaman', 'Penulis suka membaca', 'Buku berwarna menarik', 'Gedung perpustakaan besar', 'A', 'Hasil uji secara langsung mengukur dampak kebiasaan membaca.', 'sedang'),
(@lbi_topic_id, 'practice', 18, 'Judul paling sesuai untuk teks dampak mikroplastik pada ekosistem perairan adalah ...', 'Dampak Mikroplastik pada Ekosistem Perairan', 'Cara Memasak Ikan', 'Sejarah Pelabuhan', 'Harga Bahan Bakar', 'A', 'Judul tersebut mencerminkan pusat pembahasan teks.', 'mudah'),
(@lbi_topic_id, 'practice', 19, 'Penulis menyebut satu kota yang berhasil tanpa perbandingan. Pembaca sebaiknya ...', 'Tidak langsung menggeneralisasi ke semua kota', 'Memastikan semua kota berhasil', 'Mengabaikan kasus kota', 'Menolak semua data kota', 'A', 'Satu contoh tidak cukup untuk membuktikan klaim umum.', 'sedang'),
(@lbi_topic_id, 'practice', 20, 'Grafik memiliki statistik tetapi skalanya tidak jelas. Pembaca sebaiknya ...', 'Memeriksa satuan dan skala sebelum menyimpulkan', 'Menganggap tinggi batang sebagai nilai pasti', 'Mengabaikan judul', 'Mengubah data sendiri', 'A', 'Satuan dan skala menentukan makna nilai pada grafik.', 'menantang')
ON DUPLICATE KEY UPDATE
    prompt = VALUES(prompt),
    option_a = VALUES(option_a),
    option_b = VALUES(option_b),
    option_c = VALUES(option_c),
    option_d = VALUES(option_d),
    correct_option = VALUES(correct_option),
    explanation = VALUES(explanation),
    difficulty = VALUES(difficulty);

-- LBE: practice pool
INSERT INTO utbk_questions (
    topic_id, assessment_type, position, prompt, option_a, option_b, option_c, option_d,
    correct_option, explanation, difficulty
) VALUES
(@lbe_topic_id, 'practice', 11, 'The author says, ''The device is efficient, yet expensive.'' This means ...', 'Efficiency does not eliminate the high cost', 'The device is inefficient', 'It has no cost', 'Expense makes it inefficient', 'A', 'Yet contrasts efficiency with expense, but both statements can be true.', 'mudah'),
(@lbe_topic_id, 'practice', 12, '''The bridge reduced travel time for commuters.'' The likely beneficiaries are ...', 'People making regular journeys', 'Bridge builders only', 'Local birds', 'Weather stations', 'A', 'Commuters are people traveling regularly, often to work or school.', 'sedang'),
(@lbe_topic_id, 'practice', 13, 'A study found an association between screen use and fatigue. Safest conclusion: ...', 'The two are associated, not necessarily causally linked', 'Screens certainly cause fatigue', 'Fatigue prevents screens', 'There is no relationship', 'A', 'Association alone does not establish causation.', 'sedang'),
(@lbe_topic_id, 'practice', 14, 'The word ''scarce'' in ''water became scarce'' most nearly means ...', 'Available in small supply', 'Completely fresh', 'Very expensive', 'Unexpectedly abundant', 'A', 'Scarce means insufficient or hard to obtain.', 'mudah'),
(@lbe_topic_id, 'practice', 15, 'A paragraph uses one successful case to prove every school benefits. A critical reader should ...', 'Ask for broader representative evidence', 'Accept it immediately', 'Reject all evidence', 'Assume identical data', 'A', 'One case cannot support a general claim about every school.', 'sedang'),
(@lbe_topic_id, 'practice', 16, 'The phrase ''on the other hand'' signals ...', 'A contrast', 'A sequence', 'A definition', 'A repetition', 'A', 'The phrase introduces an opposing or contrasting point.', 'mudah'),
(@lbe_topic_id, 'practice', 17, 'A graph rises steeply after 2020. This suggests ...', 'An increase occurred after 2020', 'No change occurred', 'A decline began before 2020', 'Values were constant', 'A', 'An upward steep line indicates rapid increase in that period.', 'sedang'),
(@lbe_topic_id, 'practice', 18, 'The sentence ''Its success depends on cooperation'' implies ...', 'Cooperation is necessary', 'Cooperation is harmful', 'Success is impossible', 'Cooperation is optional', 'A', 'Depends on means cooperation is required.', 'mudah'),
(@lbe_topic_id, 'practice', 19, 'The author calls an argument ''premature.'' It was probably made ...', 'Before enough evidence was available', 'After all evidence was confirmed', 'By many experts', 'At the perfect time', 'A', 'Premature means too early, especially before adequate evidence.', 'sedang'),
(@lbe_topic_id, 'practice', 20, 'Which title fits a passage comparing urban and rural diets?', 'How Diets Differ Across Urban and Rural Areas', 'A History of Farming Tools', 'Why Cars Use Fuel', 'The Anatomy of a Flower', 'A', 'It directly identifies the urban-rural comparison.', 'mudah')
ON DUPLICATE KEY UPDATE
    prompt = VALUES(prompt),
    option_a = VALUES(option_a),
    option_b = VALUES(option_b),
    option_c = VALUES(option_c),
    option_d = VALUES(option_d),
    correct_option = VALUES(correct_option),
    explanation = VALUES(explanation),
    difficulty = VALUES(difficulty);

-- PM: practice pool
INSERT INTO utbk_questions (
    topic_id, assessment_type, position, prompt, option_a, option_b, option_c, option_d,
    correct_option, explanation, difficulty
) VALUES
(@pm_topic_id, 'practice', 11, 'Harga Rp20.000 naik menjadi Rp25.000. Persentase kenaikan adalah ...', '25 persen', '20 persen', '30 persen', '22,5 persen', 'A', 'Kenaikan Rp5.000 dibagi Rp20.000 sama dengan 25 persen.', 'mudah'),
(@pm_topic_id, 'practice', 12, 'Persegi panjang berukuran 8 m × 5 m memiliki luas ...', '40 m²', '26 m²', '13 m²', '80 m²', 'A', 'Luas = 8 × 5 = 40 m².', 'mudah'),
(@pm_topic_id, 'practice', 13, 'Dua pekerja membuat 10 paket per jam. Waktu membuat 50 paket adalah ...', '5 jam', '10 jam', '2 jam', '25 jam', 'A', 'Laju gabungan 10 paket/jam; 50/10=5 jam.', 'sedang'),
(@pm_topic_id, 'practice', 14, 'Kolam berkapasitas 600 liter diisi pompa 40 liter/menit. Waktu pengisian adalah ...', '15 menit', '14 menit', '20 menit', '12 menit', 'A', '600 dibagi 40 = 15 menit.', 'mudah'),
(@pm_topic_id, 'practice', 15, 'Rata-rata 4, 6, 8, 10 adalah ...', '7', '8', '6', '9', 'A', 'Jumlah 28 dibagi 4 sama dengan 7.', 'mudah'),
(@pm_topic_id, 'practice', 16, 'Skala peta 1:200.000; jarak pada peta 4 cm mewakili ...', '8 km', '80 km', '800 m', '2 km', 'A', '4 × 200.000 cm = 800.000 cm = 8 km.', 'sedang'),
(@pm_topic_id, 'practice', 17, 'Peluang dadu bernomor 1–6 menghasilkan bilangan prima adalah ...', '3/6', '2/6', '4/6', '1/6', 'A', 'Bilangan prima adalah 2, 3, dan 5; ada 3 dari 6 kemungkinan.', 'mudah'),
(@pm_topic_id, 'practice', 18, 'Segitiga bersudut 50° dan 60°. Sudut ketiga adalah ...', '70°', '80°', '90°', '60°', 'A', '180°-50°-60°=70°.', 'mudah'),
(@pm_topic_id, 'practice', 19, 'Mobil menempuh 120 km dalam 2 jam. Kecepatan rata-rata adalah ...', '60 km/jam', '240 km/jam', '30 km/jam', '80 km/jam', 'A', 'Kecepatan = 120/2 = 60 km/jam.', 'mudah'),
(@pm_topic_id, 'practice', 20, 'Model y=3x+10. Kenaikan y untuk setiap kenaikan satu pada x adalah ...', '3', '10', '13', '30', 'A', 'Koefisien x, yaitu 3, merupakan laju perubahan y.', 'sedang')
ON DUPLICATE KEY UPDATE
    prompt = VALUES(prompt),
    option_a = VALUES(option_a),
    option_b = VALUES(option_b),
    option_c = VALUES(option_c),
    option_d = VALUES(option_d),
    correct_option = VALUES(correct_option),
    explanation = VALUES(explanation),
    difficulty = VALUES(difficulty);

-- PU: tryout pool
INSERT INTO utbk_questions (
    topic_id, assessment_type, position, prompt, option_a, option_b, option_c, option_d,
    correct_option, explanation, difficulty
) VALUES
(@pu_topic_id, 'tryout', 1, 'Urutan 2, 5, 10, 17, ... menambah berturut-turut 3, 5, 7. Suku berikutnya adalah ...', '26', '24', '27', '25', 'A', 'Selisih berikutnya adalah 9, sehingga 17 + 9 = 26.', 'sedang'),
(@pu_topic_id, 'tryout', 2, 'Semua anggota tim L dilatih. 5 orang adalah anggota tim L. Kesimpulan yang pasti adalah ...', 'Semua orang di organisasi dilatih.', 'Semua 5 orang itu dilatih.', '5 orang itu bukan anggota.', '5 orang belum tentu dilatih.', 'B', 'Anggota tim L yang disebutkan memenuhi sifat seluruh anggota tim.', 'mudah'),
(@pu_topic_id, 'tryout', 3, 'Tiga jenis rapat membutuhkan 2, 3, dan 6 ruangan. Ada 2 pilihan waktu untuk tiap jenis. Banyak pasangan jenis-waktu adalah ...', '5', '12', '6', '18', 'C', 'Ada 3 jenis rapat dan 2 waktu, sehingga 3 × 2 = 6 pasangan.', 'sedang'),
(@pu_topic_id, 'tryout', 4, 'Dari 7 kandidat dipilih ketua dan sekretaris. Urutan jabatan penting. Banyak susunan adalah ...', '7', '49', '13', '42', 'D', 'Ketua dapat dipilih 7 cara dan sekretaris 6 cara, sehingga 42 susunan.', 'sedang'),
(@pu_topic_id, 'tryout', 5, 'Sebuah nilai 80 turun 10 persen menjadi ...', '72', '80', '64', '88', 'A', 'Pengurangan adalah 10 persen dari 80, yaitu 8, sehingga hasilnya 72.', 'sedang'),
(@pu_topic_id, 'tryout', 6, 'A lebih ringan dari B, C sama beratnya dengan B, dan D lebih berat dari C. Urutan dari teringan adalah ...', 'D, lalu B dan C setara, lalu A', 'A, lalu B dan C setara, lalu D', 'B, lalu A dan C setara, lalu D', 'C, lalu D dan A setara, lalu B', 'B', 'A lebih ringan daripada B dan C; B dan C setara; D lebih berat daripada keduanya.', 'menantang'),
(@pu_topic_id, 'tryout', 7, 'Jika lampu peringatan menyala, mesin dihentikan. Mesin tidak dihentikan. Simpulan paling tepat adalah ...', 'Lampu peringatan pasti menyala.', 'Mesin rusak.', 'Lampu peringatan tidak menyala.', 'Semua mesin berhenti.', 'C', 'Akibat tidak terjadi, sehingga penyebab bersyarat juga tidak terjadi.', 'sedang'),
(@pu_topic_id, 'tryout', 8, 'Rata-rata dari 3 dan 7 adalah ...', '10', '3', '7', '5', 'D', 'Rata-rata dua bilangan adalah (3+7)/2=5.', 'mudah'),
(@pu_topic_id, 'tryout', 9, 'Satu barisan memiliki pola 3, 6, 12, 24. Suku kelima adalah ...', '48', '36', '30', '42', 'A', 'Setiap suku dikalikan 2, sehingga suku kelima 24 × 2 = 48.', 'mudah'),
(@pu_topic_id, 'tryout', 10, 'Rapat dimulai pukul 09.00 hanya jika ketua hadir. Rapat dimulai pukul 09.00. Kesimpulan yang pasti adalah ...', 'Sekretaris tidak hadir.', 'Ketua hadir.', 'Semua peserta sudah datang.', 'Rapat berlangsung tepat satu jam.', 'B', 'Pernyataan “hanya jika” menjadikan kehadiran ketua syarat perlu dimulainya rapat pada waktu itu.', 'sedang'),
(@pu_topic_id, 'tryout', 11, 'Semua anggota tim L dilatih. 6 orang adalah anggota tim L. Kesimpulan yang pasti adalah ...', '6 orang itu bukan anggota.', 'Semua orang di organisasi dilatih.', 'Semua 6 orang itu dilatih.', '6 orang belum tentu dilatih.', 'C', 'Anggota tim L yang disebutkan memenuhi sifat seluruh anggota tim.', 'mudah'),
(@pu_topic_id, 'tryout', 12, 'Tiga jenis rapat membutuhkan 2, 3, dan 7 ruangan. Ada 2 pilihan waktu untuk tiap jenis. Banyak pasangan jenis-waktu adalah ...', '21', '14', '5', '6', 'D', 'Ada 3 jenis rapat dan 2 waktu, sehingga 3 × 2 = 6 pasangan.', 'sedang'),
(@pu_topic_id, 'tryout', 13, 'Dari 8 kandidat dipilih ketua dan sekretaris. Urutan jabatan penting. Banyak susunan adalah ...', '56', '64', '15', '8', 'A', 'Ketua dapat dipilih 8 cara dan sekretaris 7 cara, sehingga 56 susunan.', 'sedang'),
(@pu_topic_id, 'tryout', 14, 'Sebuah nilai 90 turun 10 persen menjadi ...', '90', '81', '72', '99', 'B', 'Pengurangan adalah 10 persen dari 90, yaitu 9, sehingga hasilnya 81.', 'sedang'),
(@pu_topic_id, 'tryout', 15, 'Semua arsip digital diberi nomor. Sebagian dokumen kantor adalah arsip digital. Simpulan yang tepat adalah ...', 'Tidak ada dokumen kantor yang bernomor.', 'Semua dokumen kantor adalah arsip digital.', 'Sebagian dokumen kantor diberi nomor.', 'Semua arsip digital merupakan dokumen kantor.', 'C', 'Dokumen kantor yang termasuk arsip digital mengikuti aturan penomoran.', 'mudah'),
(@pu_topic_id, 'tryout', 16, 'Urutan 4, 9, 16, 25, ... mengikuti pola bilangan kuadrat. Suku berikutnya adalah ...', '49', '30', '35', '36', 'D', 'Urutannya adalah 2², 3², 4², 5², sehingga suku berikutnya 6² = 36.', 'mudah'),
(@pu_topic_id, 'tryout', 17, 'Rata-rata dari 4 dan 8 adalah ...', '6', '4', '8', '12', 'A', 'Rata-rata dua bilangan adalah (4+8)/2=6.', 'mudah'),
(@pu_topic_id, 'tryout', 18, 'Harga sebuah tas setelah diskon 20% adalah Rp240.000. Harga sebelum diskon ialah ...', 'Rp288.000', 'Rp300.000', 'Rp280.000', 'Rp320.000', 'B', 'Rp240.000 merupakan 80% harga awal; 240.000 ÷ 0,8 = 300.000.', 'sedang'),
(@pu_topic_id, 'tryout', 19, 'Rata-rata lima nilai adalah 72. Empat nilai pertama berjumlah 280. Nilai kelima adalah ...', '76', '72', '80', '92', 'C', 'Jumlah lima nilai ialah 5 × 72 = 360; nilai terakhir 360 − 280 = 80.', 'sedang'),
(@pu_topic_id, 'tryout', 20, 'Semua anggota tim L dilatih. 7 orang adalah anggota tim L. Kesimpulan yang pasti adalah ...', '7 orang belum tentu dilatih.', 'Semua orang di organisasi dilatih.', '7 orang itu bukan anggota.', 'Semua 7 orang itu dilatih.', 'D', 'Anggota tim L yang disebutkan memenuhi sifat seluruh anggota tim.', 'mudah'),
(@pu_topic_id, 'tryout', 21, 'Tiga jenis rapat membutuhkan 2, 3, dan 8 ruangan. Ada 2 pilihan waktu untuk tiap jenis. Banyak pasangan jenis-waktu adalah ...', '6', '16', '5', '24', 'A', 'Ada 3 jenis rapat dan 2 waktu, sehingga 3 × 2 = 6 pasangan.', 'sedang'),
(@pu_topic_id, 'tryout', 22, 'Dari 9 kandidat dipilih ketua dan sekretaris. Urutan jabatan penting. Banyak susunan adalah ...', '81', '72', '17', '9', 'B', 'Ketua dapat dipilih 9 cara dan sekretaris 8 cara, sehingga 72 susunan.', 'sedang'),
(@pu_topic_id, 'tryout', 23, 'Sebuah nilai 100 turun 10 persen menjadi ...', '80', '100', '90', '110', 'C', 'Pengurangan adalah 10 persen dari 100, yaitu 10, sehingga hasilnya 90.', 'sedang'),
(@pu_topic_id, 'tryout', 24, 'Perbandingan tepung dan gula dalam resep adalah 5:2. Jika tepung yang dipakai 750 gram, gula yang diperlukan ialah ...', '500 gram', '250 gram', '350 gram', '300 gram', 'D', 'Setiap satu bagian bernilai 750 ÷ 5 = 150 gram; dua bagian gula berjumlah 300 gram.', 'sedang'),
(@pu_topic_id, 'tryout', 25, 'Dalam antrean, Raka berada di depan Sari. Tono berada di belakang Sari, tetapi di depan Wulan. Siapa yang paling belakang di antara mereka?', 'Wulan', 'Raka', 'Sari', 'Tono', 'A', 'Urutan dari depan adalah Raka, Sari, Tono, lalu Wulan.', 'mudah'),
(@pu_topic_id, 'tryout', 26, 'Rata-rata dari 5 dan 9 adalah ...', '5', '7', '9', '14', 'B', 'Rata-rata dua bilangan adalah (5+9)/2=7.', 'mudah'),
(@pu_topic_id, 'tryout', 27, 'Semua peserta lokakarya menerima sertifikat. Tidak seorang pun yang menerima sertifikat absen. Simpulan yang pasti adalah ...', 'Tidak ada peserta yang menerima sertifikat.', 'Semua yang hadir mengikuti lokakarya.', 'Semua peserta lokakarya hadir.', 'Sebagian peserta lokakarya absen.', 'C', 'Peserta menerima sertifikat dan penerima sertifikat tidak absen, sehingga semua peserta hadir.', 'sedang'),
(@pu_topic_id, 'tryout', 28, 'Dari 6 buku berbeda, dua buku akan dipilih untuk dibawa. Banyak pasangan buku yang mungkin adalah ...', '36', '12', '30', '15', 'D', 'Urutan pemilihan tidak penting, jadi banyak pasangan ialah 6 × 5 ÷ 2 = 15.', 'sedang'),
(@pu_topic_id, 'tryout', 29, 'Semua anggota tim L dilatih. 8 orang adalah anggota tim L. Kesimpulan yang pasti adalah ...', 'Semua 8 orang itu dilatih.', 'Semua orang di organisasi dilatih.', '8 orang itu bukan anggota.', '8 orang belum tentu dilatih.', 'A', 'Anggota tim L yang disebutkan memenuhi sifat seluruh anggota tim.', 'mudah'),
(@pu_topic_id, 'tryout', 30, 'Tiga jenis rapat membutuhkan 2, 3, dan 9 ruangan. Ada 2 pilihan waktu untuk tiap jenis. Banyak pasangan jenis-waktu adalah ...', '18', '6', '5', '27', 'B', 'Ada 3 jenis rapat dan 2 waktu, sehingga 3 × 2 = 6 pasangan.', 'sedang'),
(@pu_topic_id, 'tryout', 31, 'Dari 10 kandidat dipilih ketua dan sekretaris. Urutan jabatan penting. Banyak susunan adalah ...', '19', '100', '90', '10', 'C', 'Ketua dapat dipilih 10 cara dan sekretaris 9 cara, sehingga 90 susunan.', 'sedang'),
(@pu_topic_id, 'tryout', 32, 'Sebuah nilai 30 turun 10 persen menjadi ...', '33', '30', '24', '27', 'D', 'Pengurangan adalah 10 persen dari 30, yaitu 3, sehingga hasilnya 27.', 'sedang'),
(@pu_topic_id, 'tryout', 33, 'Sebuah kode terdiri atas satu huruf dari A, B, C dan satu angka dari 1 sampai 4. Banyak kode berbeda adalah ...', '12', '7', '9', '16', 'A', 'Setiap tiga pilihan huruf dapat dipasangkan dengan empat angka: 3 × 4 = 12.', 'mudah'),
(@pu_topic_id, 'tryout', 34, 'Sebanyak 15% dari 240 peserta memilih kelas pagi. Jumlah peserta kelas pagi adalah ...', '24', '36', '30', '40', 'B', '0,15 × 240 = 36 peserta.', 'mudah'),
(@pu_topic_id, 'tryout', 35, 'Rata-rata dari 6 dan 10 adalah ...', '10', '6', '8', '16', 'C', 'Rata-rata dua bilangan adalah (6+10)/2=8.', 'mudah'),
(@pu_topic_id, 'tryout', 36, 'Pola bilangan 1, 4, 10, 19, ... bertambah 3, 6, 9. Bilangan berikutnya adalah ...', '34', '28', '30', '31', 'D', 'Selisih berikutnya 12, sehingga 19 + 12 = 31.', 'sedang'),
(@pu_topic_id, 'tryout', 37, 'Tiga kotak berlabel merah, biru, dan hijau. Tepat satu label benar; kotak merah berisi kelereng. Pernyataan “kotak merah berisi kelereng” adalah ...', 'Benar.', 'Salah.', 'Tidak dapat dipastikan.', 'Benar hanya jika kotak biru kosong.', 'A', 'Informasi menyatakan isi kotak merah secara langsung; syarat satu label benar tidak mengubahnya.', 'sedang'),
(@pu_topic_id, 'tryout', 38, 'Semua anggota tim L dilatih. 9 orang adalah anggota tim L. Kesimpulan yang pasti adalah ...', 'Semua orang di organisasi dilatih.', 'Semua 9 orang itu dilatih.', '9 orang itu bukan anggota.', '9 orang belum tentu dilatih.', 'B', 'Anggota tim L yang disebutkan memenuhi sifat seluruh anggota tim.', 'mudah'),
(@pu_topic_id, 'tryout', 39, 'Tiga jenis rapat membutuhkan 2, 3, dan 10 ruangan. Ada 2 pilihan waktu untuk tiap jenis. Banyak pasangan jenis-waktu adalah ...', '5', '20', '6', '30', 'C', 'Ada 3 jenis rapat dan 2 waktu, sehingga 3 × 2 = 6 pasangan.', 'sedang'),
(@pu_topic_id, 'tryout', 40, 'Dari 3 kandidat dipilih ketua dan sekretaris. Urutan jabatan penting. Banyak susunan adalah ...', '3', '9', '5', '6', 'D', 'Ketua dapat dipilih 3 cara dan sekretaris 2 cara, sehingga 6 susunan.', 'sedang'),
(@pu_topic_id, 'tryout', 41, 'Sebuah nilai 40 turun 10 persen menjadi ...', '36', '40', '32', '44', 'A', 'Pengurangan adalah 10 persen dari 40, yaitu 4, sehingga hasilnya 36.', 'sedang'),
(@pu_topic_id, 'tryout', 42, 'Pecahan yang lebih besar antara 3/5 dan 5/8 adalah ...', '3/5', '5/8', 'Keduanya sama.', 'Tidak dapat dibandingkan.', 'B', 'Dengan penyebut 40, 3/5 = 24/40 sedangkan 5/8 = 25/40.', 'sedang'),
(@pu_topic_id, 'tryout', 43, 'Jika semua peta berskala mencantumkan legenda dan peta X tidak memiliki legenda, simpulan yang tepat adalah ...', 'Semua peta tanpa legenda adalah peta X.', 'Peta X pasti tidak akurat.', 'Peta X bukan peta berskala.', 'Peta X tidak menunjukkan wilayah.', 'C', 'Peta berskala selalu memiliki legenda; ketiadaan legenda berarti X tidak termasuk kelompok itu.', 'sedang'),
(@pu_topic_id, 'tryout', 44, 'Rata-rata dari 7 dan 11 adalah ...', '18', '7', '11', '9', 'D', 'Rata-rata dua bilangan adalah (7+11)/2=9.', 'mudah'),
(@pu_topic_id, 'tryout', 45, 'Empat orang duduk berjajar. Nita harus duduk di salah satu ujung. Banyak susunan berbeda adalah ...', '12', '6', '18', '24', 'A', 'Nita dapat menempati dua ujung; tiga orang lain dapat diatur 3! cara, jadi 2 × 6 = 12.', 'menantang')
ON DUPLICATE KEY UPDATE
    prompt = VALUES(prompt),
    option_a = VALUES(option_a),
    option_b = VALUES(option_b),
    option_c = VALUES(option_c),
    option_d = VALUES(option_d),
    correct_option = VALUES(correct_option),
    explanation = VALUES(explanation),
    difficulty = VALUES(difficulty);

-- PPU: tryout pool
INSERT INTO utbk_questions (
    topic_id, assessment_type, position, prompt, option_a, option_b, option_c, option_d,
    correct_option, explanation, difficulty
) VALUES
(@ppu_topic_id, 'tryout', 1, 'In “The committee reached a unanimous decision,” unanimous means ...', 'agreed to by everyone.', 'made without discussion.', 'delayed until later.', 'based on a random choice.', 'A', 'A unanimous decision is one supported by all members.', 'mudah'),
(@ppu_topic_id, 'tryout', 2, 'A notice says, “Attendance is mandatory for all new staff.” Mandatory means ...', 'recommended.', 'required.', 'optional.', 'temporary.', 'B', 'Mandatory attendance is required rather than left to personal choice.', 'mudah'),
(@ppu_topic_id, 'tryout', 3, 'In “The editor removed redundant sentences,” redundant means ...', 'essential to the argument.', 'difficult to understand.', 'repeating information unnecessarily.', 'written in a formal style.', 'C', 'Redundant material repeats content without adding needed information.', 'sedang'),
(@ppu_topic_id, 'tryout', 4, 'A “credible source” is one that readers can reasonably ...', 'translate word for word.', 'change without permission.', 'ignore as outdated.', 'trust as reliable.', 'D', 'Credible describes a source that is believable and dependable.', 'mudah'),
(@ppu_topic_id, 'tryout', 5, 'If a plan is “feasible,” it is ...', 'practical enough to be carried out.', 'certain to succeed in every case.', 'already completed.', 'unrelated to available resources.', 'A', 'A feasible plan can realistically be implemented.', 'mudah'),
(@ppu_topic_id, 'tryout', 6, 'In “The witness gave a concise account,” concise means ...', 'uncertain and contradictory.', 'brief but clear.', 'lengthy and detailed.', 'emotional and persuasive.', 'B', 'A concise account expresses the main information in few words.', 'mudah'),
(@ppu_topic_id, 'tryout', 7, 'A “temporary closure” is a closure that is ...', 'limited to one building entrance.', 'caused by a new law.', 'not intended to last permanently.', 'made without warning.', 'C', 'Temporary means lasting for a limited period, not permanently.', 'mudah'),
(@ppu_topic_id, 'tryout', 8, 'In a report, “the evidence is inconclusive” means it ...', 'contradicts every earlier result.', 'proves the claim beyond doubt.', 'contains no relevant observations.', 'does not establish a definite answer.', 'D', 'Inconclusive evidence leaves the question unsettled.', 'sedang'),
(@ppu_topic_id, 'tryout', 9, 'A “mutual agreement” is one reached ...', 'by the parties involved together.', 'by one side alone.', 'after a court imposes terms.', 'without anyone knowing.', 'A', 'Mutual indicates that the agreement is shared by the parties.', 'mudah'),
(@ppu_topic_id, 'tryout', 10, 'In “The policy aims to mitigate flood damage,” mitigate means ...', 'predict exactly when floods occur.', 'make the damage less severe.', 'move the damage elsewhere.', 'prevent all rain from falling.', 'B', 'To mitigate is to reduce the severity or harmful effects of something.', 'sedang'),
(@ppu_topic_id, 'tryout', 11, 'A “subsequent review” takes place ...', 'at the same time as every review.', 'before the first draft exists.', 'after an earlier event or review.', 'only when a dispute occurs.', 'C', 'Subsequent means following something in time.', 'mudah'),
(@ppu_topic_id, 'tryout', 12, 'If a comment is “ambiguous,” it can be understood ...', 'without any words.', 'only by a specialist.', 'as a confirmed fact.', 'in more than one way.', 'D', 'Ambiguous language allows multiple interpretations.', 'mudah'),
(@ppu_topic_id, 'tryout', 13, 'An “accurate estimate” is best understood as ...', 'an approximation close to the actual value.', 'an exact value with no uncertainty.', 'a guess unrelated to evidence.', 'a maximum that cannot be exceeded.', 'A', 'An estimate remains approximate, but accuracy means it is close to the true value.', 'sedang'),
(@ppu_topic_id, 'tryout', 14, 'In “The two accounts are consistent,” consistent means they ...', 'were written at the same time.', 'do not conflict with each other.', 'use identical words throughout.', 'are both impossible to verify.', 'B', 'Consistent accounts agree in relevant respects and do not contradict one another.', 'sedang'),
(@ppu_topic_id, 'tryout', 15, 'A “scarce resource” is one that is ...', 'unnecessary for any purpose.', 'easy to replace everywhere.', 'available in limited amounts.', 'distributed equally to everyone.', 'C', 'Scarce means limited or difficult to obtain.', 'mudah'),
(@ppu_topic_id, 'tryout', 16, 'If a rule is “explicit,” it is ...', 'subject to frequent change.', 'suggested but never stated.', 'known only to its author.', 'stated clearly and directly.', 'D', 'Explicit information is expressed directly rather than left implicit.', 'mudah'),
(@ppu_topic_id, 'tryout', 17, 'A “contradictory statement” ...', 'conflicts with another claim.', 'provides an additional example.', 'restates the same idea clearly.', 'describes an uncertain event.', 'A', 'Contradictory claims cannot both be true in the same respect at the same time.', 'sedang'),
(@ppu_topic_id, 'tryout', 18, 'In “The data were compiled from several surveys,” compiled means ...', 'deleted from the records.', 'collected and assembled.', 'estimated without review.', 'translated into another language.', 'B', 'To compile data is to gather it into an organized form.', 'sedang'),
(@ppu_topic_id, 'tryout', 19, 'A “reluctant participant” is someone who ...', 'is chosen by drawing lots.', 'has already completed the activity.', 'is hesitant or unwilling to take part.', 'is eager to lead the activity.', 'C', 'Reluctant describes hesitation or unwillingness.', 'mudah'),
(@ppu_topic_id, 'tryout', 20, 'If a conclusion is “premature,” it is reached ...', 'only after the issue is settled.', 'after careful review of all evidence.', 'at exactly the agreed time.', 'before enough information is available.', 'D', 'Premature conclusions are made too early, before adequate evidence.', 'sedang'),
(@ppu_topic_id, 'tryout', 21, 'A “subtle difference” is ...', 'small and not immediately obvious.', 'large and impossible to overlook.', 'unrelated to either item.', 'caused by a direct contradiction.', 'A', 'Subtle describes a distinction that is slight or hard to notice.', 'mudah'),
(@ppu_topic_id, 'tryout', 22, 'In “The guidelines are applicable to remote workers,” applicable means ...', 'written by remote workers.', 'relevant or able to be applied.', 'optional for every employee.', 'likely to be removed soon.', 'B', 'Applicable guidelines are relevant to the people or situation described.', 'sedang'),
(@ppu_topic_id, 'tryout', 23, 'An “impartial assessment” should be ...', 'completed before evidence is reviewed.', 'based only on personal preference.', 'fair and not favoring either side.', 'designed to support one conclusion.', 'C', 'Impartial means unbiased and even-handed.', 'mudah'),
(@ppu_topic_id, 'tryout', 24, 'If a result is “negligible,” it is ...', 'identical to the expected result.', 'large enough to change the decision.', 'impossible to measure under any condition.', 'so small that it has little practical effect.', 'D', 'Negligible describes an amount or effect too small to matter much.', 'sedang'),
(@ppu_topic_id, 'tryout', 25, 'A “comprehensive review” examines ...', 'the subject broadly and in detail.', 'only the opening paragraph.', 'one example chosen at random.', 'the subject without any evidence.', 'A', 'Comprehensive means covering the relevant parts thoroughly.', 'sedang'),
(@ppu_topic_id, 'tryout', 26, 'In “The team revised its initial proposal,” initial means ...', 'the final approved version.', 'the first version.', 'a version written by another team.', 'a proposal with no changes.', 'B', 'Initial refers to what came first in a sequence.', 'mudah'),
(@ppu_topic_id, 'tryout', 27, 'A “coherent argument” is one whose ideas ...', 'depend on unfamiliar vocabulary.', 'are listed without any connection.', 'fit together in a logical way.', 'change meaning from sentence to sentence.', 'C', 'Coherence comes from clear, logically connected ideas.', 'sedang'),
(@ppu_topic_id, 'tryout', 28, 'If access is “restricted,” it is ...', 'required in every situation.', 'available to everyone without limits.', 'temporarily forgotten.', 'limited to certain people or conditions.', 'D', 'Restricted access is limited rather than open without conditions.', 'mudah'),
(@ppu_topic_id, 'tryout', 29, 'A “persistent problem” is one that ...', 'continues over time despite attempts to resolve it.', 'appears only once and disappears.', 'has no effect on anyone.', 'is solved immediately.', 'A', 'Persistent describes something that lasts or keeps recurring.', 'sedang'),
(@ppu_topic_id, 'tryout', 30, 'In “The findings corroborate the earlier report,” corroborate means ...', 'replace it with an unrelated claim.', 'support or confirm it.', 'prove it was deliberately false.', 'summarize it without evidence.', 'B', 'To corroborate is to provide support for an existing account or finding.', 'sedang')
ON DUPLICATE KEY UPDATE
    prompt = VALUES(prompt),
    option_a = VALUES(option_a),
    option_b = VALUES(option_b),
    option_c = VALUES(option_c),
    option_d = VALUES(option_d),
    correct_option = VALUES(correct_option),
    explanation = VALUES(explanation),
    difficulty = VALUES(difficulty);

-- PBM: tryout pool
INSERT INTO utbk_questions (
    topic_id, assessment_type, position, prompt, option_a, option_b, option_c, option_d,
    correct_option, explanation, difficulty
) VALUES
(@pbm_topic_id, 'tryout', 1, 'Kalimat yang paling efektif untuk menjelaskan hasil rapat adalah ...', 'Rapat menghasilkan tiga keputusan yang dicatat oleh sekretaris.', 'Rapat itu menghasilkan keputusan-keputusan yang oleh sekretaris dicatat.', 'Dihasilkan rapat tiga keputusan oleh sekretaris pencatat.', 'Keputusan-keputusan tiga oleh rapat sekretaris.', 'A', 'Kalimat ini menyampaikan hasil rapat secara langsung dengan subjek, predikat, dan objek yang jelas.', 'sedang'),
(@pbm_topic_id, 'tryout', 2, 'Konjungsi yang tepat untuk hubungan sebab-akibat adalah ...', 'tetapi', 'walaupun', 'meskipun', 'sehingga', 'D', '“Sehingga” menghubungkan suatu sebab dengan akibat yang ditimbulkannya.', 'sedang'),
(@pbm_topic_id, 'tryout', 3, 'Kata depan yang tepat untuk melengkapi “Delegasi itu berangkat ... Jakarta” adalah ...', 'dari', 'pada', 'ke', 'oleh', 'C', 'Kata “ke” menyatakan arah tujuan keberangkatan, yaitu Jakarta.', 'sedang'),
(@pbm_topic_id, 'tryout', 4, 'Urutan paragraf yang paling padu adalah ...', 'Bukti utama, simpulan, pernyataan umum, bukti pendukung.', 'Simpulan, bukti pendukung, pernyataan umum, bukti utama.', 'Bukti pendukung, simpulan, bukti utama, pernyataan umum.', 'Pernyataan umum, bukti utama, bukti pendukung, simpulan.', 'D', 'Paragraf yang runtut menyampaikan gagasan umum, bukti, lalu simpulan.', 'sedang'),
(@pbm_topic_id, 'tryout', 5, 'Kalimat yang memperbaiki bentuk ''para siswa-siswa'' adalah ...', 'Para siswa mengikuti kegiatan tanpa pengecualian.', 'Para siswa-siswa mengikuti kegiatan.', 'Siswa-siswa para mengikuti kegiatan.', 'Semua para siswa mengikuti kegiatan.', 'A', '“Para” sudah menandai bentuk jamak, sehingga kata “siswa” tidak perlu diulang.', 'sedang'),
(@pbm_topic_id, 'tryout', 6, 'Kalimat penutup yang paling sesuai untuk laporan kegiatan adalah ...', 'Kegiatan belum pernah dimulai kemarin.', 'Kegiatan layak dilanjutkan dengan evaluasi berkala.', 'Semua peserta harus pulang segera.', 'Laporan tidak perlu disimpan.', 'B', 'Usulan melanjutkan kegiatan dengan evaluasi merupakan simpulan yang sesuai dengan laporan hasil kegiatan.', 'sedang'),
(@pbm_topic_id, 'tryout', 7, 'Penggunaan tanda baca yang paling tepat terdapat pada kalimat ...', 'Ia membeli buku pena, dan tas untuk sekolah.', 'Ia membeli buku, pena dan tas untuk sekolah.', 'Ia membeli buku, pena, dan tas untuk sekolah.', 'Ia membeli, buku pena dan tas untuk sekolah.', 'C', 'Koma memisahkan unsur perincian, termasuk sebelum unsur terakhir dalam daftar.', 'sedang'),
(@pbm_topic_id, 'tryout', 8, 'Kalimat yang memiliki subjek dan predikat jelas adalah ...', 'Sangat bersih dan para petani.', 'Karena petani sebelum musim hujan.', 'Pada saluran yang musim hujan.', 'Petani membersihkan saluran sebelum musim hujan.', 'D', 'Kalimat tersebut memiliki subjek “petani” dan predikat “membersihkan”.', 'sedang'),
(@pbm_topic_id, 'tryout', 9, 'Pengulangan kata yang mubazir dapat diperbaiki menjadi ...', 'Taman itu indah karena memiliki banyak pohon.', 'Taman itu indah, taman itu memiliki pohon.', 'Taman memiliki pohon karena taman itu.', 'Pohon indah membuat taman itu pohon.', 'A', 'Pilihan ini menggabungkan gagasan tanpa mengulang subjek “taman” secara mubazir.', 'sedang'),
(@pbm_topic_id, 'tryout', 10, 'Kalimat baku yang paling tepat adalah ...', 'Pemerintah daerah memperluas terhadap ruang terbuka.', 'Pemerintah daerah memperluas ruang terbuka hijau.', 'Memperluas ruang terbuka hijau pemerintah daerah.', 'Pemerintah daerah memperluas di ruang terbuka hijau.', 'B', 'Kata kerja “memperluas” langsung diikuti objek “ruang terbuka hijau”.', 'sedang'),
(@pbm_topic_id, 'tryout', 11, 'Kalimat yang paling efektif untuk laporan panitia adalah ...', 'Panitia mengumumkan tentang jadwal baru yang mana berubah.', 'Pengumuman jadwal baru telah diumumkan oleh pihak panitia.', 'Panitia mengumumkan jadwal baru melalui laman resmi.', 'Jadwal baru diumumkan panitia kepada melalui laman resmi.', 'C', 'Predikat “mengumumkan” langsung diikuti objek “jadwal baru” dan keterangan medianya.', 'mudah'),
(@pbm_topic_id, 'tryout', 12, 'Kata depan yang tepat: “Peserta berkumpul ... aula sebelum acara dimulai.”', 'daripada', 'ke', 'dari', 'di', 'D', 'Kata “di” menyatakan lokasi tempat berkumpul.', 'mudah'),
(@pbm_topic_id, 'tryout', 13, 'Perbaikan tepat untuk “Para relawan-relawan menata buku” adalah ...', 'Para relawan menata buku.', 'Para relawan-relawan semua menata buku.', 'Relawan para menata buku-buku semua.', 'Semua para relawan-relawan menata buku.', 'A', 'Kata “para” sudah menandai bentuk jamak, sehingga pengulangan “relawan” tidak diperlukan.', 'mudah'),
(@pbm_topic_id, 'tryout', 14, 'Susun langkah membuat kompos: (1) Aduk bahan. (2) Pisahkan sampah organik. (3) Simpan dalam wadah berlubang. (4) Periksa kelembapan berkala.', '1-2-4-3', '2-3-1-4', '3-2-1-4', '4-1-3-2', 'B', 'Bahan organik dipilah lebih dahulu, dimasukkan ke wadah, diaduk, lalu kelembapannya dipantau.', 'sedang'),
(@pbm_topic_id, 'tryout', 15, 'Konjungsi yang tepat: “Hujan turun sangat deras, ... pertandingan dipindahkan ke dalam gedung.”', 'sedangkan', 'meskipun', 'sehingga', 'atau', 'C', 'Klausa kedua menyatakan akibat dari hujan deras, sehingga “sehingga” tepat.', 'mudah'),
(@pbm_topic_id, 'tryout', 16, 'Kalimat dengan penulisan tanda baca yang tepat adalah ...', 'Ibu membeli beras; sayur; dan buah di pasar.', 'Ibu membeli beras sayur dan, buah di pasar.', 'Ibu membeli, beras, sayur dan buah di pasar.', 'Ibu membeli beras, sayur, dan buah di pasar.', 'D', 'Koma memisahkan unsur perincian dan koma digunakan sebelum unsur terakhir dalam daftar.', 'mudah'),
(@pbm_topic_id, 'tryout', 17, 'Kalimat yang memiliki hubungan sebab-akibat logis adalah ...', 'Jalan tergenang karena saluran air tersumbat.', 'Jalan tergenang tetapi saluran air tersumbat.', 'Jalan tergenang agar saluran air tersumbat.', 'Jalan tergenang meskipun karena saluran air.', 'A', 'Kata “karena” menghubungkan genangan dengan penyebab yang dinyatakan secara logis.', 'mudah'),
(@pbm_topic_id, 'tryout', 18, 'Penulisan kata baku terdapat pada kalimat ...', 'Petugas memeriksa kwalitas air setiap pekan.', 'Petugas memeriksa kualitas air setiap pekan.', 'Petugas memeriksa kualitas air tiap-pekan.', 'Petugas memeriksa kwalitas air setiap minggu sekali.', 'B', 'Bentuk baku yang digunakan adalah “kualitas”.', 'mudah'),
(@pbm_topic_id, 'tryout', 19, 'Kalimat yang paling jelas dan hemat adalah ...', 'Botol bekas dikumpulkan warga untuk supaya didaur ulang.', 'Warga mengumpulkan botol bekas-bekas yang telah pernah digunakan.', 'Warga mengumpulkan botol bekas untuk didaur ulang.', 'Warga melakukan pengumpulan terhadap botol bekas untuk didaur ulang.', 'C', 'Kalimat tersebut menyatakan tindakan warga dan tujuan pengumpulan secara ringkas.', 'sedang'),
(@pbm_topic_id, 'tryout', 20, 'Kalimat penjelas yang paling padu setelah “Kebun sekolah dirawat bersama oleh siswa” adalah ...', 'Sebagian siswa memilih naik bus ke sekolah.', 'Harga pupuk di pasar berubah setiap bulan.', 'Gedung olahraga berada di belakang perpustakaan.', 'Mereka menyiram tanaman dan membersihkan gulma secara bergiliran.', 'D', 'Tindakan menyiram tanaman dan membersihkan gulma menjelaskan cara siswa merawat kebun.', 'sedang'),
(@pbm_topic_id, 'tryout', 21, 'Kalimat efektif yang tepat adalah ...', 'Pemerintah memperbaiki jembatan yang rusak akibat banjir.', 'Pemerintah melakukan perbaikan terhadap jembatan yang mengalami kerusakan akibat banjir.', 'Jembatan yang rusak akibat banjir diperbaiki oleh pemerintah melakukan.', 'Pemerintah memperbaiki daripada jembatan rusak akibat banjir.', 'A', 'Pilihan A memakai predikat aktif yang ringkas dan hubungan antarkata yang tepat.', 'sedang'),
(@pbm_topic_id, 'tryout', 22, 'Kata penghubung yang tepat: “Ruang baca itu kecil, ... koleksinya tertata rapi.”', 'karena', 'tetapi', 'agar', 'sehingga', 'B', 'Klausa kedua berlawanan dengan dugaan dari klausa pertama, sehingga konjungsi pertentangan tepat.', 'mudah'),
(@pbm_topic_id, 'tryout', 23, 'Penulisan huruf kapital yang benar terdapat pada kalimat ...', 'Mereka berlibur ke Danau Toba pada bulan februari.', 'Mereka berlibur ke danau toba pada Bulan September.', 'Mereka berlibur ke Danau Toba pada bulan Juli.', 'Mereka berlibur ke danau toba pada bulan Agustus.', 'C', 'Nama geografi “Danau Toba” dan nama bulan “Juli” diawali huruf kapital.', 'mudah'),
(@pbm_topic_id, 'tryout', 24, 'Kalimat yang secara jelas menyebut Rina sebagai orang yang pulang adalah ...', 'Sebelum pulang, buku itu dipinjamkan Rina kepada Dedi.', 'Rina meminjamkan buku itu kepada Dedi sebelum ia pulang.', 'Sebelum pulang, Rina buku itu meminjamkan kepada Dedi.', 'Sebelum pulang, Rina meminjamkan buku itu kepada Dedi.', 'D', 'Pada pilihan yang tepat, Rina menjadi subjek yang jelas baik saat meminjamkan buku maupun sebelum pulang.', 'sedang'),
(@pbm_topic_id, 'tryout', 25, 'Perbaikan kalimat “Karena listrik padam sehingga rapat dihentikan” adalah ...', 'Karena listrik padam, rapat dihentikan.', 'Karena listrik padam sehingga rapat pun dihentikan oleh sebab itu.', 'Listrik padam karena sehingga rapat dihentikan.', 'Rapat dihentikan karena sebab listrik padam.', 'A', 'Kalimat sebab-akibat cukup menggunakan “karena” tanpa pasangan “sehingga”.', 'sedang'),
(@pbm_topic_id, 'tryout', 26, 'Kalimat dengan perincian yang sejajar adalah ...', 'Tim meneliti kualitas air, pengukuran debit sungai, serta suhu dicatat.', 'Tim meneliti kualitas air, mengukur debit sungai, dan mencatat suhu.', 'Tim melakukan penelitian air, mengukur debit, serta pencatatan suhu.', 'Penelitian air, debit diukur, dan tim mencatat suhu.', 'B', 'Ketiga unsur pada pilihan A sejajar sebagai tindakan aktif.', 'sedang'),
(@pbm_topic_id, 'tryout', 27, 'Kalimat yang paling baku adalah ...', 'Hasil survei kami membahas dalam rapat kemarin.', 'Kami membahas tentang hasil survei di dalam rapat kemarin.', 'Kami membahas hasil survei dalam rapat kemarin.', 'Kami membahas daripada hasil survei saat rapat kemarin.', 'C', 'Kata kerja “membahas” langsung memerlukan objek, bukan kata depan “tentang”.', 'sedang'),
(@pbm_topic_id, 'tryout', 28, 'Kalimat yang memperkenalkan perincian dengan tepat adalah ...', 'Perlengkapan yang dibawa meliputi; peta, kompas, dan air minum.', 'Perlengkapan yang dibawa meliputi peta, kompas, dan air minum.', 'Perlengkapan yang dibawa: meliputi peta, kompas dan air minum.', 'Perlengkapan yang dibawa meliputi: peta, kompas, dan air minum.', 'B', 'Kata “meliputi” sudah mengantar perincian sehingga tidak memerlukan tanda titik dua.', 'sedang'),
(@pbm_topic_id, 'tryout', 29, 'Kalimat yang menunjukkan tujuan secara tepat adalah ...', 'Relawan berangkat lebih awal agar dapat menata ruang sebelum peserta datang.', 'Relawan berangkat lebih awal sebab dapat menata ruang sebelum peserta datang.', 'Relawan berangkat lebih awal meskipun menata ruang sebelum peserta datang.', 'Relawan berangkat lebih awal sedangkan menata ruang sebelum peserta datang.', 'A', 'Konjungsi “agar” menyatakan tujuan keberangkatan lebih awal.', 'mudah'),
(@pbm_topic_id, 'tryout', 30, 'Kalimat yang bebas dari pemborosan kata adalah ...', 'Masing-masing setiap peserta menerima satu lembar formulir.', 'Setiap peserta menerima satu lembar formulir.', 'Para peserta-peserta menerima masing-masing satu lembar formulir.', 'Setiap peserta menerima satu lembar formulir masing-masing tiap orang.', 'B', '“Setiap” sudah menyatakan cakupan semua peserta, tanpa penanda jamak tambahan.', 'mudah')
ON DUPLICATE KEY UPDATE
    prompt = VALUES(prompt),
    option_a = VALUES(option_a),
    option_b = VALUES(option_b),
    option_c = VALUES(option_c),
    option_d = VALUES(option_d),
    correct_option = VALUES(correct_option),
    explanation = VALUES(explanation),
    difficulty = VALUES(difficulty);

-- PK: tryout pool
INSERT INTO utbk_questions (
    topic_id, assessment_type, position, prompt, option_a, option_b, option_c, option_d,
    correct_option, explanation, difficulty
) VALUES
(@fungsi_topic_id, 'tryout', 1, 'Fungsi f(x)=3x+3. Nilai f(5) adalah ...', '18', '11', '9', '6', 'A', 'Ganti x dengan 5: 3(5)+3=18.', 'mudah'),
(@fungsi_topic_id, 'tryout', 2, 'Domain fungsi y=√(x-4) adalah ...', 'x≤4', 'x≥4', 'x>-4', 'x≠4', 'B', 'Isi akar tidak boleh negatif, sehingga x-4≥0 atau x≥4.', 'sedang'),
(@fungsi_topic_id, 'tryout', 3, 'Diketahui g(x)=x²-5. Nilai g(6) adalah ...', '6', '25', '31', '0', 'C', 'g(6)=(6)²-5=31.', 'sedang'),
(@fungsi_topic_id, 'tryout', 4, 'Persegi panjang berukuran 6 cm × 10 cm memiliki luas ...', '36', '32', '16', '60', 'D', 'Luas = 6 × 10 = 60 cm².', 'mudah'),
(@fungsi_topic_id, 'tryout', 5, 'Segitiga mempunyai sudut 70° dan 35°. Sudut ketiga adalah ...', '75', '105', '90°', '110', 'A', 'Sudut ketiga = 180°-70°-35°=75°.', 'sedang'),
(@fungsi_topic_id, 'tryout', 6, 'Rata-rata data 8, 10, 12, dan 14 adalah ...', '10', '11', '12', '14', 'B', 'Jumlah data 8+10+12+14=44; 44 dibagi 4 menghasilkan rata-rata 11.', 'sedang'),
(@fungsi_topic_id, 'tryout', 7, 'Pecahan 2/5 disederhanakan. Jika penyebut digandakan menjadi 10, pembilang agar senilai adalah ...', '2', '5', '4', '8', 'C', 'Penyebut dikalikan 2, sehingga pembilang juga dikalikan 2 menjadi 4.', 'sedang'),
(@fungsi_topic_id, 'tryout', 8, 'Jika 2a+3=17, nilai a adalah ...', '10', '14', '3', '7', 'D', '2a=17-3=14, sehingga a=7.', 'mudah'),
(@fungsi_topic_id, 'tryout', 9, 'Fungsi h(x)=1/(x-4). Nilai h tidak terdefinisi pada ...', 'x=4', 'x=-4', 'x=0', 'x=5', 'A', 'Penyebut x-4 menjadi nol pada x=4.', 'mudah'),
(@fungsi_topic_id, 'tryout', 10, 'Persamaan garis y=5x+2. Jika x=3, nilai y adalah ...', '7', '17', '15', '20', 'B', 'Substitusi x=3 menghasilkan y=5(3)+2=17.', 'mudah'),
(@fungsi_topic_id, 'tryout', 11, 'Fungsi f(x)=3x+6. Nilai f(8) adalah ...', '36', '20', '30', '9', 'C', 'Ganti x dengan 8: 3(8)+6=30.', 'mudah'),
(@fungsi_topic_id, 'tryout', 12, 'Domain fungsi y=√(x-7) adalah ...', 'x≠7', 'x≤7', 'x>-7', 'x≥7', 'D', 'Isi akar tidak boleh negatif, sehingga x-7≥0 atau x≥7.', 'sedang'),
(@fungsi_topic_id, 'tryout', 13, 'Diketahui g(x)=x²-8. Nilai g(9) adalah ...', '73', '64', '9', '0', 'A', 'g(9)=(9)²-8=73.', 'sedang'),
(@fungsi_topic_id, 'tryout', 14, 'Persegi panjang berukuran 2 cm × 6 cm memiliki luas ...', '16', '12', '8', '4', 'B', 'Luas = 2 × 6 = 12 cm².', 'mudah'),
(@fungsi_topic_id, 'tryout', 15, 'Segitiga mempunyai sudut 30° dan 15°. Sudut ketiga adalah ...', '90°', '45', '135', '150', 'C', 'Sudut ketiga = 180°-30°-15°=135°.', 'sedang'),
(@fungsi_topic_id, 'tryout', 16, 'Rata-rata data 4, 6, 8, dan 10 adalah ...', '10', '6', '8', '7', 'D', 'Jumlah data 4+6+8+10=28; 28 dibagi 4 menghasilkan rata-rata 7.', 'sedang'),
(@fungsi_topic_id, 'tryout', 17, 'Pecahan 5/8 disederhanakan. Jika penyebut digandakan menjadi 16, pembilang agar senilai adalah ...', '10', '8', '5', '11', 'A', 'Penyebut dikalikan 2, sehingga pembilang juga dikalikan 2 menjadi 10.', 'sedang'),
(@fungsi_topic_id, 'tryout', 18, 'Jika 2a+6=17, nilai a adalah ...', '11', '11/2', '6', '5', 'B', '2a=17-6=11, sehingga a=11/2.', 'mudah'),
(@fungsi_topic_id, 'tryout', 19, 'Fungsi h(x)=1/(x-7). Nilai h tidak terdefinisi pada ...', 'x=0', 'x=-7', 'x=7', 'x=8', 'C', 'Penyebut x-7 menjadi nol pada x=7.', 'mudah'),
(@fungsi_topic_id, 'tryout', 20, 'Persamaan garis y=8x+2. Jika x=3, nilai y adalah ...', '29', '10', '24', '26', 'D', 'Substitusi x=3 menghasilkan y=8(3)+2=26.', 'mudah'),
(@fungsi_topic_id, 'tryout', 21, 'Fungsi f(x)=3x+2. Nilai f(4) adalah ...', '14', '8', '4', '5', 'A', 'Ganti x dengan 4: 3(4)+2=14.', 'mudah'),
(@fungsi_topic_id, 'tryout', 22, 'Domain fungsi y=√(x-3) adalah ...', 'x≤3', 'x≥3', 'x>-3', 'x≠3', 'B', 'Isi akar tidak boleh negatif, sehingga x-3≥0 atau x≥3.', 'sedang'),
(@fungsi_topic_id, 'tryout', 23, 'Diketahui g(x)=x²-4. Nilai g(5) adalah ...', '5', '16', '21', '0', 'C', 'g(5)=(5)²-4=21.', 'sedang'),
(@fungsi_topic_id, 'tryout', 24, 'Persegi panjang berukuran 5 cm × 9 cm memiliki luas ...', '25', '28', '14', '45', 'D', 'Luas = 5 × 9 = 45 cm².', 'mudah'),
(@fungsi_topic_id, 'tryout', 25, 'Segitiga mempunyai sudut 60° dan 30°. Sudut ketiga adalah ...', '90°', '75°', '100°', '120°', 'A', 'Sudut ketiga = 180°-60°-30°=90°.', 'sedang'),
(@fungsi_topic_id, 'tryout', 26, 'Rata-rata data 7, 9, 11, dan 13 adalah ...', '9', '10', '11', '13', 'B', 'Jumlah data 7+9+11+13=40; 40 dibagi 4 menghasilkan rata-rata 10.', 'sedang'),
(@fungsi_topic_id, 'tryout', 27, 'Pecahan 8/11 disederhanakan. Jika penyebut digandakan menjadi 22, pembilang agar senilai adalah ...', '8', '11', '16', '14', 'C', 'Penyebut dikalikan 2, sehingga pembilang juga dikalikan 2 menjadi 16.', 'sedang'),
(@fungsi_topic_id, 'tryout', 28, 'Jika 2a+2=17, nilai a adalah ...', '8', '15', '2', '15/2', 'D', '2a=17-2=15, sehingga a=15/2.', 'mudah'),
(@fungsi_topic_id, 'tryout', 29, 'Fungsi h(x)=1/(x-3). Nilai h tidak terdefinisi pada ...', 'x=3', 'x=-3', 'x=0', 'x=4', 'A', 'Penyebut x-3 menjadi nol pada x=3.', 'mudah'),
(@fungsi_topic_id, 'tryout', 30, 'Persamaan garis y=4x+2. Jika x=3, nilai y adalah ...', '6', '14', '12', '17', 'B', 'Substitusi x=3 menghasilkan y=4(3)+2=14.', 'mudah')
ON DUPLICATE KEY UPDATE
    prompt = VALUES(prompt),
    option_a = VALUES(option_a),
    option_b = VALUES(option_b),
    option_c = VALUES(option_c),
    option_d = VALUES(option_d),
    correct_option = VALUES(correct_option),
    explanation = VALUES(explanation),
    difficulty = VALUES(difficulty);

-- LBI: tryout pool
INSERT INTO utbk_questions (
    topic_id, assessment_type, position, prompt, option_a, option_b, option_c, option_d,
    correct_option, explanation, difficulty
) VALUES
(@lbi_topic_id, 'tryout', 1, 'Bacaan menilai efektivitas bank sampah berdasarkan tiga indikator. Kesimpulan paling tepat adalah ...', 'Hasil bank sampah dinilai dari ketiga indikator.', 'Bank sampah tidak memerlukan indikator.', 'Hasil semua wilayah sama.', 'Indikator dapat diabaikan.', 'A', 'Teks secara eksplisit menggunakan tiga indikator untuk menilai program.', 'mudah'),
(@lbi_topic_id, 'tryout', 2, 'Teks menyebut hubungan korelasi, bukan sebab-akibat. Kesimpulan paling aman adalah ...', 'Satu variabel pasti menyebabkan yang lain.', 'Dua variabel berkaitan tanpa bukti sebab langsung.', 'Tidak ada kedua variabel.', 'Hubungannya selalu negatif.', 'B', 'Korelasi menunjukkan keterkaitan statistik, bukan bukti sebab tunggal.', 'menantang'),
(@lbi_topic_id, 'tryout', 3, 'Penulis membahas pengolahan limbah dengan data satu tahun saja. Pembaca seharusnya ...', 'Mengabaikan periode pengamatan.', 'Menganggap hasil tetap sama untuk semua tahun.', 'Menilai hasil hanya untuk periode yang diamati.', 'Menjadikan satu tahun sebagai seluruh sejarah.', 'C', 'Data satu tahun tidak cukup untuk menyimpulkan pola jangka panjang.', 'sedang'),
(@lbi_topic_id, 'tryout', 4, 'Teks menilai kelebihan dan kelemahan transportasi umum. Tujuan utama penulis adalah ...', 'Mengulang tujuan program.', 'Menghilangkan kritik.', 'Membujuk tanpa bukti.', 'Memberikan penilaian yang seimbang.', 'D', 'Pembahasan dua sisi menunjukkan penilaian yang seimbang.', 'sedang'),
(@lbi_topic_id, 'tryout', 5, 'Cara pemilihan sampel tidak dijelaskan dalam bacaan. Implikasinya adalah ...', 'Generalisasi hasil perlu hati-hati.', 'Sampel pasti mewakili seluruh populasi.', 'Ukuran sampel tidak relevan.', 'Hasil sudah tidak dapat ditafsirkan.', 'A', 'Tanpa metode pemilihan yang jelas, tingkat keterwakilan sampel belum diketahui.', 'menantang'),
(@lbi_topic_id, 'tryout', 6, 'Dua program dibandingkan memakai indikator yang berbeda. Kesimpulan paling tepat adalah ...', 'Program pertama pasti terbaik.', 'Perbandingan belum sepenuhnya setara.', 'Program kedua pasti terburuk.', 'Indikator dapat diabaikan.', 'B', 'Indikator yang berbeda mengurangi validitas perbandingan langsung.', 'menantang'),
(@lbi_topic_id, 'tryout', 7, 'Penulis menggunakan kata ''diperkirakan'' untuk suatu jumlah. Kata itu menunjukkan ...', 'Tidak ada data sama sekali.', 'Jumlah sudah pasti.', 'Jumlah merupakan estimasi.', 'Jumlah ditetapkan sebagai maksimum.', 'C', 'Diperkirakan menandai nilai taksiran, bukan kepastian.', 'mudah'),
(@lbi_topic_id, 'tryout', 8, 'Grafik disertai judul, satuan, dan rentang waktu. Langkah menafsirkan yang tepat adalah ...', 'Menganggap semua satuan sama.', 'Mengabaikan rentang waktu.', 'Menebak nilai setiap batang.', 'Membaca tren dengan memperhatikan ketiga unsur itu.', 'D', 'Judul, satuan, dan rentang waktu menentukan makna grafik.', 'sedang'),
(@lbi_topic_id, 'tryout', 9, 'Kalimat ''Meskipun biaya awal arsip digital besar, manfaat jangka panjang dapat diperoleh'' menunjukkan ...', 'Kontras antara kendala awal dan manfaat kemudian.', 'Ketidakmungkinan memperoleh manfaat.', 'Ketiadaan biaya.', 'Urutan dua biaya yang sama.', 'A', 'Meskipun memperkenalkan kendala awal sebelum manfaat jangka panjang.', 'mudah'),
(@lbi_topic_id, 'tryout', 10, 'Sebuah perpustakaan memperpanjang jam buka selama tiga bulan. Kunjungan naik 18%, tetapi jumlah peminjam buku tetap. Simpulan paling kuat adalah ...', 'Perpanjangan jam buka meningkatkan jumlah buku yang dipinjam.', 'Jam buka lebih panjang berkaitan dengan kenaikan kunjungan, belum tentu peminjaman.', 'Semua pengunjung datang untuk meminjam buku.', 'Program itu gagal menarik pengunjung.', 'B', 'Data menunjukkan kunjungan meningkat, sementara peminjaman tidak berubah; sebab kenaikan belum dibuktikan.', 'sedang'),
(@lbi_topic_id, 'tryout', 11, 'Survei terhadap 80 pelanggan di satu gerai menunjukkan kepuasan tinggi. Klaim yang paling berhati-hati adalah ...', 'Survei tidak berguna karena hanya melibatkan 80 orang.', 'Seluruh pelanggan perusahaan pasti puas.', 'Temuan menggambarkan responden gerai itu, belum tentu semua pelanggan.', 'Kepuasan tinggi disebabkan harga murah.', 'C', 'Satu gerai dan sampel terbatas belum cukup untuk mewakili seluruh pelanggan.', 'sedang'),
(@lbi_topic_id, 'tryout', 12, 'Penjualan payung meningkat pada minggu yang sama dengan curah hujan. Penjelasan yang paling masuk akal namun tetap hati-hati adalah ...', 'Kedua data tidak mungkin berhubungan.', 'Hujan pasti satu-satunya penyebab kenaikan penjualan.', 'Penjualan payung menyebabkan hujan.', 'Hujan mungkin berkaitan dengan kenaikan penjualan payung.', 'D', 'Kesesuaian waktu mendukung dugaan hubungan, tetapi tidak menyingkirkan faktor lain.', 'sedang'),
(@lbi_topic_id, 'tryout', 13, 'Laporan menyebut biaya proyek Rp2 miliar, tetapi tidak mencantumkan tahun harga maupun cakupan biaya. Keterbatasan utamanya adalah ...', 'Angka sulit dibandingkan tanpa tahun harga dan rincian cakupan.', 'Proyek pasti menghabiskan lebih dari anggaran.', 'Biaya tidak dapat ditulis dalam laporan.', 'Nilai rupiah tidak berubah dari waktu ke waktu.', 'A', 'Tahun harga dan cakupan diperlukan untuk menafsirkan serta membandingkan biaya.', 'sedang'),
(@lbi_topic_id, 'tryout', 14, 'Dua sekolah dibandingkan: satu melaporkan nilai rata-rata, lainnya melaporkan nilai median. Pembaca sebaiknya ...', 'Menyimpulkan sekolah dengan angka lebih besar lebih baik.', 'Meminta ukuran statistik yang sebanding sebelum membandingkan.', 'Mengabaikan seluruh data kedua sekolah.', 'Menganggap rata-rata selalu sama dengan median.', 'B', 'Rata-rata dan median mengukur pusat data dengan cara berbeda dan tidak langsung sebanding.', 'menantang'),
(@lbi_topic_id, 'tryout', 15, 'Dalam laporan, angka produksi disebut “sekitar 1.200 unit” tanpa rentang galat. Makna kata “sekitar” adalah ...', 'Produksi tidak pernah dihitung.', 'Angka itu pasti tepat sampai satu unit.', 'Angka tersebut merupakan perkiraan.', 'Jumlah sebenarnya kurang dari 1.200.', 'C', 'Kata “sekitar” menunjukkan pendekatan, bukan pengukuran yang dinyatakan presisi.', 'mudah'),
(@lbi_topic_id, 'tryout', 16, 'Sebuah grafik memakai sumbu vertikal yang dimulai dari 95, bukan nol, sehingga perubahan kecil tampak besar. Pembaca perlu ...', 'Mengubah data agar sumbu dimulai dari nol.', 'Menganggap perbedaan visual sebagai perubahan besar.', 'Mengabaikan angka pada sumbu.', 'Memeriksa skala sebelum menilai besar perubahan.', 'D', 'Awal sumbu dapat memperbesar kesan visual terhadap selisih nilai yang kecil.', 'sedang'),
(@lbi_topic_id, 'tryout', 17, 'Peneliti mewawancarai hanya warga yang hadir di balai kota untuk mengetahui pendapat seluruh kecamatan. Risiko utama metode itu adalah ...', 'Pendapat warga yang tidak hadir mungkin tidak terwakili.', 'Semua jawaban pasti tidak jujur.', 'Wawancara tidak dapat digunakan untuk mengumpulkan pendapat.', 'Jumlah warga kecamatan tidak dapat diketahui.', 'A', 'Pengunjung balai kota mungkin berbeda dari warga lain sehingga sampel berpotensi bias.', 'menantang'),
(@lbi_topic_id, 'tryout', 18, 'Teks menyebut “meskipun biaya awal tinggi, penghematan energi baru terlihat setelah lima tahun.” Hubungan gagasan yang ditunjukkan adalah ...', 'Penghematan terjadi sebelum biaya dikeluarkan.', 'Biaya awal menjadi kendala, sedangkan manfaat muncul dalam jangka panjang.', 'Biaya awal dan penghematan tidak berkaitan.', 'Program tidak pernah menghasilkan penghematan.', 'B', 'Kata “meskipun” mengontraskan biaya awal dengan hasil yang muncul kemudian.', 'mudah'),
(@lbi_topic_id, 'tryout', 19, 'Setelah sebuah kota menambah jalur sepeda, jumlah pesepeda naik. Tidak ada data tentang perubahan harga bahan bakar. Simpulan yang tepat adalah ...', 'Harga bahan bakar tidak berubah.', 'Jalur sepeda pasti menjadi satu-satunya penyebab kenaikan.', 'Kenaikan terjadi setelah jalur ditambah, tetapi penyebabnya belum dapat dipastikan.', 'Jumlah pesepeda seharusnya menurun.', 'C', 'Urutan waktu saja belum membuktikan hubungan sebab-akibat dan faktor lain belum diperiksa.', 'sedang'),
(@lbi_topic_id, 'tryout', 20, 'Survei daring tentang kebiasaan membaca disebarkan melalui komunitas buku. Hasilnya paling mungkin ...', 'Tidak dipengaruhi cara penyebaran survei.', 'Mewakili warga yang tidak menggunakan internet.', 'Mengukur kebiasaan membaca semua orang secara acak.', 'Lebih banyak menjangkau orang yang memang tertarik pada buku.', 'D', 'Penyebaran melalui komunitas buku dapat menarik responden dengan minat membaca lebih tinggi.', 'sedang'),
(@lbi_topic_id, 'tryout', 21, 'Sebuah laporan hanya memuat persentase kelulusan, tanpa jumlah peserta. Informasi tambahan yang paling berguna adalah ...', 'Jumlah peserta yang menjadi dasar persentase.', 'Warna sampul laporan.', 'Nama penulis laporan saja.', 'Urutan alfabet nama sekolah.', 'A', 'Jumlah peserta diperlukan untuk memahami ukuran sampel dan kestabilan persentase.', 'mudah'),
(@lbi_topic_id, 'tryout', 22, 'Dalam percobaan, kelompok yang menerima pelatihan juga memperoleh perangkat baru, sedangkan kelompok pembanding tidak. Kesimpulan tentang efek pelatihan menjadi ...', 'Pasti benar karena kedua kelompok berbeda.', 'Sulit dipisahkan dari pengaruh perangkat baru.', 'Tidak memerlukan kelompok pembanding.', 'Bukti bahwa perangkat tidak berpengaruh.', 'B', 'Dua perlakuan berubah bersamaan sehingga pengaruh masing-masing tidak dapat diisolasi.', 'menantang'),
(@lbi_topic_id, 'tryout', 23, 'Penulis menyatakan program “berhasil” setelah hanya satu peserta memberi testimoni positif. Kelemahan bukti itu adalah ...', 'Program pasti gagal bagi peserta lain.', 'Testimoni tidak pernah dapat menjadi bukti.', 'Testimoni tunggal belum menunjukkan hasil umum program.', 'Peserta tersebut tidak mengikuti program.', 'C', 'Satu pengalaman dapat memberi ilustrasi, tetapi belum mewakili keseluruhan peserta.', 'sedang'),
(@lbi_topic_id, 'tryout', 24, 'Klaim “semua taman kota menjadi lebih sejuk” didukung pengukuran hanya di dua taman. Penilaian yang tepat adalah ...', 'Klaim itu terbukti karena menggunakan angka.', 'Dua taman cukup untuk membuktikan semua taman serupa.', 'Suhu tidak bisa diukur di taman.', 'Cakupan pengukuran terlalu sempit untuk mendukung klaim semua taman.', 'D', 'Dua lokasi belum tentu mewakili seluruh taman kota.', 'sedang'),
(@lbi_topic_id, 'tryout', 25, 'Artikel menyebut jumlah pengguna aplikasi naik 40%, dari 10 menjadi 14 orang. Pembaca perlu memperhatikan bahwa ...', 'Persentasenya besar, tetapi kenaikan absolut hanya empat orang.', 'Kenaikan absolutnya 40 orang.', 'Jumlah pengguna turun empat orang.', 'Persentase tidak dapat dihitung dari angka awal.', 'A', 'Kenaikan dari 10 menjadi 14 adalah empat orang; persentase relatifnya memang 40%.', 'mudah'),
(@lbi_topic_id, 'tryout', 26, 'Sebuah grafik membandingkan jumlah kecelakaan di dua wilayah, tetapi luas wilayah dan jumlah penduduk berbeda. Perbandingan yang lebih adil memerlukan ...', 'Warna batang yang sama.', 'Angka kecelakaan relatif terhadap ukuran populasi atau paparan.', 'Penghapusan salah satu wilayah.', 'Jumlah kecelakaan tanpa konteks tambahan.', 'B', 'Tingkat per kapita atau ukuran paparan membantu mengatasi perbedaan ukuran populasi.', 'menantang'),
(@lbi_topic_id, 'tryout', 27, 'Laporan menyatakan “sebagian besar peserta menyukai modul baru,” tetapi tidak menjelaskan pilihan jawaban survei. Pembaca sebaiknya ...', 'Menyimpulkan survei dilakukan secara lisan.', 'Menganggap semua peserta menyukai setiap bagian modul.', 'Memeriksa pertanyaan dan pilihan jawaban yang digunakan.', 'Menolak hasil tanpa membaca laporan.', 'C', 'Redaksi pertanyaan dan opsi dapat memengaruhi cara responden menjawab.', 'sedang'),
(@lbi_topic_id, 'tryout', 28, 'Jumlah sampah menurun setelah jadwal pengangkutan diubah, tetapi laporan tidak mencatat perubahan perilaku warga. Simpulan paling tepat adalah ...', 'Pengangkutan tidak berhubungan dengan jumlah sampah.', 'Jadwal baru pasti mengubah perilaku warga.', 'Warga tidak lagi menghasilkan sampah.', 'Penurunan bertepatan dengan perubahan jadwal; faktor lain belum dinilai.', 'D', 'Data tidak cukup untuk mengaitkan penurunan secara pasti dengan satu faktor.', 'sedang'),
(@lbi_topic_id, 'tryout', 29, 'Sebuah survei kepuasan menerima jawaban dari 20% orang yang diundang. Hal yang perlu dipertimbangkan adalah ...', 'Orang yang tidak merespons mungkin memiliki pandangan berbeda.', 'Semua orang yang diam pasti tidak puas.', 'Tingkat respons tidak memengaruhi kesimpulan.', 'Survei otomatis mewakili seluruh undangan.', 'A', 'Respons yang rendah dapat menimbulkan bias jika responden berbeda dari nonresponden.', 'sedang'),
(@lbi_topic_id, 'tryout', 30, 'Bacaan menyebut suhu rata-rata tahunan naik, tetapi tidak menyajikan data tiap musim. Kesimpulan yang didukung adalah ...', 'Suhu meningkat pada setiap hari sepanjang tahun.', 'Rata-rata tahunan naik; pola setiap musim belum diketahui.', 'Semua musim mengalami kenaikan yang sama.', 'Data tahunan tidak memberikan informasi apa pun.', 'B', 'Rata-rata tahunan tidak menunjukkan bagaimana perubahan tersebar di tiap musim.', 'mudah'),
(@lbi_topic_id, 'tryout', 31, 'Sebuah tabel mencatat “0” untuk wilayah yang tidak mengirim laporan. Interpretasi yang aman adalah ...', 'Wilayah tersebut pasti tidak memiliki penduduk.', 'Tidak ada kejadian di wilayah itu.', 'Nol mungkin menandakan data tidak dilaporkan, bukan kejadian nihil.', 'Semua nilai nol harus dihapus.', 'C', 'Keterangan tabel membedakan nilai nol dari data yang tidak tersedia.', 'sedang'),
(@lbi_topic_id, 'tryout', 32, 'Dua metode belajar diuji pada kelas yang berbeda; kelas metode baru memiliki lebih banyak siswa berpengalaman. Faktor ini berarti ...', 'Kedua kelas sebenarnya identik.', 'Metode baru pasti lebih efektif.', 'Pengalaman siswa tidak pernah memengaruhi hasil.', 'Pengalaman awal dapat menjadi faktor pengganggu dalam perbandingan.', 'D', 'Perbedaan pengalaman awal dapat menjelaskan sebagian perbedaan hasil.', 'menantang'),
(@lbi_topic_id, 'tryout', 33, 'Sebuah artikel mengutip ahli yang berpengalaman di bidang terkait, tetapi tidak menyertakan data penelitian. Cara membaca yang tepat adalah ...', 'Pertimbangkan keahlian narasumber, sambil mencari bukti pendukung.', 'Anggap pendapat ahli sebagai bukti final untuk semua klaim.', 'Tolak seluruh pernyataan karena tanpa grafik.', 'Simpulkan data penelitian pasti dirahasiakan.', 'A', 'Keahlian menambah bobot pandangan, tetapi klaim tetap dapat diperiksa dengan bukti lain.', 'sedang'),
(@lbi_topic_id, 'tryout', 34, 'Teks menyebut “pada empat dari lima desa, penggunaan air berkurang.” Pernyataan yang paling setia pada bukti adalah ...', 'Penggunaan air turun di semua desa.', 'Pengurangan tercatat di empat desa yang diamati.', 'Satu desa menggunakan lebih banyak air dari sebelumnya.', 'Pengurangan terjadi pada tepat 80% seluruh desa di wilayah itu.', 'B', 'Bukti hanya menyebut empat dari lima desa yang diteliti, bukan seluruh wilayah.', 'mudah'),
(@lbi_topic_id, 'tryout', 35, 'Sebuah studi mengukur hasil tepat satu minggu setelah pelatihan. Batas kesimpulan yang penting adalah ...', 'Hasil satu minggu pasti berlaku selamanya.', 'Pelatihan tidak memiliki dampak apa pun.', 'Dampak jangka panjang belum diketahui.', 'Peserta lupa semua materi setelah seminggu.', 'C', 'Pengukuran singkat tidak memberi informasi tentang keberlanjutan dampak.', 'sedang'),
(@lbi_topic_id, 'tryout', 36, 'Penulis menyimpulkan kebijakan berhasil karena anggaran terserap penuh. Informasi yang paling diperlukan untuk menilai keberhasilan adalah ...', 'Nama seluruh pemasok barang.', 'Apakah semua kuitansi dicetak berwarna.', 'Jumlah halaman laporan keuangan.', 'Apakah tujuan kebijakan tercapai dan manfaatnya sepadan.', 'D', 'Penyerapan anggaran menunjukkan penggunaan dana, bukan dengan sendirinya pencapaian tujuan.', 'sedang'),
(@lbi_topic_id, 'tryout', 37, 'Angka “rata-rata waktu tunggu 12 menit” disertai satu kasus ekstrem selama 90 menit. Ukuran tambahan yang membantu adalah ...', 'Median waktu tunggu.', 'Jumlah loket yang dicat.', 'Nama petugas paling senior.', 'Waktu buka kantor tahun lalu saja.', 'A', 'Median membantu menggambarkan nilai tengah ketika rata-rata dipengaruhi nilai ekstrem.', 'menantang'),
(@lbi_topic_id, 'tryout', 38, 'Sebuah infografik menyebut sumber data, tetapi datanya berusia sepuluh tahun. Pembaca sebaiknya ...', 'Menganggap data pasti salah karena berusia sepuluh tahun.', 'Mempertimbangkan apakah data lama masih relevan dengan kondisi kini.', 'Mengabaikan sumber yang tercantum.', 'Menggunakan angka tanpa memperhatikan waktunya.', 'B', 'Usia data penting untuk menilai relevansinya terhadap situasi saat ini.', 'mudah'),
(@lbi_topic_id, 'tryout', 39, 'Laporan menyatakan “hasil membaik setelah prosedur diperbarui,” tetapi tidak menampilkan hasil sebelum pembaruan. Kekurangan utamanya adalah ...', 'Hasil tidak dapat dicatat dengan angka.', 'Prosedur baru pasti memperburuk hasil.', 'Tidak ada pembanding untuk mengukur besarnya perbaikan.', 'Perbaikan selalu berarti hasil sempurna.', 'C', 'Tanpa nilai sebelum perubahan, pembaca sulit mengukur atau memverifikasi peningkatan.', 'sedang'),
(@lbi_topic_id, 'tryout', 40, 'Sebuah kutipan dipotong sebelum kalimat yang menjelaskan pengecualian. Pembaca perlu ...', 'Menilai argumen hanya dari judul.', 'Menganggap kutipan pendek selalu menyesatkan.', 'Mengabaikan pengecualian dalam teks.', 'Membaca konteks lengkap sebelum menafsirkan kutipan.', 'D', 'Kalimat di sekitarnya dapat membatasi makna kutipan dan mengubah interpretasinya.', 'sedang'),
(@lbi_topic_id, 'tryout', 41, 'Program percontohan dijalankan di kota kecil yang memiliki jaringan relawan kuat. Penerapan di kota besar memerlukan kehati-hatian karena ...', 'Kondisi pelaksanaan mungkin berbeda dan memengaruhi hasil.', 'Program percontohan tidak pernah memberi informasi.', 'Semua kota kecil dan besar memiliki relawan yang sama.', 'Kota besar tidak dapat menjalankan program sosial.', 'A', 'Konteks setempat, termasuk dukungan relawan, dapat memengaruhi keterterapan hasil.', 'menantang'),
(@lbi_topic_id, 'tryout', 42, 'Sebuah studi melaporkan hubungan antara tidur cukup dan nilai ujian, tetapi tidak mengukur waktu belajar. Hal yang belum dapat disimpulkan adalah ...', 'Kedua hal tercatat berhubungan dalam sampel.', 'Tidur cukup sendirilah yang menyebabkan nilai lebih tinggi.', 'Waktu belajar mungkin relevan sebagai faktor lain.', 'Hasil studi berlaku untuk peserta yang diukur.', 'B', 'Faktor waktu belajar yang tidak diukur dapat ikut menjelaskan hubungan tersebut.', 'menantang'),
(@lbi_topic_id, 'tryout', 43, 'Teks menyebut dua kelompok memiliki jumlah peserta sama, tetapi kelompok pertama dipilih sukarela. Risiko yang tersisa adalah ...', 'Pemilihan sukarela menghapus semua bias.', 'Jumlah peserta sama menjamin kedua kelompok setara.', 'Kesediaan ikut dapat membuat kelompok berbeda sejak awal.', 'Kelompok pertama tidak dapat dianalisis.', 'C', 'Kesamaan ukuran tidak menjamin kesamaan karakteristik; sukarelawan mungkin berbeda.', 'sedang'),
(@lbi_topic_id, 'tryout', 44, 'Pernyataan “sebagian besar pengguna memilih fitur A” tidak menyebut berapa orang yang disurvei. Untuk menilai kekuatan klaim, pembaca perlu ...', 'Membandingkan nama pengguna secara alfabetis.', 'Mengetahui warna ikon fitur A.', 'Menghapus kata “sebagian besar”.', 'Mengetahui jumlah dan cara pemilihan responden.', 'D', 'Ukuran dan pemilihan sampel membantu menilai keterwakilan hasil survei.', 'mudah'),
(@lbi_topic_id, 'tryout', 45, 'Penelitian melaporkan hasil positif, tetapi tidak menjelaskan apakah hasil yang gagal juga dihitung. Pembaca patut menanyakan ...', 'Apakah semua hasil yang direncanakan dilaporkan.', 'Apakah peneliti menggunakan kertas berwarna.', 'Apakah hasil positif ditulis lebih dahulu.', 'Apakah laporan memiliki lampiran foto.', 'A', 'Pelaporan hasil secara selektif dapat memberi gambaran yang tidak lengkap.', 'menantang')
ON DUPLICATE KEY UPDATE
    prompt = VALUES(prompt),
    option_a = VALUES(option_a),
    option_b = VALUES(option_b),
    option_c = VALUES(option_c),
    option_d = VALUES(option_d),
    correct_option = VALUES(correct_option),
    explanation = VALUES(explanation),
    difficulty = VALUES(difficulty);

-- LBE: tryout pool
INSERT INTO utbk_questions (
    topic_id, assessment_type, position, prompt, option_a, option_b, option_c, option_d,
    correct_option, explanation, difficulty
) VALUES
(@lbe_topic_id, 'tryout', 1, 'The passage says a policy had mixed results. The best conclusion is:', 'Some effects were positive and others negative.', 'Every effect was positive.', 'No data was collected.', 'The policy was identical everywhere.', 'A', '“Mixed results” indicates that outcomes were not uniformly positive or negative.', 'sedang'),
(@lbe_topic_id, 'tryout', 2, 'The phrase ''despite a limited budget'' suggests:', 'The project had unlimited funds.', 'An obstacle was overcome or managed.', 'There was no restriction.', 'Success was impossible.', 'B', '“Despite” introduces a difficulty that did not prevent the project from proceeding.', 'sedang'),
(@lbe_topic_id, 'tryout', 3, 'An article establishes correlation but not causation:', 'Both variables are identical.', 'One variable certainly caused the other.', 'The variables changed together.', 'Neither variable changed.', 'C', 'Correlation shows that variables vary together, but it does not prove that one caused the other.', 'sedang'),
(@lbe_topic_id, 'tryout', 4, 'The word ''scarce'' most nearly means:', 'Dangerous.', 'Abundant.', 'Modern.', 'Limited in supply.', 'D', '“Scarce” means limited in amount or supply.', 'sedang'),
(@lbe_topic_id, 'tryout', 5, 'A graph rises steadily from 2020 to 2022:', 'The measured value increased during that interval.', 'The value fell before 2020.', 'No measurement was taken.', 'The value stayed constant.', 'A', 'An upward graph over that interval indicates an increase in the measured quantity.', 'sedang'),
(@lbe_topic_id, 'tryout', 6, 'The word ''yet'' in ''It is simple, yet expensive'' indicates:', 'An agreement that both are expensive.', 'A contrast between simplicity and expense.', 'A statement that it is free.', 'A claim that expense is impossible.', 'B', '“Yet” introduces a contrast between the two properties.', 'sedang'),
(@lbe_topic_id, 'tryout', 7, 'The author calls an argument ''premature'':', 'It was made after complete testing.', 'It was confirmed by every expert.', 'It was made before enough evidence was available.', 'It was perfectly timed.', 'C', '“Premature” means made too early, before sufficient evidence is available.', 'sedang'),
(@lbe_topic_id, 'tryout', 8, 'A passage lists several examples after a general claim:', 'The examples are unrelated.', 'The examples contradict the claim.', 'The examples replace the claim.', 'The examples illustrate or support the claim.', 'D', 'Examples following a general claim can illustrate or support that claim.', 'sedang'),
(@lbe_topic_id, 'tryout', 9, 'The sentence ''Cooperation is necessary for success'' means:', 'Success depends on cooperation.', 'Cooperation makes success harmful.', 'Success can never involve cooperation.', 'Cooperation is optional.', 'A', 'If cooperation is necessary, success depends on having cooperation.', 'sedang'),
(@lbe_topic_id, 'tryout', 10, 'Which title best fits a passage on water-saving technologies?', 'The History of Mountain Climbing', 'Using Water More Efficiently', 'A Guide to Classroom Posters', 'The Habitats of Desert Birds.', 'B', 'The title names the passage’s central subject: using water more efficiently.', 'sedang'),
(@lbe_topic_id, 'tryout', 11, 'In the report, bus use rose after the city added evening routes, but fuel prices also increased. What is the safest conclusion?', 'Higher fuel prices had no possible effect.', 'Evening routes alone caused the increase.', 'The changes happened together, and either may have influenced bus use.', 'Bus use rose before the routes were added.', 'C', 'Both changes could relate to the increase, so the evidence does not isolate one cause.', 'sedang'),
(@lbe_topic_id, 'tryout', 12, 'A notice says, “Applications must arrive by 5 p.m. on Friday; late submissions will not be reviewed.” What follows?', 'Only paper applications are accepted.', 'Applicants may submit any time next week.', 'The office closes permanently on Friday.', 'An application received after the deadline will be excluded.', 'D', 'The notice explicitly says late submissions will not be reviewed.', 'mudah'),
(@lbe_topic_id, 'tryout', 13, 'The phrase “a modest improvement” most nearly describes a change that is ...', 'small but noticeable.', 'large and unexpected.', 'temporary and harmful.', 'impossible to measure.', 'A', '“Modest” means limited in size or degree, rather than substantial.', 'mudah'),
(@lbe_topic_id, 'tryout', 14, 'A study surveyed 40 volunteers who already use a fitness app. Its results are least certain for ...', 'the volunteers who answered.', 'people who do not use fitness apps.', 'users of the surveyed app.', 'participants who exercise regularly.', 'B', 'The volunteer sample of existing users may not represent people who avoid such apps.', 'sedang'),
(@lbe_topic_id, 'tryout', 15, 'The schedule says the museum is open Tuesday through Sunday and closed on public holidays. When can a visitor be sure it is open?', 'A Sunday public holiday.', 'A Monday that is not a holiday.', 'A Wednesday that is not a public holiday.', 'Any day after closing time.', 'C', 'Wednesday falls within the listed days, provided it is not a public holiday.', 'mudah'),
(@lbe_topic_id, 'tryout', 16, 'A paragraph first describes a failed trial, then explains how the team revised the method. The paragraph mainly shows ...', 'why the trial produced no useful information.', 'that the team abandoned the project.', 'that the original method was already perfect.', 'how an unsuccessful attempt informed a later improvement.', 'D', 'The revision is presented as a response to the earlier failure.', 'sedang'),
(@lbe_topic_id, 'tryout', 17, 'The word “retain” in “the filter can retain fine particles” means ...', 'keep them from passing through.', 'break them into smaller pieces.', 'make them disappear completely.', 'measure their temperature.', 'A', 'A filter retains particles by holding them rather than letting them pass.', 'mudah'),
(@lbe_topic_id, 'tryout', 18, 'A graph uses equal intervals on the horizontal axis but unequal intervals on the vertical axis. A reader should ...', 'assume every visual gap represents the same amount.', 'check the vertical scale before comparing apparent gaps.', 'ignore the axis labels.', 'conclude that the largest bar is inaccurate.', 'B', 'Unequal scale intervals affect how visual differences should be interpreted.', 'menantang'),
(@lbe_topic_id, 'tryout', 19, 'The author writes, “Although the device is inexpensive, its replacement parts are difficult to find.” This indicates ...', 'replacement parts are easy to obtain.', 'the device is expensive to buy and maintain.', 'low purchase cost does not remove a maintenance concern.', 'the device has no practical limitations.', 'C', '“Although” contrasts the low price with the difficulty of obtaining parts.', 'sedang'),
(@lbe_topic_id, 'tryout', 20, 'A school reports that attendance improved in September, but it changed both the bus schedule and the start time that month. What is missing?', 'A definition of attendance.', 'A record of the September calendar.', 'The names of students who attended.', 'Evidence separating the effects of the two changes.', 'D', 'Because two changes occurred together, their individual contributions are unclear.', 'menantang'),
(@lbe_topic_id, 'tryout', 21, 'In a passage, a local shop offers reusable containers and gives customers a discount for returning them. The policy is intended to ...', 'encourage customers to reuse the containers.', 'increase the number of disposable packages.', 'prevent customers from entering the shop.', 'make returned containers more expensive.', 'A', 'The discount rewards customers for returning containers for reuse.', 'mudah'),
(@lbe_topic_id, 'tryout', 22, 'The phrase “in the long run” refers to ...', 'a short delay before an event.', 'a period extending into the future.', 'the physical length of a route.', 'an action repeated every minute.', 'B', 'The phrase refers to effects or developments over an extended period.', 'mudah'),
(@lbe_topic_id, 'tryout', 23, 'A researcher calls the findings “preliminary” and says a larger study is planned. The findings should be treated as ...', 'unrelated to the research question.', 'a final proof that settles the issue.', 'early evidence that needs further investigation.', 'a result that cannot be revised.', 'C', '“Preliminary” signals that the evidence is initial, not conclusive.', 'sedang'),
(@lbe_topic_id, 'tryout', 24, 'A passage states that coastal wetlands absorb some storm water and provide habitat for birds. Which claim is supported?', 'Wetlands are useful only during storms.', 'Wetlands prevent every coastal flood.', 'Birds create all storm water.', 'Wetlands can serve both flood-related and ecological functions.', 'D', 'Both functions are directly described in the passage.', 'sedang'),
(@lbe_topic_id, 'tryout', 25, 'A reviewer praises a book’s clear examples but says its final chapter lacks evidence. The review is best described as ...', 'balanced, noting a strength and a weakness.', 'entirely negative.', 'a summary with no evaluation.', 'proof that the book is inaccurate throughout.', 'A', 'The reviewer gives both positive and critical observations.', 'sedang'),
(@lbe_topic_id, 'tryout', 26, 'The word “sparse” in “the records were sparse for the early years” means the records were ...', 'highly detailed.', 'few or incomplete.', 'recently corrected.', 'available everywhere.', 'B', '“Sparse” describes something that is thinly distributed or limited in amount.', 'mudah'),
(@lbe_topic_id, 'tryout', 27, 'A chart reports percentages but does not state the number of people surveyed. Why does that matter?', 'The chart must be incorrect.', 'Percentages cannot be displayed in a chart.', 'The sample size helps readers judge how much weight to give the percentages.', 'The total number is always exactly one hundred.', 'C', 'Sample size gives context for the reliability and precision of reported percentages.', 'sedang'),
(@lbe_topic_id, 'tryout', 28, 'A town’s recycling rate rose from 20% to 25%. Which interpretation is correct?', 'The rate fell by 5 percentage points.', 'The rate rose by 5 percent of the original value.', 'The rate doubled.', 'The rate rose by 5 percentage points.', 'D', 'The difference between 25% and 20% is five percentage points.', 'sedang'),
(@lbe_topic_id, 'tryout', 29, 'An article quotes a scientist describing one successful pilot project. What should a reader ask before applying the result elsewhere?', 'Whether the new setting has conditions similar to the pilot.', 'Whether the scientist used a long quotation.', 'Whether the article has a photograph.', 'Whether the pilot had a memorable name.', 'A', 'Results may depend on local conditions, so transfer to another setting requires comparison.', 'menantang'),
(@lbe_topic_id, 'tryout', 30, 'The phrase “The clinic extended its hours; consequently, more evening appointments became available.” The connector “consequently” signals ...', 'a contrast with the clinic’s schedule.', 'a result of the extended hours.', 'an example unrelated to the change.', 'a condition that has not occurred.', 'B', '“Consequently” introduces an outcome resulting from the preceding action.', 'mudah')
ON DUPLICATE KEY UPDATE
    prompt = VALUES(prompt),
    option_a = VALUES(option_a),
    option_b = VALUES(option_b),
    option_c = VALUES(option_c),
    option_d = VALUES(option_d),
    correct_option = VALUES(correct_option),
    explanation = VALUES(explanation),
    difficulty = VALUES(difficulty);

-- PM: tryout pool
INSERT INTO utbk_questions (
    topic_id, assessment_type, position, prompt, option_a, option_b, option_c, option_d,
    correct_option, explanation, difficulty
) VALUES
(@pm_topic_id, 'tryout', 1, 'Tiga buku catatan berharga Rp24.000. Dengan harga satuan yang sama, berapa harga lima buku?', 'Rp40.000', 'Rp36.000', 'Rp42.000', 'Rp48.000', 'A', 'Harga satu buku Rp24.000 ÷ 3 = Rp8.000; lima buku berharga Rp40.000.', 'mudah'),
(@pm_topic_id, 'tryout', 2, 'Trapesium memiliki sisi sejajar 10 cm dan 16 cm serta tinggi 5 cm. Luasnya adalah ...', '60 cm²', '65 cm²', '70 cm²', '130 cm²', 'B', 'Luas trapesium = ½ × (10 + 16) × 5 = 65 cm².', 'sedang'),
(@pm_topic_id, 'tryout', 3, 'Sebuah kantong berisi 3 kelereng merah dan 2 biru. Peluang mengambil kelereng merah dalam satu pengambilan adalah ...', '2/5', '1/2', '3/5', '5/3', 'C', 'Ada 3 hasil merah dari 5 kelereng yang peluang terambilnya sama, jadi peluangnya 3/5.', 'mudah'),
(@pm_topic_id, 'tryout', 4, 'Sebuah wadah berisi 2,4 liter air. Volume itu setara dengan ...', '240 mL', '2,4 mL', '24.000 mL', '2.400 mL', 'D', 'Satu liter sama dengan 1.000 mL, sehingga 2,4 liter = 2.400 mL.', 'mudah'),
(@pm_topic_id, 'tryout', 5, 'Median dari data 4, 6, 9, 13, dan 18 adalah ...', '9', '10', '11', '12', 'A', 'Data sudah berurutan dan nilai tengah dari lima data adalah 9.', 'mudah'),
(@pm_topic_id, 'tryout', 6, 'Tarif taksi terdiri atas biaya awal Rp6.000 dan Rp2.500 per kilometer. Biaya perjalanan 8 km adalah ...', 'Rp24.000', 'Rp26.000', 'Rp20.000', 'Rp28.000', 'B', 'Biaya = Rp6.000 + (8 × Rp2.500) = Rp26.000.', 'sedang'),
(@pm_topic_id, 'tryout', 7, 'Harga sebuah jaket Rp200.000 dan mendapat diskon 15%. Harga setelah diskon adalah ...', 'Rp30.000', 'Rp185.000', 'Rp170.000', 'Rp230.000', 'C', 'Diskon 15% adalah Rp30.000; harga setelah diskon Rp200.000 − Rp30.000 = Rp170.000.', 'mudah'),
(@pm_topic_id, 'tryout', 8, 'Panjang dan lebar sebuah persegi panjang berbanding 2:3. Jika kelilingnya 50 cm, luasnya adalah ...', '100 cm²', '125 cm²', '200 cm²', '150 cm²', 'D', 'Jumlah panjang dan lebar 25 cm; lima bagian bernilai 5 cm, jadi sisinya 10 cm dan 15 cm. Luasnya 150 cm².', 'menantang'),
(@pm_topic_id, 'tryout', 9, 'Dua keping uang logam seimbang dilempar bersamaan. Peluang muncul tepat satu sisi gambar adalah ...', '1/2', '1/4', '3/4', '1', 'A', 'Dari GG, GA, AG, AA, dua hasil memuat tepat satu gambar; peluangnya 2/4 = 1/2.', 'sedang'),
(@pm_topic_id, 'tryout', 10, 'Tiket dewasa berharga Rp20.000 dan tiket anak Rp12.000. Harga dua tiket dewasa dan tiga tiket anak adalah ...', 'Rp64.000', 'Rp76.000', 'Rp72.000', 'Rp80.000', 'B', 'Totalnya 2 × Rp20.000 + 3 × Rp12.000 = Rp76.000.', 'mudah'),
(@pm_topic_id, 'tryout', 11, 'Sebanyak 35% dari 480 peserta mendaftar sesi pagi. Berapa peserta yang mendaftar sesi itu?', '144', '160', '168', '180', 'C', '0,35 × 480 = 168 peserta.', 'mudah'),
(@pm_topic_id, 'tryout', 12, 'Pada peta berskala 1:25.000, jarak dua tempat adalah 8 cm. Jarak sebenarnya adalah ...', '0,2 km', '0,8 km', '20 km', '2 km', 'D', 'Jarak sebenarnya 8 × 25.000 = 200.000 cm = 2 km.', 'sedang'),
(@pm_topic_id, 'tryout', 13, 'Sebuah lingkaran berjari-jari 7 cm. Dengan π = 22/7, keliling lingkaran itu adalah ...', '44 cm', '22 cm', '154 cm', '49 cm', 'A', 'Keliling = 2πr = 2 × 22/7 × 7 = 44 cm.', 'mudah'),
(@pm_topic_id, 'tryout', 14, 'Kotak berbentuk balok berukuran 4 cm × 5 cm × 6 cm. Volumenya adalah ...', '60 cm³', '120 cm³', '100 cm³', '240 cm³', 'B', 'Volume balok = 4 × 5 × 6 = 120 cm³.', 'mudah'),
(@pm_topic_id, 'tryout', 15, 'Nilai x yang memenuhi 3(x − 2) = 18 adalah ...', '6', '7', '8', '10', 'C', 'Membagi kedua ruas dengan 3 memberi x − 2 = 6, sehingga x = 8.', 'sedang'),
(@pm_topic_id, 'tryout', 16, 'Rata-rata nilai empat ujian adalah 70. Tiga nilai pertama berjumlah 204. Nilai ujian keempat adalah ...', '72', '70', '74', '76', 'D', 'Jumlah empat nilai 4 × 70 = 280; nilai keempat 280 − 204 = 76.', 'sedang'),
(@pm_topic_id, 'tryout', 17, 'Lima buku berbeda disusun berjajar di rak. Banyak susunan yang mungkin adalah ...', '120', '25', '60', '100', 'A', 'Banyak susunan lima benda berbeda adalah 5! = 120.', 'menantang'),
(@pm_topic_id, 'tryout', 18, 'Sebuah bus menempuh 180 km dalam 3 jam dengan kecepatan rata-rata tetap. Kecepatannya adalah ...', '30 km/jam', '60 km/jam', '90 km/jam', '540 km/jam', 'B', 'Kecepatan rata-rata = jarak ÷ waktu = 180 ÷ 3 = 60 km/jam.', 'mudah'),
(@pm_topic_id, 'tryout', 19, 'Jumlah pengunjung naik dari 80 menjadi 100 orang. Kenaikan itu setara dengan ...', '20%', '20 poin persentase', '25%', '125%', 'C', 'Kenaikan 20 orang dibandingkan jumlah awal 80 adalah 20/80 × 100% = 25%.', 'sedang'),
(@pm_topic_id, 'tryout', 20, 'Satu kartu bernomor 1 sampai 10 diambil secara acak. Peluang mendapat kelipatan 3 adalah ...', '1/10', '1/2', '2/5', '3/10', 'D', 'Kelipatan 3 yang tersedia adalah 3, 6, dan 9, jadi peluangnya 3 dari 10.', 'mudah'),
(@pm_topic_id, 'tryout', 21, 'Empat mesin identik menyelesaikan satu pekerjaan dalam 3 jam. Dengan laju yang sama, dua mesin memerlukan ...', '6 jam', '3 jam', '9 jam', '12 jam', 'A', 'Pekerjaan memerlukan 4 × 3 = 12 jam-mesin; dengan dua mesin waktunya 12 ÷ 2 = 6 jam.', 'menantang'),
(@pm_topic_id, 'tryout', 22, 'Resep untuk 12 muffin membutuhkan 300 gram tepung. Untuk membuat 20 muffin dengan resep sebanding diperlukan ...', '450 gram', '500 gram', '600 gram', '800 gram', 'B', 'Faktor pengali 20/12; tepung yang diperlukan 300 × 20/12 = 500 gram.', 'sedang'),
(@pm_topic_id, 'tryout', 23, 'Barisan aritmetika dimulai 7, 12, 17, ... . Suku ke-10 adalah ...', '47', '50', '52', '55', 'C', 'Suku ke-10 = 7 + 9 × 5 = 52.', 'sedang'),
(@pm_topic_id, 'tryout', 24, 'Luas persegi dengan sisi 5 cm dibandingkan dengan luas persegi yang sisinya 10 cm. Luas kedua adalah ...', 'dua kali luas pertama', 'tiga kali luas pertama', '2,5 kali luas pertama', 'empat kali luas pertama', 'D', 'Sisi menjadi dua kali, sehingga luas menjadi 2² = 4 kali luas semula.', 'sedang'),
(@pm_topic_id, 'tryout', 25, 'Jika y = 3x − 4 dan y = 11, nilai x adalah ...', '5', '7', '3', '15', 'A', '11 = 3x − 4, jadi 3x = 15 dan x = 5.', 'mudah'),
(@pm_topic_id, 'tryout', 26, 'Tangki berkapasitas 30 liter telah berisi 6 liter. Jika air mengalir masuk 4 liter per menit, tangki penuh dalam ...', '5 menit', '6 menit', '7,5 menit', '8 menit', 'B', 'Air yang masih diperlukan 30 − 6 = 24 liter; 24 ÷ 4 = 6 menit.', 'sedang'),
(@pm_topic_id, 'tryout', 27, 'Dua dadu bersisi enam dilempar. Peluang jumlah kedua mata dadu sama dengan 7 adalah ...', '1/12', '1/3', '1/6', '1/2', 'C', 'Ada 6 pasangan berjumlah 7 dari 36 pasangan berpeluang sama, sehingga peluangnya 6/36 = 1/6.', 'menantang'),
(@pm_topic_id, 'tryout', 28, 'Harga barang Rp50.000 naik 12%. Harga setelah kenaikan adalah ...', 'Rp52.000', 'Rp55.000', 'Rp60.000', 'Rp56.000', 'D', 'Kenaikannya 0,12 × Rp50.000 = Rp6.000, sehingga harga baru Rp56.000.', 'mudah'),
(@pm_topic_id, 'tryout', 29, 'Segitiga siku-siku memiliki sisi miring 13 cm dan satu sisi siku-siku 5 cm. Panjang sisi siku-siku lainnya adalah ...', '12 cm', '10 cm', '8 cm', '18 cm', 'A', 'Teorema Pythagoras memberi sisi lain √(13² − 5²) = √144 = 12 cm.', 'sedang'),
(@pm_topic_id, 'tryout', 30, 'Seorang siswa menjawab benar 18 dari 24 soal. Persentase jawaban benarnya adalah ...', '70%', '75%', '80%', '90%', 'B', 'Persentasenya 18/24 × 100% = 75%.', 'mudah')
ON DUPLICATE KEY UPDATE
    prompt = VALUES(prompt),
    option_a = VALUES(option_a),
    option_b = VALUES(option_b),
    option_c = VALUES(option_c),
    option_d = VALUES(option_d),
    correct_option = VALUES(correct_option),
    explanation = VALUES(explanation),
    difficulty = VALUES(difficulty);
