---
name: review-change
description: Run the six review agents (tests, quality, security, architecture, spec, simplicity) on the current branch before opening or updating a PR, then triage their findings with review-triage.
---

# Review a change before its PR

1. Base: `develop` (or the given base). Make sure the branch is committed and the test suite is green.
2. Launch the agents, **two at a time** (a small machine), each with the base and the branch name: `test-reviewer`, `quality-reviewer`, `security-reviewer`, `architecture-reviewer`, `spec-reviewer`, `simplicity-reviewer`. They are installed at the user level by review-kit (`scripts/install-local.sh`) and follow its rules (three levels, at most five findings, a scenario for anything blocking); each also reads the project's `docs/THREAT-MODEL.md` and `.claude/review/<name>.md`. If the agents are not registered in the session, run `install-local.sh` of review-kit first.
3. **Triage** with the `review-triage` protocol: fix what is blocking, decide the rest yourself, two rounds at most, and bring to the maintainer only a blocking finding you would not fix.
4. Add a **Review** section to the PR description, with the entries of `docs/review-decisions/<pr>.md` for what is not a nit.

The same agents run in CI (`.github/workflows/ai-review.yml`, which pins a commit of review-kit) as advisory PR comments; this skill is the local version.
