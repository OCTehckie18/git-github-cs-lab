# L08: `git pull` and Keeping Repos in Sync 🔄

> **You will:** pretend to be two people working on the same GitHub repo from two laptops, and learn how to bring each copy up to date with `git fetch` and `git pull`.

⏱ **About 75 minutes** · 🟡 Intermediate · **You need:** Lab 07 done (you reuse its GitHub repo `l07-push-demo`).

## The big idea

When someone else pushes to GitHub, your laptop doesn't know until you ask:

```text
git fetch            download new commits from GitHub. Your files do NOT change. (Always safe.)
git pull             fetch + merge them into your branch. Your files DO change.
```

Your branch is always in one of these states compared with GitHub:

| `git status` says | Meaning | What to do |
|---|---|---|
| "up to date" | Same as GitHub | Nothing |
| "ahead by N" | You have N commits GitHub doesn't | `git push` |
| "behind by N" | GitHub has N commits you don't | `git pull` |
| "have diverged" | Both sides have new commits | `git pull` (combines them), then `git push` |

In this lab you'll play **two people**, Asha and Ben, each with a different folder:

```text
 sandbox/l07-push-demo  = Asha's laptop  (from Lab 07)
 sandbox/l08-laptopB    = Ben's laptop   (a second clone you make now)
```

---

## Before you start
```bash
cd ~/labs/git-github-lab
./scripts/lab.sh start 8
```

---

## Step 1: Create Ben's laptop (a second clone)

💻 **Type this** (use your own username):
```bash
cd ~/labs/git-github-lab/sandbox
git clone https://github.com/<you>/l07-push-demo.git l08-laptopB
ls
```
✅ **You should see** both folders: `l07-push-demo  l08-laptopB`.

> 💡 Tip: open **two Git Bash windows**, one per laptop, so you don't mix them up.
> - Window A: `cd ~/labs/git-github-lab/sandbox/l07-push-demo`
> - Window B: `cd ~/labs/git-github-lab/sandbox/l08-laptopB`

---

## Step 2: Case 1, "behind": Ben pushes, Asha pulls

**In window B (Ben):**
```bash
echo "from Ben" > ben.txt
git add ben.txt
git commit -m "feat: ben.txt from Ben"
git push
```
**In window A (Asha):**
```bash
git status            # still says "up to date": Asha's laptop doesn't know yet!
git fetch             # ask GitHub what's new
git status            # now: "Your branch is behind 'origin/main' by 1 commit"
ls                    # ben.txt is NOT here yet. Fetch doesn't change your files.
git pull              # merge the new commit in
ls                    # now ben.txt is here
```
✅ **You should see** `Fast-forward` in the `git pull` output.
**Fast-forward** means Asha had no new work of her own, so Git simply moved her branch forward.

📝 **Write in your manual:** *Step 2* = Asha's commands and their output. Explain why `ls` showed different files before and after `git pull`.

---

## Step 3: Case 2, "diverged": both work at once

**Window B (Ben):**
```bash
echo "Ben's second change" >> ben.txt
git commit -am "feat: Ben second change"
git push
```
**Window A (Asha)**, without pulling first:
```bash
echo "from Asha" > asha.txt
git add asha.txt
git commit -m "feat: asha.txt from Asha"
git push               # ✗ REJECTED
```
✅ **You should see:**
```text
 ! [rejected]        main -> main (fetch first)
error: failed to push some refs to '…'
hint: Updates were rejected because the remote contains work that you do not have locally.
```
That's Git protecting Ben's work. Fix it the normal way:
```bash
git pull               # brings in Ben's commit and makes a "merge commit"
```
🆘 **If a Notepad window opens** with "Merge branch 'main' of …": that's the merge commit's message. Just **save and close** Notepad.
```bash
git log --oneline --graph -5      # see the diamond shape: two lines joining
git push                          # now it works
```

🛑 **Stop and check:** `git status` says up to date, and `git log --graph` shows the two lines of work joined by a merge commit.

---

## Step 4: Case 3, a straight history with `pull --rebase`

Same situation, but a different way to combine the work.

**Window B (Ben):** first catch up, then make a change:
```bash
git pull
echo "Ben third" >> ben.txt
git commit -am "feat: Ben third"
git push
```
**Window A (Asha):**
```bash
echo "Asha second" >> asha.txt
git commit -am "feat: Asha second"
git pull --rebase                 # put Asha's commit ON TOP of Ben's, with no merge commit
git log --oneline --graph -5      # a straight line this time
git push
```
📝 **Write in your manual,** under **Under the Hood**: draw (or paste) the graph from Step 3 and from Step 4. What is the difference?

---

## Step 5: Finish
```bash
cd ~/labs/git-github-lab
./scripts/lab.sh finish 8
```
(It captures Asha's repo, `sandbox/l07-push-demo`.)

---

## Checkpoint
1. Why is `git fetch` always safe, but `git pull` can change your files?
2. Your push was rejected with "fetch first". What does that mean, and what do you do?
3. What is the difference between the history after `git pull` (Step 3) and after `git pull --rebase` (Step 4)?

## 🚀 Going further (optional)
- `git config pull.ff only` makes `git pull` refuse to create a merge commit. Try a diverged pull with it on.
- Run `git reflog` in Asha's repo after Step 4. Can you find her commit's **old** SHA from before the rebase?
