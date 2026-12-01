# L02: LeetCode Arrays and Strings: Strategy Reflection 🔍

> **You will:** solve at least 2 array problems and 2 string problems on LeetCode. For each one, write the slow (brute-force) idea first, then find a faster one and explain why it is faster.

⏱ **About 2 hours** · 🟢→🟡 Beginner to intermediate · **You need:** Lab 01 done.

## The big idea

Most array and string problems are solved with a few standard **patterns**. Learning to spot them is what makes you faster.

| Pattern | When to think of it | Example problem |
|---|---|---|
| **Hash map / set** | "find a pair", "seen before?", "count how many" | 1 Two Sum, 242 Valid Anagram |
| **Two pointers** | sorted array, or comparing from both ends | 125 Valid Palindrome |
| **Sliding window** | "longest/shortest **substring** or **subarray** that…" | 3 Longest Substring Without Repeating Characters |
| **Running best (Kadane)** | "maximum sum subarray", "best time to buy" | 53 Maximum Subarray, 121 Best Time to Buy and Sell Stock |

**Brute force** means trying every possibility. It's a good place to start, because it's easy to get right. Then ask: *what work am I repeating?* Removing that repeated work usually takes the solution from O(n²) to O(n).

**Example: Two Sum.**
- Brute force: try every pair, i and j. That's about n² pairs, so **O(n²)**.
- Better: walk through the array once. For each number x, check in a hash map whether `target − x` has already appeared. That's one pass, so **O(n)**.

---

## Before you start
```bash
cd ~/labs/git-github-lab
./scripts/lab.sh start 2
```

---

## Step 1: Pick your 4 problems

Choose at least **2 array** and **2 string** problems. Start with the 🟢 ones.

| Type | Problem | Level |
|---|---|---|
| Array | [1. Two Sum](https://leetcode.com/problems/two-sum/) | 🟢 |
| Array | [121. Best Time to Buy and Sell Stock](https://leetcode.com/problems/best-time-to-buy-and-sell-stock/) | 🟢 |
| Array | [53. Maximum Subarray](https://leetcode.com/problems/maximum-subarray/) | 🟡 |
| String | [242. Valid Anagram](https://leetcode.com/problems/valid-anagram/) | 🟢 |
| String | [125. Valid Palindrome](https://leetcode.com/problems/valid-palindrome/) | 🟢 |
| String | [3. Longest Substring Without Repeating Characters](https://leetcode.com/problems/longest-substring-without-repeating-characters/) | 🟡 |

If you already solved Two Sum in Lab 01, pick a different array problem.

---

## Step 2: For each problem, brute force first

1. On paper, write the simplest idea that works, even if it's slow. What is its complexity?
2. Ask: which work is repeated? Could a hash map, two pointers or a window avoid it?
3. Code the faster version on LeetCode and submit it until it's **Accepted**. Screenshot the result into `evidence/L02/`.
4. Save the code as `solutions/leetcode/<number>-<name>.<ext>`. Put both versions in the file: the brute force as a comment or a second function, and the fast one.

---

## Step 3: Commit each solution

💻 **Type this** (once per problem):
```bash
git add solutions/leetcode/0242-valid-anagram.py
git commit -m "cp(lc): 242 valid anagram - hash count, O(n)"
```
✅ **You should see:** `1 file changed …`.

---

## Step 4: Fill a strategy card for each problem

📝 **Write in your manual**, under **Analysis**, one card per problem like this:

```text
LC 242: Valid Anagram
  Brute force : sort both strings and compare      → O(n log n)
  Bottleneck  : sorting does more work than needed
  Better idea : count each letter with an array of 26 numbers
  Complexity  : O(n) time, O(1) extra space (always 26 counters)
  Edge cases  : different lengths → false straight away; empty strings
```

In **Procedure**, record each `git add` / `git commit` as a Step. In **Conclusion**, say which pattern you found easiest to spot, and which edge case caught you out.

---

## Step 5: Finish
```bash
./scripts/lab.sh finish 2
```

---

## Checkpoint
1. When does a sliding window *not* work? (Hint: what if the array has negative numbers and you want "sum ≥ k"?)
2. Why can building a string with `s = s + c` inside a loop be slow in Python or Java, and what should you use instead?
3. A hash map lookup is usually O(1). When can it become slow?

## 🚀 Going further (optional)
- Solve [238. Product of Array Except Self](https://leetcode.com/problems/product-of-array-except-self/) without using division. Hint: multiply from the left in one pass, then from the right in a second pass.
- Solve [49. Group Anagrams](https://leetcode.com/problems/group-anagrams/).
