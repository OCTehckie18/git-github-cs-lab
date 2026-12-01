# Git & GitHub + Competitive Programming: Zero to Hero 🧠⚙️

> A hands-on lab track that takes you from *"what is a commit?"* to rebasing, cherry-picking and resolving conflicts like an engineer, with competitive programming practice alongside it.
> **The rule here: learn why it works first, then type the command.**

You complete **15 labs** (`L00`–`L14`). After **every** lab you:

1. Fill in a copy of [`templates/LAB_TEMPLATE.md`](templates/LAB_TEMPLATE.md) and **append** it to your running [`LAB_MANUAL.md`](LAB_MANUAL.md).
2. Capture your **commit tree** with `./scripts/lab.sh capture <NN>`.
3. Seal and package the lab with `./scripts/lab.sh submit <NN>`, then upload the zip it creates.

By the end, `LAB_MANUAL.md` is one continuous engineering logbook covering all 15 labs. Your Git history shows the work was done lab by lab.

---

## 🗺️ Learning path

```
                 ┌──────────────────────── TRACK A: Problem Solving ────────────────────────┐
  L00 Bootstrap ─┤  L01 Accounts + 2×3 problems → L02 LeetCode arrays/strings → L03 CF contest │
                 └──────────────────────────────────────────────────────────────────────────┘
                 ┌──────────────────────── TRACK B: Git Internals → Collaboration ──────────┐
                 │  L04 Install/config → L05 init/commit → L06 status/log                    │
                 │       → L07 remote/push → L08 pull/sync → L09 fork/PR                     │
                 │       → L10 branch/merge → L11 conflicts → L12 stash                      │
                 │       → L13 rebase → L14 tag + cherry-pick                                │
                 └──────────────────────────────────────────────────────────────────────────┘
```

### Track A: Problem Solving 🧩

| Lab | Folder | You will… | 💥 Key insight |
|---|---|---|---|
| L00 | [`labs/L00-bootstrap`](labs/L00-bootstrap) | Get your own copy of this repo and set up the lab workflow | The repo *is* your submission record |
| L01 | [`labs/L01-cp-accounts`](labs/L01-cp-accounts) | Create LeetCode, HackerRank and Codeforces accounts and solve 2 problems on each | Each judge has its own I/O contract |
| L02 | [`labs/L02-leetcode-arrays-strings`](labs/L02-leetcode-arrays-strings) | Solve array and string problems and write up the strategy for each | O(n²) to O(n) is a pattern you can recognise |
| L03 | [`labs/L03-codeforces-contest`](labs/L03-codeforces-contest) | Take part in a live Codeforces contest and write a solution analysis report | Reading the verdicts (WA/TLE/MLE) |

### Track B: Git & GitHub 🌳

| Lab | Folder | You will… | 💥 Key insight |
|---|---|---|---|
| L04 | [`labs/L04-git-install-config`](labs/L04-git-install-config) | Install Git and configure your identity, editor, line endings and SSH | Config has 3 scopes: system → global → local |
| L05 | [`labs/L05-init-and-first-commit`](labs/L05-init-and-first-commit) | `init`, `add`, `commit` while watching `.git/` change | A commit is a hashed snapshot (tree + parent + author) |
| L06 | [`labs/L06-status-and-log`](labs/L06-status-and-log) | Read state with `status`, `log`, `diff`, `show` | There are 3 trees: working dir, index, HEAD |
| L07 | [`labs/L07-github-remote-push`](labs/L07-github-remote-push) | Link a local repo to GitHub and `push` | `origin/main` is a *local* tracking ref |
| L08 | [`labs/L08-pull-and-sync`](labs/L08-pull-and-sync) | `fetch`, `pull`, `pull --rebase`, handle divergence | `pull` = `fetch` + `merge` |
| L09 | [`labs/L09-fork-clone-pr`](labs/L09-fork-clone-pr) | Fork, clone, add `upstream`, open a Pull Request | A fork is a server-side clone |
| L10 | [`labs/L10-branching-merging`](labs/L10-branching-merging) | Create and switch feature branches, then merge them fast-forward and 3-way | A branch is a 41-byte file |
| L11 | [`labs/L11-merge-conflicts`](labs/L11-merge-conflicts) | Simulate a 2-developer conflict and resolve it | Conflict markers show the stages `:1:` `:2:` `:3:` |
| L12 | [`labs/L12-git-stash`](labs/L12-git-stash) | `stash push/list/apply/pop/drop` during an "urgent hotfix" | A stash is stored as commits |
| L13 | [`labs/L13-git-rebase`](labs/L13-git-rebase) | Rebase a feature onto `main` and compare the graph with a merge | Rebase *rewrites* commits, so the SHAs change |
| L14 | [`labs/L14-tag-cherry-pick`](labs/L14-tag-cherry-pick) | Lightweight and annotated tags, `cherry-pick` across branches | Cherry-pick replays a single commit's diff |

---

## 🏗️ Repository layout

```
.
├── README.md                     ← you are here (course map)
├── LAB_MANUAL.md                 ← YOUR continuous lab manual (append after every lab)
├── SUBMISSION.md                 ← exactly what to submit, and how
├── templates/
│   ├── LAB_TEMPLATE.md           ← copy this for every lab
│   └── CF_CONTEST_REPORT.md      ← used in L03
├── labs/
│   └── LNN-<topic>/README.md     ← lab guide: concept → commands → expected output → challenge
├── solutions/                    ← YOUR code for L01–L03 (one file per problem)
├── evidence/
│   └── LNN/                      ← auto-generated: commit-tree.txt, env.txt (+ your screenshots)
├── sandbox/                      ← git-ignored playground for the practice repos in L05–L14
├── cheatsheets/git.md            ← one-page command reference
├── scripts/lab.sh                ← start / capture / submit / check helper
└── .github/
    ├── workflows/lab-manual-check.yml   ← CI checks your manual on every push
    └── PULL_REQUEST_TEMPLATE.md
```

> **Why `sandbox/`?** The Git labs make you create throwaway repos. A repo nested inside another repo would confuse both of them, so `sandbox/` is listed in `.gitignore`. Your course repo never tracks the practice repos. It only tracks their **commit tree**, which `lab.sh capture` exports for you.

---

## 🔁 The per-lab loop (memorise this)

```bash
./scripts/lab.sh start 05                 # appends a pre-filled Lab 05 section to LAB_MANUAL.md
# ... do the lab, working in sandbox/ ...
# ... fill the Lab 05 section in LAB_MANUAL.md as you go ...
./scripts/lab.sh capture 05 sandbox/l05-first-repo   # exports that repo's commit tree + env info
./scripts/lab.sh check 05                 # lints your manual section (no TODOs left)
./scripts/lab.sh submit 05                # commits, tags lab-05, builds submit/lab-05.zip
git push --follow-tags                    # publishes the commit + tag to your GitHub repo
```

Upload `submit/lab-05.zip` to the LMS. Full details are in [SUBMISSION.md](SUBMISSION.md).

---

## 🧑‍🏫 For instructors

- Publish this repo as a **GitHub template repository** (Settings → *Template repository*). Students click **Use this template** to create a **private** copy, then add you as a collaborator.
- Every submission is a tag (`lab-NN`), so you can grade any lab with `git checkout lab-NN`.
- The CI workflow blocks a push whose manual has leftover placeholders or is missing a section.
- To see how each student's manual grew from one lab to the next, run `git diff lab-04 lab-05 -- LAB_MANUAL.md`.

## ✅ Prerequisites

A laptop (Windows, macOS or Linux), a browser and an email address. Lab L00 walks you through everything else.
On Windows, **run every command in Git Bash** (it is installed with Git for Windows).
