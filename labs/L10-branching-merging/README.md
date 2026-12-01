# L10: Feature Branches, Switching and Merging 🌿

> **You will:** create branches for new features, switch between them, and merge them back into `main`, seeing both kinds of merge Git can do.

⏱ **About 60 minutes** · 🟡 Intermediate · **You need:** Lab 06 done.

## The big idea

A **branch** is a label that points at a commit. Creating one is instant and costs almost nothing. That's why developers make a new branch for every feature, then **merge** it back when it's done.

```text
 FAST-FORWARD merge                         THREE-WAY merge
 (main had no new commits)                  (main moved on while you worked)

 main ●──●                                  main ●──●──●──────M   ← M = merge commit
          ╲                                          ╲        ╱      (it has TWO parents)
 feat      ●──●                             feat      ●──●───
 → Git just moves main forward to feat      → Git creates a new commit joining both
```

---

## Before you start
```bash
cd ~/labs/git-github-lab
./scripts/lab.sh start 10
```

---

## Step 1: Set up a small project

💻 **Type this:**
```bash
mkdir -p sandbox/l10-branches
cd sandbox/l10-branches
git init
printf "def add(a, b):\n    return a + b\n" > calc.py     # printf writes multiple lines (\n = new line)
git add calc.py
git commit -m "feat: add()"
cat calc.py
```
✅ **You should see** the two lines of the `add` function.

---

## Step 2: Create a branch and switch to it

💻 **Type this:**
```bash
git branch                       # lists branches; * marks the one you're on → * main
git branch feature/sub           # create a branch (you stay on main)
git switch feature/sub           # move to it
git branch                       # now * feature/sub
```
`git switch -c <name>` does both steps (create **and** switch) in one go. You'll use it next.

---

## Step 3: A fast-forward merge

💻 **Type this:**
```bash
printf "\ndef sub(a, b):\n    return a - b\n" >> calc.py
git commit -am "feat: sub()"
git switch main
cat calc.py                      # no sub() here: it only exists on feature/sub
git merge feature/sub
cat calc.py                      # now sub() is here
```
✅ **You should see** `Fast-forward` in the merge output. Git simply moved `main` forward, and no new commit was needed.

---

## Step 4: A three-way merge

This time `main` will have its own new commit before you merge.

💻 **Type this:**
```bash
git switch -c feature/mul                               # branch from the current main
printf "def mul(a, b):\n    return a * b\n" > mul.py    # a NEW file, so no clash
git add mul.py
git commit -m "feat: mul()"

git switch main
echo "# Calculator project" > README.md                 # main also gets a new commit
git add README.md
git commit -m "docs: README"

git merge feature/mul -m "merge: feature/mul into main"
git log --oneline --graph --all
```
✅ **You should see** a graph where two lines join:
```text
*   e4f5a6b (HEAD -> main) merge: feature/mul into main
|\
| * 1c2d3e4 (feature/mul) feat: mul()
* | 9a8b7c6 docs: README
|/
* …       feat: sub()
* …       feat: add()
```
Look at the merge commit. It has **two parents**:
```bash
git cat-file -p HEAD             # two "parent" lines
```

🛑 **Stop and check:** your graph has one merge commit with two parents. If yours is a straight line, `main` didn't get the README commit before the merge. Re-read Step 4.

📝 **Write in your manual,** under **Under the Hood**: why was Step 3 a fast-forward, but Step 4 needed a merge commit?

---

## Step 5: Clean up finished branches

💻 **Type this:**
```bash
git branch --merged              # branches whose work is already in main
git branch -d feature/sub feature/mul
git branch                       # only main is left
```
`-d` refuses to delete a branch that isn't merged yet, which protects you from losing work.

---

## Step 6: Finish
```bash
cd ~/labs/git-github-lab
./scripts/lab.sh finish 10
```

---

## Checkpoint
1. When does Git do a fast-forward, and when does it make a merge commit?
2. What is special about a merge commit, compared with a normal commit?
3. What is the difference between `git branch -d` and `git branch -D`?

## 🚀 Going further (optional)
- `git merge --no-ff <branch>` forces a merge commit even when a fast-forward is possible. Why might a team want that?
- Delete an unmerged branch with `-D`, then get it back: find its commit with `git reflog`, then run `git branch rescued <sha>`.
- Branches are tiny files: `cat .git/refs/heads/main`.
