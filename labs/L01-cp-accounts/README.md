# L01: Accounts on LeetCode, HackerRank and Codeforces + 2 Problems Each 🧩

> **You will:** create accounts on three coding-practice websites, solve 2 easy problems on each (6 in total), and save every solution in your course repo with Git.

⏱ **About 2 hours** · 🟢 Beginner · **You need:** Lab 00 done, and any language you know (C, C++, Java or Python).

## The big idea

These websites are called **online judges**. You submit code; the judge runs it on hidden test cases and replies with a **verdict**:

```text
 your code ──► compile ──► run on hidden tests ──► compare with correct answers ──► verdict
```

| Verdict | Meaning |
|---|---|
| ✅ **AC**, Accepted | Every test passed. |
| ❌ **WA**, Wrong Answer | Some output was wrong. |
| ⏱ **TLE**, Time Limit Exceeded | The code was too slow. |
| 💥 **RE**, Runtime Error | The code crashed. |
| 🔧 **CE**, Compilation Error | The code didn't compile. |

The three sites read input differently:

| Site | How your code gets its input | What you write |
|---|---|---|
| **LeetCode** | As function arguments | Only the body of a given function, inside `class Solution` |
| **HackerRank** | From standard input (keyboard input) | Usually a full program, sometimes a given function |
| **Codeforces** | From standard input | A **complete program** that reads input and prints output |

---

## Before you start

💻 **Type this** in Git Bash:
```bash
cd ~/labs/git-github-lab
./scripts/lab.sh start 1
```
Open `LAB_MANUAL.docx` and go to **Lab 01**.

---

## Step 1: Create the three accounts

Use the same username on all three sites if you can.

- LeetCode: <https://leetcode.com/accounts/signup/>
- HackerRank: <https://www.hackerrank.com/auth/signup>
- Codeforces: <https://codeforces.com/register>

📝 **Write in your manual:** *Step 1* = your three usernames and profile links (for example `https://codeforces.com/profile/<username>`).

---

## Step 2: Make folders for your solutions

💻 **Type this:**
```bash
mkdir -p solutions/leetcode solutions/hackerrank solutions/codeforces
ls solutions
```
✅ **You should see:**
```text
README.md  codeforces  hackerrank  leetcode
```

---

## Step 3: Solve 2 problems on each site

Solve these (or the list your teacher gives you):

| Site | Problem 1 | Problem 2 |
|---|---|---|
| LeetCode | [1. Two Sum](https://leetcode.com/problems/two-sum/) | [217. Contains Duplicate](https://leetcode.com/problems/contains-duplicate/) |
| HackerRank | [Simple Array Sum](https://www.hackerrank.com/challenges/simple-array-sum) | [Staircase](https://www.hackerrank.com/challenges/staircase) |
| Codeforces | [4A Watermelon](https://codeforces.com/problemset/problem/4/A) | [71A Way Too Long Words](https://codeforces.com/problemset/problem/71/A) |

For each problem:
1. Read it twice. Work out a small example **by hand on paper** first.
2. Write the code on the website, click **Run** to try the sample test, then **Submit**.
3. Not Accepted? Read the verdict, fix the code, submit again. Note what went wrong. It goes in your manual's *Problems Faced and Fixes* table.
4. Once it's Accepted, take a **screenshot** of the verdict (`Windows + Shift + S`) and save it into `evidence/L01/`.

> 💡 **Codeforces tip:** your program must read from standard input and print to standard output. Nothing else, not even "Enter a number:".
> ```cpp
> // C++ Watermelon skeleton
> #include <bits/stdc++.h>
> using namespace std;
> int main() {
>     int w;
>     cin >> w;
>     cout << ((w % 2 == 0 && w > 2) ? "YES" : "NO") << endl;
> }
> ```

---

## Step 4: Save each solution as a file

Save each accepted solution in VS Code or Notepad, in the matching folder. Use names like these:
```text
solutions/leetcode/0001-two-sum.py
solutions/leetcode/0217-contains-duplicate.py
solutions/hackerrank/simple-array-sum.py
solutions/hackerrank/staircase.py
solutions/codeforces/4A-watermelon.cpp
solutions/codeforces/71A-way-too-long-words.cpp
```
Put this header at the top of every file (use `#` instead of `//` in Python):
```cpp
// Problem : CF 4A Watermelon - https://codeforces.com/problemset/problem/4/A
// Verdict : Accepted
// Time    : O(1)   Space: O(1)
// Idea    : w must be even and greater than 2
```

---

## Step 5: Commit each solution with Git

A **commit** saves a snapshot with a message. Make **one commit per problem**:

💻 **Type this** (once per file, changing the file name and message):
```bash
git add solutions/codeforces/4A-watermelon.cpp
git commit -m "cp(cf): 4A Watermelon - accepted"
```
✅ **You should see:**
```text
[main 3f2a9c1] cp(cf): 4A Watermelon - accepted
 1 file changed, 9 insertions(+)
 create mode 100644 solutions/codeforces/4A-watermelon.cpp
```
After all six, look at your history:
```bash
git log --oneline -6
```
✅ **You should see** your six commits, newest first.

🆘 **If it goes wrong:** `pathspec … did not match any files` means the file name or folder is spelled differently. Run `ls solutions/codeforces` to see the real name.

📝 **Write in your manual:** *Step 2…* = the `git add` / `git commit` commands and their output. Under **Analysis**, give each problem 2–3 lines: the idea, and its time complexity.

---

## Step 6: Finish

Save the manual and close Word. Then:
```bash
./scripts/lab.sh finish 1
```
Follow what it says. Then upload `submit/lab-01.zip`.

---

## Checkpoint
1. What is the difference between WA, TLE and RE? Give one possible cause of each.
2. Why does Codeforces need you to read input yourself, while LeetCode does not?
3. A computer does roughly 100 million (10⁸) simple steps per second. If n = 100,000, is an O(n²) solution fast enough? Show the arithmetic.

## 🚀 Going further (optional)
- Fast input in C++: add `ios::sync_with_stdio(false); cin.tie(nullptr);` at the start of `main`. In Python: `import sys; input = sys.stdin.readline`.
- Solve one more Codeforces problem rated 800 and commit it.
