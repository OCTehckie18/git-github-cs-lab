
<!-- ============================ LAB {{NN}} START ============================ -->
## Lab {{NN}}: {{TITLE}}

| Field | Value |
|---|---|
| **Lab ID** | L{{NN}} |
| **Student** | <your name> |
| **Roll / ID** | <roll number> |
| **Date performed** | <YYYY-MM-DD> |
| **Time spent** | <e.g. 1h 40m> |
| **OS / Shell** | {{OS}} |
| **Git version** | {{GITVER}} |
| **Practice repo(s)** | <path in sandbox/ or GitHub URL, or N/A> |
| **Course-repo HEAD at start** | `{{HEAD}}` |

### 1. Objective
<!-- One or two sentences in YOUR words. What capability did this lab give you? -->
<objective>

### 2. Concept (explain it like an engineer)
<!-- 5–10 lines. Explain the internals, not only what the command does.
     e.g. "A branch is a ref in .git/refs/heads/ that holds a 40-char SHA…"
     A small ASCII diagram earns extra marks. -->
<concept>

### 3. Pre-state
<!-- What did the repo/account look like BEFORE you started? Paste `git status` / `git log --oneline` or describe it. -->
```text
<pre-state>
```

### 4. Procedure: commands and outputs
<!-- EVERY command you ran, in order, each followed by its REAL output (trimmed if long).
     Do not paste commands you did not run. Add a short "why" comment above each step. -->

#### Step 1: <what this step does>
```bash
# why: <reason>
<command>
```
```text
<output>
```

#### Step 2: <what this step does>
```bash
<command>
```
```text
<output>
```

<!-- add as many steps as needed -->

### 5. Under the hood
<!-- What changed inside .git/ (objects, refs, HEAD, index)? Or for CP labs: the complexity analysis.
     Use git cat-file -p, git rev-parse, ls .git/refs/heads, etc. -->
<under-the-hood>

### 6. Verification and evidence
<!-- How do you PROVE the lab worked? Reference the files in evidence/L{{NN}}/. -->
- Commit tree: [`evidence/L{{NN}}/commit-tree.txt`](evidence/L{{NN}}/commit-tree.txt)
- Screenshot(s) / links: <evidence>

### 7. Problems faced and fixes (debug log)
| # | Symptom / error message | Root cause | Fix |
|---|---|---|---|
| 1 | <symptom> | <cause> | <fix> |

### 8. Reflection
<!-- 4–6 lines: What surprised you? What would you do differently?
     Where would you use this at work or in a team project? -->
<reflection>

### 9. Checkpoint questions
<!-- Answer the checkpoint questions from the lab guide (labs/L{{NN}}-*/README.md). -->
1. <answer>
2. <answer>
3. <answer>

### 10. Submission checklist
- [ ] Every command in §4 was actually run, and its real output is pasted
- [ ] `./scripts/lab.sh capture {{NN}} <repo>` run → `evidence/L{{NN}}/commit-tree.txt` exists
- [ ] `./scripts/lab.sh check {{NN}}` passes
- [ ] `./scripts/lab.sh submit {{NN}}` run → tag `lab-{{NN}}` created and pushed
<!-- ============================= LAB {{NN}} END ============================= -->
