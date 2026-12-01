# L11: Simulate and Resolve a Merge Conflict 💥

> **You will:** play **two developers** who edit the *same lines*, cause a conflict locally *and* on a GitHub PR, then resolve both cleanly.

## Concept in 60 seconds

A conflict happens when both sides changed the **same hunk** compared with the **merge base**. During a conflict, the index holds 3 versions of the file:

```
 stage :1:  merge base  (common ancestor)
 stage :2:  "ours"      (the branch you are on)
 stage :3:  "theirs"    (the branch being merged in)
```
```text
<<<<<<< HEAD
ours
||||||| base          ← shown only with merge.conflictStyle=diff3 / zdiff3
original
=======
theirs
>>>>>>> feature/x
```

## Steps

### Part A: local conflict
> On macOS, BSD `sed` needs `sed -i '' 's/…/…/' file`. Or just edit the file in your editor.

```bash
mkdir -p sandbox/l11-conflict && cd sandbox/l11-conflict && git init
git config merge.conflictStyle zdiff3          # show the base version too
cat > config.yml <<'EOF'
app: shop
port: 8080
log_level: info
EOF
git add . && git commit -m "chore: base config"

git switch -c dev/alice
sed -i 's/port: 8080/port: 9090/' config.yml && git commit -am "feat(alice): port 9090"

git switch main
git switch -c dev/bob
sed -i 's/port: 8080/port: 3000/' config.yml && git commit -am "feat(bob): port 3000"

git switch main && git merge dev/alice          # fast-forward
git merge dev/bob                               # CONFLICT (content): Merge conflict in config.yml
```

**Investigate before you edit anything:**
```bash
git status                      # both modified: config.yml
git diff                        # combined diff
git ls-files -u                 # the three stages, :1: :2: :3:
git show :1:config.yml          # base
git show :2:config.yml          # ours   (alice)
git show :3:config.yml          # theirs (bob)
cat config.yml                  # the markers
```

**Resolve.** The team decides on `port: 3000` and adds a comment:
```bash
# edit config.yml: remove ALL markers and keep the agreed content
git add config.yml              # marks it resolved (stage 0)
git commit                      # the editor opens with a prefilled "Merge branch 'dev/bob'" message
git log --graph --oneline --all
```

**Know your escape hatches:**
```bash
git merge --abort               # back out of a merge in progress
git checkout --ours   config.yml   # take one side wholesale
git checkout --theirs config.yml
```

### Part B: conflict on a GitHub PR (collaborative)
Work in pairs on a shared repo, or use your L07 repo with two clones:
1. Both students branch from `main` and edit **the same line** of `README.md`.
2. Student 1 opens a PR, and it gets merged.
3. Student 2 opens a PR. GitHub says *"This branch has conflicts that must be resolved"*.
4. Student 2 resolves it **locally** (the professional way):
   ```bash
   git fetch origin
   git switch my-branch
   git merge origin/main           # resolve as in Part A
   git push                        # the PR becomes mergeable
   ```

## Under the hood
- During the conflict, run `cat .git/MERGE_HEAD`. That is the commit being merged in.
- Turn on `git config rerere.enabled true`: Git remembers how you resolved a conflict and replays the same fix next time.

## Checkpoint
1. What do stages :1:, :2: and :3: contain?
2. Why does `zdiff3` make conflicts easier to resolve?
3. Which is safer for shared branches: resolving with `git merge origin/main`, or with `git rebase origin/main`? Why?

## Evidence
```bash
cd ../.. && ./scripts/lab.sh capture 11 sandbox/l11-conflict
```
Paste the **raw conflict-marker file** and your **resolved file** into *Procedure*. Add a screenshot of the GitHub conflict banner → `evidence/L11/`.
