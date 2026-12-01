# L05: `git init` and Your First Commit, Watched from Inside `.git/` 🔬

> **You will:** create a repo, commit a file, and track **every object** Git writes along the way.

## Concept in 60 seconds: Git is a content-addressed key–value store

```
  HEAD ──► refs/heads/main ──► commit 9f3c…
                                 ├─ tree   a1b2…      (directory snapshot)
                                 │    └─ blob 5e6f…  hello.txt  (file contents)
                                 ├─ author / committer / timestamp
                                 └─ message
```
Every object is stored under the **SHA-1 of its content** (`.git/objects/9f/3c…`). If the content is the same, the hash is the same. If one byte changes, the hash is completely different.

## Steps

```bash
mkdir -p sandbox/l05-first-repo && cd sandbox/l05-first-repo
git init
ls -A .git                       # HEAD config description hooks info objects refs
cat .git/HEAD                    # ref: refs/heads/main   ← points at a branch that does not exist yet
find .git/objects -type f        # (empty)
```

**Create a file:**
```bash
echo "Hello, Git" > hello.txt
git status                       # Untracked files: hello.txt
```

**Stage it.** This writes a blob *now*, before you commit:
```bash
git add hello.txt
find .git/objects -type f        # .git/objects/xx/yyyy…  ← 1 blob
git ls-files --stage             # 100644 <blob-sha> 0  hello.txt   ← the index
git hash-object hello.txt        # same SHA, computed without writing anything
```

**Commit:**
```bash
git commit -m "feat: add hello.txt"
find .git/objects -type f | wc -l     # 3 = blob + tree + commit
cat .git/refs/heads/main              # the commit SHA: the branch now exists
```

**Look at each object:**
```bash
git cat-file -t HEAD                  # commit
git cat-file -p HEAD                  # tree <sha> / author … / committer … / message
git cat-file -p HEAD^{tree}           # 100644 blob <sha>  hello.txt
git cat-file -p HEAD:hello.txt        # Hello, Git
```

**Make a second commit** and look at the parent link:
```bash
echo "Second line" >> hello.txt
git commit -am "feat: extend hello"
git cat-file -p HEAD                  # now has a "parent <sha>" line
git log --oneline
```

## Under the hood: what to record in the manual
- The object count after `add`, and after each `commit`.
- Why a **new blob** appears for the edited file while the unchanged objects are reused.
- The SHA of `HEAD`, `HEAD~1`, and both trees.

## Challenge 🏆
Build a commit **without** `git add` or `git commit`, using only plumbing commands:
```bash
echo "plumbing!" | git hash-object -w --stdin           # → blob sha
git update-index --add --cacheinfo 100644,<blob-sha>,plumb.txt
git write-tree                                          # → tree sha
echo "chore: plumbing commit" | git commit-tree <tree-sha> -p HEAD   # → commit sha
git update-ref refs/heads/main <commit-sha>
git log --oneline
```

## Checkpoint
1. Name the 3 object types created by your first commit, and what each one stores.
2. Why does `git add` write to `.git/objects` even though you haven't committed yet?
3. Two files with identical content: how many blobs are stored? Why?

## Evidence
```bash
cd ../.. && ./scripts/lab.sh capture 05 sandbox/l05-first-repo
```
