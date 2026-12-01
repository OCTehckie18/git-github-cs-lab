# Git & GitHub + Competitive Programming: Zero to Hero 🧠⚙️

> A hands-on lab course for **first-year Computer Science students**. You'll start from *"what is a terminal?"* and work up to using Git and GitHub the way software teams do, and solving problems on LeetCode, HackerRank and Codeforces along the way.
> **No previous experience needed.**

## 👉 New here? Start with these, in order

1. 📘 **[START_HERE.md](START_HERE.md)**: the terminal basics and how this course works (20 minutes)
2. ⭐ **[Lab 00](labs/L00-bootstrap/README.md)**: install Git and set up your own copy of this course
3. Keep **[HELP.md](HELP.md)** (common errors and fixes) and **[GLOSSARY.md](GLOSSARY.md)** (word meanings) open while you work

---

## 🔁 What you do in every lab

```bash
cd ~/labs/git-github-lab         # 1. go to your course folder
./scripts/lab.sh start 5         # 2. begin the lab (it tells you what to open)
#    … follow the lab guide, and fill in the "Lab 05" section of LAB_MANUAL.docx as you go …
./scripts/lab.sh finish 5        # 3. it walks you through: commit tree → check → submit → push
#    … then upload submit/lab-05.zip to the LMS
```

Two more helpers:
```bash
./scripts/lab.sh doctor          # checks your setup and tells you how to fix problems
./scripts/lab.sh status          # shows which labs you've finished and what's next
```

Your **lab manual** is one Word file, [`LAB_MANUAL.docx`](LAB_MANUAL.docx), for the whole course. Every lab already has a section waiting for you, with blue **[Replace: …]** prompts showing what to write. Near the start of the manual there is a **completed example** so you can see what a good write-up looks like.

---

## 🗺️ The 15 labs

### Part A: Problem solving 🧩

| Lab | You will… | Time |
|---|---|---|
| [L00](labs/L00-bootstrap/README.md) | Install Git, make your own copy of this course, and practise the lab routine | 90 min |
| [L01](labs/L01-cp-accounts/README.md) | Create LeetCode, HackerRank and Codeforces accounts and solve 2 problems on each | 2 h |
| [L02](labs/L02-leetcode-arrays-strings/README.md) | Solve array and string problems, and explain how you made the slow version fast | 2 h |
| [L03](labs/L03-codeforces-contest/README.md) | Take part in a Codeforces contest and write a short report on it | 3.5 h |

### Part B: Git and GitHub 🌳

| Lab | You will… | Time |
|---|---|---|
| [L04](labs/L04-git-install-config/README.md) | Set up Git properly, and learn where its settings live | 75 min |
| [L05](labs/L05-init-and-first-commit/README.md) | Create a repo and make your first commits (`init`, `add`, `commit`) | 60 min |
| [L06](labs/L06-status-and-log/README.md) | Read what Git is telling you (`status`, `diff`, `log`) | 60 min |
| [L07](labs/L07-github-remote-push/README.md) | Put a repo on GitHub with `git push` | 60 min |
| [L08](labs/L08-pull-and-sync/README.md) | Keep two copies in sync with `fetch` and `pull` (play two people) | 75 min |
| [L09](labs/L09-fork-clone-pr/README.md) | Contribute to a class repo with a fork and a Pull Request | 75 min |
| [L10](labs/L10-branching-merging/README.md) | Work on feature branches and merge them | 60 min |
| [L11](labs/L11-merge-conflicts/README.md) | Cause a merge conflict on purpose and resolve it | 75 min |
| [L12](labs/L12-git-stash/README.md) | Put unfinished work aside with `stash` to fix an urgent bug | 45 min |
| [L13](labs/L13-git-rebase/README.md) | Move a branch onto the latest `main` with `rebase` | 60 min |
| [L14](labs/L14-tag-cherry-pick/README.md) | Mark releases with tags and copy one fix with `cherry-pick` | 60 min |

Every guide follows the same pattern: **the big idea** in plain English → numbered steps, each with 💻 *Type this*, ✅ *You should see* and 🆘 *If it goes wrong* → 📝 what to write in your manual → checkpoint questions → 🚀 optional extras.

---

## 🏗️ What's in this repository

```
.
├── START_HERE.md          ← read this first
├── HELP.md                ← common errors and their fixes
├── GLOSSARY.md            ← what each word means
├── LAB_MANUAL.docx        ← YOUR lab manual (Word): fill in one section per lab
├── SUBMISSION.md          ← how submission works and how labs are marked
├── labs/LNN-<topic>/      ← the 15 lab guides
├── scripts/lab.sh         ← your lab assistant: doctor, start, finish, status
├── solutions/             ← YOUR code for labs 01–03
├── evidence/LNN/          ← saved automatically: your commit tree (+ your screenshots)
├── sandbox/               ← practice repos for labs 04–14 (Git ignores this folder)
├── cheatsheets/git.md     ← one-page command reference
├── templates/             ← the Codeforces report template (lab 03)
└── tools/build-manual/    ← teachers only: rebuilds the blank LAB_MANUAL.docx
```

---

## 🧑‍🏫 For teachers

- Publish this repo as a **template repository** (*Settings → General → Template repository*). Students click **Use this template**, name their copy `git-github-lab`, make it **private**, and add you as a collaborator (Lab 00).
- Each submission is a tag (`lab-NN`) plus a zip containing the student's `LAB_MANUAL.docx`, ready to open in Word. Every lab section ends with an *Evaluation (for faculty)* table.
- CI checks each submitted lab: placeholders filled in, the commit tree pasted, and earlier labs left unchanged. Details are in [SUBMISSION.md](SUBMISSION.md).
- After editing a lab guide, rebuild the blank manual with `cd tools/build-manual && npm install && npm run build`. Do this before the semester starts, because student copies don't receive later changes.
- Lab 09 needs a public practice repo called `class-contributions` for students to fork.
