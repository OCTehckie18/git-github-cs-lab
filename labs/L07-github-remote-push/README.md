# L07: Link a Local Repo to GitHub and `git push` 🚀

> **You will:** create an empty GitHub repo, wire up `origin`, push with upstream tracking, and understand **remote-tracking refs**.

## Concept in 60 seconds

```
   your laptop                                         GitHub
 ┌──────────────────────────────┐                ┌───────────────────┐
 │ refs/heads/main      ●──●──● │ ── git push ─► │ refs/heads/main   │
 │ refs/remotes/origin/main ●──●│ ◄─ git fetch ──│                   │
 └──────────────────────────────┘                └───────────────────┘
```
`origin/main` is a **local read-only snapshot** of where `main` was on the server *the last time you talked to it*. `git push -u` also sets `branch.main.remote` and `branch.main.merge`, so later a plain `git push` or `git pull` knows where to go.

## Steps

1. **On GitHub:** **New repository** → name `l07-push-demo` → **do not** add a README, .gitignore or licence (keep it empty).

2. **Locally:**
   ```bash
   mkdir -p sandbox/l07-push-demo && cd sandbox/l07-push-demo
   git init
   echo "# l07-push-demo" > README.md
   git add README.md && git commit -m "docs: initial README"
   git branch -M main
   ```

3. **Wire up the remote:**
   ```bash
   git remote add origin git@github.com:<you>/l07-push-demo.git     # SSH
   # or: https://github.com/<you>/l07-push-demo.git                  # HTTPS
   git remote -v
   cat .git/config               # see the new [remote "origin"] section
   ```

4. **First push, with upstream tracking:**
   ```bash
   git push -u origin main
   git branch -vv                # * main  abc1234 [origin/main] docs: initial README
   cat .git/config               # [branch "main"] remote = origin, merge = refs/heads/main
   ls .git/refs/remotes/origin/  # main
   ```

5. **Ahead / behind in action:**
   ```bash
   echo "## Usage" >> README.md && git commit -am "docs: usage section"
   git status                    # "Your branch is ahead of 'origin/main' by 1 commit."
   git push
   git status                    # "up to date"
   ```

6. **Push a second branch and a tag:**
   ```bash
   git switch -c dev && echo dev > dev.txt && git add . && git commit -m "feat: dev file"
   git push -u origin dev
   git tag v0.1 main && git push origin v0.1
   git ls-remote origin          # what the server has right now
   ```

## Common failures and fixes (copy the ones you hit into *Problems Faced and Fixes*)
| Error | Cause | Fix |
|---|---|---|
| `Permission denied (publickey)` | SSH key not added to GitHub | `ssh -T git@github.com`, then add the `.pub` key |
| `Support for password authentication was removed` | Used your account password over HTTPS | Use a PAT or Git Credential Manager |
| `! [rejected] main -> main (fetch first)` | Remote has commits you don't have | L08: `git pull` first |
| `src refspec main does not match any` | No commits yet, or the branch is called `master` | Commit first / `git branch -M main` |

## Checkpoint
1. What is the difference between `main`, `origin/main` and `origin main`?
2. What does `-u` write into `.git/config`?
3. Why must the GitHub repo be *empty* for this lab?

## Evidence
```bash
cd ../.. && ./scripts/lab.sh capture 07 sandbox/l07-push-demo
```
Add a screenshot of the GitHub repo page showing both branches → `evidence/L07/`.
