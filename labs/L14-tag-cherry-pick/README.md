# L14: `git tag` and `git cherry-pick` 🏷️🍒

> **You will:** mark releases with tags, and copy one urgent bug fix from the development branch into a release branch with `git cherry-pick`, without bringing along the unfinished work around it.

⏱ **About 60 minutes** · 🟡 Intermediate · **You need:** Lab 07 and Lab 10 done.

## The big idea

**Tags** give a permanent name to one commit, like `v1.0`. You have used them all along: every lab you submitted is a tag (`lab-05`, …).

| | Lightweight tag | Annotated tag |
|---|---|---|
| Stores | just a name → commit | name, **who**, **when**, a **message** → commit |
| Use it for | private bookmarks | **releases** (`v1.0`) |
| Command | `git tag v1.0-light` | `git tag -a v1.0 -m "Release 1.0"` |

**Cherry-pick** copies **one** commit from another branch onto the branch you're on:

```text
 develop   A──B──X──FIX──Y          X and Y are unfinished experiments
            ╲
 release     R──FIX'                git cherry-pick FIX  → copies only the fix
```

---

## Before you start
```bash
cd ~/labs/git-github-lab
./scripts/lab.sh start 14
```

---

## Step 1: Set up and tag a release

💻 **Type this:**
```bash
mkdir -p sandbox/l14-tag-pick
cd sandbox/l14-tag-pick
git init -b develop                          # this repo's main branch is called "develop"
echo "core feature" > app.txt && git add app.txt && git commit -m "feat: core"
echo "search feature" >> app.txt && git commit -am "feat: search"

git tag -a v1.0 -m "Release 1.0: core + search"     # annotated tag
git tag v1.0-bookmark                                # lightweight tag
git tag -n1                                          # list tags with their messages
```
✅ **You should see:**
```text
v1.0            Release 1.0: core + search
v1.0-bookmark   feat: search
```
See the difference between the two kinds:
```bash
git show v1.0              # starts with "tag v1.0 / Tagger: … / Release 1.0…", then the commit
git show v1.0-bookmark     # goes straight to the commit: no tagger, no message
```

📝 **Write in your manual,** under **Under the Hood**: what does `git show v1.0` show that `git show v1.0-bookmark` doesn't?

---

## Step 2: Create a release branch from the tag

The release goes to users, so it only ever gets bug fixes:
```bash
git switch -c release/1.0 v1.0          # new branch, starting at the v1.0 commit
git switch develop                      # go back to keep developing
```

---

## Step 3: Development continues, and a bug fix lands in the middle

💻 **Type this:**
```bash
echo "experimental: not ready" >> app.txt
git commit -am "feat: experimental (NOT for 1.0)"

echo "input is now sanitized" > security.txt
git add security.txt
git commit -m "fix: sanitize user input"

echo "more experiments" >> app.txt
git commit -am "feat: more experiments"

git log --oneline
```
✅ **You should see** 5 commits. **Copy the 7-character SHA** of `fix: sanitize user input` by selecting it with the mouse.

---

## Step 4: Cherry-pick only the fix into the release

💻 **Type this** (paste your SHA with `Shift + Insert`):
```bash
git switch release/1.0
git cherry-pick -x <paste-the-fix-sha-here>
git log --oneline
ls
```
✅ **You should see:**
- `git log` on `release/1.0` shows the two v1.0 commits plus `fix: sanitize user input`, and **not** the experimental commits.
- `ls` shows `security.txt`.
- `cat app.txt` has **no** "experimental" line.

The `-x` adds a note to the copied commit's message, saying where it came from:
```bash
git log -1                 # the message ends with "(cherry picked from commit …)"
```

🆘 **If it goes wrong:** `bad revision` means the SHA was mistyped. Run `git log --oneline develop` and copy it again.

---

## Step 5: Tag the fixed release

💻 **Type this:**
```bash
git tag -a v1.0.1 -m "Hotfix 1.0.1: sanitize input"
git tag -n1
git log --oneline --graph --all
```
✅ **You should see** `v1.0`, `v1.0.1` and `v1.0-bookmark` in the list, and two branches in the graph.

🛑 **Stop and check:** `release/1.0` contains the fix but not the experiments; `develop` contains everything.

---

## Step 6: Push tags to GitHub

Tags are **not** pushed by `git push` unless you ask. Use your Lab 07 GitHub repo:
```bash
git remote add origin https://github.com/<you>/l07-push-demo.git
git push origin v1.0 v1.0.1          # push these two tags
```
On GitHub, open the repo → **Tags**. Both appear. (Optional: click **Releases → Draft a new release** and choose `v1.0.1`.)
Take a screenshot and save it into `evidence/L14/`.

---

## Step 7: Finish
```bash
cd ~/labs/git-github-lab
./scripts/lab.sh finish 14
```

---

## Checkpoint
1. Why should releases use annotated tags rather than lightweight ones?
2. What does the `-x` option of `git cherry-pick` add, and why is that useful?
3. Why did you cherry-pick the fix instead of merging `develop` into `release/1.0`?

## 🚀 Going further (optional)
- `git describe --tags` names your current commit relative to the nearest tag, like `v1.0.1-2-g3f2a9c1`.
- `git cherry -v develop release/1.0` shows which commits have been copied across. Lines starting with `-` already exist on the other branch.
- `git push --follow-tags` pushes your commits together with their annotated tags. That's what `lab.sh` uses for your submissions.
