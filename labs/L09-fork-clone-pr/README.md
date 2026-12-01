# L09: Fork, Clone and Open a Pull Request 🍴

> **You will:** contribute a file to a shared class repo the way open-source developers do: fork it, clone your fork, make a change on a branch, push it, and open a Pull Request.

⏱ **About 75 minutes** · 🟡 Intermediate · **You need:** Lab 07 done, and the address of the class repo `class-contributions` from your teacher.

## The big idea

You **can't push** to someone else's repo. Instead, you work on your own copy and ask the owner to take your changes:

```text
    Teacher's repo  (upstream)  ◄──── ④ Pull Request: "please take my change"
          │
          │ ① Fork (a button on GitHub)
          ▼
    YOUR fork on GitHub  (origin)  ◄──── ③ git push
          │
          │ ② git clone
          ▼
    Your laptop
```

| Word | Meaning |
|---|---|
| **Fork** | Your own copy of someone's repo, made on GitHub. |
| **upstream** | The original repo (the teacher's). |
| **origin** | Your fork. |
| **Pull Request (PR)** | A request on GitHub: "please pull my branch into your repo". |

---

## Before you start
```bash
cd ~/labs/git-github-lab
./scripts/lab.sh start 9
```

---

## Step 1: Fork the class repo

1. Open the class repo link your teacher gave you (`…/class-contributions`).
2. Click **Fork** (top right) → **Create fork**.
3. You land on `https://github.com/<you>/class-contributions`. That's **your** copy.

---

## Step 2: Clone your fork

💻 **Type this** (your username):
```bash
cd ~/labs/git-github-lab/sandbox
git clone https://github.com/<you>/class-contributions.git l09-fork
cd l09-fork
git remote add upstream https://github.com/<teacher>/class-contributions.git
git remote -v
```
✅ **You should see** four lines: `origin` (your fork) and `upstream` (the teacher's repo).

---

## Step 3: Make your change on a new branch

Never work directly on `main` when contributing. Use a branch named after you:

💻 **Type this** (use your register number instead of `2541234`):
```bash
git switch -c add-2541234                      # new branch, and move onto it
mkdir -p students
echo "Priya Sharma - I like solving puzzles" > students/2541234.md
git add students/2541234.md
git commit -m "feat(students): add 2541234"
git push -u origin add-2541234                 # push the branch to YOUR fork
```
✅ **You should see** at the end, a GitHub hint:
```text
remote: Create a pull request for 'add-2541234' on GitHub by visiting:
remote:      https://github.com/<you>/class-contributions/pull/new/add-2541234
```

---

## Step 4: Open the Pull Request

1. Open your fork on GitHub. A yellow bar says **"add-2541234 had recent pushes"** → click **Compare & pull request**.
2. Check the arrows at the top read: **base repository: `<teacher>/class-contributions`, base: `main`** ← **head repository: `<you>/class-contributions`, compare: `add-2541234`**.
3. Title: `Add 2541234`. In the description, fill in the checklist from the template.
4. Click **Create pull request**.

📝 **Write in your manual:** put the PR link (`…/pull/<number>`) in the **GitHub link** row. Take a screenshot of the PR page and save it into `evidence/L09/`.

---

## Step 5: Respond to a review

If your teacher or TA asks for a change, **push again to the same branch**. The PR updates by itself:
```bash
echo "Favourite Git command: git log --graph" >> students/2541234.md
git commit -am "docs(students): add favourite command"
git push
```
Refresh the PR page. The new commit appears in it.

---

## Step 6: After it is merged: sync your fork

When the PR shows **Merged** (purple), bring your fork up to date:
```bash
git switch main
git fetch upstream                       # get the teacher's latest commits
git merge upstream/main                  # add them to your main
git push origin main                     # update your fork on GitHub
git branch -d add-2541234                # delete the finished branch on your laptop
```
✅ **You should see** your file `students/2541234.md` on `main`, alongside your classmates' files.

🆘 **If it isn't merged yet:** do Steps 1–5 now, and Step 6 when it is. You can still run `finish`, because your branch has commits to capture.

---

## Step 7: Finish
```bash
cd ~/labs/git-github-lab
./scripts/lab.sh finish 9
```

---

## Checkpoint
1. In your own words: what is the difference between a fork, a clone and a branch?
2. Why does pushing a new commit to your branch update a Pull Request that's already open?
3. Your fork's `main` is 20 commits behind the teacher's repo. Which commands bring it up to date?

## 🚀 Going further (optional)
- Review a classmate's PR: open it, go to **Files changed**, and leave a comment on a line.
- Check out someone's PR on your laptop: `git fetch upstream pull/<number>/head:pr-<number>`, then `git switch pr-<number>`.
