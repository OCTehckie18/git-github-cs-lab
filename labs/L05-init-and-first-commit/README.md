# L05: `git init` and Your First Commit 🔬

> **You will:** create a Git repository from scratch, save your first two commits, and look inside the hidden `.git` folder to see what Git stored.

⏱ **About 60 minutes** · 🟢 Beginner · **You need:** Lab 04 done.

## The big idea

Saving work in Git takes **two moves**:

```text
  your files  ──git add──►  staging area  ──git commit──►  history
  (edit freely)            ("this goes in the next          (a permanent snapshot
                            snapshot")                       with a message)
```

Why two moves? You might change 5 files but want to save only 2 of them in this snapshot. `git add` picks them; `git commit` saves them.

Every commit gets a unique code called a **SHA** (like `3f2a9c1…`). Git keeps everything inside a hidden folder called **`.git`**.

---

## Before you start
```bash
cd ~/labs/git-github-lab
./scripts/lab.sh start 5
```

---

## Step 1: Create a new repository

💻 **Type this:**
```bash
mkdir -p sandbox/l05-first-repo     # a new folder for this lab
cd sandbox/l05-first-repo           # go into it
git init                            # turn it into a Git repository
```
✅ **You should see:**
```text
Initialized empty Git repository in C:/Users/<you>/labs/git-github-lab/sandbox/l05-first-repo/.git/
```
Look at the hidden folder Git just created:
```bash
ls -a          # the -a shows hidden files: you'll see  .  ..  .git
ls .git        # Git's storage: HEAD  config  hooks  objects  refs  ...
```

📝 **Write in your manual:** *Step 1* = these commands and their output.

---

## Step 2: Create a file and check the status

💻 **Type this:**
```bash
echo "Hello, Git" > hello.txt      # create a file with one line
git status
```
✅ **You should see:**
```text
On branch main

No commits yet

Untracked files:
  (use "git add <file>..." to include in what will be committed)
        hello.txt
```
**Untracked** means Git can see the file, but isn't saving it yet.

---

## Step 3: Stage the file (`git add`)

💻 **Type this:**
```bash
git add hello.txt
git status
```
✅ **You should see:**
```text
Changes to be committed:
  (use "git rm --cached <file>..." to unstage)
        new file:   hello.txt
```
The file is now in the **staging area**, ready for the next snapshot.

---

## Step 4: Commit it

💻 **Type this:**
```bash
git commit -m "feat: add hello.txt"
```
✅ **You should see** (your code will differ):
```text
[main (root-commit) 3f2a9c1] feat: add hello.txt
 1 file changed, 1 insertion(+)
 create mode 100644 hello.txt
```
`3f2a9c1` is the start of your commit's SHA. `root-commit` means it's the very first commit.

🆘 **If it goes wrong:** `Author identity unknown` → go back to Lab 00, Step 5.

Look at your history:
```bash
git log
```
✅ **You should see** your commit with its full SHA, your name, the date and the message. (If the output fills the screen and shows `(END)`, press `q`.)

---

## Step 5: Make a second commit

💻 **Type this:**
```bash
echo "Second line" >> hello.txt     # >> adds a line to the file
git status                          # "modified: hello.txt"
git diff                            # shows exactly what changed (+ is an added line)
git add hello.txt
git commit -m "feat: add a second line"
git log --oneline
```
✅ **You should see** two commits, newest first:
```text
8b41d0e (HEAD -> main) feat: add a second line
3f2a9c1 feat: add hello.txt
```

🛑 **Stop and check:** you should have exactly 2 commits. If not, re-do Steps 4–5.

---

## Step 6: Look inside a commit

Every commit records its **parent** (the commit before it). That's how Git chains your history together.

💻 **Type this:**
```bash
git cat-file -p HEAD
```
✅ **You should see** something like:
```text
tree 9c1f…
parent 3f2a9c1…
author Priya Sharma <priya@example.com> 1764601200 +0530
committer Priya Sharma <priya@example.com> 1764601200 +0530

feat: add a second line
```
`HEAD` means "the commit I'm on now". The **parent** line points at your first commit. Now see the file as it was in the **first** commit:
```bash
git show HEAD~1:hello.txt       # HEAD~1 = one commit before HEAD
```
✅ **You should see** only `Hello, Git`. The second line wasn't there yet.

📝 **Write in your manual,** under **Under the Hood**:
- What `git add` does, and what `git commit` does (in your own words).
- The `parent` line from Step 6, and why it matters.
- Why the two commits have completely different SHAs.

---

## Step 7: Finish

Go back to your course folder and run finish:
```bash
cd ~/labs/git-github-lab
./scripts/lab.sh finish 5
```

---

## Checkpoint
1. What is the difference between `git add` and `git commit`?
2. What does "untracked" mean in `git status`?
3. Your second commit has a "parent" line. Which commit does it point to, and why does Git store it?

## 🚀 Going further (optional)
- Run `find .git/objects -type f`. Each file is one stored object. Can you work out which one is the blob for `hello.txt`? (Hint: `git hash-object hello.txt`.)
- Build a commit using only Git's low-level "plumbing" commands:
  ```bash
  echo "plumbing!" | git hash-object -w --stdin            # → blob SHA
  git update-index --add --cacheinfo 100644,<blob-sha>,plumb.txt
  git write-tree                                           # → tree SHA
  echo "chore: plumbing commit" | git commit-tree <tree-sha> -p HEAD   # → commit SHA
  git update-ref refs/heads/main <commit-sha>
  git log --oneline
  ```
