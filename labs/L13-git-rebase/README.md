# L13: Rebase a Feature Branch onto `main` ✂️

> **You will:** rebase a feature onto an updated `main`, compare the result with a merge, resolve a conflict *during* a rebase, and clean up commits with interactive rebase.

## Concept in 60 seconds

```
Before:            main  A──B──C
                          ╲
                  feature  D──E

git rebase main   main  A──B──C
(on feature)                    ╲
                        feature  D'──E'     ← NEW commits, NEW SHAs (same diffs, new parent)
```
Rebase = take the commits in `main..feature`, set them aside as patches, reset `feature` to `main`, and **replay** each patch.
**The golden rule:** never rebase commits that other people have already pulled.

## Steps

**Setup:**
```bash
mkdir -p sandbox/l13-rebase && cd sandbox/l13-rebase && git init
echo "A" > log.txt && git add . && git commit -m "A"
git switch -c feature
echo "D" > d.txt && git add . && git commit -m "D: feature part 1"
echo "E" > e.txt && git add . && git commit -m "E: feature part 2"
git switch main
echo "B" >> log.txt && git commit -am "B"
echo "C" >> log.txt && git commit -am "C"
git log --graph --oneline --all              # record the SHAs of D and E
```

### A: basic rebase
```bash
git switch feature
git rev-parse HEAD~1 HEAD                    # D and E before
git rebase main
git rev-parse HEAD~1 HEAD                    # D' and E' after: different SHAs
git log --graph --oneline --all              # linear
git switch main && git merge feature         # now a fast-forward
```

### B: compare with a merge (do it in a copy)
```bash
cd .. && git clone -q l13-rebase l13-merge-compare && cd l13-merge-compare
# recreate a diverged feature, merge it instead of rebasing, and compare the two graphs under Under the Hood
```

### C: conflict during a rebase
```bash
cd ../l13-rebase
git switch -c feature2 main~1
echo "X from feature2" >> log.txt && git commit -am "X"
git rebase main                               # CONFLICT in log.txt
git status                                    # "interactive rebase in progress; onto <sha>"
# edit log.txt and fix the conflict
git add log.txt
git rebase --continue                         # or: --skip this commit / --abort the whole rebase
```

### D: interactive rebase, cleaning history before a PR
```bash
git switch -c feature3
for m in "feat: login" "fix typo" "wip" "feat: logout"; do echo "$m" >> auth.txt; git add .; git commit -qm "$m"; done
git rebase -i HEAD~4
#   pick   feat: login
#   fixup  fix typo        ← fold into the previous commit, discard its message
#   fixup  wip
#   pick   feat: logout
git log --oneline -3
```
> Windows tip: if no editor opens, set one: `git config --global core.editor "code --wait"`.

### E: recovery, because rebase is not scary when you know the reflog
```bash
git reflog -10                                # find the pre-rebase SHA ("rebase (start)" … before it)
git reset --hard ORIG_HEAD                    # undo the last rebase
```

## Under the hood
- During a rebase, `ls .git/rebase-merge/` shows `git-rebase-todo`, `onto` and `orig-head`.
- `git range-diff main@{1}..feature@{1} main..feature` shows that the patches are identical even though the SHAs differ.

## Checkpoint
1. Why do the SHAs change after a rebase even when the diffs are identical?
2. When must you **not** rebase? What does `git push --force-with-lease` protect you from?
3. Merge vs rebase: give one situation where each is the right choice.

## Evidence
```bash
cd ../.. && ./scripts/lab.sh capture 13 sandbox/l13-rebase
```
Paste the **before** and **after** `git log --graph` output side by side under *Under the Hood*.
