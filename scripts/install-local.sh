#!/usr/bin/env bash
# Installs the review agents and the skills of review-kit for Claude Code on this machine (user level: ~/.claude), so that a local
# review runs the same agents as the pipeline. Each agent file is built from the kit's rules and the agent's persona; the project's
# notes (.claude/review/<agent>.md) and threat model (docs/THREAT-MODEL.md) are read in the project at review time.
# A project that still has its own .claude/agents/<agent>.md overrides these (Claude Code prefers the project's): remove it.
set -euo pipefail
kit="$(cd "$(dirname "$0")/.." && pwd)"
target="${CLAUDE_HOME:-$HOME/.claude}"
mkdir -p "$target/agents" "$target/skills"
version="$(git -C "$kit" describe --tags --always 2>/dev/null || echo unknown)"
for persona in "$kit"/agents/*.md; do
  name="$(basename "$persona" .md)"
  # The front matter of the persona, then the rules, then its instructions
  front="$(awk 'NR==1 && /^---$/ {f=1; print; next} f {print} f && /^---$/ {exit}' "$persona")"
  body="$(awk 'BEGIN {n=0} /^---$/ && n<2 {n++; next} n>=2 {print}' "$persona")"
  {
    echo "$front"
    echo
    echo "<!-- Built by review-kit $version (scripts/install-local.sh): do not edit, change review-kit. -->"
    echo
    sed 's/^# Rules of the review agents$/# The rules of the review (review-kit)/' "$kit/rules/review-rules.md"
    echo
    echo "# Your instructions"
    echo
    echo "$body" | sed 's/Read the rules of the review first (`review-rules.md` of review-kit, given before these instructions)/The rules of the review are above/'
    echo
    echo "In a local review, the change is \`git diff <base>...HEAD\`; read the project's \`docs/THREAT-MODEL.md\` and \`.claude/review/$name.md\` when they exist."
  } > "$target/agents/$name.md"
  echo "installed agent $name"
done
for skill in "$kit"/skills/*/; do
  name="$(basename "$skill")"
  rm -rf "${target:?}/skills/$name" && cp -r "$skill" "$target/skills/$name"
  echo "installed skill $name"
done
echo "$version" > "$target/review-kit.version"
echo "review-kit $version installed in $target"
