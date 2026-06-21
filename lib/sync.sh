#!/usr/bin/env bash
# gitf sync [--branch <branch>] [--no-push]

gitf_sync_usage() {
  cat <<'EOF'
Usage: gitf sync [--branch <branch>] [--no-push]

Run from inside a gitf-managed clone. Fetches 'upstream', rebases the
current branch onto it, and pushes the result to 'origin' (force-with-lease).
EOF
}

gitf_sync_main() {
  local branch="" no_push=0

  while [[ $# -gt 0 ]]; do
    case "$1" in
      --branch) branch="$2"; shift 2 ;;
      --no-push) no_push=1; shift ;;
      -h|--help) gitf_sync_usage; exit 0 ;;
      -*) gitf_die "unknown option: $1" ;;
      *) gitf_die "unexpected argument: $1" ;;
    esac
  done

  gitf_require_managed_repo

  local current_branch
  current_branch="$(git symbolic-ref --short HEAD 2>/dev/null)" \
    || gitf_die "not on a branch (detached HEAD?)"

  echo "Fetching upstream ..."
  git fetch upstream || gitf_die "git fetch upstream failed"

  [[ -n "$branch" ]] || branch="$(gitf_default_branch upstream)"
  [[ -n "$branch" ]] || gitf_die "could not determine upstream's default branch; pass --branch explicitly"

  echo "Rebasing $current_branch onto upstream/$branch ..."
  if ! git rebase "upstream/$branch"; then
    cat >&2 <<EOF

gitf: rebase hit a conflict.
  1. Resolve the conflicts shown above.
  2. git add <files>
  3. git rebase --continue   (or 'git rebase --abort' to bail out)
  4. Re-run 'gitf sync' (or just 'git push origin $current_branch --force-with-lease')
EOF
    exit 1
  fi

  if [[ "$no_push" -eq 1 ]]; then
    echo "Rebase complete. Skipping push (--no-push)."
    return 0
  fi

  echo "Pushing $current_branch to origin ..."
  git push origin "$current_branch" --force-with-lease || gitf_die "push failed"

  echo "Sync complete."
}
