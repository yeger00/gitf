#!/usr/bin/env bash
# Shared helpers for gitf subcommands.

gitf_die() {
  echo "gitf: $*" >&2
  exit 1
}

gitf_require_gh_auth() {
  gh auth status >/dev/null 2>&1 || gitf_die "not logged in to GitHub CLI. Run 'gh auth login' first."
}

# Parse owner/repo (without .git) out of a github SSH or HTTPS url.
gitf_parse_owner_repo() {
  local url="$1"
  local rest="$url"
  rest="${rest#git@github.com:}"
  rest="${rest#https://github.com/}"
  rest="${rest#http://github.com/}"
  rest="${rest%.git}"
  [[ "$rest" == */* ]] || gitf_die "could not parse owner/repo from '$url'"
  echo "$rest"
}

gitf_repo_name() {
  local owner_repo="$1"
  echo "${owner_repo##*/}"
}

# Default branch of a remote, e.g. gitf_default_branch upstream
gitf_default_branch() {
  local remote="$1"
  git remote show "$remote" 2>/dev/null | sed -n 's/.*HEAD branch: //p'
}

gitf_require_managed_repo() {
  local managed
  managed="$(git config --get gitf.managed 2>/dev/null || true)"
  [[ "$managed" == "true" ]] || gitf_die "this directory is not a gitf-managed clone (missing git config gitf.managed=true). Run 'gitf fork' first."
  git remote get-url upstream >/dev/null 2>&1 || gitf_die "no 'upstream' remote found. Is this really a gitf-managed clone?"
}
