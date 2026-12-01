# 📦 How Submission Works

Every lab is submitted the **same way**, and one command does most of it:

```bash
cd ~/labs/git-github-lab
./scripts/lab.sh finish 7
```

`finish` walks you through 4 steps and tells you exactly what to do at each one:

| Step | What happens | What you do |
|---|---|---|
| 1. Save the commit tree | Saves `evidence/L07/commit-tree.txt` from the lab's practice repo, and **copies a short version to your clipboard** | Nothing |
| 2. Paste it | Waits for you | In Word, click the blue prompt in Lab 07's **Commit Tree (Last Commit)** box, press `Ctrl + V`, save, and **close Word**. Then press Enter |
| 3. Check and submit | Checks your Lab 07 section. If anything is missing, it says exactly what and how to fix it. Then it saves a commit and creates the tag `lab-07` | Fix anything it lists, then press Enter to check again |
| 4. Push | Sends everything to GitHub | Sign in if a browser window asks |

At the end it prints the file to upload: **`submit/lab-07.zip`**. Upload that to the LMS.

The zip contains:
- `LAB_MANUAL.docx`: your whole manual, as it was at this submission
- `evidence/L07/`: your commit tree, setup info and screenshots
- `SUBMISSION.txt`: the lab number, tag, commit code, your repo address and the time

> The individual commands are still there if you need them: `capture`, `check` and `submit`. `./scripts/lab.sh help` lists them.

---

## What the "commit tree" is

`evidence/LNN/commit-tree.txt` is a record of the practice repo at the end of the lab:

| Part | Command it comes from | What it shows |
|---|---|---|
| GRAPH | `git log --graph --oneline --decorate --all` | A picture of all your commits and branches |
| HEAD COMMIT | `git cat-file -p HEAD` | Your last commit: its code (SHA), parent, author, time and message |
| HEAD TREE | `git ls-tree -r HEAD` | Every file saved in that last commit |

The short version you paste into Word contains the GRAPH and HEAD COMMIT parts. Commit codes depend on **your name and the exact time**, so nobody else's commit tree can match yours.

## How each lab is marked (10 marks)

| What | Marks |
|---|---|
| **Procedure:** every step you did, with the command and its real output, in order, each with a reason | 3 |
| **Concept** and **Under the Hood** (or **Analysis** for labs 01–03), in your own words | 2 |
| **Commit tree** matches what your Procedure describes | 2 |
| **Problems Faced and Fixes**, and **Conclusion** | 1 |
| **Checkpoint** answers | 1 |
| **Tidiness:** submitted with `finish`, green tick on GitHub, earlier labs not changed | 1 |

## Rules ⚠️

- **Paste real output only.** Your teacher compares the commit codes in your Procedure with your commit tree. Made-up output doesn't match.
- **Don't change a lab after you've submitted it.** If you find a mistake later, add an "Errata" note to your *current* lab explaining it.
- **Never paste passwords, tokens or private keys** into the manual or the repo.
- **Late resubmission:** fix the lab and run `./scripts/lab.sh finish NN` again. It creates `lab-NN-r2`, and your first submission is kept.
- **What the automatic check looks for:**
  - your cover page and page header are filled in
  - no blue `[Replace: …]` prompts are left in the lab
  - the headings are unchanged
  - at least 2 Steps are written
  - your last commit's code appears in the Commit Tree box
