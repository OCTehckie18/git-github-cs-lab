# L10: Feature Branches, Switching and Merging 🌿

> **You will:** create feature branches, move between them, and perform both a **fast-forward** merge and a **three-way** merge. You will also see why a branch costs almost nothing.

## Concept in 60 seconds: a branch is a 41-byte file

```bash
cat .git/refs/heads/main      # 40 hex characters + newline. That is the whole branch.
```
```
Fast-forward:                         3-way merge:
 main ●──●                             main ●──●──●──────M
          ╲                                     ╲        ╱
 feat      ●──●   → main just moves      feat    ●──●───
                    to feat's tip         M has TWO parents; the merge base is the common ancestor
```

## Steps

**Setup:**
```bash
mkdir -p sandbox/l10-branches && cd sandbox/l10-branches && git init
printf "def add(a,b):\n    return a+b\n" > calc.py
git add . && git commit -m "feat: add()"
```

### A: create and switch
```bash
git branch                          # * main
git branch feature/sub              # create only
git switch feature/sub              # move HEAD   (older syntax: git checkout feature/sub)
cat .git/HEAD                       # ref: refs/heads/feature/sub
git switch -c feature/mul           # create + switch in one step
git branch -v
```

### B: fast-forward merge
```bash
git switch feature/sub
printf "def sub(a,b):\n    return a-b\n" >> calc.py
git commit -am "feat: sub()"
git switch main
git merge feature/sub               # "Fast-forward": no new commit created
git log --oneline --graph --all
```

### C: three-way merge
```bash
git switch feature/mul              # branched from the OLD main
printf "def mul(a,b):\n    return a*b\n" > mul.py      # a different file, so no conflict
git add . && git commit -m "feat: mul()"
git switch main
git merge-base main feature/mul     # the common ancestor
git merge feature/mul -m "merge: feature/mul into main"
git cat-file -p HEAD                # TWO parent lines
git log --oneline --graph --all
```

### D: force a merge commit even when a fast-forward is possible
```bash
git switch -c feature/div
printf "def div(a,b):\n    return a/b\n" >> calc.py && git commit -am "feat: div()"
git switch main
git merge --no-ff feature/div -m "merge: feature/div (no-ff)"
```

### E: clean up
```bash
git branch --merged                 # safe to delete
git branch -d feature/sub feature/mul feature/div
git branch -D <unmerged>            # force delete (careful: the commits become unreachable)
```

## Under the hood
- Run `ls .git/refs/heads/feature/`. Branch names that contain `/` become directories.
- Before deleting a branch, write down its SHA. After `-D`, find it again with `git reflog` and restore it with `git branch rescued <sha>`.

## Challenge 🏆
Recreate the GitFlow skeleton: `main`, `develop`, `feature/*`, `release/1.0`, `hotfix/1.0.1`. Merge them in the right order and draw the graph under *Concept*.

## Checkpoint
1. When does Git do a fast-forward, and when does it create a merge commit?
2. What does `--no-ff` preserve that a fast-forward loses?
3. You deleted an unmerged branch by mistake. How do you get it back?

## Evidence
```bash
cd ../.. && ./scripts/lab.sh capture 10 sandbox/l10-branches
```
