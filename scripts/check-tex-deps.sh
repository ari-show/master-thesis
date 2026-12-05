#!/usr/bin/env bash
# 論文で使用している LaTeX パッケージ・クラス・BibTeX スタイルが
# TeX Live 環境にインストールされているかを kpsewhich で確認する．
# 使い方（コンテナ内）: scripts/check-tex-deps.sh [tex ファイル...]
set -euo pipefail

files=("$@")
if [ ${#files[@]} -eq 0 ]; then
  files=(thesis.tex *.sty contents/*.tex)
fi

# コメント（エスケープされていない %以降）を除去してから抽出する
strip_comments() { sed -E 's/(^|[^\\])%.*$/\1/' "$@"; }

extract() { # $1: コマンド名, $2: 拡張子
  strip_comments "${files[@]}" 2>/dev/null |
    grep -oE "\\\\$1(\\[[^]]*\\])?\\{[^}]+\\}" |
    sed -E 's/.*\{([^}]+)\}/\1/' | tr ',' '\n' | tr -d ' ' |
    grep -v '^$' | sed "s/\$/.$2/" | sort -u
}

# upLaTeX / upBibTeX の探索パスで検索する（日本語用 .bst は upbibtex のパスにしかない）
kpse() {
  case "$1" in
    *.bst) kpsewhich -progname=upbibtex -format=bst "$1" 2>/dev/null ;;
    *)     kpsewhich -progname=uplatex "$1" 2>/dev/null ;;
  esac
}

local_files=$(ls *.sty *.cls 2>/dev/null || true)
missing=0
check() {
  local f=$1
  if echo "$local_files" | grep -qx "$f"; then
    printf '  %-24s (local)\n' "$f"
  elif path=$(kpse "$f") && [ -n "$path" ]; then
    printf '  %-24s %s\n' "$f" "$path"
  else
    printf '  %-24s MISSING\n' "$f"
    missing=1
  fi
}

echo "== packages / classes / bibliography styles"
for f in $( { extract usepackage sty; extract RequirePackage sty; extract documentclass cls; extract bibliographystyle bst; } | sort -u); do
  check "$f"
done

echo "== commands"
for c in uplatex upbibtex dvipdfmx mendex latexmk; do
  if path=$(command -v "$c"); then printf '  %-24s %s\n' "$c" "$path"; else printf '  %-24s MISSING\n' "$c"; missing=1; fi
done

if [ "$missing" -ne 0 ]; then
  echo "不足しているパッケージがあります．Dockerfile の TEXLIVE_PACKAGES に追加してください．" >&2
  exit 1
fi
echo "OK: すべての依存が見つかりました"
