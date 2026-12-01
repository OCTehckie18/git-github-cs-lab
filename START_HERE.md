# 👋 Start Here

Welcome! This course assumes **no previous experience** with the terminal, Git or GitHub. Read this page once, top to bottom, before Lab 00. It takes about 20 minutes.

**On this page:**
1. [What you are going to learn](#1-what-you-are-going-to-learn)
2. [How the lab guides are written](#2-how-the-lab-guides-are-written)
3. [The terminal in 10 minutes](#3-the-terminal-in-10-minutes)
4. [Your routine for every lab](#4-your-routine-for-every-lab)
5. [When something goes wrong](#5-when-something-goes-wrong)

---

## 1. What you are going to learn

| Word | In plain English |
|---|---|
| **Git** | A program on your computer that keeps a **history of every version** of your files. Think of it as unlimited "undo", with a note explaining each change. |
| **Repository (repo)** | A folder whose history Git is tracking. |
| **Commit** | One saved snapshot in that history, with a message like "add login page". |
| **GitHub** | A website that stores a copy of your repo online, so you can back it up, share it and work with others. |
| **Competitive programming** | Solving small, well-defined coding problems on websites (LeetCode, HackerRank, Codeforces) that check your answer automatically. |

New words appear in every lab. Look them up in [GLOSSARY.md](GLOSSARY.md).

---

## 2. How the lab guides are written

Every lab guide (`labs/LNN-…/README.md`) uses the same signs:

| Sign | Meaning |
|---|---|
| 💻 **Type this** | A command to type (or copy-paste) into the terminal, then press **Enter**. |
| ✅ **You should see** | What the terminal should print. Yours will have different codes and dates, which is normal. |
| 🆘 **If it goes wrong** | The most common mistake at this step, and how to fix it. |
| 📝 **Write in your manual** | What to put in `LAB_MANUAL.docx` at this point. |
| 🛑 **Stop and check** | Make sure this works before you move on. Ask for help if it doesn't. |
| 🚀 **Going further** | Optional extras for when you finish early. They are not marked. |

**Lines starting with `#` inside a command box are comments.** They explain the command; you don't need to type them (typing them does nothing).

Words in `<angle brackets>` are placeholders. Replace the whole thing, brackets included, with your own value.
Example: `git clone https://github.com/<you>/my-repo.git` becomes `git clone https://github.com/priya-s/my-repo.git`.

---

## 3. The terminal in 10 minutes

The terminal is a window where you type commands instead of clicking. On Windows you will use **Git Bash**, which you install in Lab 00.

> ⚠️ **Windows users:** always use **Git Bash**, not PowerShell or Command Prompt. The course commands only work in Git Bash.
> To open it: press the Windows key, type `Git Bash`, press Enter.

### Copy and paste in Git Bash
- **Paste:** `Shift + Insert`, or right-click → Paste. (`Ctrl + V` may not work.)
- **Copy:** select text with the mouse. It is copied automatically. (`Ctrl + C` does **not** copy. It stops the running command.)

### The 10 commands you need

Try each one now in Git Bash. Nothing here can break anything.

| Command | What it does | Try it |
|---|---|---|
| `pwd` | **P**rint **w**orking **d**irectory: shows which folder you are in | `pwd` |
| `ls` | **L**i**s**t the files in this folder | `ls` |
| `ls -a` | List **a**ll files, including hidden ones like `.git` | `ls -a` |
| `mkdir name` | **M**a**k**e a new **dir**ectory (folder) | `mkdir practice` |
| `cd name` | **C**hange **d**irectory: go into a folder | `cd practice` |
| `cd ..` | Go **up** one folder (`..` means "the parent folder") | `cd ..` |
| `cd ~` | Go to your **home** folder | `cd ~` |
| `echo text > file` | Create a file containing `text` (it replaces the file if it exists) | `echo hello > hi.txt` |
| `echo text >> file` | **Add** a line to the end of a file | `echo again >> hi.txt` |
| `cat file` | Show what is inside a file | `cat hi.txt` |

✅ **You should see** after `cat hi.txt`:
```text
hello
again
```

### Four habits that save hours
1. **Read the error message.** It usually says exactly what is wrong. Search for it in [HELP.md](HELP.md).
   (Exception: on Windows you'll often see `warning: … LF will be replaced by CRLF`. That one is harmless; ignore it.)
2. **Check where you are with `pwd`** before running Git commands. Most mistakes come from being in the wrong folder.
3. **Use the Tab key.** Type the first few letters of a folder name and press `Tab`; the terminal completes it.
4. **Press the ↑ arrow** to bring back the last command, instead of retyping it.

### Stuck inside a strange screen?
| You see… | You are in… | Get out with |
|---|---|---|
| `~` symbols down the left side, or `-- INSERT --` at the bottom | the **Vim** editor | Press `Esc`, then type `:wq` and press Enter |
| `(END)`, or a `:` at the bottom of a long listing | a **pager** (long output) | Press `q` |
| A command that never ends | a running program | Press `Ctrl + C` |

---

## 4. Your routine for every lab

You keep one Word file, `LAB_MANUAL.docx`, for the whole course. Each lab already has its own section in it, waiting to be filled in.

```text
  ┌───────────────────────────────┐
  │ 1. ./scripts/lab.sh start 5   │  tells you what to open and fill in
  └──────────────┬────────────────┘
                 ▼
  ┌───────────────────────────────┐
  │ 2. Follow the lab guide       │  after each step, write it into the
  │    step by step               │  "Lab 05" section of LAB_MANUAL.docx
  └──────────────┬────────────────┘
                 ▼
  ┌───────────────────────────────┐
  │ 3. ./scripts/lab.sh finish 5  │  walks you through: save the commit tree →
  │                               │  paste it into Word → check → submit → push
  └──────────────┬────────────────┘
                 ▼
  ┌───────────────────────────────┐
  │ 4. Upload submit/lab-05.zip   │  to the LMS
  └───────────────────────────────┘
```

You can ask the assistant for help at any time:
```bash
./scripts/lab.sh doctor    # is my setup OK?
./scripts/lab.sh status    # which labs are done, what's next?
```

> **Important:** always run `./scripts/lab.sh …` from your **course folder** (the one with `LAB_MANUAL.docx` in it). If you are inside a practice repo, go back with `cd ~/labs/<your-copy>` first.

### How to fill in the manual
- Each lab section has blue **[Replace: …]** prompts. Click one and type over it.
- **Procedure:** write one **Step** for each thing you did: what and why, the command, and its output. Copy-paste the output from Git Bash, or paste a screenshot (`Windows + Shift + S` takes one). For more steps, copy the Step 1 block and paste it below.
- **Commit Tree:** `finish` copies this for you. Just paste it with `Ctrl + V`.
- The **"Example of a completed lab section"** pages near the start of the manual show a filled-in lab. Look at them before Lab 00.

---

## 5. When something goes wrong

1. Read the error. Look it up in **[HELP.md](HELP.md)**. Most problems are listed there with the exact fix.
2. Run `./scripts/lab.sh doctor`. It checks the most common setup problems.
3. Still stuck? Ask your teacher or TA, and show them:
   - the command you typed,
   - the full error message,
   - the output of `pwd` and `git status`.

Mistakes are part of the course: write them in your manual's **Problems Faced and Fixes** table. That table carries marks.

**Ready? Start with [Lab 00](labs/L00-bootstrap/README.md).**
