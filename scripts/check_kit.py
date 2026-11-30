#!/usr/bin/env python3
"""The kit is consistent: every agent the templates run has a persona with its front matter, the actions read files that exist, and
the install script builds an agent for each persona. Text only, nothing is run."""
import pathlib
import re
import sys

root = pathlib.Path(__file__).resolve().parent.parent
problems = []
agents = {p.stem for p in (root / "agents").glob("*.md")}
for name in sorted(agents):
    text = (root / "agents" / f"{name}.md").read_text()
    front = re.match(r"^---\n(.*?)\n---\n", text, re.S)
    if not front or f"name: {name}\n" not in front[1] + "\n" or "description:" not in front[1]:
        problems.append(f"agents/{name}.md: front matter with its name and a description")
    if "rules of the review first" not in text:
        problems.append(f"agents/{name}.md: it must send the agent to the rules first")
action = (root / "action.yml").read_text()
listed = set(re.search(r"case \"\$AGENT\" in ([^)]*)\)", action)[1].split("|"))
if listed != agents:
    problems.append(f"action.yml accepts {sorted(listed)}, the personas are {sorted(agents)}")
for template in ("templates/ai-review.yml", "templates/review-decisions.yml"):
    if "{{REVIEW_KIT_SHA}}" not in (root / template).read_text():
        problems.append(f"{template}: the pin is a placeholder that the scaffolding fills")
ran = set(re.findall(r'"agent":"([a-z-]+-reviewer)"', (root / "templates/ai-review.yml").read_text()))
if ran != agents:
    problems.append(f"templates/ai-review.yml runs {sorted(ran)}, the personas are {sorted(agents)}")
for required in ("rules/review-rules.md", "decisions/check.py", "decisions/action.yml", "publish/action.yml", "skills/review-triage/SKILL.md", "templates/THREAT-MODEL.md"):
    if not (root / required).is_file():
        problems.append(f"{required} is missing")
print("\n".join(problems) or "the kit is consistent")
sys.exit(1 if problems else 0)
