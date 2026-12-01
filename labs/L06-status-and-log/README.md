# L06: Reading State: `git status`, `git log`, `git diff`, `git show` 🧭

> **You will:** learn to read Git's **three trees** and to query history the way you would query a database.

## Concept in 60 seconds: the three trees

```
  Working directory  ──git add──►  Index (staging)  ──git commit──►  HEAD (last commit)
        ▲                                                              │
        └──────────────────────── git restore / checkout ◄────────────┘

  git diff            = working dir  vs index
  git diff --staged   = index        vs HEAD
  git diff HEAD       = working dir  vs HEAD
```
`git status` is just a summary of those three comparisons.

## Steps

**Set up a repo with some history:**
```bash
mkdir -p sandbox/l06-state && cd sandbox/l06-state && git init
for i in 1 2 3 4 5; do echo "line $i" >> app.txt; git add app.txt; git commit -qm "feat: line $i"; done
echo "# notes" > notes.md && git add notes.md && git commit -qm "docs: add notes"
```

### Part A: every state `git status` can report
```bash
echo "line 6" >> app.txt                 # modified, not staged
git status
git status -s                            # " M app.txt"   (right column = working dir)
git add app.txt
git status -s                            # "M  app.txt"   (left column = index)
echo "line 7" >> app.txt
git status -s                            # "MM app.txt"   staged AND unstaged changes
echo tmp > scratch.tmp
git status -s                            # "?? scratch.tmp"
echo "*.tmp" > .gitignore
git status -s --ignored                  # "!! scratch.tmp"
```
Record what each 2-letter code means under *Under the Hood* in your manual.

### Part B: the diffs
```bash
git diff               # shows only "line 7"
git diff --staged      # shows only "line 6"
git diff HEAD          # shows both
git commit -qam "feat: lines 6-7"
```

### Part C: `git log` as a query language
```bash
git log
git log --oneline --graph --decorate --all
git log -3 --stat
git log -p -1                                  # patch of the last commit
git log --pretty=format:"%h | %an | %ar | %s"
git log --since="1 hour ago"
git log --grep="docs"                          # search commit messages
git log -S "line 3" --oneline                  # "pickaxe": commits that added/removed the string
git log -- notes.md                            # history of a single file
git show HEAD~2                                # one commit in full
git show HEAD~2:app.txt                        # the file as it was at that commit
git blame app.txt                              # who last changed each line
```

### Part D: relative references
```bash
git rev-parse HEAD HEAD~1 HEAD~2 HEAD^
git log --oneline HEAD~3..HEAD                 # the last 3 commits
```

## Challenge 🏆
Write a one-line alias that prints `sha  date  author  subject` coloured, one commit per line, then add it to your `~/.gitconfig`:
```bash
git config --global alias.hist 'log --pretty=format:"%C(yellow)%h%Creset %ad %C(cyan)%an%Creset %s%C(auto)%d" --date=short --graph'
```

## Checkpoint
1. What do `MM`, `A `, ` D` and `??` mean in `git status -s`?
2. `git diff` shows nothing, but `git status` says "Changes to be committed". Why?
3. How would you find the commit that introduced the string `TODO` into a file?

## Evidence
```bash
cd ../.. && ./scripts/lab.sh capture 06 sandbox/l06-state
```
