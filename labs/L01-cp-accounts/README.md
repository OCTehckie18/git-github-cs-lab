# L01: Accounts on LeetCode, HackerRank and Codeforces + 2 problems each 🧩

> **You will:** set up a profile on 3 online judges, solve **2 problems on each** (6 in total), and learn how each judge reads input and checks output.

## Concept in 60 seconds: the judge contract

```
 your code ──► [ compile ] ──► run on hidden tests ──► compare output ──► verdict
                   │                 │    │                                  │
                   CE                TLE  MLE / RE                    AC  |  WA
```

| Platform | Input style | What you write | Typical limit |
|---|---|---|---|
| **LeetCode** | Function arguments | Fill in `class Solution { … }` | ~1–2 s, 10⁴–10⁵ n |
| **HackerRank** | stdin (sometimes a stub function) | Full program or function | 2–10 s depending on language |
| **Codeforces** | **raw stdin/stdout** | Full program, fast I/O matters | 1–2 s, n up to 2·10⁵ |

**Rule of thumb:** about 10⁸ simple operations per second. With n = 10⁵, O(n²) = 10¹⁰ operations and gets TLE, while O(n log n) ≈ 1.7·10⁶ is fine.

## Steps

1. **Create the accounts.** Use the same handle everywhere if you can:
   - <https://leetcode.com/accounts/signup/>
   - <https://www.hackerrank.com/auth/signup>
   - <https://codeforces.com/register>
   Write your handles and profile URLs into the Procedure of your Lab 01 section.

2. **Solve 2 problems per platform.** Suggested problems, or your instructor's list:

   | Platform | Problem 1 | Problem 2 |
   |---|---|---|
   | LeetCode | 1. Two Sum | 217. Contains Duplicate |
   | HackerRank | Simple Array Sum | Staircase |
   | Codeforces | 4A Watermelon | 71A Way Too Long Words |

3. **Commit every solution** to the course repo, one file per problem:
   ```
   solutions/
     leetcode/0001-two-sum.py
     leetcode/0217-contains-duplicate.cpp
     hackerrank/simple-array-sum.py
     hackerrank/staircase.py
     codeforces/4A-watermelon.cpp
     codeforces/71A-way-too-long-words.cpp
   ```
   Start each file with a header comment:
   ```cpp
   // Problem : CF 4A Watermelon — https://codeforces.com/problemset/problem/4/A
   // Verdict : Accepted  (submission #123456789)
   // Time    : O(1)   Space: O(1)
   // Idea    : w even and w > 2  → split into two even parts
   ```

4. **Commit as you go**, one commit per problem:
   ```bash
   git add solutions/codeforces/4A-watermelon.cpp
   git commit -m "cp(cf): 4A Watermelon — AC, O(1)"
   ```

## Codeforces fast I/O snippets
```cpp
// C++
ios::sync_with_stdio(false); cin.tie(nullptr);
```
```python
# Python
import sys; input = sys.stdin.readline
```

## Checkpoint
1. What is the difference between WA, TLE and RE? Give one cause of each.
2. Why does Codeforces need you to read stdin, while LeetCode does not?
3. For n = 2·10⁵, which complexities are safe in 1 second: O(n²), O(n log n), O(n√n)?

## Evidence
- One screenshot of the **Accepted** verdict per problem → `evidence/L01/`
- `./scripts/lab.sh capture 01` (captures the course repo: it should show your 6 commits)
