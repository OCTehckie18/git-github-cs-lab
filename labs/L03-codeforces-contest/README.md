# L03: Codeforces Contest + Solution Analysis Report 🏁

> **You will:** take part in a timed Codeforces contest (a live one, or a past one in "virtual" mode), then write a short report on what went well and what to practise next.

⏱ **About 2.5 hours for the contest + 1 hour for the report** · 🟡 Intermediate · **You need:** Lab 01 done and a Codeforces account.

## The big idea

A contest is a set of problems (A, B, C, …, roughly easiest first) with a time limit, usually 2 hours. You earn points for each problem you solve.

| Word | Meaning |
|---|---|
| **Div. 4 / Div. 3** | Contests for beginners. **Start here.** Div. 2 and Div. 1 are harder. |
| **Virtual contest** | Re-running a past contest as if it were live: same problems, same timer. Use this if no live contest fits your timetable. |
| **Pretests** | During the contest, your code is tested on only some of the tests. The full set runs afterwards. |
| **Penalty** | In Div. 3/4, each wrong submission on a problem you later solve adds 10 minutes to your time. |
| **Editorial** | The official explanation of the solutions, published after the contest. |
| **Upsolving** | Solving the problems you missed **after** the contest, with the editorial's help. This is where most of the learning happens. |

---

## Before you start
```bash
cd ~/labs/git-github-lab
./scripts/lab.sh start 3
mkdir -p solutions/codeforces/contest-<id>        # <id> = the contest number from its web address
```

---

## Step 1: Choose a contest

- **Live:** go to <https://codeforces.com/contests>, find an upcoming **Div. 3** or **Div. 4** round, and click **Register**.
- **Virtual:** open a past Div. 3/4 contest from the same page → **Virtual participation** → start whenever you're ready.

The contest number is in the address: `codeforces.com/contest/2050` means the id is `2050`.

---

## Step 2: During the contest

1. **First 5 minutes:** read **all** the problems. Rank them from easiest to hardest *for you*.
2. Solve them in that order. Test each one on the sample input before submitting.
3. **Save and commit every attempt, including wrong ones.** Your Git history becomes the data for your report:
   ```bash
   git add solutions/codeforces/contest-2050/A.cpp
   git commit -m "cf(2050): A attempt 1 - WA on pretest 2"
   ```
4. Stuck for more than 20 minutes? Move on to the next problem.

🆘 **If it goes wrong:** "Wrong answer on test 1" means your output doesn't match the **sample**. Run your code on the sample yourself and compare character by character, including spaces and line breaks.

---

## Step 3: After the contest: upsolve one problem

Pick the first problem you **didn't** solve. Read its editorial (the link is on the contest page), then write and submit your own solution. Commit it:
```bash
git commit -am "cf(2050): C upsolved after editorial"
```

---

## Step 4: Write the report

💻 **Type this:**
```bash
cp templates/CF_CONTEST_REPORT.md solutions/codeforces/contest-2050/REPORT.md
```
Open `REPORT.md` in VS Code or Notepad and fill in every section: the timeline, analysis of each problem, the verdicts, and your action items. Then:
```bash
git add solutions/codeforces/contest-2050/REPORT.md
git commit -m "cf(2050): contest report"
git log --oneline -- solutions/codeforces/contest-2050/     # your contest history
```

📝 **Write in your manual:**
- **Procedure:** the commits you made, with the output of the `git log` above.
- **Analysis:** a short summary of the report: problems solved, your rank, the main mistake, and your top action item.
- **Evidence:** screenshots of your standings row and your submissions page → `evidence/L03/`.

---

## Step 5: Finish
```bash
./scripts/lab.sh finish 3
```

---

## Checkpoint
1. What is the difference between "Accepted on pretests" and "Accepted"?
2. Your code got TLE on test 14. Give three possible reasons.
3. Name one specific thing you will do differently in your next contest.

## 🚀 Going further (optional)
- **Stress testing:** write a slow brute-force solution and a random-input generator, and compare both solutions on 1000 random inputs. It finds WA bugs before the judge does.
- Take part in a second contest and compare your two reports.
