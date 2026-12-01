# L08: `git pull` and Repository Synchronisation 🔄

> **You will:** simulate **two machines** working on one remote, then handle *behind*, *ahead* and *diverged* states with `fetch`, `pull` (merge) and `pull --rebase`.

## Concept in 60 seconds

```
 git pull            ≡  git fetch  +  git merge  origin/main
 git pull --rebase   ≡  git fetch  +  git rebase origin/main
 git pull --ff-only  ≡  git fetch  +  merge, but only if it's a fast-forward, else abort
```

| State | `git status` says | Safe action |
|---|---|---|
| behind | "behind 'origin/main' by N" | `git pull` → fast-forward |
| ahead | "ahead … by N" | `git push` |
| diverged | "have diverged, N and M different commits" | `pull` (merge commit) or `pull --rebase` (linear) |

## Steps

Reuse your **L07 remote** `l07-push-demo`. Clone it a second time to act as "laptop B":
```bash
cd sandbox
git clone git@github.com:<you>/l07-push-demo.git l08-laptopB
# laptop A = sandbox/l07-push-demo     laptop B = sandbox/l08-laptopB
```

### Case 1: behind (fast-forward)
```bash
cd l08-laptopB
echo "from B" > b.txt && git add . && git commit -m "feat: b.txt from laptop B" && git push
cd ../l07-push-demo
git fetch                         # downloads objects and updates origin/main; working tree untouched
git status                        # behind by 1
git log --oneline main..origin/main   # what you're about to receive
git pull                          # "Fast-forward"
```

### Case 2: diverged → merge
```bash
cd ../l08-laptopB && echo "B2" >> b.txt && git commit -am "feat: B2" && git push
cd ../l07-push-demo && echo "A2" > a.txt && git add . && git commit -m "feat: A2"
git push                          # ✗ rejected (fetch first)
git fetch && git status           # diverged 1 and 1
git pull --no-rebase              # creates a merge commit
git log --graph --oneline -5      # the "diamond" shape
git push
```

### Case 3: diverged → rebase (linear history)
```bash
cd ../l08-laptopB && git pull && echo "B3" >> b.txt && git commit -am "feat: B3" && git push
cd ../l07-push-demo && echo "A3" >> a.txt && git commit -am "feat: A3"
git pull --rebase                 # A3 gets a NEW SHA on top of B3
git log --graph --oneline -5      # straight line
git push
```

### Case 4: guard rail
```bash
git config pull.ff only           # refuse to create surprise merge commits
```

## Under the hood
- Run `git rev-parse origin/main` before and after `git fetch`. Only the remote-tracking ref moves.
- Compare `git reflog` on laptop A after Case 3. The old A3 commit is still there under its old SHA.

## Checkpoint
1. Why is `git fetch` always safe, while `git pull` can modify your working tree?
2. Draw the graph after Case 2 and after Case 3. Which commit SHAs changed in Case 3, and why?
3. When should a team pick `pull.rebase=true` over the default merge?

## Evidence
```bash
cd ../.. && ./scripts/lab.sh capture 08 sandbox/l07-push-demo
```
