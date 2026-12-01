# L11: Simulate and Resolve a Merge Conflict 💥

> **You will:** cause a merge conflict on purpose by having two "developers" change the same line, then resolve it calmly: first on your laptop, then on GitHub with a classmate.

⏱ **About 75 minutes** · 🟡 Intermediate · **You need:** Lab 10 done.

## The big idea

Git merges automatically when changes are in **different places**. When two branches change **the same line** in different ways, Git can't guess which version is right, so it stops and asks you. That's a **conflict**. It's normal, not an error.

Git marks the clash inside the file like this:
```text
<<<<<<< HEAD
port: 9090              ← YOUR version (the branch you are on)
=======
port: 3000              ← THEIR version (the branch you are merging in)
>>>>>>> dev/bob
```
**To resolve it:** edit the file so it contains what you want, **delete the three marker lines**, then `git add` the file and `git commit`.

---

## Before you start
```bash
cd ~/labs/git-github-lab
./scripts/lab.sh start 11
```

---

## Part A: A conflict on your laptop

### Step 1: The starting file

💻 **Type this:**
```bash
mkdir -p sandbox/l11-conflict
cd sandbox/l11-conflict
git init
printf "app: shop\nport: 8080\nlog_level: info\n" > config.yml
git add config.yml
git commit -m "chore: base config"
cat config.yml
```
✅ **You should see:**
```text
app: shop
port: 8080
log_level: info
```

### Step 2: Alice changes the port to 9090

💻 **Type this:**
```bash
git switch -c dev/alice
printf "app: shop\nport: 9090\nlog_level: info\n" > config.yml
git commit -am "feat(alice): port 9090"
```

### Step 3: Bob changes the SAME line to 3000

Bob starts from the original `main`, not from Alice's work:
```bash
git switch main
git switch -c dev/bob
printf "app: shop\nport: 3000\nlog_level: info\n" > config.yml
git commit -am "feat(bob): port 3000"
```

### Step 4: Merge both into main

💻 **Type this:**
```bash
git switch main
git merge dev/alice              # works: Fast-forward
git merge dev/bob                # CONFLICT
```
✅ **You should see:**
```text
Auto-merging config.yml
CONFLICT (content): Merge conflict in config.yml
Automatic merge failed; fix conflicts and then commit the result.
```
🛑 **Don't panic.** Nothing is lost. If you ever want to cancel and go back: `git merge --abort`.

### Step 5: Look before you fix

💻 **Type this:**
```bash
git status                       # "both modified: config.yml"
cat config.yml                   # see the markers
```
✅ **You should see:**
```text
app: shop
<<<<<<< HEAD
port: 9090
=======
port: 3000
>>>>>>> dev/bob
log_level: info
```
📝 **Write in your manual:** paste this file, with the markers, as a Step.

### Step 6: Resolve it

The team decides the port should be **3000**. Open the file in Notepad (or VS Code):
```bash
notepad config.yml               # macOS/Linux: nano config.yml
```
Edit it to exactly this. **Delete all three marker lines**:
```text
app: shop
port: 3000
log_level: info
```
Save and close the editor. Then tell Git it's resolved, and commit:
```bash
cat config.yml                   # check: no <<<<<<<, ======= or >>>>>>> left
git add config.yml               # "I have resolved this file"
git commit -m "merge: resolve port conflict, use 3000"
git log --oneline --graph --all
```
✅ **You should see** the graph join Alice's and Bob's work in a merge commit.

🆘 **If it goes wrong:**
- `git commit` says there are unmerged files → you forgot `git add config.yml`.
- You can still see `<<<<<<<` in the file → open it again and delete the marker lines.
- VS Code shows buttons like **Accept Current / Accept Incoming / Accept Both**. These do the same edit for you. Then save, `git add`, and `git commit`.

📝 **Write in your manual:** paste the resolved file, and explain your decision in one sentence.

---

## Part B: A conflict on GitHub (with a partner)

Work with a classmate on one shared repo, for example the `l07-push-demo` repo of one of you. Add the other person under *Settings → Collaborators*.

1. Both of you `git pull` so you start from the same version.
2. Each of you creates your own branch and edits **the same line** of `README.md` differently, then commits and pushes the branch.
3. Partner 1 opens a Pull Request, and it gets **merged**.
4. Partner 2 opens a PR. GitHub shows: **"This branch has conflicts that must be resolved."**
5. Partner 2 resolves it on their laptop:
   ```bash
   git switch <my-branch>
   git pull origin main             # brings in partner 1's change → CONFLICT
   # fix README.md exactly as in Step 6, then:
   git add README.md
   git commit -m "merge: resolve README conflict"
   git push
   ```
6. Refresh the PR page. It now says it can be merged.

Screenshot the conflict message and the resolved PR, and save them into `evidence/L11/`.

---

## Step 7: Finish
```bash
cd ~/labs/git-github-lab
./scripts/lab.sh finish 11
```

---

## Checkpoint
1. When does Git create a conflict, and when can it merge by itself?
2. What do the `<<<<<<<`, `=======` and `>>>>>>>` lines mean?
3. Why must you run `git add` on the file after fixing it?

## 🚀 Going further (optional)
- `git config merge.conflictStyle zdiff3` also shows the **original** line in the markers, which makes it easier to decide. Repeat Part A with it on.
- During a conflict, `git show :1:config.yml`, `:2:` and `:3:` show the original, your version and their version.
- `git config rerere.enabled true` makes Git remember how you resolved a conflict, and reuse that fix the next time.
