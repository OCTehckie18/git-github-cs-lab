# 📦 Submission Protocol

Every lab is submitted the **same way**. You submit three things:

| # | Artifact | Where it comes from | Why |
|---|---|---|---|
| 1 | **`LAB_MANUAL.docx`**, the latest full version | Your course repo root | One continuous Word manual. You fill in the next lab's section each time |
| 2 | **`evidence/LNN/commit-tree.txt`** | `./scripts/lab.sh capture NN <repo>` | The last commit tree: commit graph, `HEAD` commit object, and file tree |
| 3 | **Tag `lab-NN` pushed to GitHub** | `./scripts/lab.sh submit NN` + `git push --follow-tags` | A fixed pointer the instructor can check out |

`lab.sh submit` bundles 1 and 2 (plus a `SUBMISSION.txt` with the SHA and repo URL) into **`submit/lab-NN.zip`**. That zip is what you upload to the LMS.

---

## Step by step

```bash
# 0. Before you start the lab
./scripts/lab.sh start 07          # prepares evidence/L07, says how many prompts are left

# 1. Do the lab. In Word, fill the "Lab 07" section of LAB_MANUAL.docx AS YOU GO:
#    replace every blue [Replace: …] prompt, and copy the Step block for each extra step.
#    Paste real output as text, or a screenshot under it.

# 2. Capture the commit tree of the repo the lab was about
./scripts/lab.sh capture 07 sandbox/l07-push-demo
#    → evidence/L07/commit-tree.txt   (graph + HEAD commit + tree listing)
#    → evidence/L07/env.txt           (OS, git version, config — no secrets)
#    For CP labs (L01–L03) leave out the path; it captures the course repo itself.
#    Paste the GRAPH and HEAD COMMIT parts into the lab's "Commit Tree (Last Commit)" box,
#    then SAVE AND CLOSE Word.

# 3. Self-check (the same check CI runs)
./scripts/lab.sh check 07

# 4. Seal it
./scripts/lab.sh submit 07
#    → git add LAB_MANUAL.docx evidence/L07 solutions
#    → git commit -m "lab(07): submit"
#    → git tag -a lab-07 -m "Lab 07 submission"
#    → submit/lab-07.zip
git push --follow-tags
```

## What "commit tree" means here

`evidence/LNN/commit-tree.txt` contains three views of the repo's last state:

```text
== GRAPH ==        git log --graph --oneline --decorate --all     (the DAG of commits)
== HEAD COMMIT ==  git cat-file -p HEAD                           (tree SHA, parent(s), author, message)
== HEAD TREE ==    git ls-tree -r HEAD                            (every blob in the snapshot)
```

## Grading rubric (per lab, 10 marks)

| Criterion | Marks |
|---|---|
| Procedure: commands + real outputs (complete, in order, with a "why" for each) | 3 |
| Concept + Under the Hood / Analysis | 2 |
| Evidence: commit tree matches the procedure described | 2 |
| Problems Faced and Fixes + Conclusion | 1 |
| Checkpoint answers | 1 |
| Hygiene: clean tag, CI green, earlier sections untouched | 1 |

## Rules of the road ⚠️

- **Append only.** Do not change the words of an earlier lab section after it is tagged (formatting is fine). Late fixes go in an *Errata* note in the *current* lab.
- **What `check` enforces:** the cover and page header are filled in, no `[Replace: …]` prompt is left in the lab, the main headings are intact, at least 2 steps are documented, and the HEAD SHA from `commit-tree.txt` appears in the Commit Tree box.
- **Real output only.** Outputs must match the SHAs in your commit tree. Fabricated output is easy to spot because SHAs depend on time and author.
- **Never commit secrets:** no tokens, passwords or `~/.ssh` keys. `env.txt` is redacted automatically. Check it before you submit anyway.
- Late resubmission: run `./scripts/lab.sh submit NN` again. It creates `lab-NN-r2`. The original tag is kept.
