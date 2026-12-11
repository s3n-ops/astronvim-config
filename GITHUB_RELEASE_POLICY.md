# GitHub Release Policy

This repository uses trunk-based development with squash merges.

## Rules

- `main` is the only long-lived branch. It changes only through pull
  requests. Direct pushes are blocked.
- Branches are short-lived and start from the current `main`.
- Every pull request is merged with **Squash and Merge**. One pull request
  becomes one commit on `main`.
- Pull requests are merged one at a time.
- A pull request must pass the `just check` status check before it merges.
  The check runs the `check` recipe from the `justfile`: stylua format
  check, selene lint, a Lua syntax check and a gitleaks secret scan.
- Plugin updates are their own pull request: `just update`, then commit
  `lazy-lock.json` alone.

## Pull request text

The pull request title and description become the commit message on `main`.
Keep them short.

- Title: one line, sentence case, imperative mood, no prefix such as
  `feat:`, no trailing period.
- Description: what changed and why, in a few lines of plain English.

## What is published

`.gitignore` is an allowlist. A file is published only after it is named
there.

## Secrets

This repository contains no secrets, not even encrypted ones. Machine-local
settings live in `lua/local.lua`, which is ignored by git.
