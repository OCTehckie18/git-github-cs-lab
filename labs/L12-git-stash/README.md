# L12: `git stash`: Park Work, Ship a Hotfix, Resume 🅿️

> **Scenario:** you're halfway through a feature when production breaks. You need a clean tree *now*, without committing half-finished code.

## Concept in 60 seconds: a stash is stored as commits

```
 refs/stash ──► W (working-tree state)  ── parents ──► HEAD at stash time
                                         └─────────► I (index state)
                                         └─────────► U (untracked files, only with -u)
```
`stash@{0}`, `stash@{1}`, … are entries in the **reflog of `refs/stash`**.

## Steps

**Setup:**
```bash
mkdir -p sandbox/l12-stash && cd sandbox/l12-stash && git init
printf "v1\n" > app.txt && git add . && git commit -m "feat: v1"
git switch -c feature/search
```

### A: work in progress, then interrupted
```bash
echo "search WIP" >> app.txt               # tracked, modified
echo "search.py WIP" > search.py           # untracked
git add app.txt                            # partly staged
git status -s
git stash push -u -m "WIP: search feature" # -u also stashes untracked files
git status -s                              # clean
git stash list                             # stash@{0}: On feature/search: WIP: search feature
```

### B: the hotfix
```bash
git switch main
echo "hotfix: null check" >> app.txt && git commit -am "fix: null check"
git switch feature/search
```

### C: inspect and restore
```bash
git stash show -p stash@{0}                # the diff
git stash show --include-untracked stash@{0}
git stash apply --index stash@{0}          # restore and keep the staged/unstaged split; the stash stays
git stash list                             # still there
git restore --staged . && git checkout -- . && rm -f search.py   # undo, so we can try pop
git stash pop --index                      # apply + drop
git stash list                             # empty
```

### D: multiple stashes and selective stashing
```bash
echo a > a.txt; echo b > b.txt; git add a.txt b.txt
git stash push -m "only a" -- a.txt        # stash one path only
git stash push -m "only b" -- b.txt
git stash list
git stash apply stash@{1}                  # 'only a'
git stash drop stash@{1}
git stash branch feature/from-stash stash@{0}   # new branch from the stash's base + apply it
```

### E: when a stash conflicts
Stash a change to a line, commit a different change to the **same line**, then `git stash pop`. When it conflicts, the stash is **not dropped**. Resolve the conflict, then `git stash drop` yourself.

## Under the hood
```bash
git stash push -m demo && git log --graph --oneline refs/stash -3
git cat-file -p stash@{0}                  # 2–3 parents!
git reflog show refs/stash
```

## Checkpoint
1. What is the difference between `apply` and `pop`? When does `pop` *not* drop the stash?
2. Why does `git stash` (without `-u`) leave new files behind?
3. Why is `git stash branch` the safest way to restore an old stash?

## Evidence
Leave **one** stash in place before capturing, so the `STASH` section of the commit tree is not empty:
```bash
echo leftover >> app.txt && git stash push -m "evidence stash"
cd ../.. && ./scripts/lab.sh capture 12 sandbox/l12-stash
```
