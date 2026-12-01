# 📖 Glossary

Plain-English meanings of the words used in this course, in alphabetical order. The lab where each word first appears is in brackets.

| Word | Meaning |
|---|---|
| **Accepted (AC)** | The judge ran your code on all its hidden tests and every answer was correct. (L01) |
| **Annotated tag** | A tag that also stores who made it, when, and a message. Used for releases. (L14) |
| **Blob** | How Git stores the contents of one file. (L05) |
| **Branch** | A movable label pointing at a commit. Lets you work on a feature without touching `main`. (L10) |
| **Brute force** | Trying every possibility. Simple to write, often too slow. (L02) |
| **Cherry-pick** | Copy one commit from another branch onto the branch you are on. (L14) |
| **Clone** | Download a copy of a repo, with its full history, to your computer. (L00) |
| **Commit** | A saved snapshot of your files, with a message and an author. Identified by a code (SHA) such as `3f2a9c1`. (L05) |
| **Commit tree** | In this course: the picture of your commits (`git log --graph`) plus the details of your last commit. You paste it into your manual. (L00) |
| **Complexity, O(n)** | How the running time grows as the input gets bigger. O(n) grows in step with the input; O(n²) grows much faster. (L01) |
| **Conflict** | Two branches changed the same lines differently, so Git asks you to choose. (L11) |
| **Fast-forward** | A merge where Git just moves the branch label forward, because there is nothing to combine. (L10) |
| **Fetch** | Download new commits from GitHub without changing your files. (L08) |
| **Fork** | Your own copy of someone else's GitHub repo, on GitHub. (L09) |
| **Git Bash** | The terminal program that comes with Git for Windows. Use it for every command in this course. (L00) |
| **`.git` folder** | The hidden folder inside a repo where Git keeps all of its history. Don't edit it by hand. (L05) |
| **`.gitignore`** | A file listing names Git should ignore, such as temporary files. (L06) |
| **HEAD** | "Where you are now": usually the latest commit of the branch you are on. (L05) |
| **Index / staging area** | The waiting area where `git add` puts changes before `git commit` saves them. (L05) |
| **Judge** | The website's checker that runs your code on hidden tests. (L01) |
| **Merge** | Combine the work of two branches into one. (L10) |
| **`main`** | The name of the default branch. (L05) |
| **`origin`** | The usual nickname for "my repo on GitHub". (L07) |
| **Pull** | Fetch new commits from GitHub **and** merge them into your branch. (L08) |
| **Pull Request (PR)** | A request on GitHub asking the owner of a repo to accept your changes. (L09) |
| **Push** | Upload your new commits to GitHub. (L07) |
| **Rebase** | Move your commits so they start from a newer point, giving a straight-line history. (L13) |
| **Remote** | A copy of the repo somewhere else, usually on GitHub. (L07) |
| **Repository (repo)** | A folder whose history Git tracks. (L00) |
| **SHA / hash** | The unique code that names a commit, like `3f2a9c1e…`. The first 7 characters are usually enough. (L05) |
| **Stash** | A shelf where Git puts your unfinished changes so you can switch tasks. (L12) |
| **Tag** | A permanent name for one commit, like `v1.0` or `lab-05`. (L14) |
| **Terminal** | A window where you type commands. (Start Here) |
| **TLE** | Time Limit Exceeded: your code was too slow. (L01) |
| **Tracking branch** | A local branch linked to a branch on GitHub, so `git push` and `git pull` know where to go. (L07) |
| **Upstream** | The original repo you forked from. (L09) |
| **WA** | Wrong Answer: your code gave an incorrect output on some test. (L01) |
| **Working directory** | The files you see and edit in the folder. (L06) |
