# review-kit

The review agents of the MafLabs projects: **six agents** (tests, quality, security, architecture, spec, simplicity) that review a pull request and
each keep one advisory comment on it, **one set of rules** that binds them, and **the register** in which the author answers their
findings. One place, versioned: a project pins a commit of the kit, Dependabot proposes the next version, and every report says which
version of the kit wrote it, so that the quality of the reviews can be followed from one version to the next.

## Why the rules

Review agents are made to find something, and they always do. Left alone, they rate form as major, imagine attacks that the product's
threat model does not contain, and find a new hole each time the last one is closed: a pull request can go through ten rounds for
nothing. The rules (`rules/review-rules.md`) follow Google's standard of code review (a change is good when it improves the code, not
when it is perfect) and what teams that run review agents learned (precision over volume, severity tiers, evidence, a sceptic pass):

- **three levels**: *blocking* only with a realistic scenario, on the real target, that the agent tried to refute against the existing
  controls and the project's threat model; *to fix*; *nit*. **Form is never more than a nit.**
- **at most five findings** per report, three nits; "nothing blocking" is an expected answer;
- **two rounds**: the second reviews what changed since the first; what a review adds is the next pull request;
- the agents read the **register of decisions** and do not raise again what it answers.

## What is here

| Path | What |
|---|---|
| `rules/review-rules.md` | The rules: levels, proof, size, rounds, register, output |
| `agents/*.md` | The six personas: what each looks at |
| `action.yml` | The action that runs one agent on a pull request, in a job with no write permission: it prepares the diff with no model, refuses a link that leaves the checkout, gives the model read-only tools on the repository and no shell, and keeps its final message as the report |
| `publish/` | The action that publishes a report, in a job with no model: it refuses a report that looks like it carries a secret, and only edits the Actions bot's own comment |
| `decisions/` | The action and the checker of the register: a blocking finding that is not fixed must cite the maintainer's comment |
| `skills/` | `review-triage` (the author's side: two rounds, only an unfixed blocking finding reaches the maintainer) and `review-change` (a local review) |
| `templates/` | What a project holds: the two workflows that call the kit, its threat model, the README of its register |
| `scripts/install-local.sh` | Installs the agents and the skills for Claude Code on a machine (`~/.claude`), built from the same rules |

## Using it in a project

1. Copy `templates/ai-review.yml` and `templates/review-decisions.yml` to `.github/workflows/`, and pin the kit: replace
   `{{REVIEW_KIT_SHA}}` with the commit of a release and `{{REVIEW_KIT_VERSION}}` with its tag. Dependabot (`github-actions`) then
   proposes the next version.
2. Write `docs/THREAT-MODEL.md` from `templates/THREAT-MODEL.md`: one page, the maintainer's. It decides what is blocking.
3. Optionally, `.claude/review/<agent>.md`: what matters in this project for one agent (its safety model, its conventions). The rules of
   the kit win over it.
4. The register: `docs/review-decisions/README.md` from `templates/review-decisions-README.md`, and `.github/review-approvers` (the
   GitHub logins whose comment approves a blocking finding that is not fixed).
5. The secret `CLAUDE_CODE_OAUTH_TOKEN` (from `claude setup-token`, the subscription); without it the review is skipped.
6. Put the two workflows, `.claude/`, `docs/THREAT-MODEL.md`, the register's README and `.github/review-approvers` in the files that only
   the maintainer merges (`CODEOWNERS`): they decide what the review checks.
7. On the machine where the assistant works: `scripts/install-local.sh`, and remove the project's own `.claude/agents/*-reviewer.md`
   (a project's agent overrides the user's).

## Versions

A version is a tag of `main` (semantic-release, from the Conventional Commits): `feat` for a change of what the agents report, `fix` for a
correction, a breaking change when a project must change what it holds. Only the maintainer merges into `main`: what runs here receives
each project's Claude token during its reviews. Every report says `review-kit <commit>`; the registers of the projects record what was
done with each finding, which is the measure of a version: how many findings, how many led to a fix.
