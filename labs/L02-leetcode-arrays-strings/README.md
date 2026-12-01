# L02: LeetCode Arrays and Strings: Strategy Reflection 🔍

> **You will:** solve at least **2 array problems and 2 string problems** on LeetCode. For each one, write down **the brute-force approach → the bottleneck you spotted → the optimised pattern**.

## Concept in 60 seconds: the 6 patterns behind most array/string problems

| Pattern | Signal in the problem | Turns | Example |
|---|---|---|---|
| **Hashing** | "find a pair/duplicate", "count" | O(n²) → O(n) | 1 Two Sum, 242 Valid Anagram |
| **Two pointers** | sorted input, "in-place", palindromes | O(n²) → O(n) | 125 Valid Palindrome, 167 Two Sum II |
| **Sliding window** | "longest/shortest **substring/subarray** with…" | O(n²) → O(n) | 3 Longest Substring w/o Repeat |
| **Prefix sum** | "sum of range", "subarray sum = k" | O(n²) → O(n) | 560 Subarray Sum Equals K |
| **Kadane / DP-on-array** | "maximum subarray" | O(n²) → O(n) | 53 Maximum Subarray |
| **Sort + scan** | "merge intervals", "group" | — → O(n log n) | 49 Group Anagrams, 56 Merge Intervals |

## Suggested set (pick ≥ 4, at least 2 of each)

- **Arrays:** 1 Two Sum · 121 Best Time to Buy and Sell Stock · 53 Maximum Subarray · 238 Product of Array Except Self
- **Strings:** 242 Valid Anagram · 125 Valid Palindrome · 3 Longest Substring Without Repeating Characters · 49 Group Anagrams

## Steps

1. Solve each problem. Write the brute-force version **first**, even if you never submit it.
2. Commit both versions into the same file:
   ```bash
   solutions/leetcode/0003-longest-substring.py   # contains brute() and optimal()
   git commit -am "cp(lc): 3 longest substring — sliding window O(n)"
   ```
3. Use this **strategy card** for each problem in the *Analysis* part of your Lab 02 section:

   ```markdown
   #### LC 3: Longest Substring Without Repeating Characters
   - Brute force : check every substring → O(n³) (O(n²) with a set)
   - Bottleneck  : re-scanning characters we already know are unique
   - Pattern     : sliding window + last-seen index map
   - Invariant   : s[l..r] has no duplicates
   - Complexity  : O(n) time, O(min(n, Σ)) space
   - Edge cases  : "", "bbbb", "abba" (l must never move left)
   - Runtime     : 12 ms, beats 91%
   ```

4. In *Conclusion / Inference*, compare the problems. Which pattern did you recognise fastest? Which edge case caught you out?

## Challenge 🏆
Solve **238 Product of Array Except Self** without division in O(1) extra space (the output array doesn't count). Explain the two-pass prefix/suffix idea in *Analysis*.

## Checkpoint
1. When does a sliding window *not* work? (Hint: negative numbers in a "sum ≥ k" problem.)
2. Why is `s += c` in a loop O(n²) in Python or Java, and what should you use instead?
3. Hashing gives an expected O(1) lookup. What is the worst case, and why do anti-hash tests exist on Codeforces?

## Evidence
Submission screenshots → `evidence/L02/`, then `./scripts/lab.sh capture 02`.
