# L00: Bootstrap: Set Up Your Course Repo ⭐

> **You will:** install Git, create your own private copy of this course on GitHub, download it to your computer, and practise the routine you will use after every lab.

⏱ **About 90 minutes** · 🟢 Beginner · **You need:** a laptop, an email address, and the [Start Here](../../START_HERE.md) page read once.

## The big idea

There are **three copies** of this course. Understanding them now will save you confusion later:

```text
  ① Teacher's template on GitHub         (you can't change it)
            │  "Use this template" button
            ▼
  ② YOUR copy on GitHub (private)        (your teacher can see it)
            │  git clone
            ▼
  ③ YOUR copy on your laptop             (where you actually work)
       └── LAB_MANUAL.docx               (fill it in, lab by lab)
```

You work in ③. When a lab is done, you **push** it up to ②, and your teacher grades it there.

---

## Step 1: Install Git

**Windows:**
1. Go to <https://git-scm.com/download/win>. The download starts by itself.
2. Run the installer. Click **Next** on every page, **except these two**:
   - **"Choosing the default editor used by Git"**: choose **Use Notepad as Git's default editor**.
   - **"Adjusting the name of the initial branch"**: choose **Override… → `main`**.
3. Finish, then open **Git Bash** (Windows key → type `Git Bash` → Enter).

**macOS:** open the Terminal app and run `xcode-select --install`. **Linux:** `sudo apt install -y git`.

💻 **Type this** in Git Bash:
```bash
git --version
```
✅ **You should see** something like:
```text
git version 2.50.0.windows.1
```
🆘 **If it goes wrong:** `bash: git: command not found` means you opened PowerShell or Command Prompt by mistake. Close it and open **Git Bash**.

📝 **Write in your manual** later: this is your *Step 1*.

---

## Step 2: Create a GitHub account

Go to <https://github.com/signup>. Use an email address you can check, and pick a professional username (for example `priya-sharma-cs`). Write your username in the class roster.

---

## Step 3: Make your own copy of the course

1. Open the course page your teacher gave you (the template repo).
2. Click the green **Use this template** button → **Create a new repository**.
3. Fill in the form:
   - **Repository name:** `git-github-lab` (exactly this name, so the guides' commands work as written)
   - **Visibility:** **Private**
4. Click **Create repository**.
5. In your new repo, go to **Settings → Collaborators → Add people** and add your teacher's GitHub username.

🛑 **Stop and check:** the page address should be `https://github.com/<your-username>/git-github-lab`, and the repo name should show a **Private** label.

---

## Step 4: Download your copy (clone)

💻 **Type this** (replace `<your-username>` with your GitHub username):
```bash
mkdir -p ~/labs          # make a folder called "labs" in your home folder
cd ~/labs                # go into it
git clone https://github.com/<your-username>/git-github-lab.git
cd git-github-lab        # go into the downloaded course
ls                       # list what's inside
```
✅ **You should see** at the end:
```text
Cloning into 'git-github-lab'...
...
GLOSSARY.md  LAB_MANUAL.docx  START_HERE.md  cheatsheets  labs     solutions  tools
HELP.md      README.md        SUBMISSION.md  evidence     scripts  templates
```
🆘 **If it goes wrong:**
- A browser window asks you to sign in to GitHub. That's normal for a private repo. Sign in and click **Authorize**.
- `Repository not found`: check the spelling of your username, and that you are signed in as the owner of the repo.

> 📌 From now on, **your course folder is `~/labs/git-github-lab`**. Whenever a guide says "go to your course folder", type `cd ~/labs/git-github-lab`.

---

## Step 5: Tell Git who you are

Every commit records its author. Use the **same email as your GitHub account**.

💻 **Type this** (with your own name and email):
```bash
git config --global user.name  "Priya Sharma"
git config --global user.email "priya.sharma@example.com"
git config --global core.editor "notepad"      # macOS/Linux: use "nano" instead
```
These commands print nothing when they work. To check:
```bash
git config --global --list
```
✅ **You should see** your name, email and editor in the list.

---

## Step 6: Run the doctor

The course includes an assistant script. Let it check your setup:

💻 **Type this:**
```bash
./scripts/lab.sh doctor
```
✅ **You should see** green ✓ lines. One yellow `!` about the cover page is expected, because you haven't filled it in yet.

🆘 **If it goes wrong:** for each red ✗, the line below it says **Fix:** followed by the exact command to run.

---

## Step 7: Fill in your manual's cover

1. Open `LAB_MANUAL.docx` in Word. It's in your course folder (`C:\Users\<you>\labs\git-github-lab` on Windows).
2. **Page 1:** replace every blue `[Replace: …]` prompt in the table with your details.
3. **Page header:** double-click the very top of any page and replace `[Replace: Name Reg-No]` with, e.g., `Priya Sharma 2541234`.
4. Look at the **"Example of a completed lab section"** pages near the start. This is what a good lab write-up looks like.
5. Save (`Ctrl + S`).

---

## Step 8: Do your first lab write-up

💻 **Type this:**
```bash
./scripts/lab.sh start 0
```
It tells you what to fill in. In Word, scroll to the page titled **Lab 00** and fill in:
- **Date performed, Git version** (from Step 1), **Repository used**: `the course repository`.
- **Concept:** in your own words, what is the difference between Git and GitHub? What are the three copies in "The big idea"?
- **Procedure:** one *Step* for each of Steps 1, 4 and 5 above: what you did, the command, and what the terminal printed. Copy the output from Git Bash, or paste a screenshot.
- **Problems Faced and Fixes**, **Checkpoint Questions** (at the end of this guide) and **Conclusion**.

Leave the **Commit Tree** box for now. The next step fills it.

---

## Step 9: Finish and submit

Save the manual and **close Word**. Then:

💻 **Type this:**
```bash
./scripts/lab.sh finish 0
```
It walks you through four steps and tells you exactly what to do at each one:
1. It saves your commit tree and **copies it to the clipboard**.
2. You paste it into the **Commit Tree (Last Commit)** box in Word (`Ctrl + V`), save, and close Word, then press Enter.
3. It checks your Lab 00 section. If something is missing, it says what and how to fix it.
4. It submits (tag `lab-00`) and pushes to GitHub.

✅ **You should see** at the end:
```text
🎉 Lab 00 done!
   Upload this file to the LMS: …/git-github-lab/submit/lab-00.zip
```
Upload that zip file to the LMS.

🛑 **Stop and check:** on GitHub, open your repo → **Actions** tab. Within about 2 minutes, `lab-manual-check` should show a green ✓.

---

## Checkpoint
1. In one sentence each: what is Git, and what is GitHub?
2. Why did you use "Use this template" to make a private copy, instead of working directly in the teacher's repo?
3. What does `git clone` do?

## 🚀 Going further (optional)
- Run `git log --oneline` in your course folder. These are the commits that came with the template.
- Run `git cat-file -p lab-00`. That's your submission tag: it records who submitted, and when.
