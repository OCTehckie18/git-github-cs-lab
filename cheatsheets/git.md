# Git One-Page Cheatsheet

| Goal | Command |
|---|---|
| Identity | `git config --global user.name "N"` · `git config --global user.email e` |
| Where a setting comes from | `git config --show-origin --show-scope <key>` |
| New repo / clone | `git init` · `git clone <url> [dir]` |
| State | `git status -sb` · `git diff` · `git diff --staged` |
| Stage / unstage | `git add -p` · `git restore --staged <f>` |
| Discard working changes | `git restore <f>` |
| Commit | `git commit -m "type(scope): msg"` · `git commit --amend` |
| History | `git log --graph --oneline --decorate --all` · `git log -S str` · `git log -- <file>` |
| Inspect objects | `git cat-file -t/-p <obj>` · `git ls-tree -r HEAD` · `git rev-parse HEAD~2` |
| Branch | `git switch -c b` · `git branch -vv` · `git branch -d/-D b` |
| Merge | `git merge b` · `git merge --no-ff b` · `git merge --abort` |
| Conflict | `git ls-files -u` · `git show :1:/:2:/:3:<f>` · `git checkout --ours/--theirs <f>` |
| Remote | `git remote add origin <url>` · `git remote -v` · `git push -u origin main` |
| Sync | `git fetch` · `git pull` · `git pull --rebase` · `git pull --ff-only` |
| Fork sync | `git fetch upstream && git merge --ff-only upstream/main && git push` |
| Stash | `git stash push -u -m m` · `git stash list` · `git stash pop --index` · `git stash branch b` |
| Rebase | `git rebase main` · `git rebase -i HEAD~n` · `--continue/--skip/--abort` |
| Tag | `git tag -a v1 -m m` · `git push --follow-tags` · `git describe --tags` |
| Cherry-pick | `git cherry-pick -x <sha>` · `git cherry -v up head` |
| Undo anything | `git reflog` → `git reset --hard <sha>` / `git branch rescue <sha>` |
| Safe force-push | `git push --force-with-lease` |

**Commit message convention:** `feat` · `fix` · `docs` · `chore` · `refactor` · `test` · `cp` (competitive-programming solutions)
