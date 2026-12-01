# 🆘 Help: common problems and fixes

Find your error message below. Press `Ctrl + F` in the browser and search for a few words of it.
If it isn't here, run `./scripts/lab.sh doctor`, then ask your teacher with: the command you typed, the full error, and the output of `pwd` and `git status`.

---

## Terminal and setup

| You see | What it means | Fix |
|---|---|---|
| `bash: ./scripts/lab.sh: No such file or directory` | You are not in your course folder | `cd ~/labs/<your-copy>`, then try again. `ls` should show `LAB_MANUAL.docx` |
| `Permission denied` when running `./scripts/lab.sh` | The file lost its "runnable" setting | Run it as `bash scripts/lab.sh …` instead |
| `'./scripts/lab.sh' is not recognized…` or a PowerShell error | You are in PowerShell or Command Prompt | Close it and open **Git Bash** |
| `$'\r': command not found` | The script got Windows line endings | `git checkout -- scripts/lab.sh` |
| `fatal: not a git repository` | You are in a folder that isn't a repo | `pwd` to see where you are; `cd` into the right folder |
| A screen full of `~`, or `-- INSERT --` | You are in the Vim editor | Press `Esc`, type `:wq`, press Enter. To avoid it in future: `git config --global core.editor "notepad"` |
| `(END)` at the bottom and you can't type | Long output in a pager | Press `q` |
| `Ctrl + V` doesn't paste in Git Bash | Git Bash uses different shortcuts | `Shift + Insert`, or right-click → Paste |
| `warning: in the working copy of '…', LF will be replaced by CRLF` | Git is converting line endings for Windows | **Harmless. Ignore it.** It isn't an error, and your command worked |

## Git identity and GitHub sign-in

| You see | What it means | Fix |
|---|---|---|
| `Author identity unknown` / `Please tell me who you are` | Git doesn't know your name and email | `git config --global user.name "Your Name"` and `git config --global user.email "you@example.com"` |
| `Support for password authentication was removed` | You typed your GitHub password in the terminal | Use the browser sign-in window that pops up. If none appears, run `git config --global credential.helper manager` and push again |
| `Permission denied (publickey)` | You used an SSH address without setting up SSH keys | Use the `https://github.com/…` address instead: `git remote set-url origin https://github.com/<you>/<repo>.git` |
| `remote: Repository not found` | Wrong repo address, or you aren't signed in as the owner | Check the address with `git remote -v`. Copy it again from the green **Code** button on GitHub |
| `fatal: remote origin already exists` | You ran `git remote add` twice | `git remote set-url origin <correct-address>` |

## Push and pull

| You see | What it means | Fix |
|---|---|---|
| `! [rejected] main -> main (fetch first)` | GitHub has commits you don't have yet | `git pull`, then push again |
| `error: src refspec main does not match any` | No commits yet, or your branch is called `master` | Make a commit first, or rename the branch: `git branch -M main` |
| `Your branch and 'origin/main' have diverged` | You and GitHub both have new commits | `git pull` (creates a merge commit), then `git push` |
| `hint: You have divergent branches and need to specify how to reconcile them` | Git wants to know how `pull` should combine work | Run once: `git config --global pull.rebase false`, then `git pull` again |
| Notepad opens with "Merge branch …" during `git pull` | Git is asking for a merge commit message | The message is already written. Save and close Notepad |
| `CONFLICT (content): Merge conflict in <file>` | Both sides changed the same lines | See Lab 11. Open the file, keep the right lines, delete the `<<<<<<<`, `=======` and `>>>>>>>` lines, then `git add <file>` and `git commit` |
| `error: Your local changes would be overwritten` | You have unsaved (uncommitted) edits | Commit them, or put them aside with `git stash` (Lab 12) |

## The lab assistant (`lab.sh`) and the manual

| You see | What it means | Fix |
|---|---|---|
| `blue prompt(s) still need your text` | Some `[Replace: …]` prompts are not filled in | Click each one in Word and type over it. If a part doesn't apply, write one honest line, e.g. "No problems faced in this lab." |
| `your last commit (…) is not in the 'Commit Tree (Last Commit)' box` | The commit tree wasn't pasted, or is out of date | Run `./scripts/lab.sh capture NN` again and paste into that box |
| `Procedure needs at least 2 steps` | Only one Step block in Procedure | In Word, copy the "Step 1" block and paste it below. Change it to "Step 2:" |
| `the heading '…' was changed or deleted` | A heading in the lab section was edited | Retype it exactly as shown in the message |
| `Please save and close LAB_MANUAL.docx in Word first` | Word still has the file open | Save (`Ctrl + S`), close Word, run the command again |
| `Cover page / page header: still has prompts` | Your name and details aren't filled in | Fill in the table on page 1. For the header, double-click the very top of any page |
| `The practice repo '…' does not exist yet` | You skipped the step that creates it, or named it differently | Do the guide's steps in order. If you used another name: `./scripts/lab.sh capture NN <your-folder>` |
| `Lab NN was changed after it was submitted` | You edited an earlier, submitted lab | Ask your teacher. Corrections go in an "Errata" note in your current lab |
| `LAB_MANUAL.docx is missing` | The file was moved or deleted | `git checkout -- LAB_MANUAL.docx` restores the last committed version |

## Competitive programming

| Verdict | Meaning | Usual cause |
|---|---|---|
| **WA** (Wrong Answer) | Some output was wrong | An edge case: empty input, n = 1, negative numbers, very large numbers (use `long long`) |
| **TLE** (Time Limit Exceeded) | Too slow | A nested loop over large input (O(n²) with n = 10⁵); slow input reading |
| **RE** (Runtime Error) | The program crashed | Reading past the end of an array, dividing by zero, deep recursion |
| **CE** (Compilation Error) | The code didn't compile | Wrong language selected, or a missing `#include` / `import` |
| **MLE** (Memory Limit Exceeded) | Used too much memory | A huge array; a 2D array that wasn't needed |
