# L14: `git tag` and `git cherry-pick` 🏷️🍒

> **You will:** mark releases with **lightweight** and **annotated** tags, push them, and **cherry-pick** a hotfix from `develop` back into a `release` branch.

## Concept in 60 seconds

| | Lightweight tag | Annotated tag |
|---|---|---|
| Stored as | a ref only (`refs/tags/x` → commit) | a **tag object** (tagger, date, message, optional GPG signature) → commit |
| Use for | private bookmarks | releases (`v1.2.0`) |
| Created by | `git tag v1` | `git tag -a v1 -m "…"` |

**Cherry-pick** takes the *diff* of one commit and applies it as a **new commit** on the current branch:
```
 develop  A──B──F(fix)──G
           ╲
 release    R1 ──F'            ← git cherry-pick F   (F' has a new SHA and the same patch)
```

## Steps

**Setup:**
```bash
mkdir -p sandbox/l14-tag-pick && cd sandbox/l14-tag-pick && git init -b develop
echo "v1" > app.txt && git add . && git commit -m "feat: v1 core"
echo "feature" >> app.txt && git commit -am "feat: search"
```

### A: tags
```bash
git tag v1.0-light                                  # lightweight
git tag -a v1.0 -m "Release 1.0 — core + search"    # annotated
git tag -n1                                         # list tags with their messages
git cat-file -t v1.0-light                          # commit
git cat-file -t v1.0                                # tag    ← a real object
git cat-file -p v1.0                                # object/type/tag/tagger/message
git show v1.0
git tag -a v0.9 HEAD~1 -m "Retro-tag the earlier commit"   # tag a past commit
git tag -l "v1.*"
git describe --tags                                 # v1.0  (or v1.0-2-gabc123 after more commits)
```

**Push the tags.** They are *not* pushed by default:
```bash
git remote add origin git@github.com:<you>/l07-push-demo.git   # reuse your L07 remote, or create a new one
git push origin v1.0                 # one tag
git push origin --tags               # all of them
git push --follow-tags               # only annotated tags reachable from the pushed commits ← recommended
git push origin --delete v1.0-light  # delete a remote tag
git tag -d v1.0-light                # delete the local tag
```
On GitHub, open **Releases → Draft a new release → choose v1.0**.

### B: cherry-pick a hotfix
```bash
git switch -c release/1.0 v1.0              # maintenance branch cut from the tag
git switch develop
echo "experimental" >> app.txt && git commit -am "feat: experimental (NOT for 1.0)"
echo "security fix" > patch.txt && git add . && git commit -m "fix: sanitize input (CVE-demo)"
FIX=$(git rev-parse HEAD)
echo "more" >> app.txt && git commit -am "feat: more experiments"

git switch release/1.0
git cherry-pick -x $FIX                     # -x adds "(cherry picked from commit …)" to the message
git log --oneline --graph --all
git show --stat HEAD
git tag -a v1.0.1 -m "Hotfix 1.0.1: sanitize input"
```

### C: picking a range and handling conflicts
```bash
git cherry-pick A..B           # the commits after A, up to and including B
git cherry-pick --no-commit X  # apply the changes but don't commit (combine several picks into one)
# on conflict: fix → git add → git cherry-pick --continue   |   --skip   |   --abort
```

### D: detect duplicates
```bash
git cherry -v develop release/1.0     # "-" = an equivalent patch already exists upstream
```

## Under the hood
- `ls .git/refs/tags/` and `cat .git/refs/tags/v1.0`: an annotated tag ref points at a **tag object**, not at a commit. Use `git rev-parse v1.0^{commit}` to peel it.
- Compare `git patch-id` for F and F'. The patch IDs are equal even though the SHAs differ.

## Checkpoint
1. Why should releases use annotated tags rather than lightweight ones?
2. What does `-x` add, and why does it matter for auditing?
3. Cherry-pick vs merge for a hotfix: what are the trade-offs? What problem can arise when `develop` is later merged into `release`?

## Evidence
```bash
cd ../.. && ./scripts/lab.sh capture 14 sandbox/l14-tag-pick
```
The commit tree must show `v1.0`, `v1.0.1` and the `(cherry picked from commit …)` line.
