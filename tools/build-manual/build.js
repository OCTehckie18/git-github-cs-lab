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
    "Before the lab: in Git Bash, go to your course folder and run `./scripts/lab.sh start NN` (for example `./scripts/lab.sh start 5`).",
    "During the lab: follow the lab guide step by step, and fill in the Lab NN section of this manual as you go. Replace every blue prompt that starts with “Replace”.",
    "After the lab: save and close Word, then run `./scripts/lab.sh finish NN`. It copies your commit tree for you to paste into the Commit Tree box, checks your section, submits it as tag `lab-NN` and pushes to GitHub.",
    "Upload `submit/lab-NN.zip` to the LMS before the deadline.",
    "Keep this one file for the whole course. Every lab has its own section in it. Never change a lab after it has been submitted.",
  ].map((t) => new Paragraph({ numbering: { reference: "numbers2", level: 0 }, children: runs(t) })),
];

// ---------------------------------------------------------------- how to fill + worked example
const grey = (t) => new TextRun({ text: t, italics: true, color: "666666", size: 20 });
const howTo = [
  pageBreak(),
  centre("How to Fill In This Manual", 32),
  p("Each lab has its own section, starting on a new page with a big heading such as “Lab 05”. Fill in only the section for the lab you are doing."),
  ...[
    "Click a blue prompt that starts with “Replace”, select all of it including the square brackets, and type your own text over it.",
    "Procedure: write one Step for each thing you did. Say what you did and why, then paste the command and its output. Copy text from Git Bash by selecting it with the mouse, then paste it here with Ctrl+V. A screenshot (Windows + Shift + S) is fine too.",
    "Need more steps? Select the whole Step 2 block (the Step line and its two grey boxes), copy it, paste it below, and change the number to Step 3, Step 4, …",
    "Commit Tree: you don't type this. `./scripts/lab.sh finish NN` copies it for you; click the blue prompt in the box and press Ctrl+V.",
    "Problems Faced and Fixes: write down every error you met and how you fixed it. If everything worked first time, write “No problems faced”.",
    "Don't rename the headings (Aim, Procedure: Commands and Output, Commit Tree (Last Commit), …). The checker looks for them.",
  ].map((t) => new Paragraph({ numbering: { reference: "numbers3", level: 0 }, children: runs(t), spacing: { after: 80 } })),
  p("The next two pages show a completed example, so you can see what a good write-up looks like."),
];

const exampleTitle = (t) => new Paragraph({ spacing: { before: 200, after: 80 }, keepNext: true, children: [new TextRun({ text: t, bold: true, size: 26 })] });
const example = [
  pageBreak(),
  centre("Example of a Completed Lab Section", 32),
  new Paragraph({ alignment: AlignmentType.CENTER, spacing: { after: 200 }, children: [grey("(A sample answer for Lab 05, to show the expected level of detail. Your own lab sections will have your real commands and output.)")] }),
  table([2600, CONTENT_W - 2600], [
    ["Date performed", "14-07-2026"],
    ["Git version", "git version 2.50.0.windows.1"],
    ["Repository used", "sandbox/l05-first-repo"],
    ["Submission tag", "lab-05"],
    ["GitHub link", "https://github.com/priya-sharma-cs/git-github-lab/tree/lab-05"],
  ], { header: false }),
  exampleTitle("Concept"),
  p("Git saves work in two moves. git add copies the current version of a file into the staging area, which is the list of what goes into the next snapshot. git commit then saves everything in the staging area as a commit: a permanent snapshot with my name, the time and a message. Each commit stores the SHA of the commit before it (its parent), which is how Git chains the history together. All of this is kept in the hidden .git folder."),
  exampleTitle("Procedure: Commands and Output"),
  new Paragraph({ children: [new TextRun({ text: "Step 1: ", bold: true }), new TextRun("Create a new folder and turn it into a Git repository, so Git can start tracking it.")], spacing: { before: 120, after: 80 } }),
  ...codeBox(["mkdir -p sandbox/l05-first-repo", "cd sandbox/l05-first-repo", "git init"]),
  new Paragraph({ spacing: { after: 60 } }),
  ...codeBox(["Initialized empty Git repository in C:/Users/Priya/labs/git-github-lab/sandbox/l05-first-repo/.git/"]),
  new Paragraph({ children: [new TextRun({ text: "Step 2: ", bold: true }), new TextRun("Create a file, stage it, and commit it, to save the first snapshot.")], spacing: { before: 200, after: 80 } }),
  ...codeBox(['echo "Hello, Git" > hello.txt', "git add hello.txt", 'git commit -m "feat: add hello.txt"']),
  new Paragraph({ spacing: { after: 60 } }),
  ...codeBox(["[main (root-commit) 3f2a9c1] feat: add hello.txt", " 1 file changed, 1 insertion(+)", " create mode 100644 hello.txt"]),
  new Paragraph({ children: [grey("(…Steps 3–6 continue the same way…)")], spacing: { before: 120 } }),
  exampleTitle("Under the Hood"),
  p("After my second commit, git cat-file -p HEAD showed a line “parent 3f2a9c1…”, which is the SHA of my first commit. The two commits have completely different SHAs because the SHA is calculated from the content, the author, the time and the parent. git show HEAD~1:hello.txt printed only “Hello, Git”, so the old version is still stored."),
  exampleTitle("Commit Tree (Last Commit)"),
  ...codeBox([
    "Commit graph (git log --graph --oneline --decorate --all):",
    "* 8b41d0e (HEAD -> main) feat: add a second line",
    "* 3f2a9c1 feat: add hello.txt",
    "",
    "Last commit (git cat-file -p HEAD):",
    "sha: 8b41d0e5c7a2f1e9b3d4c6a8e0f2b4d6c8e0a2b4",
    "tree 9c1f2e3d…",
    "parent 3f2a9c1e…",
    "author Priya Sharma <priya@example.com> 1784012400 +0530",
  ]),
  exampleTitle("Problems Faced and Fixes"),
  table([3000, 2700, CONTENT_W - 5700], [
    ["Symptom / error message", "Root cause", "Fix"],
    ["Author identity unknown", "My name and email were not set in Git", "git config --global user.name and user.email"],
    ["Screen showed (END) after git log", "Long output opens in a pager", "Pressed q to quit"],
  ]),
  exampleTitle("Checkpoint Questions"),
  new Paragraph({ children: [new TextRun({ text: "Q1. What is the difference between git add and git commit?", bold: true })], spacing: { after: 60 } }),
  new Paragraph({ children: [new TextRun("Answer: git add only puts a change in the staging area; nothing is saved in the history yet. git commit takes everything in the staging area and saves it as a permanent snapshot with a message.")] }),
  exampleTitle("Conclusion / Inference"),
  p("I learned that Git keeps every version, and that each commit points to its parent. Staging lets me choose exactly what goes into a commit. In a team project I would make small commits with clear messages, so teammates can see what changed and why."),
];

// ---------------------------------------------------------------- one lab section
function labSection(l) {
  const isCP = l.n >= 1 && l.n <= 3;
  const REPOS = { "04": "l04-scope", "05": "l05-first-repo", "06": "l06-state", "07": "l07-push-demo", "08": "l07-push-demo (and l08-laptopB)",
    "09": "l09-fork", "10": "l10-branches", "11": "l11-conflict", "12": "l12-stash", "13": "l13-rebase", "14": "l14-tag-pick" };
  const repoHint = l.n === 0 || isCP ? "the course repository" : `sandbox/${REPOS[l.nn]}`;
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
      ["GitHub link", phCell(`https://github.com/<you>/git-github-lab/tree/lab-${l.nn}`)],
    ], { header: false }),

    h("Aim"),
    p(l.aim),
    p(`Lab guide: labs/L${l.nn}-…/README.md`, { children: [new TextRun({ text: `Lab guide: `, color: "666666" }), new TextRun({ text: `labs/${fs.readdirSync(path.join(ROOT, "labs")).find((d) => d.startsWith("L" + l.nn))}/README.md`, font: MONO, size: 19, color: "666666" })] }),
    rule(),

    h("Concept"),
    phPara(isCP
      ? "in 5–10 lines, the key idea or pattern behind the problems in this lab, in your own words"
      : "in 5–10 lines, in your own words, explain the main idea of this lab (see “The big idea” in the guide). A small diagram earns extra credit"),

    h("Procedure: Commands and Output"),
    new Paragraph({ spacing: { after: 120 }, children: [grey("One Step for each thing you did: what and why, the command, and its real output (or a screenshot). Need more? Copy the Step 2 block and paste it below as Step 3, Step 4, …")] }),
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
      : "what you observed: the outputs that show what Git stored or changed, and what they mean. The guide's “Write in your manual” notes tell you what to include"),

    h("Commit Tree (Last Commit)"),
    new Paragraph({ spacing: { after: 120 }, children: [grey("You don't type this. Run "), new TextRun({ text: `./scripts/lab.sh finish ${Number(l.nn)}`, font: MONO, size: 19, color: "666666" }), grey(": it copies the commit tree for you. Click the blue prompt below and press Ctrl+V.")] }),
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
    config: ["bullets", "numbers", "numbers2", "numbers3"].map((ref) => ({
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
      ...cover, ...overview, ...listOfPrograms, ...howTo, ...example,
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
