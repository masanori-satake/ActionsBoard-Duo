#!/usr/bin/env bash
if command -v node >/dev/null 2>&1; then
  # pre-commit.ci は PR のマージコミットだけを clone するため origin/main が無い。
  # その場合はマージの第一親（取り込み先）を版数チェックの基準にする。
  if [ -z "${VERSION_BASE_REF:-}" ] \
    && ! git rev-parse --verify --quiet origin/main >/dev/null \
    && ! git rev-parse --verify --quiet main >/dev/null \
    && git rev-parse --verify --quiet 'HEAD^2' >/dev/null; then
    VERSION_BASE_REF="$(git rev-parse 'HEAD^1')"
    export VERSION_BASE_REF
  fi
  node scripts/check-version.js --check-bump || exit 1
  if [ -f scripts/check-readme-anchors.js ]; then
    node scripts/check-readme-anchors.js || exit 1
  fi
else
  echo "Warning: node executable not found in PATH. Skipping local version check."
fi
