document.querySelectorAll(".site-nav").forEach((nav) => {
	const links = [...nav.querySelectorAll(".site-nav-link")];

	const setActiveLink = (activeLink) => {
		links.forEach((link) => {
			const isActive = link === activeLink;
			link.classList.toggle("is-active", isActive);
			if (isActive) {
				link.setAttribute("aria-current", "page");
			} else {
				link.removeAttribute("aria-current");
			}
		});
	};

	const syncActiveLink = () => {
		const hashLink = links.find((link) => link.hash === window.location.hash);
		if (hashLink) {
			setActiveLink(hashLink);
		}
	};

	links.forEach((link) => {
		link.addEventListener("click", () => setActiveLink(link));
	});
	window.addEventListener("hashchange", syncActiveLink);
	syncActiveLink();
});

document.querySelectorAll("[data-role]").forEach((button) => {
	button.addEventListener("click", () => {
		const loginLayout = button.closest(".login-layout");
		const form = loginLayout.querySelector("[data-login-form]");
		const roleInput = form.querySelector("[data-role-input]");
		const role = button.dataset.role;

		if (!form.hidden && roleInput.value === role) {
			loginLayout.classList.remove("has-selected-role", "is-admin", "is-student");
			loginLayout.querySelectorAll("[data-role]").forEach((option) => {
				option.setAttribute("aria-pressed", "false");
			});
			form.hidden = true;
			form.removeAttribute("data-selected-role");
			roleInput.value = "";
			form.querySelector("[data-register-link]").hidden = true;
			loginLayout.querySelector("[data-role-hint]").hidden = false;
			return;
		}

		loginLayout.classList.add("has-selected-role");
		loginLayout.classList.toggle("is-admin", role === "admin");
		loginLayout.classList.toggle("is-student", role === "student");
		loginLayout.querySelectorAll("[data-role]").forEach((option) => {
			option.setAttribute("aria-pressed", option === button ? "true" : "false");
		});

		roleInput.value = role;
		form.hidden = false;
		form.dataset.selectedRole = role;
		form.querySelector("[data-login-title]").textContent =
			role === "admin" ? "Masuk sebagai admin" : "Masuk sebagai pelajar";
		form.querySelector("[data-login-icon]").textContent = role === "admin" ? "A" : "P";
		const registerLink = form.querySelector("[data-register-link]");
		if (role === "admin") {
			registerLink.hidden = true;
		} else {
			registerLink.hidden = false;
		}
		loginLayout.querySelector("[data-role-hint]").hidden = true;
	});
});

const progressDashboard = document.querySelector("[data-student-progress]");
if (progressDashboard) {
	const statusElement = progressDashboard.querySelector("[data-progress-status]");
	const summaryElement = progressDashboard.querySelector("[data-progress-summary]");
	const listElement = progressDashboard.querySelector("[data-progress-list]");

	const toPercent = (value, total) => total > 0
		? Math.round((value / total) * 100)
		: 0;

	const createProgressStat = (label, value, detail, icon, variant) => {
		const card = document.createElement("article");
		card.className = `progress-stat progress-stat-${variant}`;
		const iconElement = document.createElement("span");
		iconElement.className = "progress-stat-icon";
		iconElement.setAttribute("aria-hidden", "true");
		iconElement.textContent = icon;
		const number = document.createElement("strong");
		const caption = document.createElement("span");
		caption.className = "progress-stat-caption";
		caption.textContent = label;
		const description = document.createElement("small");
		description.textContent = detail;
		const copy = document.createElement("div");
		copy.className = "progress-stat-copy";
		number.textContent = value;
		copy.append(caption, number, description);
		card.append(iconElement, copy);
		return card;
	};

	const createProgressMeter = (label, percent, detail) => {
		const metric = document.createElement("div");
		metric.className = "progress-metric";
		const heading = document.createElement("div");
		heading.className = "progress-metric-heading";
		const title = document.createElement("span");
		title.textContent = label;
		const percentage = document.createElement("strong");
		percentage.textContent = `${percent}%`;
		heading.append(title, percentage);

		const meter = document.createElement("progress");
		meter.className = "subtest-progress-meter";
		meter.max = 100;
		meter.value = percent;
		meter.setAttribute("aria-label", `${label}: ${percent}%`);
		const description = document.createElement("small");
		description.textContent = detail;
		metric.append(heading, meter, description);
		return metric;
	};

	fetch("index.php?api=progress", {
		headers: { Accept: "application/json" },
		credentials: "same-origin",
	})
		.then(async (response) => {
			const result = await response.json();
			if (!response.ok || !result.success || !Array.isArray(result.progress)) {
				throw new Error(result.message || "Progres belajar gagal dimuat.");
			}
			return result.progress;
		})
		.then((progress) => {
			const totals = progress.reduce((sum, item) => ({
				topics: sum.topics + item.topic_count,
				completedTopics: sum.completedTopics + item.completed_topic_count,
				questions: sum.questions + item.question_count,
				answered: sum.answered + item.answered_count,
				correct: sum.correct + item.correct_count,
			}), { topics: 0, completedTopics: 0, questions: 0, answered: 0, correct: 0 });

			summaryElement.replaceChildren(
				createProgressStat(
					"Materi dituntaskan",
					`${toPercent(totals.completedTopics, totals.topics)}%`,
					`${totals.completedTopics} dari ${totals.topics} materi selesai`,
					"✓",
					"lessons"
				),
				createProgressStat(
					"Latihan dikerjakan",
					`${toPercent(totals.answered, totals.questions)}%`,
					`${totals.answered} dari ${totals.questions} soal dijawab`,
					"↗",
					"practice"
				),
				createProgressStat(
					"Akurasi jawaban",
					totals.answered > 0 ? `${toPercent(totals.correct, totals.answered)}%` : "—",
					totals.answered > 0
						? `${totals.correct} dari ${totals.answered} jawaban benar`
						: "Akurasi tampil setelah kamu menjawab soal",
					"%",
					"accuracy"
				)
			);

			listElement.replaceChildren();
			progress.forEach((item) => {
				const card = document.createElement("article");
				card.className = "progress-card";
				const cardHeader = document.createElement("div");
				cardHeader.className = "progress-card-header";
				const heading = document.createElement("h2");
				heading.textContent = `${item.code} · ${item.name}`;
				const status = document.createElement("span");
				const isComplete = item.topic_count > 0
					&& item.completed_topic_count === item.topic_count;
				status.className = `progress-card-status${isComplete ? " is-complete" : ""}`;
				status.textContent = item.topic_count === 0
					? "Segera hadir"
					: isComplete
						? "Tuntas"
						: item.answered_count > 0
							? "Berlangsung"
							: "Belum dimulai";
				cardHeader.append(heading, status);

				const lessonPercent = toPercent(item.completed_topic_count, item.topic_count);
				const exercisePercent = toPercent(item.answered_count, item.question_count);
				const accuracy = item.answered_count > 0
					? `${toPercent(item.correct_count, item.answered_count)}% · ${item.correct_count}/${item.answered_count} benar`
					: "Belum ada hasil latihan";
				const accuracyElement = document.createElement("p");
				accuracyElement.className = "progress-card-accuracy";
				accuracyElement.textContent = `Akurasi latihan: ${accuracy}`;

				card.append(
					cardHeader,
					createProgressMeter(
						"Materi",
						lessonPercent,
						`${item.completed_topic_count} dari ${item.topic_count} topik selesai`
					),
					createProgressMeter(
						"Latihan",
						exercisePercent,
						`${item.answered_count} dari ${item.question_count} soal dijawab`
					),
					accuracyElement
				);
				listElement.append(card);
			});
			statusElement.textContent = "Persentase materi menunjukkan topik yang selesai, sedangkan akurasi dihitung dari jawaban yang sudah diperiksa.";
		})
		.catch((error) => {
			statusElement.textContent = error.message || "Progres belajar gagal dimuat.";
			statusElement.classList.add("is-error");
		});
}

const learningApp = document.querySelector("[data-learning-app]");
if (learningApp) {
	const statusElement = learningApp.querySelector("[data-learning-status]");
	const contentElement = learningApp.querySelector("[data-learning-content]");
	const subtestCatalog = learningApp.querySelector("[data-subtest-catalog]");
	const topicList = learningApp.querySelector("[data-topic-list]");
	const lessonElement = learningApp.querySelector("[data-lesson-content]");
	const exerciseElement = learningApp.querySelector("[data-exercise-content]");
	const discussionElement = learningApp.querySelector("[data-discussion-content]");
	const tryoutElement = learningApp.querySelector("[data-tryout-content]");
	const roadmapElement = learningApp.querySelector("[data-learning-roadmap]");
	const stageButtons = [...learningApp.querySelectorAll("[data-learning-step]")];
	const questionList = learningApp.querySelector("[data-question-list]");
	const tryoutQuestionList = learningApp.querySelector("[data-tryout-question-list]");
	const discussionList = learningApp.querySelector("[data-discussion-list]");
	const completeLessonButton = learningApp.querySelector("[data-complete-lesson]");
	const lessonProgressElement = learningApp.querySelector("[data-lesson-progress]");
	const csrfToken = document.querySelector('input[name="csrf_token"]')?.value;
	let learningData;
	let tryoutTimerId = null;
	let finishingTryout = false;

	const createVisualFigure = (title, description) => {
		const figure = document.createElement("figure");
		figure.className = "lesson-visual";
		const caption = document.createElement("figcaption");
		caption.textContent = title;
		const descriptionElement = document.createElement("p");
		descriptionElement.className = "lesson-visual-description";
		descriptionElement.textContent = description;
		figure.append(caption, descriptionElement);
		return figure;
	};

	const createVisualSvg = (label) => {
		const svg = document.createElementNS("http://www.w3.org/2000/svg", "svg");
		svg.setAttribute("viewBox", "0 0 360 220");
		svg.setAttribute("role", "img");
		svg.setAttribute("aria-label", label);
		return svg;
	};

	const addVisualFlow = (container, steps, labels) => {
		const flow = document.createElement("div");
		flow.className = "lesson-visual-flow";
		steps.forEach((step, index) => {
			const card = document.createElement("div");
			card.className = "lesson-visual-step";
			const label = document.createElement("strong");
			label.textContent = step[0];
			const text = document.createElement("span");
			text.textContent = step[1];
			card.append(label, text);
			flow.append(card);
			if (index < steps.length - 1) {
				const arrow = document.createElement("span");
				arrow.className = "lesson-visual-arrow";
				arrow.setAttribute("aria-hidden", "true");
				arrow.textContent = "→";
				flow.append(arrow);
			}
		});
		container.append(flow);
		if (labels) {
			const note = document.createElement("p");
			note.className = "lesson-visual-note";
			note.textContent = labels;
			container.append(note);
		}
	};

	const renderLinearGraph = (figure) => {
		const svg = createVisualSvg("Grafik fungsi linear y sama dengan m x ditambah b");
		const svgNode = (name, attributes) => {
			const node = document.createElementNS("http://www.w3.org/2000/svg", name);
			Object.entries(attributes).forEach(([key, value]) => node.setAttribute(key, String(value)));
			return node;
		};
		const xAt = (x) => 36 + (x + 5) * 28.8;
		const yAt = (y) => 110 - y * 8;
		for (let x = -5; x <= 5; x += 1) {
			svg.append(svgNode("line", {
				x1: xAt(x), y1: 30, x2: xAt(x), y2: 190,
				class: x === 0 ? "visual-axis" : "visual-grid",
			}));
		}
		for (let y = -10; y <= 10; y += 2) {
			svg.append(svgNode("line", {
				x1: 36, y1: yAt(y), x2: 324, y2: yAt(y),
				class: y === 0 ? "visual-axis" : "visual-grid",
			}));
		}
		for (let x = -4; x <= 4; x += 2) {
			const label = svgNode("text", {
				x: xAt(x), y: 207, class: "visual-tick-label", "text-anchor": "middle",
			});
			label.textContent = String(x);
			svg.append(label);
		}
		for (let y = -8; y <= 8; y += 4) {
			if (y !== 0) {
				const label = svgNode("text", {
					x: xAt(0) - 6, y: yAt(y) + 3, class: "visual-tick-label", "text-anchor": "end",
				});
				label.textContent = String(y);
				svg.append(label);
			}
		}
		[
			{ text: "x", x: 334, y: 114 },
			{ text: "y", x: 184, y: 23 },
		].forEach((item) => {
			const label = svgNode("text", { x: item.x, y: item.y, class: "visual-tick-label" });
			label.textContent = item.text;
			svg.append(label);
		});
		const graph = svgNode("path", { class: "visual-graph-line" });
		const point = svgNode("circle", { class: "visual-graph-point", r: 5 });
		svg.append(graph, point);

		const controls = document.createElement("div");
		controls.className = "lesson-visual-controls";
		const slopeLabel = document.createElement("label");
		slopeLabel.textContent = "Gradien (m)";
		const slopeInput = document.createElement("input");
		slopeInput.type = "range";
		slopeInput.min = "-3";
		slopeInput.max = "3";
		slopeInput.step = "1";
		slopeInput.value = "2";
		slopeInput.setAttribute("aria-label", "Atur gradien garis");
		slopeLabel.append(slopeInput);

		const interceptLabel = document.createElement("label");
		interceptLabel.textContent = "Titik potong y (b)";
		const interceptInput = document.createElement("input");
		interceptInput.type = "range";
		interceptInput.min = "-4";
		interceptInput.max = "4";
		interceptInput.step = "1";
		interceptInput.value = "1";
		interceptInput.setAttribute("aria-label", "Atur titik potong sumbu y");
		interceptLabel.append(interceptInput);
		const readout = document.createElement("output");
		readout.className = "lesson-visual-readout";
		controls.append(slopeLabel, interceptLabel, readout);
		const update = () => {
			const slope = Number(slopeInput.value);
			const intercept = Number(interceptInput.value);
			graph.setAttribute("d", `M ${xAt(-5)} ${yAt(slope * -5 + intercept)} L ${xAt(5)} ${yAt(slope * 5 + intercept)}`);
			point.setAttribute("cx", String(xAt(2)));
			point.setAttribute("cy", String(yAt(slope * 2 + intercept)));
			const sign = intercept < 0 ? "−" : "+";
			readout.textContent = `y = ${slope}x ${sign} ${Math.abs(intercept)} · saat x = 2, y = ${slope * 2 + intercept}`;
			svg.setAttribute("aria-label", `Grafik garis y sama dengan ${slope} x ditambah ${intercept}`);
		};
		slopeInput.addEventListener("input", update);
		interceptInput.addEventListener("input", update);
		update();
		figure.append(svg, controls);
	};

	const renderQuadraticGraph = (figure) => {
		const svg = createVisualSvg("Grafik parabola y sama dengan x kuadrat dikurangi 4 x ditambah 3");
		const svgNode = (name, attributes) => {
			const node = document.createElementNS("http://www.w3.org/2000/svg", name);
			Object.entries(attributes).forEach(([key, value]) => node.setAttribute(key, String(value)));
			return node;
		};
		const xAt = (x) => 36 + (x + 1) * 48;
		const yAt = (y) => 30 + (10 - y) * 16;
		for (let x = -1; x <= 5; x += 1) {
			svg.append(svgNode("line", {
				x1: xAt(x), y1: 30, x2: xAt(x), y2: 222,
				class: x === 0 ? "visual-axis" : "visual-grid",
			}));
		}
		for (let y = -2; y <= 10; y += 2) {
			svg.append(svgNode("line", {
				x1: 36, y1: yAt(y), x2: 324, y2: yAt(y),
				class: y === 0 ? "visual-axis" : "visual-grid",
			}));
			if (y !== -2) {
				const label = svgNode("text", {
					x: 30, y: yAt(y) + 3, class: "visual-tick-label", "text-anchor": "end",
				});
				label.textContent = String(y);
				svg.append(label);
			}
		}
		for (let x = -1; x <= 5; x += 1) {
			const label = svgNode("text", {
				x: xAt(x), y: 216, class: "visual-tick-label", "text-anchor": "middle",
			});
			label.textContent = String(x);
			svg.append(label);
		}
		const points = [];
		for (let x = -1; x <= 5.001; x += 0.1) {
			const y = x * x - 4 * x + 3;
			points.push(`${points.length === 0 ? "M" : "L"} ${xAt(x)} ${yAt(y)}`);
		}
		svg.append(svgNode("path", { d: points.join(" "), class: "visual-graph-curve" }));
		[
			{ x: 1, y: 0, label: "akar 1" },
			{ x: 3, y: 0, label: "akar 3" },
			{ x: 2, y: -1, label: "puncak (2, -1)" },
		].forEach((item) => {
			svg.append(svgNode("circle", {
				cx: xAt(item.x), cy: yAt(item.y), r: 5, class: "visual-graph-point",
			}));
			const label = svgNode("text", {
				x: xAt(item.x), y: yAt(item.y) - 10, class: "visual-graph-label",
				"text-anchor": "middle",
			});
			label.textContent = item.label;
			svg.append(label);
		});
		figure.append(svg);
	};

	const renderNumberLines = (figure) => {
		const svg = createVisualSvg("Dua garis bilangan untuk domain fungsi");
		const svgNode = (name, attributes) => {
			const node = document.createElementNS("http://www.w3.org/2000/svg", name);
			Object.entries(attributes).forEach(([key, value]) => node.setAttribute(key, String(value)));
			return node;
		};
		[75, 165].forEach((y) => svg.append(svgNode("line", {
			x1: 55, y1: y, x2: 320, y2: y, class: "visual-number-line",
		})));
		for (let value = -4; value <= 5; value += 1) {
			const x = 65 + (value + 4) * 28;
			[75, 165].forEach((y) => svg.append(svgNode("line", {
				x1: x, y1: y - 5, x2: x, y2: y + 5, class: "visual-number-tick",
			})));
			const label = svgNode("text", { x, y: 60, class: "visual-graph-label", "text-anchor": "middle" });
			label.textContent = String(value);
			svg.append(label);
		}
		svg.append(
			svgNode("circle", { cx: 317, cy: 75, r: 7, class: "visual-open-point" }),
			svgNode("circle", { cx: 205, cy: 165, r: 7, class: "visual-closed-point" })
		);
		const first = svgNode("text", { x: 55, y: 37, class: "visual-graph-label" });
		first.textContent = "x ≠ 5";
		const second = svgNode("text", { x: 55, y: 127, class: "visual-graph-label" });
		second.textContent = "x ≥ 1";
		svg.append(first, second);
		figure.append(svg);
	};

	const renderLessonVisual = (type) => {
		const titleMap = {
			"function-mapping": ["Fungsi sebagai mesin input-output", "Setiap input memiliki tepat satu output. Input berbeda boleh menghasilkan output yang sama."],
			"linear-function": ["Grafik fungsi linear", "Geser gradien dan titik potong. Perhatikan bagaimana perubahan parameter mengubah kemiringan dan posisi garis."],
			"quadratic-function": ["Menjelajahi grafik fungsi kuadrat", "Grafik y = x^2 - 4x + 3 memiliki akar di 1 dan 3 serta titik puncak di (2, -1)."],
			"function-composition": ["Urutan komposisi fungsi", "Keluaran fungsi bagian dalam menjadi masukan bagi fungsi berikutnya."],
			"number-line": ["Membaca batas domain", "Lingkaran kosong berarti batas dikecualikan; titik penuh berarti batas termasuk."],
			"sequence-pattern": ["Pola dan selisih berurutan", "Periksa perubahan antar-suku sebelum menebak aturan berikutnya."],
			"logic-chain": ["Dari premis ke kesimpulan", "Kesimpulan hanya sah jika mengikuti premis dan aturan yang diberikan."],
			"ratio-table": ["Membandingkan besaran senilai", "Jika perbandingan tetap, nilai satu besaran berubah sebanding dengan besaran lainnya."],
			"claim-evidence": ["Memeriksa kekuatan argumen", "Klaim harus didukung bukti yang relevan; simpulan tidak boleh lebih luas daripada bukti."],
			"claim-evidence-en": ["Checking an argument", "A claim needs relevant evidence, and a conclusion should not exceed what the evidence supports."],
			"word-context": ["Menemukan makna melalui petunjuk", "Gabungkan konteks kalimat, petunjuk sekitar, dan calon makna sebelum memutuskan."],
			"word-context-en": ["Using context clues", "Combine sentence context and nearby clues before choosing a possible meaning."],
			"inference-ladder": ["Tangga inferensi", "Bergerak dari petunjuk yang tertulis menuju simpulan yang tetap berada dalam batas bukti."],
			"inference-ladder-en": ["Inference ladder", "Move from details in the passage to the narrowest conclusion they support."],
			"paragraph-map": ["Peta gagasan paragraf", "Gagasan utama merangkum fokus; rincian menjelaskan atau mendukungnya."],
			"paragraph-map-en": ["Paragraph idea map", "The main idea states the focus; supporting details explain or develop it."],
			"data-chart": ["Membaca data dengan cermat", "Periksa judul, kategori, satuan, dan skala sebelum membandingkan nilai."],
			"data-chart-en": ["Reading data carefully", "Check the title, categories, units, and scale before comparing values."],
			"model-cycle": ["Siklus pemodelan matematika", "Model adalah penyederhanaan; hasil hitung perlu diterjemahkan kembali ke situasi awal."],
			"geometry-triangle": ["Melihat hubungan sisi segitiga", "Pada segitiga siku-siku 3-4-5, sisi miring memenuhi 3^2 + 4^2 = 5^2."],
			"story-arc": ["Mengikuti perkembangan cerita", "Perhatikan perubahan dari situasi awal, konflik, pilihan tokoh, hingga akibatnya."],
		};
		const title = titleMap[type];
		if (!title) {
			return null;
		}
		const figure = createVisualFigure(title[0], title[1]);
		figure.classList.add(`lesson-visual-${type}`);
		const addNode = (tag, className, text) => {
			const node = document.createElement(tag);
			if (className) {
				node.className = className;
			}
			if (text) {
				node.textContent = text;
			}
			return node;
		};
		const flow = (steps, note) => addVisualFlow(figure, steps, note);

		switch (type) {
			case "function-mapping":
				flow([
					["Input", "x = 0"],
					["Aturan", "f(x) = 2x + 1"],
					["Output", "f(0) = 1"],
				], "Input x = 2 menghasilkan 5; setiap input tetap memiliki satu output.");
				break;
			case "linear-function":
				renderLinearGraph(figure);
				break;
			case "quadratic-function":
				renderQuadraticGraph(figure);
				break;
			case "function-composition":
				flow([
					["Masukkan", "x = 5"],
					["Kerjakan g", "g(5) = 3"],
					["Lanjutkan ke f", "f(3) = 7"],
				], "(f o g)(5) = f(g(5)) = 7.");
				break;
			case "number-line":
				renderNumberLines(figure);
				break;
			case "sequence-pattern": {
				const sequence = addNode("div", "lesson-sequence");
				["2", "6", "12", "20", "30", "42"].forEach((value) => {
					sequence.append(addNode("span", "lesson-sequence-value", value));
				});
				const differences = addNode("div", "lesson-sequence-differences");
				["+4", "+6", "+8", "+10", "+12"].forEach((value) => {
					differences.append(addNode("span", "", value));
				});
				figure.append(sequence, differences);
				break;
			}
			case "logic-chain":
				flow([
					["Premis", "Semua anggota terdaftar mendapat kartu."],
					["Fakta", "Rani terdaftar."],
					["Kesimpulan", "Rani mendapat kartu."],
				]);
				break;
			case "ratio-table": {
				const table = addNode("table", "lesson-visual-table");
				const head = addNode("thead");
				const headerRow = addNode("tr");
				["Porsi", "Bahan"].forEach((text) => headerRow.append(addNode("th", "", text)));
				head.append(headerRow);
				const body = addNode("tbody");
				[["4", "300 g"], ["10", "750 g"]].forEach((row) => {
					const tableRow = addNode("tr");
					row.forEach((text) => tableRow.append(addNode("td", "", text)));
					body.append(tableRow);
				});
				table.append(head, body);
				figure.append(table, addNode("p", "lesson-visual-note", "Faktor skala = 10 / 4 = 2,5; 300 g x 2,5 = 750 g."));
				break;
			}
			case "claim-evidence":
				flow([
					["Klaim", "Perpustakaan lebih ramai pada akhir pekan."],
					["Bukti", "Catatan kunjungan pada periode yang sama."],
					["Batas", "Data kunjungan belum menjelaskan penyebabnya."],
				]);
				break;
			case "claim-evidence-en":
				flow([
					["Claim", "The library is busier on weekends."],
					["Evidence", "Visitor records from the same period."],
					["Limit", "The records do not explain the cause."],
				]);
				break;
			case "story-arc":
				flow([
					["Situasi awal", "Kenali tokoh dan latar."],
					["Konflik", "Temukan masalah utama."],
					["Pilihan", "Perhatikan tindakan tokoh."],
					["Akibat", "Tafsirkan perubahan dan nilai."],
				]);
				break;
			case "word-context":
				flow([
					["Kalimat", "Jalan itu terjal; kendaraan bergerak perlahan saat menanjak."],
					["Petunjuk", "Menanjak dan bergerak perlahan."],
					["Makna", "Memiliki kemiringan yang tajam."],
				]);
				break;
			case "word-context-en":
				flow([
					["Sentence", "The soil was barren; few plants survived."],
					["Clue", "Few plants survived."],
					["Meaning", "Unable to support much plant growth."],
				]);
				break;
			case "inference-ladder":
			case "inference-ladder-en":
				flow(type.endsWith("-en")
					? [["Detail", "The library is busy on weekends."], ["Clue", "More books are borrowed."], ["Inference", "Visits and borrowing increased then."]]
					: [["Petunjuk", "Perpustakaan ramai pada akhir pekan."], ["Bukti", "Peminjaman juga meningkat."], ["Inferensi", "Kunjungan dan peminjaman naik pada periode itu."]]);
				break;
			case "paragraph-map":
				flow([
					["Gagasan utama", "Ruang hijau kota memberi manfaat bagi warga."],
					["Dukungan 1", "Menyediakan ruang beraktivitas."],
					["Dukungan 2", "Membantu menurunkan suhu lingkungan."],
				]);
				break;
			case "paragraph-map-en":
				flow([
					["Main idea", "Urban green spaces benefit residents."],
					["Support 1", "They provide places for activity."],
					["Support 2", "They can cool nearby areas."],
				]);
				break;
			case "data-chart":
			case "data-chart-en": {
				const isEnglish = type.endsWith("-en");
				const data = isEnglish
					? [["North", 28], ["Central", 42], ["South", 35]]
					: [["Senin", 28], ["Rabu", 42], ["Jumat", 35]];
				const chart = addNode("div", "lesson-data-chart");
				chart.setAttribute("role", "img");
				chart.setAttribute("aria-label", isEnglish
					? "Values are 28 for North, 42 for Central, and 35 for South."
					: "Nilai Senin 28, Rabu 42, dan Jumat 35.");
				data.forEach(([label, value]) => {
					const row = addNode("div", "lesson-data-row");
					const name = addNode("span", "lesson-data-label", label);
					const track = addNode("span", "lesson-data-track");
					const bar = addNode("span", "lesson-data-bar");
					bar.style.width = `${Number(value) / 50 * 100}%`;
					track.append(bar);
					row.append(name, track, addNode("strong", "lesson-data-value", String(value)));
					chart.append(row);
				});
				figure.append(chart);
				break;
			}
			case "model-cycle":
				flow([
					["Situasi", "Apa yang diketahui dan ditanyakan?"],
					["Model", "Pilih diagram, tabel, atau persamaan."],
					["Hitung", "Gunakan strategi dan satuan yang tepat."],
					["Tafsirkan", "Apa arti hasil di situasi awal?"],
				]);
				break;
			case "geometry-triangle": {
				const svg = createVisualSvg("Segitiga siku-siku dengan sisi 3, 4, dan 5 satuan");
				const svgNode = (name, attributes) => {
					const node = document.createElementNS("http://www.w3.org/2000/svg", name);
					Object.entries(attributes).forEach(([key, value]) => node.setAttribute(key, String(value)));
					return node;
				};
				svg.append(
					svgNode("path", { d: "M 72 190 L 288 190 L 288 28 Z", class: "visual-triangle" }),
					svgNode("path", { d: "M 272 190 L 272 174 L 288 174", class: "visual-right-angle" })
				);
				[
					["4 satuan", 176, 211],
					["3 satuan", 300, 112],
					["5 satuan", 164, 92],
				].forEach(([text, x, y]) => {
					const label = svgNode("text", { x, y, class: "visual-graph-label", "text-anchor": "middle" });
					label.textContent = text;
					svg.append(label);
				});
				figure.append(svg);
				break;
			}
		}
		return figure;
	};

	const appendTextParagraphs = (container, text, className) => {
		text.split(/\n\s*\n/).filter(Boolean).forEach((part) => {
			const visualMatch = part.trim().match(/^\[\[visual:([a-z0-9-]+)\]\]$/);
			if (visualMatch) {
				const visual = renderLessonVisual(visualMatch[1]);
				if (visual) {
					container.append(visual);
				} else {
					container.appendChild(createVisualFigure(
						"Visualisasi belum tersedia",
						`Komponen visual "${visualMatch[1]}" perlu ditinjau sebelum ditampilkan.`
					));
				}
				return;
			}
			const paragraph = document.createElement("p");
			paragraph.className = className;
			paragraph.textContent = part;
			container.append(paragraph);
		});
	};

	const updateExerciseProgress = (progress, saved = false) => {
		const progressElement = learningApp.querySelector("[data-exercise-progress]");
		progressElement.textContent =
			`${progress.answered_count} dari ${progress.question_count} soal dijawab`;
		learningApp.querySelector('[data-step-meta="exercise"]').textContent =
			`${progress.question_count} soal · ${progress.answered_count} dijawab`;
		if (progress.complete) {
			statusElement.textContent =
				"Semua jawaban tersimpan. Pembahasan soal sekarang terbuka.";
		} else {
			statusElement.textContent = saved
				? `Jawaban tersimpan. Selesaikan ${progress.question_count - progress.answered_count} soal lagi untuk membuka pembahasan.`
				: `Simpan jawaban untuk membuka pembahasan (${progress.answered_count}/${progress.question_count}).`;
		}
		updateTopicProgress();
	};

	const updateTopicProgress = () => {
		const progressElement = topicList.querySelector("[data-topic-progress]");
		if (!progressElement || !learningData || !learningData.topic) {
			return;
		}

		const topic = learningData.topic;
		progressElement.textContent = topic.lesson_completed
			? `Materi selesai · ${topic.answered_count} dari ${topic.question_count} soal dijawab`
			: `${topic.question_count} soal latihan · materi belum ditandai selesai`;
	};

	const setLearningStage = (stage) => {
		if (!learningData || !learningData.topic) {
			return;
		}
		const hasCompletedExercise = learningData.topic.question_count > 0
			&& learningData.topic.answered_count >= learningData.topic.question_count;
		if (stage === "exercise" && !learningData.topic.lesson_completed) {
			return;
		}
		if (stage === "discussion" && !hasCompletedExercise) {
			return;
		}
		if (stage === "tryout" && (!learningData.tryout || !learningData.tryout.available)) {
			return;
		}

		lessonElement.hidden = stage !== "lesson";
		exerciseElement.hidden = stage !== "exercise";
		discussionElement.hidden = stage !== "discussion";
		tryoutElement.hidden = stage !== "tryout";
		stageButtons.forEach((button) => {
			const isActive = button.dataset.learningStep === stage;
			button.setAttribute("aria-pressed", String(isActive));
			button.classList.toggle(
				"is-complete",
				(button.dataset.learningStep === "lesson" && learningData.topic.lesson_completed)
				|| (button.dataset.learningStep === "exercise" && hasCompletedExercise)
				|| (button.dataset.learningStep === "discussion" && hasCompletedExercise)
			);
		});
	};

	const renderSubtestCatalog = (subtests, selectedSlug) => {
		subtestCatalog.replaceChildren();
		subtests.forEach((subtest) => {
			const card = document.createElement("button");
			card.className = "subtest-card";
			card.type = "button";
			card.dataset.subtestSlug = subtest.slug;
			card.setAttribute("aria-pressed", String(subtest.slug === selectedSlug));

			const group = document.createElement("span");
			group.className = "subtest-card-group";
			group.textContent = subtest.test_group;
			const heading = document.createElement("strong");
			heading.className = "subtest-card-title";
			heading.textContent = `${subtest.code} · ${subtest.name}`;
			const format = document.createElement("span");
			format.className = "subtest-card-format";
			format.textContent =
				`${subtest.official_question_count} soal · ${subtest.official_duration_minutes} menit`;
			const status = document.createElement("span");
			status.className = `subtest-card-status ${subtest.topic_count > 0 ? "is-ready" : ""}`;
			status.textContent = subtest.topic_count > 0 ? "Materi tersedia" : "Segera hadir";
			card.append(group, heading, format, status);
			subtestCatalog.append(card);
		});
	};

	const renderQuestions = (questions, list = questionList, type = "practice", readOnly = false) => {
		list.replaceChildren();
		questions.forEach((question) => {
			const card = document.createElement("article");
			card.className = "question-card";
			card.dataset.questionId = String(question.id);
			card.dataset.assessmentType = type;

			const heading = document.createElement("p");
			heading.className = "question-number";
			heading.textContent = `Soal ${question.position}`;
			const prompt = document.createElement("p");
			prompt.className = "question-prompt";
			prompt.textContent = question.prompt;
			const options = document.createElement("div");
			options.className = "question-options";

			Object.entries(question.options).forEach(([key, value]) => {
				const label = document.createElement("label");
				const input = document.createElement("input");
				input.type = "radio";
				input.name = `question-${question.id}`;
				input.value = key;
				input.checked = question.selected_option === key;
				input.disabled = readOnly;
				const text = document.createElement("span");
				text.textContent = `${key}. ${value}`;
				label.append(input, text);
				options.append(label);
			});

			const submitButton = document.createElement("button");
			submitButton.className = "auth-submit question-submit";
			submitButton.type = "button";
			submitButton.dataset.submitAnswer = "";
			submitButton.textContent = question.selected_option ? "Perbarui jawaban" : "Simpan jawaban";
			submitButton.hidden = readOnly;

			const feedback = document.createElement("div");
			feedback.className = "question-feedback";
			feedback.dataset.questionFeedback = "";
			feedback.setAttribute("role", "status");
			feedback.hidden = true;

			card.append(heading, prompt, options, submitButton, feedback);
			list.append(card);
		});
	};

	const renderDiscussion = (
		questions,
		correctCount,
		list = discussionList,
		scoreElement = learningApp.querySelector("[data-discussion-score]")
	) => {
		list.replaceChildren();
		questions.forEach((question) => {
			const card = document.createElement("article");
			card.className = "discussion-card";
			const heading = document.createElement("p");
			heading.className = "question-number";
			heading.textContent = `Pembahasan soal ${question.position}`;
			const prompt = document.createElement("p");
			prompt.className = "question-prompt";
			prompt.textContent = question.prompt;
			const options = document.createElement("div");
			options.className = "discussion-options";

			Object.entries(question.options).forEach(([key, value]) => {
				const option = document.createElement("div");
				option.className = "discussion-option";
				if (key === question.correct_option) {
					option.classList.add("is-correct");
				}
				if (key === question.selected_option) {
					option.classList.add("is-selected");
				}
				const text = document.createElement("span");
				text.textContent = `${key}. ${value}`;
				option.append(text);
				if (key === question.correct_option || key === question.selected_option) {
					const marker = document.createElement("strong");
					marker.textContent = key === question.correct_option
						? "Jawaban benar"
						: "Jawabanmu";
					option.append(marker);
				}
				options.append(option);
			});

			const feedback = document.createElement("div");
			feedback.className = `question-feedback ${question.is_correct ? "is-correct" : "is-incorrect"}`;
			const result = document.createElement("strong");
			result.textContent = question.is_correct
				? "Jawabanmu tepat."
				: question.selected_option
					? `Jawabanmu belum tepat. Jawaban benar: ${question.correct_option}.`
					: `Soal tidak dijawab. Jawaban benar: ${question.correct_option}.`;
			const explanation = document.createElement("p");
			explanation.textContent = question.explanation;
			feedback.append(result, explanation);
			card.append(heading, prompt, options, feedback);
			list.append(card);
		});

		if (scoreElement) {
			scoreElement.textContent =
				`${correctCount} dari ${questions.length} benar · ${questions.length > 0
					? Math.round((correctCount / questions.length) * 100)
					: 0}%`;
		}
	};

	const renderLearning = (result, preferredStage) => {
		if (tryoutTimerId !== null) {
			window.clearInterval(tryoutTimerId);
			tryoutTimerId = null;
		}
		learningData = result;
		contentElement.hidden = false;
		statusElement.textContent = "";
		statusElement.classList.remove("is-error");
		renderSubtestCatalog(result.subtests, result.subtest.slug);

		const overview = learningApp.querySelector("[data-subtest-overview]");
		const overviewTitle = document.createElement("h3");
		overviewTitle.textContent = `${result.subtest.code} · ${result.subtest.name}`;
		const overviewDescription = document.createElement("p");
		overviewDescription.textContent =
			`${result.subtest.test_group} · Format UTBK-SNBT 2026: ${result.subtest.official_question_count} soal dalam ${result.subtest.official_duration_minutes} menit. ${result.subtest.description}`;
		overview.replaceChildren(overviewTitle, overviewDescription);
		learningApp.querySelector("[data-tryout-title]").textContent =
			`Tryout ${result.subtest.code} belum tersedia`;
		learningApp.querySelector("[data-tryout-description]").textContent =
			"Tryout akan dibuka setelah cakupan materi dan bank soal subtes ini siap.";

		topicList.replaceChildren();
		result.topics.forEach((topic, index) => {
			const card = document.createElement("article");
			card.className = "topic-card";
			const title = document.createElement("h3");
			title.textContent = `${index + 1}. ${topic.category_name} · ${topic.title}`;
			const summary = document.createElement("p");
			const isCurrentTopic = result.topic && topic.id === result.topic.id;
			const isExerciseComplete = topic.question_count > 0
				&& topic.answered_count >= topic.question_count;
			summary.textContent = topic.lesson_completed
				? isExerciseComplete
					? "Latihan selesai. Tinjau pembahasan untuk memperkuat pemahamanmu."
					: "Materi selesai. Lanjutkan latihan untuk mengukur pemahamanmu."
				: "Mulai dari materi, pahami konsepnya, lalu lanjutkan ke latihan.";
			const progress = document.createElement("span");
			progress.className = "topic-progress";
			progress.dataset.topicProgress = "";
			progress.textContent = topic.lesson_completed
				? `Materi selesai · ${topic.answered_count} dari ${topic.question_count} soal dijawab`
				: `${topic.question_count} soal latihan · materi belum ditandai selesai`;
			const action = document.createElement("button");
			action.className = "topic-action";
			action.type = "button";
			action.dataset.topicAction = "";
			action.disabled = !isCurrentTopic;
			action.textContent = !isCurrentTopic
				? "Segera hadir"
				: topic.lesson_completed
					? isExerciseComplete ? "Lihat pembahasan" : "Lanjutkan latihan"
					: "Mulai materi";
			card.append(title, summary, progress, action);
			topicList.append(card);
		});

		if (!result.topic) {
			const empty = document.createElement("article");
			empty.className = "subtest-empty";
			const heading = document.createElement("h3");
			heading.textContent = `Materi ${result.subtest.name} sedang disiapkan`;
			const description = document.createElement("p");
			description.textContent =
				"Subtes ini sudah masuk ke peta belajar. Materi dan soal orisinalnya akan ditambahkan setelah disusun dan ditinjau pengajar.";
			empty.append(heading, description);
			topicList.append(empty);
			roadmapElement.hidden = true;
			lessonElement.hidden = true;
			exerciseElement.hidden = true;
			discussionElement.hidden = true;
			discussionList.replaceChildren();
			learningApp.querySelector("[data-tryout-lock]").hidden = false;
			return;
		}

		const topic = result.topic;
		roadmapElement.hidden = false;
		learningApp.querySelector('[data-step-meta="lesson"]').textContent =
			`${result.sections.length} bagian materi`;
		learningApp.querySelector('[data-step-meta="exercise"]').textContent =
			`${topic.question_count} soal · ${topic.answered_count} dijawab`;
		const exerciseStep = learningApp.querySelector('[data-learning-step="exercise"]');
		exerciseStep.disabled = !topic.lesson_completed;
		const hasCompletedExercise = topic.question_count > 0
			&& topic.answered_count >= topic.question_count;
		const discussionStep = learningApp.querySelector('[data-learning-step="discussion"]');
		discussionStep.disabled = !hasCompletedExercise;
		learningApp.querySelector('[data-step-meta="discussion"]').textContent =
			hasCompletedExercise ? "Semua soal selesai · lihat ulasan" : "Selesaikan semua soal untuk membuka";
		const tryoutStep = learningApp.querySelector('[data-learning-step="tryout"]');
		tryoutStep.disabled = !result.tryout_available || !hasCompletedExercise;
		learningApp.querySelector('[data-step-meta="tryout"]').textContent =
			!result.tryout_available
				? "Bank soal belum lengkap"
				: hasCompletedExercise ? "Paket resmi · acak per peserta" : "Selesaikan latihan terlebih dahulu";
		learningApp.querySelector("[data-topic-category]").textContent = topic.category_name;
		learningApp.querySelector("[data-topic-title]").textContent = topic.title;
		learningApp.querySelector("[data-topic-summary]").textContent = topic.summary;
		learningApp.querySelector("[data-review-status]").textContent =
			topic.review_status === "reviewed" ? "Ditinjau pengajar" : "Draf awal · perlu tinjauan pengajar";

		const sectionsContainer = learningApp.querySelector("[data-lesson-sections]");
		sectionsContainer.replaceChildren();
		const visitedLessonSections = new Set();
		const updateLessonCompletionState = () => {
			const sectionCount = result.sections.length;
			const allSectionsVisited = sectionCount > 0
				&& visitedLessonSections.size === sectionCount;
			completeLessonButton.disabled = topic.lesson_completed || !allSectionsVisited;
			lessonProgressElement.classList.toggle(
				"is-complete",
				topic.lesson_completed || allSectionsVisited
			);
			lessonProgressElement.textContent = topic.lesson_completed
				? "Materi selesai. Latihan soal sudah terbuka."
				: sectionCount === 0
					? "Materi belum tersedia untuk topik ini."
					: allSectionsVisited
						? "Semua bagian sudah dibuka. Tandai materi selesai untuk membuka latihan soal."
						: `Buka semua bagian materi untuk membuka latihan soal (${visitedLessonSections.size}/${sectionCount}).`;
		};
		result.sections.forEach((section, index) => {
			const sectionElement = document.createElement("details");
			sectionElement.className = "lesson-section";
			sectionElement.open = index < 2;
			if (sectionElement.open) {
				visitedLessonSections.add(index);
			}
			sectionElement.addEventListener("toggle", () => {
				if (sectionElement.open) {
					visitedLessonSections.add(index);
					updateLessonCompletionState();
				}
			});
			const summary = document.createElement("summary");
			const heading = document.createElement("h4");
			heading.textContent = section.heading;
			summary.append(heading);
			const body = document.createElement("div");
			body.className = "lesson-section-body";
			appendTextParagraphs(body, section.body, "lesson-paragraph");
			sectionElement.append(summary, body);
			sectionsContainer.append(sectionElement);
		});
		updateLessonCompletionState();

		completeLessonButton.textContent = topic.lesson_completed
			? "Materi sudah ditandai selesai"
			: "Saya selesai mempelajari materi";
		exerciseElement.hidden = !topic.lesson_completed;
		discussionElement.hidden = true;
		if (topic.lesson_completed) {
			learningApp.querySelector("#exercise-title").textContent = `Latihan ${topic.title}`;
			renderQuestions(result.questions, questionList, "practice", hasCompletedExercise);
			updateExerciseProgress({
				answered_count: topic.answered_count,
				question_count: topic.question_count,
				correct_count: topic.correct_count,
				complete: topic.answered_count >= topic.question_count,
			});
		}
		if (hasCompletedExercise) {
			renderDiscussion(result.questions, topic.correct_count);
		} else {
			discussionList.replaceChildren();
			learningApp.querySelector("[data-discussion-score]").textContent = "";
		}
		const newPracticeButton = learningApp.querySelector("[data-new-practice]");
		newPracticeButton.hidden = !hasCompletedExercise;
		const tryoutLock = learningApp.querySelector("[data-tryout-lock]");
		const tryoutStartButton = learningApp.querySelector("[data-start-tryout]");
		const tryout = result.tryout || { available: false, attempt: null };
		tryoutLock.hidden = false;
		learningApp.querySelector("[data-tryout-title]").textContent = tryout.available
			? "Tryout sesuai format resmi"
			: "Tryout belum tersedia";
		learningApp.querySelector("[data-tryout-description]").textContent = tryout.available
			? `Paket ${tryout.question_count} soal · ${tryout.duration_minutes} menit. Paket acak disimpan untuk sesi ini.`
			: "Bank soal tryout belum cukup untuk memenuhi jumlah soal resmi subtes.";
		tryoutStartButton.hidden = !tryout.available || !hasCompletedExercise || Boolean(tryout.attempt && tryout.attempt.progress && !tryout.attempt.progress.complete);
		tryoutStartButton.textContent = tryout.attempt && tryout.attempt.progress && tryout.attempt.progress.complete
			? "Mulai tryout baru"
			: "Mulai tryout";
		const tryoutTimer = learningApp.querySelector("[data-tryout-timer]");
		tryoutTimer.textContent = "";
		const tryoutReview = learningApp.querySelector("[data-tryout-review]");
		tryoutReview.replaceChildren();
		tryoutQuestionList.replaceChildren();
		if (tryout.available) {
			learningApp.querySelector("#tryout-title").textContent = `Tryout ${result.subtest.code}`;
			if (tryout.attempt) {
				const tryoutProgress = tryout.attempt.progress;
				learningApp.querySelector("[data-tryout-progress]").textContent =
					`${tryoutProgress.answered_count} dari ${tryoutProgress.question_count} dijawab`;
				learningApp.querySelector("[data-tryout-instruction]").textContent =
					`Kerjakan ${tryoutProgress.question_count} soal dalam ${tryout.duration_minutes} menit. Hasil dan pembahasan tampil setelah semua jawaban disimpan.`;
				if (tryout.attempt.complete) {
					renderDiscussion(
						tryout.attempt.questions,
						tryoutProgress.correct_count,
						tryoutReview,
						null
					);
				} else {
					renderQuestions(tryout.attempt.questions, tryoutQuestionList, "tryout");
					let remainingSeconds = tryout.attempt.remaining_seconds;
					const updateTimer = () => {
						const minutes = Math.floor(remainingSeconds / 60);
						const seconds = remainingSeconds % 60;
						tryoutTimer.textContent =
							`Sisa waktu: ${String(minutes).padStart(2, "0")}:${String(seconds).padStart(2, "0")}`;
						if (remainingSeconds <= 0) {
							window.clearInterval(tryoutTimerId);
							tryoutTimerId = null;
							finishTryout(tryout.attempt.id);
							return;
						}
						remainingSeconds -= 1;
					};
					updateTimer();
					if (remainingSeconds > 0) {
						tryoutTimerId = window.setInterval(updateTimer, 1000);
					}
				}
			} else {
				learningApp.querySelector("[data-tryout-progress]").textContent = "";
				learningApp.querySelector("[data-tryout-instruction]").textContent =
					`Paket ${tryout.question_count} soal dengan durasi ${tryout.duration_minutes} menit. Mulai untuk mengambil soal acak.`;
			}
		}
		const initialStage = preferredStage
			|| (hasCompletedExercise ? "discussion" : topic.lesson_completed ? "exercise" : "lesson");
		setLearningStage(initialStage);
	};

	const showLearningError = (message) => {
		statusElement.textContent = message;
		statusElement.classList.add("is-error");
	};

	let learningRequestId = 0;
	const loadLearning = async (subtestSlug, updateUrl, preferredStage) => {
		const requestId = ++learningRequestId;
		statusElement.classList.remove("is-error");
		statusElement.textContent = "Memuat subtes...";

		try {
			const params = new URLSearchParams({
				api: "learning",
				subtest: subtestSlug,
			});
			const response = await fetch(`index.php?${params}`, {
				headers: { Accept: "application/json" },
				credentials: "same-origin",
			});
			const result = await response.json();
			if (!response.ok || !result.success) {
				throw new Error(result.message || "Materi belajar gagal dimuat.");
			}
			if (requestId !== learningRequestId) {
				return;
			}

			if (updateUrl) {
				const url = new URL(window.location.href);
				if (subtestSlug === "pengetahuan-kuantitatif") {
					url.searchParams.delete("subtest");
				} else {
					url.searchParams.set("subtest", subtestSlug);
				}
				window.history.replaceState(null, "", url);
			}
			renderLearning(result, preferredStage);
		} catch (error) {
			if (requestId === learningRequestId) {
				showLearningError(error.message || "Materi belajar gagal dimuat.");
			}
		}
	};

	const finishTryout = async (attemptId) => {
		if (finishingTryout || !learningData || !csrfToken) {
			return;
		}
		finishingTryout = true;
		const formData = new FormData();
		formData.set("csrf_token", csrfToken);
		formData.set("subtest_slug", learningData.subtest.slug);
		formData.set("topic_slug", learningData.topic.slug);
		formData.set("attempt_id", String(attemptId));
		try {
			const response = await fetch("index.php?api=finish-assessment", {
				method: "POST",
				body: formData,
				headers: { Accept: "application/json" },
				credentials: "same-origin",
			});
			const result = await response.json();
			if (!response.ok || !result.success) {
				throw new Error(result.message || "Tryout gagal diselesaikan.");
			}
			await loadLearning(learningData.subtest.slug, false, "tryout");
		} catch (error) {
			showLearningError(error.message || "Tryout gagal diselesaikan.");
		} finally {
			finishingTryout = false;
		}
	};

	const startAssessment = async (type) => {
		if (!learningData || !learningData.topic || !csrfToken) {
			showLearningError("Sesi belajar tidak lengkap. Muat ulang halaman lalu coba lagi.");
			return;
		}
		const formData = new FormData();
		formData.set("csrf_token", csrfToken);
		formData.set("subtest_slug", learningData.subtest.slug);
		formData.set("topic_slug", learningData.topic.slug);
		formData.set("assessment_type", type);
		try {
			const response = await fetch("index.php?api=start-assessment", {
				method: "POST",
				body: formData,
				headers: { Accept: "application/json" },
				credentials: "same-origin",
			});
			const result = await response.json();
			if (!response.ok || !result.success) {
				throw new Error(result.message || "Paket soal gagal dimulai.");
			}
			await loadLearning(learningData.subtest.slug, false, type === "tryout" ? "tryout" : "exercise");
		} catch (error) {
			showLearningError(error.message || "Paket soal gagal dimulai.");
		}
	};

	subtestCatalog.addEventListener("click", (event) => {
		const card = event.target.closest("[data-subtest-slug]");
		if (card && learningData && card.dataset.subtestSlug !== learningData.subtest.slug) {
			loadLearning(card.dataset.subtestSlug, true);
		}
	});

	const initialSubtest = new URLSearchParams(window.location.search).get("subtest")
		|| "pengetahuan-kuantitatif";
	loadLearning(initialSubtest, false);

		stageButtons.forEach((button) => {
			button.addEventListener("click", async () => {
				if (button.dataset.learningStep === "discussion" && learningData) {
					loadLearning(learningData.subtest.slug, false, "discussion");
					return;
				}
				if (button.dataset.learningStep === "tryout" && learningData) {
					const attempt = learningData.tryout && learningData.tryout.attempt;
					if (!attempt) {
						await startAssessment("tryout");
					} else {
						setLearningStage("tryout");
					}
					return;
				}
				setLearningStage(button.dataset.learningStep);
			});
		});

	learningApp.querySelector("[data-new-practice]").addEventListener("click", () => {
		startAssessment("practice");
	});
	learningApp.querySelector("[data-start-tryout]").addEventListener("click", () => {
		startAssessment("tryout");
	});

	completeLessonButton.addEventListener("click", async () => {
		if (!learningData || !learningData.topic || !csrfToken) {
			showLearningError("Sesi belajar tidak lengkap. Muat ulang halaman lalu coba lagi.");
			return;
		}

		completeLessonButton.disabled = true;
		const formData = new FormData();
		formData.set("csrf_token", csrfToken);
		formData.set("subtest_slug", learningData.subtest.slug);
		formData.set("topic_slug", learningData.topic.slug);
		try {
			const response = await fetch("index.php?api=lesson-complete", {
				method: "POST",
				body: formData,
				headers: { Accept: "application/json" },
				credentials: "same-origin",
			});
			const result = await response.json();
			if (!response.ok || !result.success) {
				throw new Error(result.message || "Progres materi gagal disimpan.");
			}

			await loadLearning(learningData.subtest.slug, false, "exercise");
			statusElement.textContent = result.message;
		} catch (error) {
			completeLessonButton.disabled = false;
			showLearningError(error.message || "Progres materi gagal disimpan.");
		}
	});

	learningApp.addEventListener("click", async (event) => {
		const topicAction = event.target.closest("[data-topic-action]");
		if (topicAction && !topicAction.disabled && learningData && learningData.topic) {
			const isExerciseComplete = learningData.topic.question_count > 0
				&& learningData.topic.answered_count >= learningData.topic.question_count;
			const stage = !learningData.topic.lesson_completed
				? "lesson"
				: isExerciseComplete
					? "discussion"
					: "exercise";
			setLearningStage(stage);
			(stage === "exercise" ? exerciseElement : stage === "discussion" ? discussionElement : lessonElement).scrollIntoView({
				behavior: "smooth",
				block: "start",
			});
			return;
		}

		const button = event.target.closest("[data-submit-answer]");
		if (!button || !learningData || !learningData.topic || !csrfToken) {
			return;
		}

		const card = button.closest("[data-question-id]");
		const selectedAnswer = card.querySelector('input[type="radio"]:checked');
		if (!selectedAnswer) {
			const feedback = card.querySelector("[data-question-feedback]");
			feedback.className = "question-feedback is-saved";
			feedback.textContent = "Pilih salah satu jawaban terlebih dahulu.";
			feedback.hidden = false;
			return;
		}

		const assessmentType = card.dataset.assessmentType || "practice";
		const assessment = assessmentType === "tryout" ? learningData.tryout.attempt : learningData.assessment;
		const wasComplete = Boolean(assessment && assessment.complete);
		button.disabled = true;
		const originalText = button.textContent;
		button.textContent = "Menyimpan...";
		let openDiscussion = false;
		const formData = new FormData();
		formData.set("csrf_token", csrfToken);
		formData.set("subtest_slug", learningData.subtest.slug);
		formData.set("topic_slug", learningData.topic.slug);
		formData.set("assessment_type", assessmentType);
		formData.set("attempt_id", String(assessment.id));
		formData.set("question_id", card.dataset.questionId);
		formData.set("selected_option", selectedAnswer.value);

		try {
			const response = await fetch("index.php?api=answer", {
				method: "POST",
				body: formData,
				headers: { Accept: "application/json" },
				credentials: "same-origin",
			});
			const result = await response.json();
			if (!response.ok || !result.success) {
				throw new Error(result.message || "Jawaban gagal disimpan.");
			}

			const feedback = card.querySelector("[data-question-feedback]");
			feedback.className = "question-feedback is-saved";
			feedback.textContent = assessmentType === "tryout"
				? "Jawaban tryout tersimpan."
				: "Jawaban tersimpan. Pembahasan dibuka setelah semua soal selesai.";
			feedback.hidden = false;
			button.textContent = "Perbarui jawaban";
			const questionListData = assessmentType === "tryout"
				? learningData.tryout.attempt.questions
				: learningData.questions;
			const question = questionListData.find((item) => String(item.id) === card.dataset.questionId);
			question.selected_option = selectedAnswer.value;
			question.attempts += 1;
			if (assessmentType === "tryout") {
				learningData.tryout.attempt.progress = result.progress;
				learningData.tryout.attempt.complete = result.progress.complete;
				if (result.progress.complete && !wasComplete) {
					await loadLearning(learningData.subtest.slug, false, "tryout");
				}
			} else {
				learningData.topic.answered_count = result.progress.answered_count;
				updateExerciseProgress(result.progress, true);
				learningData.topics[0].answered_count = result.progress.answered_count;
				openDiscussion = result.progress.complete && !wasComplete;
			}
		} catch (error) {
			const feedback = card.querySelector("[data-question-feedback]");
			feedback.className = "question-feedback is-incorrect";
			feedback.textContent = error.message || "Jawaban gagal disimpan.";
			feedback.hidden = false;
			button.textContent = originalText;
		} finally {
			button.disabled = false;
		}
		if (openDiscussion && learningData) {
			await loadLearning(learningData.subtest.slug, false, "discussion");
			discussionElement.scrollIntoView({ behavior: "smooth", block: "start" });
		}
	});
}

const regionForm = document.querySelector("[data-region-form]");
if (regionForm) {
	const provinceSelect = regionForm.querySelector('[data-region="province"]');
	const regencySelect = regionForm.querySelector('[data-region="regency"]');
	const districtSelect = regionForm.querySelector('[data-region="district"]');
	const regionStatus = regionForm.querySelector("[data-region-status]");

	const resetSelect = (select, label) => {
		select.replaceChildren(new Option(label, ""));
		select.disabled = true;
	};

	const loadRegions = async (select, type, parentId, label) => {
		select.replaceChildren(new Option("Memuat data...", ""));
		select.disabled = true;
		regionStatus.textContent = "";

		const params = new URLSearchParams({ api: "regions", type });
		if (parentId) {
			params.set("parent_id", parentId);
		}

		const response = await fetch(`index.php?${params}`, {
			headers: { Accept: "application/json" },
			credentials: "same-origin",
		});
		const result = await response.json();
		if (!response.ok || !result.success || !Array.isArray(result.data)) {
			throw new Error(result.message || "Data wilayah gagal dimuat.");
		}

		select.replaceChildren(new Option(label, ""));
		result.data.forEach((region) => {
			select.add(new Option(region.name, region.id));
		});
		select.disabled = false;
	};

	provinceSelect.addEventListener("change", async () => {
		resetSelect(regencySelect, "Pilih kabupaten / kota");
		resetSelect(districtSelect, "Pilih kecamatan");
		if (!provinceSelect.value) {
			return;
		}
		try {
			await loadRegions(regencySelect, "regencies", provinceSelect.value, "Pilih kabupaten / kota");
		} catch (error) {
			regionStatus.textContent = error.message || "Data kabupaten/kota gagal dimuat.";
		}
	});

	regencySelect.addEventListener("change", async () => {
		resetSelect(districtSelect, "Pilih kecamatan");
		if (!regencySelect.value) {
			return;
		}
		try {
			await loadRegions(districtSelect, "districts", regencySelect.value, "Pilih kecamatan");
		} catch (error) {
			regionStatus.textContent = error.message || "Data kecamatan gagal dimuat.";
		}
	});

	loadRegions(provinceSelect, "provinces", "", "Pilih provinsi").catch((error) => {
		regionStatus.textContent = error.message || "Data provinsi gagal dimuat.";
	});
}

const profilePage = document.querySelector(".profile-dashboard");
if (profilePage) {
	const profileImage = profilePage.querySelector("[data-profile-photo]");
	const profileFallback = profilePage.querySelector("[data-profile-photo-fallback]");
	const loadStatus = profilePage.querySelector("[data-profile-load-status]");
	const profileForm = profilePage.querySelector("[data-profile-form]");
	const photoInput = profileForm.querySelector("[data-profile-file]");

	const showProfilePhoto = (photoUrl) => {
		profileImage.onload = () => {
			profileImage.hidden = false;
			profileFallback.hidden = true;
		};
		profileImage.onerror = () => {
			profileImage.hidden = true;
			profileFallback.hidden = false;
		};
		profileImage.src = photoUrl;
	};

	photoInput.addEventListener("change", () => {
		const selectedFile = photoInput.files && photoInput.files[0];
		if (!selectedFile) {
			return;
		}
		if (profileForm.dataset.previewUrl) {
			URL.revokeObjectURL(profileForm.dataset.previewUrl);
		}
		profileForm.dataset.previewUrl = URL.createObjectURL(selectedFile);
		showProfilePhoto(profileForm.dataset.previewUrl);
	});

	fetch("index.php?api=profile", {
		headers: { Accept: "application/json" },
		credentials: "same-origin",
	})
		.then(async (response) => {
			const result = await response.json();
			if (!response.ok || !result.success) {
				throw new Error(result.message || "Profil gagal dimuat.");
			}
			return result.profile;
		})
		.then((profile) => {
			profilePage.querySelector("[data-profile-username]").textContent = profile.username;
			profilePage.querySelector("[data-profile-birth-date]").textContent = profile.birth_date || "Belum diisi";
			profilePage.querySelector("[data-profile-region]").textContent =
				[profile.district, profile.regency, profile.province].filter(Boolean).join(", ") || "Belum diisi";
			loadStatus.textContent = "";
			if (profile.has_photo && profile.photo_url) {
				showProfilePhoto(profile.photo_url);
			}
		})
		.catch((error) => {
			loadStatus.textContent = error.message || "Profil gagal dimuat.";
			loadStatus.setAttribute("role", "alert");
		});
}

const adminDashboard = document.querySelector(".admin-dashboard");
if (adminDashboard) {
	const errorElement = adminDashboard.querySelector("[data-dashboard-error]");
	const userTable = adminDashboard.querySelector("[data-users-table]");
	const feedbackList = adminDashboard.querySelector("[data-feedback-list]");
	const studentProgressTable = adminDashboard.querySelector("[data-student-progress-table]");
	const subtestChart = adminDashboard.querySelector("[data-subtest-chart]");
	const recentActivityList = adminDashboard.querySelector("[data-recent-activity]");
	const accuracyChart = adminDashboard.querySelector("[data-accuracy-chart]");
	const numberFormatter = new Intl.NumberFormat("id-ID");
	const dateFormatter = new Intl.DateTimeFormat("id-ID", {
		dateStyle: "medium",
		timeStyle: "short",
	});
	const formatActivityDate = (timestamp) => {
		if (!timestamp) {
			return null;
		}
		const date = new Date(timestamp.replace(" ", "T"));
		return Number.isNaN(date.getTime()) ? null : dateFormatter.format(date);
	};

	const appendCell = (row, value) => {
		const cell = document.createElement("td");
		cell.textContent = value || "—";
		row.append(cell);
	};

	const appendEmptyRow = (table, columnCount, message) => {
		const row = document.createElement("tr");
		const cell = document.createElement("td");
		cell.colSpan = columnCount;
		cell.className = "table-empty";
		cell.textContent = message;
		row.append(cell);
		table.append(row);
	};

	fetch("index.php?api=dashboard", {
		headers: { Accept: "application/json" },
		credentials: "same-origin",
	})
		.then(async (response) => {
			const result = await response.json();
			if (!response.ok || !result.success) {
				throw new Error(result.message || "Dashboard gagal dimuat.");
			}
			return result;
		})
		.then((result) => {
			Object.entries(result.counts).forEach(([key, value]) => {
				const statistic = adminDashboard.querySelector(`[data-stat="${key}"]`);
				if (statistic) {
					statistic.textContent = numberFormatter.format(value);
				}
			});

			const learning = result.learning;
			const learningStats = {
				active_students: numberFormatter.format(learning.active_students),
				average_lesson_progress: `${learning.average_lesson_progress}%`,
				practice_accuracy: learning.answered_questions > 0
					? `${learning.practice_accuracy}%`
					: "—",
			};
			Object.entries(learningStats).forEach(([key, value]) => {
				const statistic = adminDashboard.querySelector(`[data-learning-stat="${key}"]`);
				if (statistic) {
					statistic.textContent = value;
				}
			});

			subtestChart.replaceChildren();
			if (learning.subtests.length === 0) {
				const empty = document.createElement("p");
				empty.className = "table-empty";
				empty.textContent = "Data subtes belum tersedia.";
				subtestChart.append(empty);
			} else {
				const svgNamespace = "http://www.w3.org/2000/svg";
				const chart = document.createElementNS(svgNamespace, "svg");
				chart.setAttribute("class", "subtest-line-chart");
				chart.setAttribute("viewBox", "0 0 720 300");
				chart.setAttribute("role", "img");
				chart.setAttribute("aria-labelledby", "subtest-chart-title subtest-chart-description");
				const title = document.createElementNS(svgNamespace, "title");
				title.setAttribute("id", "subtest-chart-title");
				title.textContent = "Rata-rata progres materi per subtes";
				const description = document.createElementNS(svgNamespace, "desc");
				description.setAttribute("id", "subtest-chart-description");
				description.textContent = learning.subtests
					.map((subtest) => `${subtest.code}: ${subtest.progress}%`)
					.join(", ");
				chart.append(title, description);

				const xStart = 62;
				const xEnd = 690;
				const yTop = 34;
				const yBottom = 232;
				[0, 25, 50, 75, 100].forEach((value) => {
					const y = yBottom - (value / 100) * (yBottom - yTop);
					const gridLine = document.createElementNS(svgNamespace, "line");
					gridLine.setAttribute("x1", String(xStart));
					gridLine.setAttribute("x2", String(xEnd));
					gridLine.setAttribute("y1", String(y));
					gridLine.setAttribute("y2", String(y));
					gridLine.setAttribute("class", "chart-grid-line");
					const axisLabel = document.createElementNS(svgNamespace, "text");
					axisLabel.setAttribute("x", "45");
					axisLabel.setAttribute("y", String(y + 4));
					axisLabel.setAttribute("class", "chart-axis-label");
					axisLabel.textContent = `${value}%`;
					chart.append(gridLine, axisLabel);
				});

				const points = learning.subtests.map((subtest, index) => {
					const x = learning.subtests.length === 1
						? (xStart + xEnd) / 2
						: xStart + index * ((xEnd - xStart) / (learning.subtests.length - 1));
					const progress = Math.max(0, Math.min(100, subtest.progress));
					const y = yBottom - (progress / 100) * (yBottom - yTop);
					return { x, y, subtest, progress };
				});
				const defs = document.createElementNS(svgNamespace, "defs");
				const gradient = document.createElementNS(svgNamespace, "linearGradient");
				gradient.setAttribute("id", "subtest-chart-fill");
				gradient.setAttribute("x1", "0");
				gradient.setAttribute("x2", "0");
				gradient.setAttribute("y1", "0");
				gradient.setAttribute("y2", "1");
				const startStop = document.createElementNS(svgNamespace, "stop");
				startStop.setAttribute("offset", "0%");
				startStop.setAttribute("stop-color", "#7650e8");
				startStop.setAttribute("stop-opacity", "0.24");
				const endStop = document.createElementNS(svgNamespace, "stop");
				endStop.setAttribute("offset", "100%");
				endStop.setAttribute("stop-color", "#7650e8");
				endStop.setAttribute("stop-opacity", "0");
				gradient.append(startStop, endStop);
				defs.append(gradient);
				chart.append(defs);

				const area = document.createElementNS(svgNamespace, "path");
				const pointPairs = points.map((point) => `${point.x},${point.y}`).join(" ");
				const areaLine = points.map((point) => `L${point.x},${point.y}`).join(" ");
				area.setAttribute(
					"d",
					`M${points[0].x},${yBottom} ${areaLine} L${points[points.length - 1].x},${yBottom} Z`
				);
				area.setAttribute("class", "chart-area");
				chart.append(area);

				const line = document.createElementNS(svgNamespace, "polyline");
				line.setAttribute("points", pointPairs);
				line.setAttribute("class", "chart-line");
				chart.append(line);
				points.forEach((point) => {
					const dot = document.createElementNS(svgNamespace, "circle");
					dot.setAttribute("cx", String(point.x));
					dot.setAttribute("cy", String(point.y));
					dot.setAttribute("r", "5");
					dot.setAttribute("class", "chart-point");
					const pointTitle = document.createElementNS(svgNamespace, "title");
					pointTitle.textContent = `${point.subtest.code}: ${point.progress}%`;
					dot.append(pointTitle);
					chart.append(dot);
					const codeLabel = document.createElementNS(svgNamespace, "text");
					codeLabel.setAttribute("x", String(point.x));
					codeLabel.setAttribute("y", "264");
					codeLabel.setAttribute("class", "chart-code-label");
					codeLabel.textContent = point.subtest.code;
					chart.append(codeLabel);
				});
				subtestChart.append(chart);
			}

			const accuracyPercent = learning.answered_questions > 0 ? learning.practice_accuracy : 0;
			accuracyChart.style.setProperty("--accuracy-percent", `${accuracyPercent}%`);
			accuracyChart.style.setProperty(
				"--accuracy-track",
				learning.answered_questions > 0 ? "#f17679" : "#e5e8f0"
			);
			accuracyChart.setAttribute(
				"aria-label",
				learning.answered_questions > 0
					? `Akurasi latihan ${accuracyPercent} persen`
					: "Belum ada jawaban latihan"
			);
			adminDashboard.querySelector("[data-accuracy-percent]").textContent =
				learning.answered_questions > 0 ? `${accuracyPercent}%` : "—";
			adminDashboard.querySelector("[data-correct-count]").textContent =
				numberFormatter.format(learning.correct_answers);
			adminDashboard.querySelector("[data-incorrect-count]").textContent =
				numberFormatter.format(learning.incorrect_answers);
			adminDashboard.querySelector("[data-answered-total]").textContent =
				learning.answered_questions > 0
					? `${numberFormatter.format(learning.answered_questions)} jawaban diperiksa`
					: "Belum ada jawaban";

			recentActivityList.replaceChildren();
			const recentStudents = [...learning.students]
				.filter((student) => student.last_activity)
				.sort((first, second) => second.last_activity.localeCompare(first.last_activity))
				.slice(0, 5);
			if (recentStudents.length === 0) {
				const empty = document.createElement("p");
				empty.className = "table-empty";
				empty.textContent = "Belum ada aktivitas belajar yang tercatat.";
				recentActivityList.append(empty);
			} else {
				recentStudents.forEach((student) => {
					const item = document.createElement("article");
					item.className = "recent-activity-item";
					const marker = document.createElement("span");
					marker.className = "activity-marker";
					marker.setAttribute("aria-hidden", "true");
					const details = document.createElement("div");
					details.className = "recent-activity-copy";
					const headline = document.createElement("strong");
					headline.textContent = `${student.username} melanjutkan belajar`;
					const summary = document.createElement("p");
					summary.textContent =
						`${student.completed_topic_count} materi selesai · ${student.answered_question_count} soal dijawab`;
					details.append(headline, summary);
					const time = document.createElement("time");
					time.dateTime = student.last_activity.replace(" ", "T");
					time.textContent = formatActivityDate(student.last_activity) || "Aktivitas tercatat";
					item.append(marker, details, time);
					recentActivityList.append(item);
				});
			}

			studentProgressTable.replaceChildren();
			if (learning.students.length === 0) {
				appendEmptyRow(studentProgressTable, 4, "Belum ada akun pelajar.");
			} else {
				const sortedStudents = [...learning.students].sort((first, second) =>
					Number(second.active) - Number(first.active)
					|| second.lesson_progress - first.lesson_progress
					|| first.username.localeCompare(second.username, "id")
				);
				sortedStudents.forEach((student) => {
					const row = document.createElement("tr");
					const studentCell = document.createElement("td");
					const studentName = document.createElement("strong");
					studentName.textContent = student.username;
					const activityLabel = document.createElement("span");
					activityLabel.className = `learner-activity-label${student.active ? " is-active" : ""}`;
					activityLabel.textContent = student.active ? "Aktif belajar" : "Belum mulai";
					studentCell.append(studentName, activityLabel);
					row.append(studentCell);

					const progressCell = document.createElement("td");
					const progressSummary = document.createElement("strong");
					progressSummary.textContent = `${student.lesson_progress}%`;
					const progressDetail = document.createElement("span");
					progressDetail.className = "learner-cell-detail";
					progressDetail.textContent =
						`${numberFormatter.format(student.completed_topic_count)} dari ${numberFormatter.format(student.topic_count)} materi`;
					progressCell.append(progressSummary, progressDetail);
					row.append(progressCell);

					appendCell(
						row,
						`${numberFormatter.format(student.answered_question_count)} / ${numberFormatter.format(student.practice_question_count)}`
					);
					appendCell(row, student.practice_accuracy === null ? "—" : `${student.practice_accuracy}%`);
					studentProgressTable.append(row);
				});
			}

			userTable.replaceChildren();
			if (result.users.length === 0) {
				const row = document.createElement("tr");
				const cell = document.createElement("td");
				cell.colSpan = 4;
				cell.className = "table-empty";
				cell.textContent = "Belum ada pengguna.";
				row.append(cell);
				userTable.append(row);
			} else {
				result.users.forEach((user) => {
					const row = document.createElement("tr");
					const userCell = document.createElement("td");
					const userIdentity = document.createElement("div");
					userIdentity.className = "admin-user-identity";
					const photoFrame = document.createElement("span");
					photoFrame.className = "admin-user-photo";
					const photoFallback = document.createElement("span");
					photoFallback.className = "admin-user-photo-fallback";
					photoFallback.textContent = (user.username || "P").slice(0, 1).toLocaleUpperCase("id-ID");
					photoFrame.append(photoFallback);
					if (user.has_profile_photo && user.role === "student") {
						const photo = document.createElement("img");
						photo.alt = "";
						photo.loading = "lazy";
						photo.src = `index.php?api=profile-photo&user_id=${encodeURIComponent(user.id)}`;
						photo.addEventListener("load", () => {
							photoFallback.hidden = true;
						});
						photo.addEventListener("error", () => {
							photo.remove();
						});
						photoFrame.append(photo);
					}
					const username = document.createElement("strong");
					username.textContent = user.username;
					userIdentity.append(photoFrame, username);
					userCell.append(userIdentity);
					row.append(userCell);
					appendCell(row, user.role === "admin" ? "Admin" : "Pelajar");
					appendCell(row, user.birth_date);
					appendCell(row, [user.district_name, user.regency_name, user.province_name]
						.filter(Boolean)
						.join(", "));
					userTable.append(row);
				});
			}

			feedbackList.replaceChildren();
			if (result.feedback.length === 0) {
				const empty = document.createElement("p");
				empty.className = "table-empty";
				empty.textContent = "Belum ada masukan dari pelajar.";
				feedbackList.append(empty);
			} else {
				result.feedback.forEach((item) => {
					const article = document.createElement("article");
					article.className = "feedback-item";
					const header = document.createElement("div");
					header.className = "feedback-meta";
					const sender = document.createElement("strong");
					sender.textContent = item.username || "Akun tidak tersedia";
					const date = document.createElement("time");
					date.dateTime = item.created_at;
					date.textContent = item.created_at;
					header.append(sender, date);
					const message = document.createElement("p");
					message.textContent = item.message;
					article.append(header, message);
					feedbackList.append(article);
				});
			}
		})
		.catch((error) => {
			errorElement.textContent = error.message || "Dashboard gagal dimuat.";
			userTable.replaceChildren();
			const row = document.createElement("tr");
			const cell = document.createElement("td");
			cell.colSpan = 4;
			cell.className = "table-empty";
			cell.textContent = "Data belum dapat ditampilkan.";
			row.append(cell);
			userTable.append(row);
			feedbackList.textContent = "Data masukan belum dapat ditampilkan.";
			subtestChart.textContent = "Grafik progres belum dapat ditampilkan.";
			studentProgressTable.replaceChildren();
			appendEmptyRow(studentProgressTable, 4, "Progres pelajar belum dapat ditampilkan.");
			recentActivityList.textContent = "Aktivitas belum dapat ditampilkan.";
		});
}

// Pasang handler pada form yang berkomunikasi dengan endpoint API.
document.querySelectorAll(".js-api-form").forEach((form) => {
	form.addEventListener("submit", async (event) => {
		event.preventDefault();

		const submitButton = form.querySelector('button[type="submit"]');
		const messageElement = form.querySelector("[data-form-message]");
		const alertElement = form.querySelector(".form-alert");
		const originalButtonText = submitButton ? submitButton.textContent : "";
		const requiredRegionSelects = form.querySelectorAll("[data-region][required]");
		const missingRegion = Array.from(requiredRegionSelects).some((select) => !select.value);

		if (missingRegion) {
			const regionStatus = form.querySelector("[data-region-status]");
			if (regionStatus) {
				regionStatus.textContent = "Pilih provinsi, kabupaten/kota, dan kecamatan.";
			}
			return;
		}

		if (messageElement) {
			messageElement.textContent = "";
			messageElement.hidden = true;
		}

		if (alertElement) {
			alertElement.hidden = true;
		}

		if (submitButton) {
			submitButton.disabled = true;
			submitButton.textContent = "Memproses...";
		}

		try {
			// Kirim data form dan cookie session, lalu baca balasan JSON dari PHP.
			const response = await fetch(form.action, {
				method: "POST",
				body: new FormData(form),
				headers: { Accept: "application/json" },
				credentials: "same-origin",
			});
			const text = await response.text();
			let result;

			try {
				result = JSON.parse(text);
			} catch {
				throw new Error("Respons server tidak valid.");
			}

			if (!response.ok || !result.success) {
				throw new Error(result.message || "Permintaan tidak dapat diproses.");
			}

			if (messageElement && result.message) {
				messageElement.textContent = result.message;
				messageElement.hidden = false;
				messageElement.setAttribute("role", "status");
			}
			if (form.matches("[data-profile-form]") && result.photo_url) {
				if (form.dataset.previewUrl) {
					URL.revokeObjectURL(form.dataset.previewUrl);
					delete form.dataset.previewUrl;
				}
				const profileImage = document.querySelector("[data-profile-photo]");
				const profileFallback = document.querySelector("[data-profile-photo-fallback]");
				if (profileImage && profileFallback) {
					profileImage.src = result.photo_url;
					profileImage.hidden = false;
					profileFallback.hidden = true;
					profileImage.onerror = () => {
						profileImage.hidden = true;
						profileFallback.hidden = false;
					};
				}
				form.reset();
			}
			if (form.matches(".suggestion-form")) {
				form.reset();
			}

			if (result.redirect) {
				// Pindah halaman hanya setelah endpoint menyatakan proses berhasil.
				window.location.assign(new URL(result.redirect, form.action));
			}
		} catch (error) {
			// Tampilkan pesan kegagalan pada halaman yang sama tanpa reload.
			if (messageElement) {
				messageElement.textContent = error.message || "Koneksi gagal. Silakan coba lagi.";
				messageElement.hidden = false;
				messageElement.setAttribute("role", "alert");
			}
		} finally {
			if (submitButton) {
				submitButton.disabled = false;
				submitButton.textContent = originalButtonText;
			}
		}
	});
});
