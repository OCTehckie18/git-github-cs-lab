# L09: Fork, Clone and Open a Pull Request 🍴

> **You will:** do the open-source contribution loop: **fork → clone → branch → commit → push to your fork → PR to upstream → sync your fork**.

## Concept in 60 seconds: the triangle workflow

```
             upstream (instructor/class-contributions)
              ▲  Pull Request         │ git fetch upstream
              │                       ▼
   origin (you/class-contributions) ◄── git push ── your laptop
            (fork: a server-side clone)              (clone of origin)
```
You **cannot** push to upstream. You push to *your fork* and ask upstream to pull, which is why it is called a *pull request*.

## Steps

1. **Fork** the practice repo your instructor shares (e.g. `class-contributions`) → click **Fork**.

2. **Clone your fork and add `upstream`:**
   ```bash
   cd sandbox
   git clone git@github.com:<you>/class-contributions.git l09-fork
   cd l09-fork
   git remote add upstream https://github.com/<instructor>/class-contributions.git
   git remote -v                  # origin = your fork (rw), upstream = the original (read only)
   ```

3. **Branch, never commit to `main`:**
   ```bash
   git switch -c add-<rollno>
   mkdir -p students && echo "<Your Name> — <one fun fact>" > students/<rollno>.md
   git add students/<rollno>.md
   git commit -m "feat(students): add <rollno>"
   git push -u origin add-<rollno>
   ```

4. **Open the PR.** GitHub shows a *Compare & pull request* banner, or use the CLI:
   ```bash
   gh pr create --repo <instructor>/class-contributions \
                --base main --head <you>:add-<rollno> \
                --title "Add <rollno>" --body "Lab L09 submission"
   ```
   Fill in the PR template. Once the PR is open, look at the **Files changed** and **Commits** tabs.

5. **Respond to a review.** If your reviewer asks for a change, just push again:
   ```bash
   echo "Favourite command: git reflog" >> students/<rollno>.md
   git commit -am "docs(students): add favourite command" && git push
   ```
   The PR updates automatically, because a PR tracks a **branch**, not a single commit.

6. **After it is merged, sync your fork:**
   ```bash
   git switch main
   git fetch upstream
   git merge --ff-only upstream/main
   git push origin main
   git branch -d add-<rollno> && git push origin --delete add-<rollno>
   ```

## Under the hood
```bash
git ls-remote upstream 'refs/pull/*/head'   # GitHub stores every PR as a hidden ref
git fetch upstream pull/<N>/head:pr-<N>     # check out anyone's PR locally to review it
```

## Checkpoint
1. What is the difference between a fork, a clone and a branch?
2. Why does pushing a new commit to your branch update an already-open PR?
3. Your fork's `main` is 20 commits behind upstream. Give the exact commands to sync it.

## Evidence
```bash
cd ../.. && ./scripts/lab.sh capture 09 sandbox/l09-fork
```
Put the PR URL in your manual's *GitHub link* row, plus a screenshot of the merged/open PR → `evidence/L09/`.
