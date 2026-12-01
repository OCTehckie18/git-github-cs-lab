# L07: Link a Local Repo to GitHub and `git push` 🚀

> **You will:** create an empty repo on GitHub, connect your local repo to it, and upload your commits with `git push`.

⏱ **About 60 minutes** · 🟢 Beginner · **You need:** Lab 06 done, and to be signed in to GitHub in your browser.

## The big idea

Your laptop and GitHub each hold a copy of the repo. They only sync when **you** say so:

```text
   your laptop                         GitHub
   ───────────                         ──────
   main   ●──●──●      git push ──►    main  ●──●──●
                       ◄── git pull
```
- A **remote** is a saved address for the GitHub copy. By convention it's called **`origin`**.
- `git push` uploads your new commits to `origin`.
- `origin/main` is your laptop's **memory** of where `main` was on GitHub the last time you synced.

---

## Before you start
```bash
cd ~/labs/git-github-lab
./scripts/lab.sh start 7
```

---

## Step 1: Create an empty repo on GitHub

1. On GitHub, click **+** (top right) → **New repository**.
2. **Repository name:** `l07-push-demo` · **Public** or **Private**: either is fine.
3. ⚠️ Leave **"Add a README file"** *unticked*. Leave .gitignore and licence as **None**. The repo must be **empty**.
4. Click **Create repository**. Keep this page open. It shows the repo's address, which looks like `https://github.com/<you>/l07-push-demo.git`.

🆘 **If it goes wrong:** if you ticked "Add a README", delete the repo (*Settings → Danger Zone → Delete*) and create it again.

---

## Step 2: Make a local repo with one commit

💻 **Type this:**
```bash
mkdir -p sandbox/l07-push-demo
cd sandbox/l07-push-demo
git init
echo "# l07-push-demo" > README.md
git add README.md
git commit -m "docs: first README"
```
✅ **You should see** `1 file changed, 1 insertion(+)`.

---

## Step 3: Connect it to GitHub (add a remote)

💻 **Type this** (use your own username):
```bash
git remote add origin https://github.com/<you>/l07-push-demo.git
git remote -v
```
✅ **You should see:**
```text
origin  https://github.com/<you>/l07-push-demo.git (fetch)
origin  https://github.com/<you>/l07-push-demo.git (push)
```
🆘 **If it goes wrong:** `remote origin already exists` → fix the address with `git remote set-url origin https://github.com/<you>/l07-push-demo.git`.

---

## Step 4: Push for the first time

💻 **Type this:**
```bash
git push -u origin main
```
- `origin main` means "send my `main` branch to `origin`".
- `-u` tells Git to remember this, so next time a plain `git push` is enough.

✅ **You should see** (a browser sign-in may pop up first: sign in and click **Authorize**):
```text
To https://github.com/<you>/l07-push-demo.git
 * [new branch]      main -> main
branch 'main' set up to track 'origin/main'.
```
**Refresh the GitHub page.** Your README is now online. 🎉

🆘 **If it goes wrong:**

| Error | Fix |
|---|---|
| `Support for password authentication was removed` | Don't type your password in the terminal. Use the browser pop-up. See [HELP.md](../../HELP.md). |
| `rejected … (fetch first)` | The GitHub repo isn't empty. Run `git pull origin main --allow-unrelated-histories`, then push again. |
| `src refspec main does not match any` | Your branch is called `master`: run `git branch -M main` and push again. |

---

## Step 5: Ahead and up to date

💻 **Type this:**
```bash
echo "## How to use" >> README.md
git commit -am "docs: add usage section"    # -a = add all changed files, then commit
git status
```
✅ **You should see:** `Your branch is ahead of 'origin/main' by 1 commit.` That means you have 1 commit GitHub doesn't have yet.
```bash
git push
git status                                   # "Your branch is up to date with 'origin/main'."
```

---

## Step 6: Push a second branch and a tag

💻 **Type this:**
```bash
git switch -c dev                     # create a new branch called dev, and move onto it
echo "dev work" > dev.txt
git add dev.txt
git commit -m "feat: dev file"
git push -u origin dev                # upload the dev branch
git switch main                       # go back to main
git tag v0.1                          # give the current commit the name v0.1
git push origin v0.1                  # tags must be pushed separately
```
On GitHub, the branch dropdown (it says **main**) should now also list **dev**, and the **tags** count should be 1. Take a screenshot and save it into `evidence/L07/`.

🛑 **Stop and check:** `git branch -vv` should show `[origin/main]` next to `main`.

📝 **Write in your manual:** each step's command and its output. Put the link `https://github.com/<you>/l07-push-demo` in the **GitHub link** row.

---

## Step 7: Finish
```bash
cd ~/labs/git-github-lab
./scripts/lab.sh finish 7
```

---

## Checkpoint
1. What is the difference between `main`, `origin`, and `origin/main`?
2. What does the `-u` in `git push -u origin main` do?
3. Why did the GitHub repo need to be empty when you created it?

## 🚀 Going further (optional)
- `cat .git/config` shows the `[remote "origin"]` and `[branch "main"]` sections that `git remote add` and `-u` created.
- `git ls-remote origin` lists exactly what GitHub has right now.
