# L06: Reading Git's State: `git status`, `git log`, `git diff` 🧭

> **You will:** learn to read `git status`, compare versions of a file with `git diff`, and search your history with `git log`.

⏱ **About 60 minutes** · 🟢 Beginner · **You need:** Lab 05 done.

## The big idea

At any moment, a file can exist in **three versions**:

```text
  Working folder        Staging area           Last commit
  (what you see)  ──►   (after git add)  ──►   (after git commit)

  git diff            compares  working folder ↔ staging area
  git diff --staged   compares  staging area   ↔ last commit
```
`git status` summarises how those three versions differ. Learn to read it and you'll always know what Git is about to do.

---

## Before you start
```bash
cd ~/labs/git-github-lab
./scripts/lab.sh start 6
```

---

## Step 1: Make a repo with some history

💻 **Type this.** The `for` line makes 5 commits in one go; read the comment to see how.
```bash
mkdir -p sandbox/l06-state
cd sandbox/l06-state
git init
# for each number 1 to 5: add a line to app.txt, stage it, commit it
for i in 1 2 3 4 5; do echo "line $i" >> app.txt; git add app.txt; git commit -q -m "feat: line $i"; done
echo "# notes" > notes.md
git add notes.md
git commit -m "docs: add notes"
git log --oneline
```
✅ **You should see** 6 commits, newest first:
```text
a1b2c3d (HEAD -> main) docs: add notes
…       feat: line 5
…
…       feat: line 1
```

---

## Step 2: The short status codes

`git status -s` shows a short two-letter code for each file. **Left letter = staging area; right letter = working folder.**

💻 **Type each line and look at the output each time:**
```bash
echo "line 6" >> app.txt
git status -s            # " M app.txt"   changed, not staged yet (M on the RIGHT)
git add app.txt
git status -s            # "M  app.txt"   staged (M on the LEFT)
echo "line 7" >> app.txt
git status -s            # "MM app.txt"   staged AND changed again
echo "temporary" > scratch.tmp
git status -s            # "?? scratch.tmp"   untracked: Git has never seen it
```

📝 **Write in your manual,** under **Under the Hood**, a small table:

| Code | Meaning |
|---|---|
| ` M` | … |
| `M ` | … |
| `MM` | … |
| `??` | … |

---

## Step 3: Ignore a file with `.gitignore`

💻 **Type this:**
```bash
echo "*.tmp" > .gitignore       # "ignore every file ending in .tmp"
git status -s                   # scratch.tmp is gone from the list; .gitignore appears as ??
```
`.gitignore` is how projects keep temporary files, passwords and build output out of Git.

---

## Step 4: See the differences with `git diff`

💻 **Type this:**
```bash
git diff              # working folder vs staging area → shows only "+line 7"
git diff --staged     # staging area vs last commit   → shows only "+line 6"
```
✅ **You should see** `+line 7` from the first command and `+line 6` from the second. Lines starting with `+` were added; lines starting with `-` were removed.

Now save it all:
```bash
git add .
git commit -m "feat: lines 6-7 and gitignore"
```

🛑 **Stop and check:** `git status` should now say `nothing to commit, working tree clean`.

---

## Step 5: Search your history with `git log`

💻 **Try each of these:**
```bash
git log --oneline                    # one line per commit
git log --oneline --graph --all      # a picture of the history (useful once you have branches)
git log -3 --stat                    # the last 3 commits, with which files changed
git log --grep="docs"                # commits whose MESSAGE contains "docs"
git log -S "line 3" --oneline        # commits that ADDED or REMOVED the text "line 3"
git log --oneline -- notes.md        # the history of one file
git show HEAD~2                      # everything about the commit 2 before the latest
```
🆘 **If it goes wrong:** if you see `(END)` or `:` at the bottom, press `q` to get back.

📝 **Write in your manual:** pick 4 of these commands. Make each one a *Step*, with its output and one line saying what it is useful for.

---

## Step 6: Finish
```bash
cd ~/labs/git-github-lab
./scripts/lab.sh finish 6
```

---

## Checkpoint
1. What do the codes ` M`, `M `, `MM` and `??` mean in `git status -s`?
2. `git diff` shows nothing, but `git status` says "Changes to be committed". Why?
3. Which command finds the commit that first added the text `TODO` to a file?

## 🚀 Going further (optional)
- `git blame app.txt` shows who last changed each line, and in which commit.
- Make a colourful history shortcut:
  `git config --global alias.hist 'log --pretty=format:"%C(yellow)%h%Creset %ad %C(cyan)%an%Creset %s%C(auto)%d" --date=short --graph'`, then run `git hist`.
