# L13: Rebase a Feature Branch onto `main` ✂️

> **You will:** move a feature branch so it starts from the latest `main` using `git rebase`, compare the result with a merge, and handle a conflict during a rebase.

⏱ **About 60 minutes** · 🟡 Intermediate · **You need:** Lab 10 and Lab 11 done.

## The big idea

While you work on a feature, `main` moves on. There are two ways to catch up:

```text
Before:          main     A──B──C
                           ╲
                 feature    D──E

MERGE  (L10):    main     A──B──C──────M        keeps the real history, adds a merge commit
                           ╲          ╱
                 feature    D──E─────

REBASE (this):   main     A──B──C
                                  ╲
                 feature           D'──E'       replays your commits on top of C: a straight line
```

`D'` and `E'` make the same changes as D and E, but they are **new commits with new SHAs**, because their parent changed.

> ⚠️ **The golden rule:** only rebase commits that **you alone** have. Never rebase commits that others have already pulled. It would rewrite history they depend on.

---

## Before you start
```bash
cd ~/labs/git-github-lab
./scripts/lab.sh start 13
```

---

## Step 1: Build the "before" picture

💻 **Type this.** It creates commits A, D, E, B and C:
```bash
mkdir -p sandbox/l13-rebase
cd sandbox/l13-rebase
git init
echo "A" > log.txt && git add log.txt && git commit -m "A"

git switch -c feature
echo "D" > d.txt && git add d.txt && git commit -m "D: feature part 1"
echo "E" > e.txt && git add e.txt && git commit -m "E: feature part 2"

git switch main
echo "B" >> log.txt && git commit -am "B"
echo "C" >> log.txt && git commit -am "C"

git log --oneline --graph --all
```
✅ **You should see** two lines splitting after A:
```text
* 7c… (HEAD -> main) C
* 5b… B
| * 9e… (feature) E: feature part 2
| * 2d… D: feature part 1
|/
* 1a… A
```
`&&` means "run the next command only if this one worked".

📝 **Write in your manual:** paste this graph as the "before" picture. **Write down the SHAs of D and E.**

---

## Step 2: Rebase the feature onto main

💻 **Type this:**
```bash
git switch feature
git rebase main
git log --oneline --graph --all
```
✅ **You should see** one straight line, A → B → C → D → E:
```text
* 4f… (HEAD -> feature) E: feature part 2
* 8a… D: feature part 1
* 7c… (main) C
* 5b… B
* 1a… A
```
🛑 **Stop and check:** compare the SHAs of D and E with the ones you wrote down. They **changed**. Why? (Hint: a commit's SHA includes its parent.)

Now `main` can catch up with a simple fast-forward:
```bash
git switch main
git merge feature            # "Fast-forward"
```

📝 **Write in your manual,** under **Under the Hood**: the before and after graphs, the old and new SHAs of D and E, and why they changed.

---

## Step 3: A conflict during a rebase

Conflicts can happen during a rebase too. The fix is the same as in Lab 11, but you finish with `git rebase --continue` instead of `git commit`.

💻 **Type this:**
```bash
git switch -c feature2 main~3                   # a branch starting from an older commit (B)
echo "X from feature2" >> log.txt
git commit -am "X: edit log.txt"
git rebase main                                 # ✗ CONFLICT in log.txt
```
✅ **You should see:**
```text
CONFLICT (content): Merge conflict in log.txt
error: could not apply …  X: edit log.txt
hint: Resolve all conflicts manually, mark them as resolved with "git add/rm <conflicted_files>", then run "git rebase --continue".
```
Fix it:
```bash
notepad log.txt          # keep the lines you want; DELETE the <<<<<<<, ======= and >>>>>>> lines
git add log.txt
git rebase --continue    # if Notepad opens with the commit message, just save and close it
git log --oneline --graph --all
```
🆘 **If it goes wrong:** `git rebase --abort` cancels the whole rebase and puts everything back as it was before.

---

## Step 4: Finish
```bash
cd ~/labs/git-github-lab
./scripts/lab.sh finish 13
```

---

## Checkpoint
1. Why do the SHAs change after a rebase, even though the changes in the files are the same?
2. When must you **not** rebase?
3. Merge or rebase: give one situation where each is the better choice.

## 🚀 Going further (optional)
- **Clean up messy commits before a PR** with interactive rebase:
  ```bash
  git rebase -i HEAD~3
  ```
  An editor opens with one line per commit. Change `pick` to `squash` (or `s`) on a commit to combine it with the one above. Save and close.
- **Undo a rebase:** `git reflog` shows where the branch was before; `git reset --hard ORIG_HEAD` goes back.
- `git push --force-with-lease` is the safe way to push a rebased branch, if you had pushed it before.
