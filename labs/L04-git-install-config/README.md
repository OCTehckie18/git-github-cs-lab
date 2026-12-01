# L04: Install and Configure Git ⚙️

> **You will:** check your Git setup, learn where Git keeps its settings and which setting wins when two disagree, and connect to GitHub securely.

⏱ **About 75 minutes** · 🟢 Beginner · **You need:** Lab 00 done.

## The big idea

Git settings live in **three places**. The more specific place wins:

```text
  system   → every user on this computer          (rarely used)
  global   → you, in every repo    ~/.gitconfig
  local    → this one repo only    <repo>/.git/config     ← wins
```
Example: your global email is your college email, but in one work repo you set a local email. Commits in that repo use the **local** one.

**Important:** `user.name` and `user.email` are just **labels written into each commit**. They are not a login. GitHub links a commit to your profile by matching the email.

---

## Before you start
```bash
cd ~/labs/git-github-lab
./scripts/lab.sh start 4
```

---

## Step 1: Check your Git version and identity

💻 **Type this:**
```bash
git --version
git config --global user.name
git config --global user.email
```
✅ **You should see** your Git version, your name and your email (set in Lab 00).
🆘 **If it goes wrong:** if a line is empty, set it again: `git config --global user.name "Your Name"`.

---

## Step 2: Set some good defaults

💻 **Type this**, one line at a time:
```bash
git config --global init.defaultBranch main        # new repos start on a branch called main
git config --global core.editor "notepad"          # macOS/Linux: "nano"
git config --global pull.rebase false              # "git pull" merges (Lab 08 explains)
git config --global core.autocrlf true             # Windows only: handle Windows line endings
git config --global alias.lg "log --graph --oneline --decorate --all"
```
The last line creates a **shortcut**: from now on, `git lg` shows a picture of your history.

Look at everything you've set:
```bash
git config --global --list
```
✅ **You should see** every setting above in the list, for example `init.defaultbranch=main`.

---

## Step 3: See where each setting comes from

💻 **Type this:**
```bash
git config --list --show-origin
```
✅ **You should see** lines like:
```text
file:C:/Users/Priya/.gitconfig    user.name=Priya Sharma
```
The left column is **the file** the setting came from. Open that file in Notepad and you'll see it's just a short text file.

---

## Step 4: Prove that "local beats global"

Now create a small practice repo inside `sandbox/`. Everything in `sandbox/` is ignored by your course repo, so it's safe to experiment there.

💻 **Type this:**
```bash
mkdir -p sandbox/l04-scope        # make the practice folder
cd sandbox/l04-scope              # go into it
git init                          # make it a Git repo
git config user.email             # which email will commits here use?
```
✅ **You should see** your **global** email, because this repo has no local setting yet.

Now set a **local** email for this repo only:
```bash
git config --local user.email "work@company.example"
git config user.email                    # → work@company.example
git config --show-origin user.email      # → file:.git/config   (the local file)
```
Make a commit so the setting shows up in history:
```bash
echo "testing settings" > scope.txt
git add scope.txt
git commit -m "chore: test local email"
git log -1 --format="%an <%ae>"          # who is the author of the last commit?
```
✅ **You should see** `Your Name <work@company.example>`. The **local** email won.

Go back to the course folder and confirm the global email is unchanged there:
```bash
cd ~/labs/git-github-lab
git config user.email                    # → your normal email
```

🛑 **Stop and check:** can you explain why the two `git config user.email` commands gave different answers? That's the main point of this lab. Write it under **Under the Hood**.

---

## Step 5: Connect to GitHub

Two ways to prove to GitHub that you are you. **Option A is enough for this course.**

**Option A: HTTPS with Git Credential Manager (the default on Windows)**
```bash
git config --global credential.helper       # → manager
```
The first time you push, a browser window opens for you to sign in. After that, Windows remembers you.

**Option B: SSH key (used by many professionals; optional)**
```bash
ssh-keygen -t ed25519 -C "your-email@example.com"   # press Enter 3 times to accept the defaults
cat ~/.ssh/id_ed25519.pub                           # prints your PUBLIC key
```
Copy the line it prints. On GitHub, go to **Settings → SSH and GPG keys → New SSH key** and paste it. Then test the connection:
```bash
ssh -T git@github.com        # type "yes" if asked → "Hi <username>! You've successfully authenticated"
```
> ⚠️ Only ever share the file ending in **`.pub`**. The other file (`id_ed25519`) is your private key. Never paste it anywhere, including your manual.

---

## Step 6: Finish
```bash
./scripts/lab.sh finish 4
```
(It automatically uses your practice repo `sandbox/l04-scope`.)

---

## Checkpoint
1. If `user.email` is set both globally and locally, which one does Git use? How did you prove it in Step 4?
2. Why does Windows need `core.autocrlf true`? What could go wrong without it?
3. Is `user.email` a password or login? Explain what it actually does.

## 🚀 Going further (optional)
Make Git use your work email automatically for every repo inside `~/work/`. Add this to `~/.gitconfig`:
```ini
[includeIf "gitdir:~/work/"]
    path = ~/.gitconfig-work
```
Put `[user]` and `email = …` in `~/.gitconfig-work`, then test it inside a repo under `~/work/`.
