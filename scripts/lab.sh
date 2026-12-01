#!/usr/bin/env bash
# =============================================================================
#  lab.sh: your lab assistant for the Git & GitHub + CP course
#
#  The 4 commands you need:
#    ./scripts/lab.sh doctor        check that your computer and repo are set up correctly
#    ./scripts/lab.sh start  NN     begin Lab NN (e.g. ./scripts/lab.sh start 5)
#    ./scripts/lab.sh finish NN     end Lab NN: capture, check, submit and push, step by step
#    ./scripts/lab.sh status        see which labs are done and what to do next
#
#  Lower-level commands (finish runs these for you):
#    capture NN [repo]   save the commit tree of the lab's practice repo
#    check   [NN]        check your Lab NN section in LAB_MANUAL.docx
#    submit  NN          commit, tag lab-NN and build submit/lab-NN.zip
#    history             check that submitted labs were not edited later
#
#  Works in Git Bash (Windows), macOS and Linux. Needs git, unzip and perl,
#  which all come with Git for Windows.
# =============================================================================
set -euo pipefail

ORIG_PWD="$PWD"
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
ROOT="$(dirname "$SCRIPT_DIR")"
cd "$ROOT"
MANUAL="LAB_MANUAL.docx"
PLACEHOLDER='[Replace:'

# ----------------------------------------------------------------------------- output helpers
if [[ -t 1 ]]; then R=$'\033[31m'; G=$'\033[32m'; Y=$'\033[33m'; C=$'\033[36m'; B=$'\033[1m'; N=$'\033[0m'; else R= G= Y= C= B= N=; fi
red()   { printf '%s\n' "${R}$*${N}"; }
green() { printf '%s\n' "${G}$*${N}"; }
warn()  { printf '%s\n' "${Y}$*${N}"; }
info()  { printf '%s\n' "${C}→ $*${N}"; }
bold()  { printf '%s\n' "${B}$*${N}"; }
fix()   { printf '%s\n' "    ${Y}Fix:${N} $*"; }
# errors go to stderr so they still show when a helper runs inside $( … )
die()   { { red "✗ $1"; shift; for f in "$@"; do fix "$f"; done; } >&2; exit 1; }

git -C "$ROOT" rev-parse --git-dir >/dev/null 2>&1 \
  || die "This folder is not a Git repository: $ROOT" \
         "You probably downloaded a ZIP instead of cloning. Follow labs/L00-bootstrap/README.md, step 4 (git clone)."

norm_nn() {
  [[ "${1:-}" =~ ^[0-9]{1,2}$ ]] || die "Please give a lab number from 0 to 14, like this: ./scripts/lab.sh ${CMD:-start} 5" \
                                        "You typed: '${1:-nothing}'"
  local n=$((10#$1)); (( n <= 14 )) || die "There are only labs 0 to 14. You typed: $1"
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

# The practice repo each lab's guide tells you to create (so you never have to type it).
default_repo() {
  case "$1" in
    00|01|02|03) echo "." ;;
    04) echo "sandbox/l04-scope" ;;
    05) echo "sandbox/l05-first-repo" ;;
    06) echo "sandbox/l06-state" ;;
    07|08) echo "sandbox/l07-push-demo" ;;
    09) echo "sandbox/l09-fork" ;;
    10) echo "sandbox/l10-branches" ;;
    11) echo "sandbox/l11-conflict" ;;
    12) echo "sandbox/l12-stash" ;;
    13) echo "sandbox/l13-rebase" ;;
    14) echo "sandbox/l14-tag-pick" ;;
  esac
}

guide_of() { ls -d labs/L"$1"-* 2>/dev/null | head -1 | sed 's#$#/README.md#'; }

# Resolve a repo path the student typed, relative to where they typed it.
resolve_repo() {
  local p="$1"
  if [[ "$p" = /* || "$p" =~ ^[A-Za-z]: ]]; then echo "$p"
  elif [[ -e "$ORIG_PWD/$p" ]]; then (cd "$ORIG_PWD/$p" && pwd)
  else echo "$ROOT/$p"; fi
}

# ----------------------------------------------------------------------------- docx → text
# One line per Word paragraph (table cells are paragraphs too). Formatting is ignored.
docx_text() {   # docx_text FILE [xml-part-glob]
  local part="${2:-word/document.xml}"
  unzip -p "$1" "$part" 2>/dev/null | perl -0777 -pe '
    s#</w:p>#\n#g; s#<w:tab/># #g; s#<w:br/>#\n#g; s#<[^>]+>##g;
    s/&lt;/</g; s/&gt;/>/g; s/&quot;/"/g; s/&apos;/\x27/g; s/&amp;/&/g;
    s/[ \t]+/ /g; s/^ +| +$//mg; s/\n{2,}/\n/g;'
  # whitespace and empty paragraphs are normalised: a re-save in Word/LibreOffice
  # adds empty paragraphs and swaps tabs for spaces, which is not a content change
}

section_from_text() {   # stdin = docx_text output
  awk -v want="Lab $1" '
    $0 == want                                                   { on = 1; print; next }
    on && ($0 ~ /^Lab [0-9][0-9]$/ || $0 == "END OF LAB MANUAL") { exit }
    on                                                           { print }'
}
section_of() { docx_text "${2:-$MANUAL}" | section_from_text "$1"; }
front_matter() { docx_text "$MANUAL" | awk '$0 == "Lab 00" { exit } { print }'; docx_text "$MANUAL" 'word/header*.xml'; }

word_is_open() { ls "$ROOT"/'~$'* >/dev/null 2>&1; }

require_manual() {
  [[ -f "$MANUAL" ]] || die "$MANUAL is missing from $ROOT" "Get it back with:  git checkout -- $MANUAL"
  command -v unzip >/dev/null || die "The 'unzip' program is missing." "On Windows, use Git Bash (not PowerShell or CMD). On Linux: sudo apt install unzip"
  command -v perl  >/dev/null || die "The 'perl' program is missing." "On Windows, use Git Bash (not PowerShell or CMD). On Linux: sudo apt install perl"
  return 0
}

pause() { [[ -t 0 ]] || return 0; read -r -p "$(printf '%s' "${B}$1${N}")" REPLY_ </dev/tty || true; }

# ----------------------------------------------------------------------------- doctor
cmd_doctor() {
  bold "Checking your setup…"; local bad=0
  ok()  { printf '  %s✓%s %s\n' "$G" "$N" "$1"; }
  bad() { printf '  %s✗%s %s\n' "$R" "$N" "$1"; shift; for f in "$@"; do fix "$f"; done; bad=1; }
  wrn() { printf '  %s!%s %s\n' "$Y" "$N" "$1"; shift; for f in "$@"; do fix "$f"; done; }

  local gv; gv=$(git --version | awk '{print $3}')
  if [[ "$(printf '%s\n2.28\n' "${gv%%.windows*}" | sort -V | head -1)" == "2.28" ]]; then ok "Git $gv"
  else bad "Git $gv is too old (need 2.28 or newer)" "Install the latest Git from https://git-scm.com/downloads"; fi

  case "$(uname -s)" in
    MINGW*|MSYS*|CYGWIN*) ok "Running in Git Bash" ;;
    *) ok "Running in $(uname -s) terminal" ;;
  esac

  local name email; name=$(git config user.name || true); email=$(git config user.email || true)
  [[ -n "$name"  ]] && ok "Your name is set: $name"   || bad "Your name is not set in Git" 'git config --global user.name "Your Full Name"'
  [[ -n "$email" ]] && ok "Your email is set: $email" || bad "Your email is not set in Git" 'git config --global user.email "the-email-you-used-on-github@example.com"'

  local ed; ed=$(git config core.editor || true)
  if [[ -z "$ed" || "$ed" == vi* ]]; then
    wrn "Git will open the Vim editor for some commands (hard for beginners)" 'git config --global core.editor "notepad"     (Windows)   or   "nano"   (macOS/Linux)'
  else ok "Editor for Git messages: $ed"; fi

  command -v unzip >/dev/null && command -v perl >/dev/null && ok "unzip and perl are available" \
    || bad "unzip/perl missing" "Use Git Bash on Windows. On Linux: sudo apt install unzip perl"

  ok "Course repo found at: $ROOT"
  local url; url=$(git remote get-url origin 2>/dev/null || true)
  if [[ -z "$url" ]]; then bad "Your course repo is not linked to GitHub" "Follow labs/L00-bootstrap/README.md, step 3 and 4"
  elif [[ "$url" == *OCTehckie18/git-github-cs-lab* ]]; then
    bad "Your repo points at the TEACHER's template, not your own copy: $url" "Make your own copy (L00 step 3), then: git remote set-url origin https://github.com/<you>/<your-copy>.git"
  else ok "Linked to GitHub: $url"; fi

  [[ -f "$MANUAL" ]] && ok "$MANUAL is here" || bad "$MANUAL is missing" "git checkout -- $MANUAL"
  if word_is_open; then wrn "$MANUAL seems to be open in Word" "That's fine while you write. Save and close Word before 'finish' or 'submit'."; fi
  if [[ -f "$MANUAL" ]] && grep -qF "$PLACEHOLDER" <<<"$(front_matter)"; then
    wrn "The cover page or page header of $MANUAL still has [Replace: …] prompts" "Open it in Word and fill in your name, register number and the other cover details"
  fi
  git check-ignore -q sandbox/x 2>/dev/null && ok "sandbox/ is ignored by Git (correct)" || bad "sandbox/ is not ignored" "git checkout -- .gitignore"

  echo
  (( bad == 0 )) && green "All good. You're ready for the labs." || red "Fix the ✗ items above, then run ./scripts/lab.sh doctor again."
  return $bad
}

# ----------------------------------------------------------------------------- start
cmd_start() {
  local nn; nn=$(norm_nn "${1:-}"); require_manual
  mkdir -p "evidence/L$nn"
  [[ -n "$(section_of "$nn")" ]] || die "The 'Lab $nn' section is missing from $MANUAL." "Did the heading 'Lab $nn' get renamed or deleted? Restore it, or ask your teacher."
  git rev-parse --short HEAD > "evidence/L$nn/start-commit.txt" 2>/dev/null || true
  local left; left=$(section_of "$nn" | grep -cF "$PLACEHOLDER" || true)
  echo
  bold  "Lab $nn: $(title_of "$nn")"
  echo  "  1. Open the guide:   $(guide_of "$nn")"
  echo  "     (on GitHub, or in VS Code: right-click the file → Open Preview)"
  echo  "  2. Open LAB_MANUAL.docx in Word and scroll to the page titled 'Lab $nn'."
  echo  "  3. Follow the guide step by step. After each step, write it into the Procedure part:"
  echo  "     what you did, the command, and its output (copy-paste the text or a screenshot)."
  if [[ "$(default_repo "$nn")" != "." ]]; then
    echo "  4. This lab's practice repo is:  $(default_repo "$nn")  (the guide creates it for you)"
  fi
  echo
  info  "There are $left blue [Replace: …] prompts to fill in for Lab $nn."
  info  "When you have finished the guide, run:  ./scripts/lab.sh finish $nn"
}

# ----------------------------------------------------------------------------- capture
CAPTURED_SHA=""
cmd_capture() {
  local nn; nn=$(norm_nn "${1:-}")
  local given="${2:-$(default_repo "$nn")}"
  local repo; repo=$(resolve_repo "$given")
  [[ -d "$repo" ]] || die "The practice repo '$given' does not exist yet." \
                          "Did you do every step of $(guide_of "$nn")? It creates $given." \
                          "If you named the folder differently, run: ./scripts/lab.sh capture $nn <your-folder>"
  git -C "$repo" rev-parse --git-dir >/dev/null 2>&1 || die "'$given' is a folder but not a Git repository." "Inside it, run: git init"
  git -C "$repo" rev-parse --verify -q HEAD >/dev/null || die "'$given' has no commits yet." "Make at least one commit there first (git add … then git commit -m \"…\")."
  local out="evidence/L$nn"; mkdir -p "$out"

  {
    echo "# Commit tree: Lab $nn"
    echo "# captured : $(date -u +%Y-%m-%dT%H:%M:%SZ)"
    echo "# repo     : $repo"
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

  # The short version that goes into the Word manual
  {
    echo "Commit graph (git log --graph --oneline --decorate --all):"
    git -C "$repo" log --graph --oneline --decorate --all -n 25
    echo
    echo "Last commit (git cat-file -p HEAD):"
    echo "sha: $(git -C "$repo" rev-parse HEAD)"
    git -C "$repo" cat-file -p HEAD
  } > "$out/paste-into-manual.txt"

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

  CAPTURED_SHA=$(git -C "$repo" rev-parse --short HEAD)
  local copied=""
  local f="$out/paste-into-manual.txt"
  if   command -v clip.exe >/dev/null; then clip.exe < "$f" 2>/dev/null && copied=1
  elif command -v pbcopy   >/dev/null; then pbcopy   < "$f" 2>/dev/null && copied=1
  elif command -v wl-copy  >/dev/null; then wl-copy  < "$f" 2>/dev/null && copied=1
  elif command -v xclip    >/dev/null; then xclip -selection clipboard < "$f" 2>/dev/null && copied=1
  fi

  green "✓ Saved the commit tree of '$given' to $out/commit-tree.txt"
  if [[ -n "$copied" ]]; then
    info "The text for your manual is COPIED to your clipboard."
  else
    info "Open $out/paste-into-manual.txt and copy all of its text."
  fi
  info "In Word: Lab $nn → 'Commit Tree (Last Commit)' box → click the blue prompt → paste (Ctrl+V)."
  info "Your last commit is $CAPTURED_SHA. The check looks for this code in the box."
}

# ----------------------------------------------------------------------------- check
check_front() {
  local hits; hits=$(front_matter | grep -F "$PLACEHOLDER" || true)
  if [[ -n "$hits" ]]; then
    red "  Cover page / page header: still has prompts to replace:"; sed 's/^/      /' <<<"$hits"
    fix "Fill in the cover table on page 1. For the header, double-click the very top of any page."
    return 1
  fi
  green "  Cover page and header ✓"
}

check_one() {
  local nn="$1" errs=0 sec
  sec=$(section_of "$nn")
  [[ -n "$sec" ]] || { red "  Lab $nn: the section is missing from $MANUAL"; fix "Was the heading 'Lab $nn' renamed or deleted? Put it back exactly as 'Lab $nn'."; return 1; }

  local hits; hits=$(grep -F "$PLACEHOLDER" <<<"$sec" || true)
  if [[ -n "$hits" ]]; then
    red "  Lab $nn: $(wc -l <<<"$hits" | tr -d ' ') blue prompt(s) still need your text:"
    sed 's/^/      /' <<<"$hits" | head -15
    fix "Click each blue [Replace: …] prompt in Word and type over it. If a part doesn't apply, write one honest line, e.g. 'No problems faced in this lab.'"
    errs=1
  fi

  for h in "Aim" "Procedure: Commands and Output" "Commit Tree (Last Commit)" "Checkpoint Questions" "Conclusion / Inference"; do
    grep -qxF "$h" <<<"$sec" || { red "  Lab $nn: the heading '$h' was changed or deleted"; fix "Retype it exactly as: $h"; errs=1; }
  done

  local steps; steps=$(grep -cE '^Step [0-9]+:' <<<"$sec" || true)
  (( steps >= 2 )) || { red "  Lab $nn: Procedure needs at least 2 steps (found $steps)"; fix "Copy the 'Step 1' block in Word and paste it below for each step you did. Keep the words 'Step 2:', 'Step 3:' …"; errs=1; }

  local tree="evidence/L$nn/commit-tree.txt"
  if [[ ! -f "$tree" ]]; then
    red "  Lab $nn: the commit tree was not captured yet"; fix "./scripts/lab.sh capture $nn"; errs=1
  else
    local sha; sha=$(sed -n 's/^sha: \([0-9a-f]\{7\}\).*/\1/p' "$tree" | head -1)
    if ! grep -qF "$sha" <<<"$sec"; then
      red "  Lab $nn: your last commit ($sha) is not in the 'Commit Tree (Last Commit)' box"
      fix "Run ./scripts/lab.sh capture $nn again and paste into that box. If you made new commits after capturing, capture again."
      errs=1
    fi
  fi

  (( errs == 0 )) && green "  Lab $nn ✓"
  return $errs
}

started_labs() {
  local text; text=$(docx_text "$MANUAL")
  for nn in $(grep -oE '^Lab [0-9]{2}$' <<<"$text" | awk '{print $2}'); do
    local sec; sec=$(section_from_text "$nn" <<<"$text")
    grep -qF "[Replace: DD-MM-YYYY]" <<<"$sec" || echo "$nn"
  done
  return 0
}

cmd_check() {
  require_manual
  word_is_open && warn "  ! $MANUAL looks open in Word. The check reads the last SAVED version, so press Ctrl+S first."
  local fail=0
  check_front || fail=1
  if [[ -n "${1:-}" ]]; then
    check_one "$(norm_nn "$1")" || fail=1
  else
    local list; list=$(started_labs)
    [[ -n "$list" ]] || info "No lab sections started yet (a lab counts as started once its 'Date performed' is filled in)."
    for nn in $list; do check_one "$nn" || fail=1; done
  fi
  if (( fail == 0 )); then green "✓ Your manual looks good."; return 0; fi
  red "✗ Fix the items above, save the file in Word, then check again."
  return 1
}

# ----------------------------------------------------------------------------- history
cmd_history() {
  require_manual
  local fail=0 tag nn tmp; tmp=$(mktemp)
  for nn in $(git tag -l 'lab-[0-9][0-9]*' | cut -c5-6 | sort -u); do
    tag=$(git tag -l "lab-$nn" "lab-$nn-r*" | sort -V | tail -1)
    git show "$tag:$MANUAL" > "$tmp" 2>/dev/null || { red "  $tag has no $MANUAL"; fail=1; continue; }
    local old new
    old=$(section_of "$nn" "$tmp"); new=$(section_of "$nn")
    if [[ "$old" != "$new" ]]; then
      red "  Lab $nn was changed after it was submitted as $tag:"
      diff <(echo "$old") <(echo "$new") | head -20 | sed 's/^/      /'
      fail=1
    else
      green "  Lab $nn unchanged since $tag ✓"
    fi
  done
  rm -f "$tmp"
  (( fail == 0 )) || die "Submitted labs must not be changed." \
    "Put corrections in an 'Errata' note inside your CURRENT lab instead." \
    "To undo the change, ask your teacher; they can restore the submitted wording from the tag."
}

# ----------------------------------------------------------------------------- submit
cmd_submit() {
  local nn; nn=$(norm_nn "${1:-}"); require_manual
  word_is_open && die "Please save and close $MANUAL in Word first." "Word keeps unsaved changes in memory. Close it, then run this again."
  info "Checking Lab $nn…"
  { check_front && check_one "$nn"; } || die "Not submitted, because the check found problems (listed above)." "Fix them in Word, save, close Word, and run this again."

  git add "$MANUAL" "evidence/L$nn"
  [[ -d solutions ]] && git add solutions
  if git diff --cached --quiet; then
    info "Nothing new to save, so the current version is tagged."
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
    git archive --format=zip --prefix="$tag/" -o "$zip" "$tag" "$MANUAL" "evidence/L$nn"
    echo "$meta" > "submit/$tag.SUBMISSION.txt"
  fi
  SUBMIT_TAG="$tag"; SUBMIT_ZIP="$zip"
  green "✓ Lab $nn is saved and tagged as $tag"
  echo  "    File to upload: $ROOT/$zip"
}

push_now() {
  info "Sending your work to GitHub (git push --follow-tags)…"
  if git push --follow-tags 2>&1 | sed 's/^/    /'; [[ ${PIPESTATUS[0]} -eq 0 ]]; then
    green "✓ Pushed to GitHub."
    return 0
  fi
  red "✗ The push did not work."
  fix "Check your internet connection, then run:  git push --follow-tags"
  fix "If it asks you to sign in, use the browser window that opens (not your password in the terminal)."
  fix "If it says 'rejected', run:  git pull   and then:  git push --follow-tags"
  return 1
}

# ----------------------------------------------------------------------------- finish (guided)
cmd_finish() {
  local nn; nn=$(norm_nn "${1:-}"); require_manual
  bold "Finishing Lab $nn: $(title_of "$nn")"
  echo

  bold "Step 1 of 4: Save the commit tree"
  cmd_capture "$nn" "${2:-}"
  echo
  bold "Step 2 of 4: Paste it into your manual"
  echo "  • In Word, go to Lab $nn → 'Commit Tree (Last Commit)' and paste (Ctrl+V) over the blue prompt."
  echo "  • Make sure every other blue [Replace: …] prompt in Lab $nn is filled in."
  echo "  • Save (Ctrl+S) and CLOSE Word."
  pause "  Press Enter when you have pasted it, saved, and closed Word… "
  echo

  bold "Step 3 of 4: Check and submit"
  while true; do
    if word_is_open; then warn "  Word still seems to be open. Close it first."; pause "  Press Enter after closing Word… "; continue; fi
    if check_front && check_one "$nn"; then break; fi
    echo
    warn "  Fix the items above in Word, save, close Word."
    [[ -t 0 ]] || exit 1
    read -r -p "  Press Enter to check again, or type q then Enter to stop: " ans </dev/tty || exit 1
    [[ "$ans" == q* ]] && { info "Stopped. Run ./scripts/lab.sh finish $nn when you're ready."; exit 1; }
  done
  cmd_submit "$nn"
  echo

  bold "Step 4 of 4: Send it to GitHub"
  push_now || true
  echo
  green "🎉 Lab $nn done!"
  echo  "   Upload this file to the LMS: $ROOT/$SUBMIT_ZIP"
  echo  "   On GitHub, the Actions tab of your repo should show a green tick in a minute or two."
}

# ----------------------------------------------------------------------------- status
cmd_status() {
  require_manual
  local text; text=$(docx_text "$MANUAL")
  bold "Your progress"
  printf '  %-5s %-58s %s\n' "Lab" "Title" "Status"
  local next=""
  for i in $(seq 0 14); do
    local nn; nn=$(printf '%02d' "$i")
    local st
    local latest; latest=$(git tag -l "lab-$nn" "lab-$nn-r*" | sort -V | tail -1)
    if [[ -n "$latest" ]]; then
      st="${G}✓ submitted ($latest)${N}"
    else
      local sec; sec=$(section_from_text "$nn" <<<"$text")
      local left; left=$(grep -cF "$PLACEHOLDER" <<<"$sec" || true)
      if grep -qF "[Replace: DD-MM-YYYY]" <<<"$sec"; then
        st="not started"
      else
        st="${Y}in progress: $left prompt(s) left${N}"
      fi
      [[ -z "$next" ]] && next="$nn"
    fi
    printf '  %-5s %-58s %s\n' "L$nn" "$(title_of "$nn")" "$st"
  done
  echo
  if [[ -n "$next" ]]; then info "Next: ./scripts/lab.sh start $next   (guide: $(guide_of "$next"))"
  else green "All 15 labs submitted. Well done!"; fi
  if [[ -n "$(git log --branches --not --remotes --oneline 2>/dev/null | head -1)" ]]; then
    warn "You have work that is not on GitHub yet. Run: git push --follow-tags"
  fi
}

# ----------------------------------------------------------------------------- help
cmd_help() {
  bold "lab.sh: your lab assistant"
  cat <<EOF

  The 4 commands you need:
    ./scripts/lab.sh doctor        check that your computer and repo are set up correctly
    ./scripts/lab.sh start  NN     begin Lab NN            e.g.  ./scripts/lab.sh start 5
    ./scripts/lab.sh finish NN     end Lab NN, step by step (capture → check → submit → push)
    ./scripts/lab.sh status        see which labs are done and what's next

  Lower-level commands (finish runs these for you):
    capture NN [repo] · check [NN] · submit NN · history

  Stuck? Read HELP.md. It lists the common errors and their fixes.
EOF
}

# ----------------------------------------------------------------------------- main
CMD="${1:-help}"
case "$CMD" in
  doctor)  shift; cmd_doctor ;;
  start)   shift; cmd_start   "$@" ;;
  finish)  shift; cmd_finish  "$@" ;;
  status)  shift; cmd_status ;;
  capture) shift; cmd_capture "$@" ;;
  check)   shift; cmd_check   "$@" ;;
  submit)  shift; cmd_submit "$@"; info "Now send it to GitHub:  git push --follow-tags" ;;
  history) shift; cmd_history ;;
  help|-h|--help) cmd_help ;;
  *) red "✗ Unknown command: $CMD"; cmd_help; exit 1 ;;
esac
