# gitf

Fork a GitHub repo into a **private repo of your own** (no public link back,
no GitHub fork graph), then keep it in sync with upstream via rebase.

## Requirements
- `git`
- [`gh`](https://cli.github.com/) CLI, authenticated (`gh auth login`)

## Install
```sh
ln -s "$PWD/bin/gitf" ~/.local/bin/gitf   # or any dir on your $PATH
```

## Usage

### Fork
```sh
gitf fork git@github.com:cloud-copilot/iam-lens.git
```
Clones the repo, creates a new **private** repo under your account (pass
`--public` to override), and pushes the default branch to it.

Options: `--name <name>` `--dir <path>` `--org <org>` `--public`

Resulting remotes in the local clone:
- `origin` → your new private repo
- `upstream` → the original repo

### Sync
Run from inside a `gitf fork`-created clone:
```sh
gitf sync
```
Fetches `upstream`, rebases your current branch on top of it, and pushes the
result to `origin` (force-with-lease).

Options: `--branch <branch>` (override upstream's detected default branch),
`--no-push` (rebase only).

If the rebase hits a conflict, `gitf sync` stops and tells you how to resolve
it with plain `git` commands (`git rebase --continue` / `--abort`), then
re-run `gitf sync` (or push manually) to finish.

## Out of scope (v1)
- Multi-branch sync (only the current/default branch)
- Bulk/org-wide forking
- Git LFS / submodules
- Conflict auto-resolution beyond what `git rebase` already does
