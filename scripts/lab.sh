#!/usr/bin/env bash
# =============================================================================
#  lab.sh: per-lab workflow helper for the Git & GitHub + CP lab track
#
#    ./scripts/lab.sh start   NN            append the lab template to LAB_MANUAL.md
#    ./scripts/lab.sh capture NN [repo]     export the commit tree of <repo> (default: .)
#    ./scripts/lab.sh check   [NN]          lint one lab section (or all of them)
#    ./scripts/lab.sh submit  NN            check → commit → tag lab-NN → submit/lab-NN.zip
#    ./scripts/lab.sh history               verify submitted sections were never edited
#
#  Works in Git Bash (Windows), macOS and Linux. Needs only git + bash.
# =============================================================================
set -euo pipefail

ROOT="$(git rev-parse --show-toplevel 2>/dev/null)" || { echo "✗ run this inside your course repo"; exit 1; }
cd "$ROOT"
MANUAL="LAB_MANUAL.md"
TEMPLATE="templates/LAB_TEMPLATE.md"

red()   { printf '\033[31m%s\033[0m\n' "$*"; }
green() { printf '\033[32m%s\033[0m\n' "$*"; }
info()  { printf '\033[36m→ %s\033[0m\n' "$*"; }
die()   { red "✗ $*"; exit 1; }

norm_nn() {
  [[ "${1:-}" =~ ^[0-9]{1,2}$ ]] || die "lab number must be 0–14 (got '${1:-}')"
  local n=$((10#$1)); (( n <= 14 )) || die "lab number must be 0–14"
  printf '%02d' "$n"
}

title_of() {
  case "$1" in
    00) echo "Bootstrap: your course repo" ;;
    01) echo "Accounts on LeetCode, HackerRank, Codeforces + 6 problems" ;;
    02) echo "LeetCode arrays and strings: strategy reflection" ;;
    03) echo "Codeforces contest + solution analysis report" ;;
    04) echo "Install and configure Git" ;;
    05) echo "git init and first commit" ;;
    06) echo "git status and git log" ;;
    07) echo "Link to GitHub and git push" ;;
    08) echo "git pull and repository sync" ;;
    09) echo "Fork, clone and Pull Request" ;;
    10) echo "Feature branches and merging" ;;
    11) echo "Merge conflict simulation and resolution" ;;
    12) echo "git stash" ;;
    13) echo "git rebase" ;;
    14) echo "git tag and git cherry-pick" ;;
  esac
}

# Print the manual section for lab NN (between the START/END markers).
section_of() {
  awk -v s="LAB $1 START" -v e="LAB $1 END" '
    index($0, s) { on=1 } on { print } index($0, e) { on=0 }' "${2:-$MANUAL}"
}

# ----------------------------------------------------------------------------- start
cmd_start() {
  local nn; nn=$(norm_nn "${1:-}")
  grep -q "LAB $nn START" "$MANUAL" && die "Lab $nn already exists in $MANUAL. Edit that section instead."
  local t; t=$(cat "$TEMPLATE")
  local os; os="$(uname -s 2>/dev/null) / ${SHELL##*/}"
  local gv; gv=$(git --version | awk '{print $3}')
  local head; head=$(git rev-parse --short HEAD 2>/dev/null || echo "no commits yet")
  # Quoted replacements: a literal '&' stays literal even with bash 5.2 patsub_replacement.
  t=${t//'{{NN}}'/"$nn"}
  t=${t//'{{TITLE}}'/"$(title_of "$nn")"}
  t=${t//'{{OS}}'/"$os"}
  t=${t//'{{GITVER}}'/"$gv"}
  t=${t//'{{HEAD}}'/"$head"}
  printf '\n%s\n' "$t" >> "$MANUAL"
  mkdir -p "evidence/L$nn"
  green "✓ Appended 'Lab $nn: $(title_of "$nn")' to $MANUAL"
  info  "Guide: $(ls -d labs/L"$nn"-* 2>/dev/null)/README.md"
}

# ----------------------------------------------------------------------------- capture
cmd_capture() {
  local nn; nn=$(norm_nn "${1:-}")
  local repo="${2:-.}"
  git -C "$repo" rev-parse --git-dir >/dev/null 2>&1 || die "'$repo' is not a git repository"
  git -C "$repo" rev-parse --verify -q HEAD >/dev/null || die "'$repo' has no commits yet"
  local out="evidence/L$nn"; mkdir -p "$out"

  {
    echo "# Commit tree: Lab $nn"
    echo "# captured : $(date -u +%Y-%m-%dT%H:%M:%SZ)"
    echo "# repo     : $(cd "$repo" && pwd)"
    echo "# remotes  :"; git -C "$repo" remote -v | sed -E 's#://[^/@]+@#://***@#; s/^/#   /'
    echo
    echo "== GRAPH (git log --graph --oneline --decorate --all) =="
    git -C "$repo" log --graph --oneline --decorate --all -n 200
    echo
    echo "== BRANCHES (git branch -avv) =="
    git -C "$repo" branch -avv
    echo
    echo "== TAGS (git tag -n1) =="
    git -C "$repo" tag -n1 || true
    echo
    echo "== STASH (git stash list) =="
    git -C "$repo" stash list || true
    echo
    echo "== HEAD COMMIT (git cat-file -p HEAD) =="
    echo "sha: $(git -C "$repo" rev-parse HEAD)"
    git -C "$repo" cat-file -p HEAD
    echo
    echo "== HEAD TREE (git ls-tree -r HEAD) =="
    git -C "$repo" ls-tree -r HEAD
    echo
    echo "== WORKING TREE (git status -sb) =="
    git -C "$repo" status -sb
  } > "$out/commit-tree.txt"

  {
    echo "os      : $(uname -a 2>/dev/null)"
    echo "git     : $(git --version)"
    echo "captured: $(date -u +%Y-%m-%dT%H:%M:%SZ)"
    echo
    echo "== effective config (secrets redacted) =="
    git -C "$repo" config --show-origin --list 2>/dev/null \
      | grep -viE 'token|password|secret|passphrase|signingkey' \
      | sed -E 's#://[^/@]+@#://***@#'
  } > "$out/env.txt"

  green "✓ Wrote $out/commit-tree.txt and $out/env.txt"
}

# ----------------------------------------------------------------------------- check
PLACEHOLDERS='<(objective|concept|pre-state|command|output|under-the-hood|evidence|symptom|cause|fix|reflection|answer|your name|roll number|YYYY-MM-DD|e\.g\. [^>]*|what this step does|reason|path in sandbox[^>]*)>|\{\{[A-Z]+\}\}'

check_one() {
  local nn="$1" file="${2:-$MANUAL}" errs=0 sec
  sec=$(section_of "$nn" "$file")
  [[ -n "$sec" ]] || { red "  L$nn: section missing (run: ./scripts/lab.sh start $nn)"; return 1; }
  grep -q "LAB $nn END" <<<"$sec" || { red "  L$nn: END marker deleted"; errs=1; }

  local hits; hits=$(grep -nE "$PLACEHOLDERS" <<<"$sec" || true)
  if [[ -n "$hits" ]]; then red "  L$nn: unfilled placeholders:"; sed 's/^/      /' <<<"$hits"; errs=1; fi

  local steps; steps=$(grep -c '^#### Step' <<<"$sec" || true)
  (( steps >= 2 )) || { red "  L$nn: §4 needs at least 2 documented steps (found $steps)"; errs=1; }

  for h in "### 1. Objective" "### 2. Concept" "### 4. Procedure" "### 5. Under the hood" \
           "### 7. Problems faced" "### 8. Reflection" "### 9. Checkpoint"; do
    grep -qF "$h" <<<"$sec" || { red "  L$nn: heading removed: $h"; errs=1; }
  done

  [[ -f "evidence/L$nn/commit-tree.txt" ]] || { red "  L$nn: evidence/L$nn/commit-tree.txt missing (run capture)"; errs=1; }

  (( errs == 0 )) && green "  L$nn ✓"
  return $errs
}

cmd_check() {
  local fail=0
  if [[ -n "${1:-}" ]]; then
    check_one "$(norm_nn "$1")" || fail=1
  else
    local list; list=$(grep -oE 'LAB [0-9]{2} START' "$MANUAL" | awk '{print $2}' || true)
    [[ -n "$list" ]] || { info "no lab sections yet"; return 0; }
    for nn in $list; do check_one "$nn" || fail=1; done
  fi
  (( fail == 0 )) && green "✓ manual OK" || die "fix the issues above"
}

# ----------------------------------------------------------------------------- history
# Every submitted lab must still look exactly as it did in its LATEST submission tag
# (lab-NN, or lab-NN-rK for a resubmission). This enforces the append-only rule.
cmd_history() {
  local fail=0 tag nn
  for nn in $(git tag -l 'lab-[0-9][0-9]*' | cut -c5-6 | sort -u); do
    tag=$(git tag -l "lab-$nn" "lab-$nn-r*" | sort -V | tail -1)
    local old new
    old=$(git show "$tag:$MANUAL" 2>/dev/null | awk -v s="LAB $nn START" -v e="LAB $nn END" \
          'index($0,s){on=1} on{print} index($0,e){on=0}')
    new=$(section_of "$nn")
    if [[ "$old" != "$new" ]]; then
      red "  L$nn was edited after $tag (append-only rule):"
      diff <(echo "$old") <(echo "$new") | head -20 | sed 's/^/      /'
      fail=1
    else
      green "  L$nn unchanged since $tag ✓"
    fi
  done
  (( fail == 0 )) || die "earlier lab sections were modified. Put corrections in an '### Errata' block under the current lab instead"
}

# ----------------------------------------------------------------------------- submit
cmd_submit() {
  local nn; nn=$(norm_nn "${1:-}")
  info "checking Lab $nn"; check_one "$nn" || die "check failed, nothing submitted"

  git add "$MANUAL" "evidence/L$nn"
  [[ -d solutions ]] && git add solutions
  if git diff --cached --quiet; then
    info "nothing new to commit, tagging current HEAD"
  else
    git commit -q -m "lab($nn): submit $(title_of "$nn")"
  fi

  local tag="lab-$nn" r=2
  while git rev-parse -q --verify "refs/tags/$tag" >/dev/null; do tag="lab-$nn-r$r"; r=$((r+1)); done
  git tag -a "$tag" -m "Lab $nn submission: $(title_of "$nn")"

  local sha url; sha=$(git rev-parse HEAD); url=$(git remote get-url origin 2>/dev/null || echo "no origin yet")
  local meta
  meta="lab: $nn
title: $(title_of "$nn")
tag: $tag
commit: $sha
repo: $url
author: $(git config user.name) <$(git config user.email)>
submitted: $(date -u +%Y-%m-%dT%H:%M:%SZ)"

  mkdir -p submit
  local zip="submit/$tag.zip"
  if git archive --format=zip --prefix="$tag/" --add-virtual-file="$tag/SUBMISSION.txt:$meta" \
       -o "$zip" "$tag" "$MANUAL" "evidence/L$nn" 2>/dev/null; then :; else
    # git < 2.40 has no --add-virtual-file
    git archive --format=zip --prefix="$tag/" -o "$zip" "$tag" "$MANUAL" "evidence/L$nn"
    echo "$meta" > "submit/$tag.SUBMISSION.txt"
  fi

  green "✓ Lab $nn sealed"
  echo  "    commit : $sha"
  echo  "    tag    : $tag"
  echo  "    upload : $zip"
  info  "now publish it:  git push --follow-tags"
}

# ----------------------------------------------------------------------------- main
case "${1:-help}" in
  start)   shift; cmd_start   "$@" ;;
  capture) shift; cmd_capture "$@" ;;
  check)   shift; cmd_check   "$@" ;;
  submit)  shift; cmd_submit  "$@" ;;
  history) shift; cmd_history "$@" ;;
  *) sed -n '3,10p' "$0" | sed -E 's/^# ?//' ;;
esac
