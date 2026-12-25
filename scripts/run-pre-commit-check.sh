#!/usr/bin/env bash
if command -v node >/dev/null 2>&1; then
  # 基準ブランチの参照が無いマージコミットだけの clone では、マージの
  # 第一親（取り込み先）を版数チェックの基準にする。check-version.js が
  # 候補にする全参照（origin/main, main, origin/master, master）が
  # 無い場合だけフォールバックし、ある参照を上書きしない。
  if [ -z "${VERSION_BASE_REF:-}" ] \
    && ! git rev-parse --verify --quiet origin/main >/dev/null \
    && ! git rev-parse --verify --quiet main >/dev/null \
    && ! git rev-parse --verify --quiet origin/master >/dev/null \
    && ! git rev-parse --verify --quiet master >/dev/null \
    && git rev-parse --verify --quiet 'HEAD^2' >/dev/null; then
    VERSION_BASE_REF="$(git rev-parse 'HEAD^1')"
    export VERSION_BASE_REF
  fi
  node scripts/check-version.js --check-bump || exit 1
  # README アンカー検査は check-readme-anchors hook 側で実行する
  # （pre-commit.ci で check-version を skip しても失われないよう分離）。
else
  echo "Warning: node executable not found in PATH. Skipping local version check."
fi
