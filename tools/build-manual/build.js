// Builds LAB_MANUAL.docx (the continuous lab manual students fill in) from labs/*/README.md.
// Usage:  cd tools/build-manual && npm install && npm run build
//
// Contract with scripts/lab.sh (keep these in sync if you change them):
//   * every lab section starts with a paragraph whose whole text is "Lab NN"
//   * the document ends with a paragraph "END OF LAB MANUAL"
//   * anything a student must replace contains "[Replace:"
//   * section headings checked by lab.sh: Aim, Procedure, Commit Tree, Checkpoint, Conclusion
const fs = require("fs");
const path = require("path");
const {
  Document, Packer, Paragraph, TextRun, Table, TableRow, TableCell, Header, Footer,
  AlignmentType, BorderStyle, WidthType, ShadingType, PageNumber, PageBreak,
  LevelFormat, TabStopType, VerticalAlign,
} = require("docx");

const ROOT = path.resolve(__dirname, "..", "..");
const OUT = path.join(ROOT, "LAB_MANUAL.docx");

// ---------------------------------------------------------------- look & feel
const FONT = "Times New Roman";
const MONO = "Consolas";
const MAROON = "8B1E2D";
const BLUE = "1F5FA8";
const PAGE_W = 11906, MARGIN = 1440, CONTENT_W = PAGE_W - 2 * MARGIN; // A4, 1in margins
const thin = { style: BorderStyle.SINGLE, size: 4, color: "999999" };
const cellBorders = { top: thin, bottom: thin, left: thin, right: thin };

// ---------------------------------------------------------------- lab data from the guides
const ROMAN = ["0", "I", "II", "III", "IV", "V", "VI", "VII", "VIII", "IX", "X", "XI", "XII", "XIII", "XIV"];
const clean = (s) => s
  .replace(/[\u{1F000}-\u{1FFFF}\u{2600}-\u{27BF}\u{2B00}-\u{2BFF}\uFE0F]/gu, "")
  .replace(/\[([^\]]+)\]\([^)]+\)/g, "$1")      // [text](url) -> text
  .replace(/\*\*/g, "").replace(/(^|\W)\*([^*]+)\*(?=\W|$)/g, "$1$2")
  .replace(/\s+/g, " ").trim();

function readLab(dir) {
  const md = fs.readFileSync(path.join(ROOT, "labs", dir, "README.md"), "utf8");
  const nn = dir.slice(1, 3);
  const title = clean(md.match(/^# L\d\d:\s*(.+)$/m)[1]);
  const aimLine = md.match(/^> \*\*(?:You will|Scenario):\*\*\s*(.+)$/m);
  let aim = aimLine ? clean(aimLine[1]) : "";
  if (aim) aim = /You will/.test(aimLine[0]) ? `To ${aim}` : aim.charAt(0).toUpperCase() + aim.slice(1);
  const cp = (md.split(/^## Checkpoint\s*$/m)[1] || "").split(/^## /m)[0];
  const questions = [...cp.matchAll(/^\d+\.\s+(.+)$/gm)].map((m) => clean(m[1]));
  return { nn, n: Number(nn), title, aim, questions };
}
const labs = fs.readdirSync(path.join(ROOT, "labs"))
  .filter((d) => /^L\d\d-/.test(d)).sort().map(readLab);

// ---------------------------------------------------------------- helpers
// inline `code` → monospace run; everything else plain
const runs = (text, opts = {}) => text.split(/(`[^`]+`)/).filter(Boolean).map((part) =>
  part.startsWith("`")
    ? new TextRun({ text: part.slice(1, -1), font: MONO, size: 20, ...opts })
    : new TextRun({ text: part, ...opts }));

const p = (text, opts = {}) => new Paragraph({ children: runs(text), spacing: { after: 120 }, ...opts });
const ph = (hint) => new TextRun({ text: `[Replace: ${hint}]`, italics: true, color: BLUE });
const phPara = (hint, opts = {}) => new Paragraph({ children: [ph(hint)], spacing: { after: 160 }, ...opts });
const h = (text, level = 1) => new Paragraph({
  children: [new TextRun({ text, bold: true, size: level === 1 ? 26 : 24, color: level === 1 ? "000000" : "333333" })],
  spacing: { before: level === 1 ? 280 : 200, after: 100 }, keepNext: true,
});
const rule = () => new Paragraph({ border: { bottom: { style: BorderStyle.SINGLE, size: 6, color: "BBBBBB", space: 4 } }, spacing: { after: 120 } });
const pageBreak = () => new Paragraph({ children: [new PageBreak()] });

function codeBox(lines) {
  return lines.map((line, i) => new Paragraph({
    children: typeof line === "string" ? [new TextRun({ text: line, font: MONO, size: 19 })] : [line],
    shading: { type: ShadingType.CLEAR, color: "auto", fill: "F3F3F3" },
    border: {
      left: { style: BorderStyle.SINGLE, size: 12, color: MAROON, space: 6 },
      ...(i === 0 ? { top: { style: BorderStyle.SINGLE, size: 2, color: "DDDDDD", space: 2 } } : {}),
      ...(i === lines.length - 1 ? { bottom: { style: BorderStyle.SINGLE, size: 2, color: "DDDDDD", space: 2 } } : {}),
    },
    spacing: { after: 0 },
  }));
}

function cell(children, width, opts = {}) {
  const kids = (Array.isArray(children) ? children : [children]).map((c) =>
    typeof c === "string" ? new Paragraph({ children: runs(c, opts.bold ? { bold: true } : {}) }) : c);
  return new TableCell({
    children: kids, width: { size: width, type: WidthType.DXA }, borders: cellBorders,
    verticalAlign: VerticalAlign.CENTER,
    margins: { top: 60, bottom: 60, left: 100, right: 100 },
    ...(opts.fill ? { shading: { type: ShadingType.CLEAR, color: "auto", fill: opts.fill } } : {}),
  });
}
function table(widths, rows, { header = true } = {}) {
  return new Table({
    width: { size: widths.reduce((a, b) => a + b, 0), type: WidthType.DXA },
    columnWidths: widths,
    rows: rows.map((r, ri) => new TableRow({
      tableHeader: header && ri === 0,
      children: r.map((c, ci) => cell(c, widths[ci], header && ri === 0 ? { bold: true, fill: "EDE3E5" } : {})),
    })),
  });
}
const phCell = (hint) => new Paragraph({ children: [ph(hint)] });

// ---------------------------------------------------------------- front matter
const centre = (text, size, opts = {}) => new Paragraph({
  alignment: AlignmentType.CENTER, spacing: { after: 240 },
  children: [new TextRun({ text, bold: true, size, ...opts })],
});

const cover = [
  new Paragraph({ spacing: { before: 1200 } }),
  centre("Department of Computer Science", 36),
  centre("Lab Manual", 30),
  centre("of", 28),
  centre("GIT & GITHUB AND COMPETITIVE PROGRAMMING", 30),
  centre("15 Labs · L00 – L14", 26, { bold: false }),
  new Paragraph({ spacing: { before: 400 } }),
  table([2600, CONTENT_W - 2600], [
    ["Student name", phCell("your full name")],
    ["Register number", phCell("register number")],
    ["Class / Section", phCell("e.g. IV MCA A")],
    ["Academic year", phCell("e.g. 2026–27")],
    ["GitHub username", phCell("username")],
    ["Course repository", phCell("https://github.com/<you>/<your-copy>")],
  ], { header: false }),
  new Paragraph({ spacing: { before: 400 } }),
  table([CONTENT_W / 2, CONTENT_W / 2], [
    ["Prepared by (student signature)", "Verified by (faculty name and signature)"],
    [new Paragraph({ spacing: { before: 600 } }), new Paragraph({ spacing: { before: 600 } })],
  ]),
  pageBreak(),
];

const overview = [
  centre("About this Manual", 32),
  h("Course Overview"),
  p("This lab course builds two engineering habits: solving algorithmic problems on online judges, and using Git and GitHub the way software teams do. Labs L01–L03 cover competitive programming on LeetCode, HackerRank and Codeforces. Labs L04–L14 cover Git from installation and configuration to branching, conflict resolution, rebase, tags and cherry-pick."),
  h("Course Outcomes"),
  ...[
    "Solve array and string problems and justify the time and space complexity of each solution.",
    "Analyse contest performance from judge verdicts and plan targeted practice.",
    "Explain how Git stores data (blobs, trees, commits, refs) and predict the effect of each command.",
    "Collaborate through GitHub: remotes, forks, Pull Requests and synchronisation.",
    "Manage history safely with branches, merges, conflict resolution, stash, rebase, tags and cherry-pick.",
  ].map((t) => new Paragraph({ numbering: { reference: "bullets", level: 0 }, children: runs(t) })),
  h("Lab Rules"),
  ...[
    "Paste only commands you actually ran, with their real output. Commit SHAs depend on your name and the exact time, so copied output does not match your commit tree.",
    "Fill in each lab during the lab session. Do not change a lab section after it has been submitted; add an Errata note in the current lab instead.",
    "Never paste passwords, access tokens or private SSH keys into this manual or the repository.",
    "Copying solutions from the internet or from classmates is not allowed. Cite any editorial or article you learned from.",
  ].map((t) => new Paragraph({ numbering: { reference: "numbers", level: 0 }, children: runs(t) })),
  pageBreak(),
];

const listOfPrograms = [
  centre("LIST OF PROGRAMS", 32),
  table([700, 3700, 1250, 1050, 1000, CONTENT_W - 700 - 3700 - 1250 - 1050 - 1000], [
    ["Sl. no", "Title of lab experiment", "Date", "Tag", "Marks (/10)", "Faculty sign"],
    ...labs.map((l) => [`L${l.nn}`, `Lab Exercise ${ROMAN[l.n]}: ${l.title}`, "", `lab-${l.nn}`, "", ""]),
  ]),
  h("Evaluation Rubrics (each lab, 10 marks)"),
  table([CONTENT_W - 1400, 1400], [
    ["Criterion", "Marks"],
    ["Procedure: every command with its real output, in order, each with a reason", "3"],
    ["Concept and under-the-hood explanation", "2"],
    ["Commit tree matches the procedure described", "2"],
    ["Problems faced and fixes, conclusion", "1"],
    ["Checkpoint answers", "1"],
    ["Tidiness: clean tag, CI green, earlier labs untouched", "1"],
  ]),
  h("Submission Guidelines"),
  ...[
    "Before the lab, run `./scripts/lab.sh start NN` in Git Bash, then fill in the Lab NN section of this manual as you work. Replace every blue prompt that starts with “Replace”.",
    "After the lab, run `./scripts/lab.sh capture NN <repo>` and paste the GRAPH and HEAD COMMIT parts of `evidence/LNN/commit-tree.txt` into the Commit Tree box.",
    "Save and close this file in Word, then run `./scripts/lab.sh submit NN`. It checks the section, commits, creates the tag `lab-NN` and builds `submit/lab-NN.zip`.",
    "Run `git push --follow-tags` and upload `submit/lab-NN.zip` to the LMS before the deadline.",
    "Keep this one file for the whole course. Every lab is added to the same manual.",
  ].map((t) => new Paragraph({ numbering: { reference: "numbers2", level: 0 }, children: runs(t) })),
];

// ---------------------------------------------------------------- one lab section
function labSection(l) {
  const isCP = l.n >= 1 && l.n <= 3;
  const repoHint = l.n === 0 || isCP ? "the course repository" : `sandbox/… practice repo used in this lab`;
  return [
    pageBreak(),
    new Paragraph({ alignment: AlignmentType.CENTER, spacing: { after: 120 },
      children: [new TextRun({ text: `Lab ${l.nn}`, bold: true, size: 38 })] }),
    new Paragraph({ spacing: { after: 200 },
      children: [new TextRun({ text: `Lab Exercise ${ROMAN[l.n]}: ${l.title.replace(/`/g, "")}`, bold: true, size: 32 })] }),
    table([2600, CONTENT_W - 2600], [
      ["Date performed", phCell("DD-MM-YYYY")],
      ["Git version", phCell("output of git --version")],
      ["Repository used", phCell(repoHint)],
      ["Submission tag", `lab-${l.nn}`],
      ["GitHub link", phCell(`https://github.com/<you>/<your-copy>/tree/lab-${l.nn}`)],
    ], { header: false }),

    h("Aim"),
    p(l.aim),
    p(`Lab guide: labs/L${l.nn}-…/README.md`, { children: [new TextRun({ text: `Lab guide: `, color: "666666" }), new TextRun({ text: `labs/${fs.readdirSync(path.join(ROOT, "labs")).find((d) => d.startsWith("L" + l.nn))}/README.md`, font: MONO, size: 19, color: "666666" })] }),
    rule(),

    h("Concept"),
    phPara(isCP
      ? "in 5–10 lines, the key idea or pattern behind the problems in this lab, in your own words"
      : "in 5–10 lines, how this works inside Git (objects, refs, index, HEAD), in your own words. A small diagram earns extra credit"),

    h("Procedure: Commands and Output"),
    p("Copy the Step block below for every step. Paste real output, or a screenshot of the terminal under it.", { children: [new TextRun({ text: "Copy the Step block below for every step. Paste real output, or a screenshot of the terminal under it.", italics: true, color: "666666", size: 20 })] }),
    new Paragraph({ children: [new TextRun({ text: "Step 1: ", bold: true }), ph("what this step does and why")], spacing: { before: 120, after: 80 } }),
    ...codeBox([ph("command(s) you ran")]),
    new Paragraph({ spacing: { after: 60 } }),
    ...codeBox([ph("real output")]),
    new Paragraph({ children: [new TextRun({ text: "Step 2: ", bold: true }), ph("what this step does and why")], spacing: { before: 200, after: 80 } }),
    ...codeBox([ph("command(s) you ran")]),
    new Paragraph({ spacing: { after: 60 } }),
    ...codeBox([ph("real output")]),

    h(isCP ? "Analysis" : "Under the Hood"),
    phPara(isCP
      ? "for each problem: brute force → bottleneck → optimised approach, with time and space complexity"
      : "what changed inside .git/ during this lab, shown with git cat-file -p, git rev-parse or ls .git/refs"),

    h("Commit Tree (Last Commit)"),
    p(`Run ./scripts/lab.sh capture ${l.nn}${l.n === 0 || isCP ? "" : " <repo>"} and paste the GRAPH and HEAD COMMIT parts of evidence/L${l.nn}/commit-tree.txt here.`,
      { children: [new TextRun({ text: `Run `, italics: true, color: "666666", size: 20 }), new TextRun({ text: `./scripts/lab.sh capture ${l.nn}${l.n === 0 || isCP ? "" : " <repo>"}`, font: MONO, size: 19, color: "666666" }), new TextRun({ text: ` and paste the GRAPH and HEAD COMMIT parts of `, italics: true, color: "666666", size: 20 }), new TextRun({ text: `evidence/L${l.nn}/commit-tree.txt`, font: MONO, size: 19, color: "666666" }), new TextRun({ text: ` here. The HEAD commit SHA must appear in this box.`, italics: true, color: "666666", size: 20 })] }),
    ...codeBox([ph("paste the commit graph and the HEAD commit, including its sha: line")]),

    h("Problems Faced and Fixes"),
    table([3000, 2700, CONTENT_W - 5700], [
      ["Symptom / error message", "Root cause", "Fix"],
      [phCell("what you saw"), phCell("why it happened"), phCell("what fixed it, or \"None\"")],
    ]),

    h("Checkpoint Questions"),
    ...l.questions.flatMap((q, i) => [
      new Paragraph({ children: [new TextRun({ text: `Q${i + 1}. `, bold: true }), ...runs(q, { bold: true })], spacing: { before: 120, after: 60 }, keepNext: true }),
      new Paragraph({ children: [new TextRun({ text: "Answer: " }), ph("your answer")], spacing: { after: 120 } }),
    ]),

    h("Conclusion / Inference"),
    phPara("4–6 lines: what you learned, what surprised you, and where you would use this in a team project"),

    h("Evaluation (for faculty)"),
    table([CONTENT_W - 2800, 1400, 1400], [
      ["Criterion", "Max", "Awarded"],
      ["Procedure with real output", "3", ""],
      ["Concept and under the hood", "2", ""],
      ["Commit tree matches procedure", "2", ""],
      ["Problems and conclusion", "1", ""],
      ["Checkpoint answers", "1", ""],
      ["Tidiness (tag, CI, append-only)", "1", ""],
      ["Total", "10", ""],
    ]),
    new Paragraph({ spacing: { before: 240 }, tabStops: [{ type: TabStopType.RIGHT, position: CONTENT_W }],
      children: [new TextRun({ text: "Faculty remarks: ____________________________" }), new TextRun({ text: "\tSignature: ______________" })] }),
  ];
}

// ---------------------------------------------------------------- document
const doc = new Document({
  creator: "Department of Computer Science",
  title: "Lab Manual: Git & GitHub and Competitive Programming",
  styles: {
    default: { document: { run: { font: FONT, size: 24 } } },
  },
  numbering: {
    config: ["bullets", "numbers", "numbers2"].map((ref) => ({
      reference: ref,
      levels: [{
        level: 0,
        format: ref === "bullets" ? LevelFormat.BULLET : LevelFormat.DECIMAL,
        text: ref === "bullets" ? "\u2022" : "%1.",
        alignment: AlignmentType.LEFT,
        style: { paragraph: { indent: { left: 540, hanging: 300 } } },
      }],
    })),
  },
  sections: [{
    properties: { page: { size: { width: PAGE_W, height: 16838 }, margin: { top: MARGIN, bottom: MARGIN, left: MARGIN, right: MARGIN } } },
    headers: {
      default: new Header({ children: [new Paragraph({
        alignment: AlignmentType.RIGHT,
        border: { bottom: { style: BorderStyle.SINGLE, size: 12, color: MAROON, space: 4 } },
        children: [ph("Name Reg-No"), new TextRun({ text: "   GIT & GITHUB AND COMPETITIVE PROGRAMMING LAB", bold: true, size: 16 })],
      })] }),
    },
    footers: {
      default: new Footer({ children: [new Paragraph({
        border: { top: { style: BorderStyle.SINGLE, size: 12, color: MAROON, space: 4 } },
        tabStops: [{ type: TabStopType.RIGHT, position: CONTENT_W }],
        children: [
          new TextRun({ text: "Dept of Computer Science · Lab Manual", italics: true, size: 20 }),
          new TextRun({ children: ["\t", PageNumber.CURRENT], size: 20 }),
        ],
      })] }),
    },
    children: [
      ...cover, ...overview, ...listOfPrograms,
      ...labs.flatMap(labSection),
      pageBreak(),
      new Paragraph({ alignment: AlignmentType.CENTER, children: [new TextRun({ text: "END OF LAB MANUAL", bold: true, color: "888888" })] }),
    ],
  }],
});

Packer.toBuffer(doc).then((buf) => {
  fs.writeFileSync(OUT, buf);
  console.log(`wrote ${path.relative(ROOT, OUT)} (${labs.length} labs, ${(buf.length / 1024).toFixed(0)} KB)`);
});
