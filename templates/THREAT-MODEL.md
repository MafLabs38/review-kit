# Threat model

> Read by the review agents of review-kit (their rules: `rules/review-rules.md`): a finding is blocking only when an attacker named here can reach an asset named here, past the barriers listed here. Keep it to one page; the maintainer decides what is in it.

## What is protected

- {{ASSETS: the real secrets, the data, the systems this product can reach, in the order that matters}}

## Who may attack, and how

- {{ATTACKERS: for example someone on the network who is not signed in, the content of a repository or a pull request that a bot or a stranger wrote, an agent steered by prompt injection}}

## Out of scope

- {{OUT_OF_SCOPE: for example a test bed and its fake secrets, an attacker who already holds the host, the maintainer's own machine}}

## Barriers that already hold

- {{BARRIERS: the controls a finding must get past to be blocking, with where they live (a permission not granted, a rule of the forge, a check of the code, a reverse proxy with sign-in)}}
