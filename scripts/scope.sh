#!/bin/sh
# Print the scope record for a codebase health audit. Reads only; changes nothing.
#
# Usage: scope.sh [target]
#   target  commit to audit (default: HEAD)
#
# Run it with the project as the working directory. The suggested mode applies to an
# automatic run. An explicit scope or mode from the user takes priority.
set -u

FULL_MAX_AGE_DAYS=90
target=${1:-HEAD}
today=$(date +%Y-%m-%d)

say() { printf '%-22s %s\n' "$1:" "$2"; }

suggest() {
  echo
  say "suggested_mode" "$1"
  say "reason" "$2"
}

# YYYY-MM-DD -> day number, so that two dates can be subtracted.
day_number() {
  y=${1%%-*}
  rest=${1#*-}
  m=${rest%%-*}
  d=${rest#*-}
  m=${m#0}
  d=${d#0}
  a=$(( (14 - m) / 12 ))
  yy=$(( y + 4800 - a ))
  mm=$(( m + 12 * a - 3 ))
  echo $(( d + (153 * mm + 2) / 5 + 365 * yy + yy / 4 - yy / 100 + yy / 400 - 32045 ))
}

is_date() {
  case $1 in
    [0-9][0-9][0-9][0-9]-[0-9][0-9]-[0-9][0-9]) return 0 ;;
    *) return 1 ;;
  esac
}

# Value of one key in the baseline's front matter. Empty when absent.
field() {
  awk -v key="$1" '
    NR == 1 { if ($0 !~ /^---[ \t\r]*$/) exit; next }
    /^---[ \t\r]*$/ { exit }
    index($0, key ":") == 1 {
      value = substr($0, length(key) + 2)
      gsub(/^[ \t"]+|[ \t\r"]+$/, "", value)
      print value
      exit
    }
  ' "$baseline"
}

say "date" "$today"

if ! root=$(git rev-parse --show-toplevel 2>/dev/null); then
  say "repository" "none (not inside a Git work tree)"
  suggest "Full" "no Git history; describe the snapshot and omit commit-based trends"
  exit 0
fi
cd "$root" || exit 1
say "repository" "$root"

if ! T=$(git rev-parse --verify --quiet "$target^{commit}"); then
  if [ "$target" = HEAD ]; then
    say "target" "none (the repository has no commits)"
    suggest "Full" "no Git history; describe the snapshot and omit commit-based trends"
    exit 0
  fi
  echo "error: '$target' does not name a commit" >&2
  exit 2
fi

branch=$(git branch --show-current 2>/dev/null)
say "branch" "${branch:-(detached)}"
say "target" "$T"
say "target_committed" "$(git show -s --format=%cs "$T")"

dirty=$(git status --porcelain -- . ':(exclude).audit' | wc -l | tr -d ' ')
if [ "$dirty" -eq 0 ]; then
  say "working_tree" "clean"
else
  say "working_tree" "dirty; changed paths outside .audit/: $dirty"
fi
say "worktrees" "$(git worktree list --porcelain | grep -c '^worktree ')"

if [ "$(git rev-parse --is-shallow-repository 2>/dev/null)" = true ]; then
  say "history" "shallow; older commits and ancestry may be unavailable"
fi

echo
baseline=.audit/baseline.md
reports=$(find .audit -maxdepth 1 -type f -name '*.md' ! -name baseline.md 2>/dev/null | sort)
if [ -n "$reports" ]; then
  say "saved_reports" "$(echo "$reports" | wc -l | tr -d ' '), latest $(echo "$reports" | tail -n 1)"
else
  say "saved_reports" "none"
fi

if [ ! -f "$baseline" ]; then
  say "baseline" "missing"
  suggest "Full" "no approved baseline"
  mode=Full
else
  say "baseline" "$baseline"
  full_date=$(field last_full_date)
  full_commit=$(field last_full_commit)
  regular_date=$(field last_regular_date)
  B=$(field last_regular_commit)
  say "last_full_date" "${full_date:-(empty)}"
  say "last_full_commit" "${full_commit:-(empty)}"
  say "last_regular_date" "${regular_date:-(empty)}"
  say "last_regular_commit" "${B:-(empty)}"

  mode=Incremental
  reason=
  if ! is_date "$full_date"; then
    mode=Full
    reason="last full date is unknown"
  else
    age=$(( $(day_number "$today") - $(day_number "$full_date") ))
    say "days_since_full" "$age"
    if [ "$age" -lt 0 ]; then
      mode=Full
      reason="last full date is in the future"
    elif [ "$age" -gt "$FULL_MAX_AGE_DAYS" ]; then
      mode=Full
      reason="last approved Full audit is more than $FULL_MAX_AGE_DAYS days old"
    fi
  fi

  if [ "$mode" = Incremental ]; then
    if [ -z "$B" ]; then
      mode=Full
      reason="the baseline records no regular checkpoint"
    elif ! B=$(git rev-parse --verify --quiet "$B^{commit}"); then
      mode=Full
      reason="the regular checkpoint is not in this repository's history"
    elif ! git merge-base --is-ancestor "$B" "$T"; then
      mode=Full
      reason="the regular checkpoint is not an ancestor of the target"
    else
      reason="within $FULL_MAX_AGE_DAYS days of the last approved Full audit; the regular checkpoint is an ancestor of the target"
    fi
  fi
  suggest "$mode" "$reason"
fi

if [ "$mode" = Incremental ]; then
  echo
  say "commits_since" "$(git rev-list --count "$B..$T")"
  if [ "$B" = "$T" ]; then
    echo "No commits since the regular checkpoint."
  else
    echo
    echo "# git log --oneline $B..$T"
    git log --oneline "$B..$T"
    echo
    echo "# git diff --find-renames --stat, excluding .audit/"
    git diff --find-renames --stat "$B" "$T" -- . ':(exclude).audit'
  fi
else
  echo
  echo "# Most changed files in the last 90 days (commits touching each)"
  git log --since="90 days ago" --format= --name-only "$T" -- . ':(exclude).audit' |
    grep -v '^$' | sort | uniq -c | sort -rn | head -n 15
fi
