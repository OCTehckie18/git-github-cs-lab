# L03: Codeforces Contest + Solution Analysis Report 🏁

> **You will:** take part in a **live** (or virtual) Codeforces round, then write a structured post-contest analysis using [`templates/CF_CONTEST_REPORT.md`](../../templates/CF_CONTEST_REPORT.md).

## Concept in 60 seconds

| Term | Meaning |
|---|---|
| **Div. 4 / Div. 3 / Div. 2** | Difficulty tiers. Beginners should start with Div. 4 or Div. 3 |
| **Pretests vs system tests** | During the round you are judged on pretests only. After it ends, the full test set runs and your solution can still fail |
| **Hacking** | Other participants can submit a test that breaks your accepted solution (Div. 2 / Educational) |
| **Penalty** | ICPC-style rounds (Div. 3/4): +10 min for each wrong attempt on a problem you solve |
| **Virtual participation** | Re-run a past contest under real timing, if no live round fits your schedule |
| **Upsolving** | Solving the problems you missed *after* the contest, using the editorial |

## Steps

1. Find a round at <https://codeforces.com/contests>. Register before it starts, or use **Virtual participation** on a past Div. 3/4 round.
2. During the contest:
   - Read **all** problems in the first 5 minutes and rank them by how confident you are.
   - Commit each attempt, including the wrong ones. The history *is* your analysis data:
     ```bash
     git add solutions/codeforces/contest-<id>/A.cpp
     git commit -m "cf(<id>): A attempt 1 — WA on pretest 2"
     ```
3. After the contest:
   - Upsolve at least **one** problem you did not solve, using the editorial.
   - `cp templates/CF_CONTEST_REPORT.md solutions/codeforces/contest-<id>/REPORT.md` and fill it in.
   - Summarise the report in the *Analysis* part of your Lab 03 section, and link to the full file.
4. Look at your history with Git:
   ```bash
   git log --oneline -- solutions/codeforces/contest-<id>/
   git log -p --follow -- solutions/codeforces/contest-<id>/A.cpp   # how A evolved
   ```

## Checkpoint
1. What is the difference between "Accepted on pretests" and "Accepted"?
2. Your solution got TLE on test 14. List 3 possible causes, from most to least likely.
3. What would you do differently in your next contest? Be concrete, e.g. "write a brute-force solution and stress-test against it before submitting B".

## Evidence
- Screenshot of your contest standings row and of your submissions page → `evidence/L03/`
- `solutions/codeforces/contest-<id>/REPORT.md`
- `./scripts/lab.sh capture 03`
