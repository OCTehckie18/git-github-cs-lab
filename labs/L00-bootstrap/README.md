# L00: Bootstrap: Your Course Repo ⭐

> **You will:** create your own private copy of this repo, clone it, and do one full start → capture → submit cycle so the workflow is familiar before the real labs.

## Concept in 60 seconds

```
 instructor/git-github-cp-lab  ──"Use this template"──►  you/git-github-cp-lab (private)
        (template repo)                                         │  git clone
                                                                ▼
                                                     your laptop: working copy
                                                     LAB_MANUAL.docx fills up lab by lab
                                                     tag lab-00, lab-01, … = submissions
```

A **template repo** gives you a fresh repo with *no shared history*. A **fork** (L09) keeps a link to the original. You use a template here so that your submissions stay private.

## Steps

1. **Install Git (minimal).** Lab L04 goes deeper. For now:
   - Windows: <https://git-scm.com/download/win>. Accept the defaults, then open **Git Bash**.
   - macOS: `xcode-select --install`
   - Debian/Ubuntu: `sudo apt update && sudo apt install -y git`
   ```bash
   git --version
   ```
   Expected output: `git version 2.4x.x` or newer.

2. **Create a GitHub account** at <https://github.com/signup> if you don't have one.

3. **Create your copy.** Open the course repo, click **Use this template → Create a new repository**, set **Visibility: Private**, and name it `git-github-cp-lab`.
   Then go to *Settings → Collaborators* and add your instructor.

4. **Clone it.**
   ```bash
   mkdir -p ~/labs && cd ~/labs
   git clone https://github.com/<you>/git-github-cp-lab.git
   cd git-github-cp-lab
   git config user.name  "Your Name"          # repo-local for now; L04 sets it globally
   git config user.email "you@example.com"
   ```
   The first push asks you to sign in through the browser (Git Credential Manager), or for a personal access token. L07 covers both.

5. **Open `LAB_MANUAL.docx` in Word** and fill in the cover table: name, register number, class, year, GitHub username and repo URL. Then fill in the page header: double-click the top of any page and replace `[Replace: Name Reg-No]`.

6. **Run the full loop once:**
   ```bash
   ./scripts/lab.sh start 00
   # in Word, fill the "Lab 00" section: Procedure = the commands above with their real output
   # paste the commit tree from evidence/L00/commit-tree.txt, then save and CLOSE Word
   ./scripts/lab.sh capture 00
   ./scripts/lab.sh check 00
   ./scripts/lab.sh submit 00
   git push --follow-tags
   ```
   If you get `Permission denied`, run `chmod +x scripts/lab.sh`, or call it as `bash scripts/lab.sh …`.

7. Open your repo on GitHub → **Actions**. The `lab-manual-check` workflow should be green ✅.

## Under the hood
- `git clone` = `git init` + `git remote add origin <url>` + `git fetch` + `git checkout main`.
- `lab.sh submit` creates an **annotated tag**, which is a real Git object with a tagger, a date and a message. Run `git cat-file -p lab-00` to see it.

## Checkpoint
1. Why does this course use "Use this template" and not "Fork" for your submission repo?
2. What 4 operations does `git clone` perform?
3. Where is the tag `lab-00` stored inside `.git/`?

## Evidence
`./scripts/lab.sh capture 00` captures the course repo itself. Add a screenshot of the green Actions run to `evidence/L00/`.
