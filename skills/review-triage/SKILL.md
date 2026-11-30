---
name: review-triage
description: Triage the findings of the review agents and of CodeQL/SonarQube on a pull request (blocking / to fix / nit; two rounds; only an unfixed blocking finding reaches the maintainer). Use whenever review reports, code-scanning alerts or Sonar issues come back on a PR, before presenting it, so as to keep control without chasing the agents.
---

# Review triage

The review agents advise; the author decides. Their rules (`rules/review-rules.md` of review-kit) make them report at most five findings at three levels, each blocking one with a scenario they tried to refute. This protocol is the author's side. Decided by the maintainer on 2026-11-05, revised on 2026-11-30 after a pull request that took eleven rounds: **the goal is a change that is good and safe, not a report that is empty.**

## The levels

| Level | Answer | Who decides |
|---|---|---|
| **blocking** | Fix it. If you would not, it is the maintainer's: say it in the chat, in plain words, and consign their answer | The maintainer, for an unfixed one |
| **to fix** | Fix it when it is right and cheap; else decline it in one line | You |
| **nit** | Take it if it costs nothing; else ignore it (no entry needed) | You |

A CodeQL security alert is blocking; a failing CodeQL check is never declined by the author alone. A SonarQube quality gate in failure is fixed.

**Check every finding in the code before you act on it.** An agent can be wrong, or right about something that does not matter: rate it yourself. If an agent rates as blocking something with no realistic scenario in the threat model, it is **to fix** or nothing: write why in one line. Never move down a finding that is truly blocking to avoid asking.

## Rounds: two, then stop

1. **Round 1** reviews the whole change. Fix the blocking findings and the cheap ones to fix; write one line for the rest.
2. **Round 2** reviews what changed since round 1 (the workflow gives the agents that diff). Fix what is blocking in it.
3. **Then stop.** Do not run a third round to get a clean report. A blocking finding that remains goes to the maintainer in the chat. A small fix after round 2 (a word, a test, a line) does not need another round; a change of behaviour does, and then it is round 2 again on that change only.
4. **What a review adds is the next pull request**, never one more mechanism in this one: a finding that asks for a new capability (a new check, a new source, a new rule) is deferred with its reason.
5. If the agents keep finding new holes in the same place round after round, the approach is wrong, not the last fix: stop, step back, and tell the maintainer what the approach cannot guarantee.

## The register

One entry per finding that is not a nit, in `docs/review-decisions/<pr>.md`: `## R-<pr>-<n> | <agent> | <blocking|to-fix> | <fixed|declined|deferred>`, then `Finding`, `Where`, `Reason`, and `Approved` (a link to a comment of the maintainer on the pull request) for a blocking one that is not fixed. The `review-decisions` job checks it. The agents read the register and do not raise again what it answers.

## What the maintainer sees

Only the blocking findings that are not fixed, in a short table in the chat: **the problem in one sentence, what it changes for them, what you propose and why, what fixing it would cost.** No identifiers without their meaning, no text for them to post: when they answer in the chat, you write the comment on the pull request (quoting their answer) and link it in the entry. Everything else is in the pull request's Review section, for the record.

Present the pull request when the checks are green on its head, the agents reviewed it (round 1, and round 2 when there were fixes), and every blocking finding is fixed or answered by the maintainer.
