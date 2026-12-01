#!/usr/bin/env bash
# =============================================================================
#  lab.sh: per-lab workflow helper for the Git & GitHub + CP lab track
#
#    ./scripts/lab.sh start   NN            prepare evidence/LNN and show what to fill in
#    ./scripts/lab.sh capture NN [repo]     export the commit tree of <repo> (default: .)
#    ./scripts/lab.sh check   [NN]          check the Lab NN section of LAB_MANUAL.docx (or all filled labs)
#    ./scripts/lab.sh submit  NN            check → commit → tag lab-NN → submit/lab-NN.zip
#    ./scripts/lab.sh history               verify submitted lab sections were never edited
#
#  Works in Git Bash (Windows), macOS and Linux. Needs git, bash, unzip and perl
#  (all four ship with Git for Windows).
# =============================================================================
set -euo pipefail

ROOT="$(git rev-parse --show-toplevel 2>/dev/null)" || { echo "✗ run this inside your course repo"; exit 1; }
cd "$ROOT"
MANUAL="LAB_MANUAL.docx"
PLACEHOLDER='[Replace:'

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

# ----------------------------------------------------------------------------- docx → text
# One line per Word paragraph (table cells are paragraphs too). Formatting is ignored,
# so only the words a student typed matter.
docx_text() {   # docx_text FILE [xml-part-glob]
  local part="${2:-word/document.xml}"
  unzip -p "$1" "$part" 2>/dev/null | perl -0777 -pe '
    s#</w:p>#\n#g; s#<w:tab/># #g; s#<w:br/>#\n#g; s#<[^>]+>##g;
    s/&lt;/</g; s/&gt;/>/g; s/&quot;/"/g; s/&apos;/\x27/g; s/&amp;/&/g;
    s/[ \t]+/ /g; s/^ +| +$//mg; s/\n{2,}/\n/g;'
  # whitespace and empty paragraphs are normalised: a re-save in Word/LibreOffice
  # adds empty paragraphs and swaps tabs for spaces, which is not a content change
}

# The Lab NN section: from the paragraph "Lab NN" up to the next "Lab MM" or the end marker.
section_from_text() {   # stdin = docx_text output
  awk -v want="Lab $1" '
    $0 == want                                        { on = 1; print; next }
    on && ($0 ~ /^Lab [0-9][0-9]$/ || $0 == "END OF LAB MANUAL") { exit }
    on                                                { print }'
}
section_of() { docx_text "${2:-$MANUAL}" | section_from_text "$1"; }

front_matter() { docx_text "$MANUAL" | awk '$0 == "Lab 00" { exit } { print }'; docx_text "$MANUAL" 'word/header*.xml'; }

require_manual() {
  [[ -f "$MANUAL" ]] || die "$MANUAL not found in the repo root"
  command -v unzip >/dev/null || die "unzip is required (it ships with Git for Windows / macOS / Linux)"
  command -v perl  >/dev/null || die "perl is required (it ships with Git for Windows / macOS / Linux)"
  [[ -e "~\$${MANUAL}" ]] && red "  ! $MANUAL looks open in Word. Save and close it before check/submit."
  return 0
}

# ----------------------------------------------------------------------------- start
cmd_start() {
  local nn; nn=$(norm_nn "${1:-}"); require_manual
  mkdir -p "evidence/L$nn"
  [[ -n "$(section_of "$nn")" ]] || die "Lab $nn section not found in $MANUAL. Was the heading 'Lab $nn' renamed?"
  git rev-parse --short HEAD > "evidence/L$nn/start-commit.txt" 2>/dev/null || true
  green "✓ Ready for Lab $nn: $(title_of "$nn")"
  info  "Guide : $(ls -d labs/L"$nn"-* 2>/dev/null)/README.md"
  info  "Fill  : the 'Lab $nn' section of $MANUAL. Replace every blue [Replace: …] prompt."
  local left; left=$(section_of "$nn" | grep -cF "$PLACEHOLDER" || true)
  info  "Prompts left to replace in Lab $nn: $left"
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
  info  "Paste its GRAPH and HEAD COMMIT parts into the 'Commit Tree' box of Lab $nn in $MANUAL"
  info  "HEAD sha: $(git -C "$repo" rev-parse --short HEAD)  (this must appear in that box)"
}

# ----------------------------------------------------------------------------- check
check_front() {
  local hits; hits=$(front_matter | grep -F "$PLACEHOLDER" || true)
  if [[ -n "$hits" ]]; then red "  cover/header: fill in your details:"; sed 's/^/      /' <<<"$hits"; return 1; fi
  green "  cover + header ✓"
}

check_one() {
  local nn="$1" errs=0 sec
  sec=$(section_of "$nn")
  [[ -n "$sec" ]] || { red "  L$nn: section 'Lab $nn' not found in $MANUAL"; return 1; }

  local hits; hits=$(grep -nF "$PLACEHOLDER" <<<"$sec" || true)
  if [[ -n "$hits" ]]; then
    red "  L$nn: $(wc -l <<<"$hits" | tr -d ' ') prompt(s) still to replace:"; sed 's/^/      /' <<<"$hits" | head -15; errs=1
  fi

  for h in "Aim" "Procedure: Commands and Output" "Commit Tree (Last Commit)" "Checkpoint Questions" "Conclusion / Inference"; do
    grep -qxF "$h" <<<"$sec" || { red "  L$nn: heading missing or renamed: $h"; errs=1; }
  done

  local steps; steps=$(grep -cE '^Step [0-9]+:' <<<"$sec" || true)
  (( steps >= 2 )) || { red "  L$nn: Procedure needs at least 2 documented steps (found $steps)"; errs=1; }

  local tree="evidence/L$nn/commit-tree.txt"
  if [[ ! -f "$tree" ]]; then
    red "  L$nn: $tree missing (run: ./scripts/lab.sh capture $nn <repo>)"; errs=1
  else
    local sha; sha=$(sed -n 's/^sha: \([0-9a-f]\{7\}\).*/\1/p' "$tree" | head -1)
    grep -qF "$sha" <<<"$sec" || { red "  L$nn: HEAD sha $sha from $tree is not in the Commit Tree box"; errs=1; }
  fi

  (( errs == 0 )) && green "  L$nn ✓"
  return $errs
}

# A lab counts as started once its "Date performed" prompt has been replaced.
started_labs() {
  local text; text=$(docx_text "$MANUAL")
  for nn in $(grep -oE '^Lab [0-9]{2}$' <<<"$text" | awk '{print $2}'); do
    section_from_text "$nn" <<<"$text" | grep -qF "[Replace: DD-MM-YYYY]" || echo "$nn"
  done
  return 0
}

cmd_check() {
  require_manual
  local fail=0
  check_front || fail=1
  if [[ -n "${1:-}" ]]; then
    check_one "$(norm_nn "$1")" || fail=1
  else
    local list; list=$(started_labs)
    [[ -n "$list" ]] || info "no lab sections started yet"
    for nn in $list; do check_one "$nn" || fail=1; done
  fi
  (( fail == 0 )) && green "✓ manual OK" || die "fix the issues above"
}

# ----------------------------------------------------------------------------- history
# Every submitted lab must read exactly as it did in its LATEST submission tag
# (lab-NN, or lab-NN-rK for a resubmission). Formatting changes are ignored; words are not.
cmd_history() {
  require_manual
  local fail=0 tag nn tmp; tmp=$(mktemp)
  for nn in $(git tag -l 'lab-[0-9][0-9]*' | cut -c5-6 | sort -u); do
    tag=$(git tag -l "lab-$nn" "lab-$nn-r*" | sort -V | tail -1)
    git show "$tag:$MANUAL" > "$tmp" 2>/dev/null || { red "  $tag has no $MANUAL"; fail=1; continue; }
    local old new
    old=$(section_of "$nn" "$tmp"); new=$(section_of "$nn")
    if [[ "$old" != "$new" ]]; then
      red "  L$nn was edited after $tag (append-only rule):"
      diff <(echo "$old") <(echo "$new") | head -20 | sed 's/^/      /'
      fail=1
    else
      green "  L$nn unchanged since $tag ✓"
    fi
  done
  rm -f "$tmp"
  (( fail == 0 )) || die "earlier lab sections were modified. Put corrections in an Errata note in the current lab instead"
}

# ----------------------------------------------------------------------------- submit
cmd_submit() {
  local nn; nn=$(norm_nn "${1:-}"); require_manual
  [[ -e "~\$${MANUAL}" ]] && die "close $MANUAL in Word first (it saves on close)"
  info "checking Lab $nn"
  { check_front && check_one "$nn"; } || die "check failed, nothing submitted"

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
  *) sed -n '3,12p' "$0" | sed -E 's/^# ?//' ;;
esac
