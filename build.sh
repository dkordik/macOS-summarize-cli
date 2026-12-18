#!/bin/zsh
# Builds ./summarize with the git commit count and hash baked in (shown by --version).
set -e
cd "${0:A:h}"
if git rev-parse --git-dir >/dev/null 2>&1; then
  v="build $(git rev-list --count HEAD) ($(git rev-parse --short HEAD)$(git diff --quiet HEAD -- . ':!Version.swift' || echo -dirty))"
else
  v="build unknown"
fi
print -r -- "let buildVersion = \"$v\"" > Version.swift
swiftc -O main.swift Version.swift -o summarize
echo "summarize $v"
