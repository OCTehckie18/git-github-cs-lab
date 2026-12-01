# L12: `git stash`: Put Work Aside, Fix a Bug, Come Back 🅿️

> **Scenario:** you are halfway through a new feature when an urgent bug report arrives. You need a clean folder right now, without committing half-finished code. `git stash` puts your changes on a shelf, and gives them back later.

⏱ **About 45 minutes** · 🟢→🟡 · **You need:** Lab 10 done.

## The big idea

```text
  half-finished work  ──git stash──►  🗄 the stash shelf   (your folder is clean again)
                                           │
  …fix the urgent bug, commit it…          │
                                           ▼
  half-finished work  ◄──git stash pop──   (taken back off the shelf)
```

| Command | What it does |
|---|---|
| `git stash push -m "msg"` | Put changes on the shelf, with a label |
| `git stash list` | See what's on the shelf |
| `git stash pop` | Take the latest item back **and** remove it from the shelf |
| `git stash apply` | Take it back but **keep** a copy on the shelf |
| `git stash drop` | Throw away an item from the shelf |

---

## Before you start
```bash
cd ~/labs/git-github-lab
./scripts/lab.sh start 12
```

---

## Step 1: Set up

💻 **Type this:**
```bash
mkdir -p sandbox/l12-stash
cd sandbox/l12-stash
git init
echo "version 1" > app.txt
git add app.txt
git commit -m "feat: version 1"
git switch -c feature/search          # start working on a new feature
```

---

## Step 2: Start the feature (don't commit it)

💻 **Type this:**
```bash
echo "search: work in progress" >> app.txt     # change a tracked file
echo "search code, unfinished" > search.txt    # create a new file
git status -s
```
✅ **You should see:**
```text
 M app.txt
?? search.txt
```

---

## Step 3: 🚨 Urgent bug! Stash your work

💻 **Type this:**
```bash
git stash push -u -m "WIP: search feature"
git status -s              # empty: your folder is clean
git stash list
ls                         # search.txt is gone (it's safe on the shelf)
```
✅ **You should see:**
```text
stash@{0}: On feature/search: WIP: search feature
```
`-u` means "include **u**ntracked files too", so the new `search.txt` is stashed as well. Without `-u` it would have stayed behind.

---

## Step 4: Fix the bug on main

💻 **Type this:**
```bash
git switch main
echo "bugfix: check for empty input" >> app.txt
git commit -am "fix: check for empty input"
git log --oneline
```

---

## Step 5: Go back and restore your work

💻 **Type this:**
```bash
git switch feature/search
git stash pop
git status -s              # " M app.txt" and "?? search.txt" are back
git stash list             # empty: pop removed it from the shelf
cat app.txt
```
✅ **You should see** your "search: work in progress" line back in `app.txt`, and `search.txt` back in the folder.

🛑 **Stop and check:** `git stash list` is empty and your two changes are back.

Now finish the feature properly:
```bash
git add .
git commit -m "feat: search (first version)"
```

---

## Step 6: Several stashes at once

💻 **Type this:**
```bash
echo "idea A" > a.txt
git stash push -u -m "idea A"
echo "idea B" > b.txt
git stash push -u -m "idea B"
git stash list
```
✅ **You should see** two entries. The newest is `stash@{0}`:
```text
stash@{0}: On feature/search: idea B
stash@{1}: On feature/search: idea A
```
```bash
git stash apply stash@{1}      # get idea A back, but KEEP it on the shelf
ls                             # a.txt is back
git stash list                 # still 2 entries (apply doesn't remove)
```
**Leave these stashes in place**. They are evidence for your commit tree.

📝 **Write in your manual,** under **Under the Hood**: the difference between `pop` and `apply`, and what `-u` changed in Step 3.

---

## Step 7: Finish
```bash
cd ~/labs/git-github-lab
./scripts/lab.sh finish 12
```
Your commit tree's STASH section will show the stashes you left.

---

## Checkpoint
1. What is the difference between `git stash pop` and `git stash apply`?
2. What would have happened to `search.txt` in Step 3 without `-u`?
3. Give one real situation (not this lab) where you would use `git stash`.

## 🚀 Going further (optional)
- `git stash show -p stash@{0}` shows exactly what's inside a stash.
- `git stash branch new-branch stash@{0}` creates a new branch and restores the stash onto it. It's the safest way to recover an old stash.
- **Conflict on pop:** stash a change to a line, commit a different change to the same line, then `git stash pop`. It conflicts, and the stash is **not** removed. Fix it as in Lab 11, then `git stash drop`.
