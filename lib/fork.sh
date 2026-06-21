#!/usr/bin/env bash
# gitf fork <repo-url> [--name <name>] [--dir <path>] [--org <org>] [--public]

gitf_fork_usage() {
  cat <<'EOF'
Usage: gitf fork <repo-url> [--name <name>] [--dir <path>] [--org <org>] [--public]

Clones <repo-url>, creates a new GitHub repo (private by default) under your
account, and pushes the default branch to it. The original repo becomes the
'upstream' remote; your new repo becomes 'origin'.
EOF
}

gitf_fork_main() {
  local repo_url="" name="" dir="" org="" visibility="--private"

  if [[ $# -eq 0 ]]; then
    gitf_fork_usage
    exit 1
  fi

  while [[ $# -gt 0 ]]; do
    case "$1" in
      --name) name="$2"; shift 2 ;;
      --dir) dir="$2"; shift 2 ;;
      --org) org="$2"; shift 2 ;;
      --public) visibility="--public"; shift ;;
      -h|--help) gitf_fork_usage; exit 0 ;;
      -*) gitf_die "unknown option: $1" ;;
      *)
        [[ -z "$repo_url" ]] || gitf_die "unexpected argument: $1"
        repo_url="$1"; shift ;;
    esac
  done

  [[ -n "$repo_url" ]] || gitf_die "missing <repo-url>"

  gitf_require_gh_auth

  local owner_repo repo_basename
  owner_repo="$(gitf_parse_owner_repo "$repo_url")"
  repo_basename="$(gitf_repo_name "$owner_repo")"

  [[ -n "$name" ]] || name="$repo_basename"
  [[ -n "$dir" ]] || dir="./$repo_basename"

  [[ -e "$dir" ]] && gitf_die "target directory '$dir' already exists"

  echo "Cloning $repo_url into $dir ..."
  git clone "$repo_url" "$dir" || gitf_die "git clone failed"

  (
    cd "$dir" || exit 1
    git remote rename origin upstream

    local target="$name"
    [[ -n "$org" ]] && target="$org/$name"

    echo "Creating GitHub repo $target ($visibility) and pushing ..."
    gh repo create "$target" "$visibility" --source=. --remote=origin --push \
      || gitf_die "gh repo create failed (maybe '$target' already exists? try --name)"

    git config gitf.managed true

    local new_url
    new_url="$(gh repo view "$target" --json url -q .url 2>/dev/null || echo "$target")"
    echo
    echo "Done. Local clone at: $dir"
    echo "  origin   -> $new_url (your private fork)"
    echo "  upstream -> $repo_url (original)"
    echo
    echo "Run 'gitf sync' from inside this directory to pull/rebase/push later."
  ) || exit $?
}
