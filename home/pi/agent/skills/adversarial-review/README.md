# adversarial-review

Independent reviewers challenge the approach and its implementation. The host verifies their candidates instead of adopting comments by majority vote. Use it for non-trivial plans, refactors, design pivots and coordinated changes, not every trivial edit.

- PR diffs and committed branch comparisons (`merge-base..HEAD`) use the GPT, Claude, Gemini, and MAI defaults in `SKILL.md` with maximum supported reasoning/context controls.
- Pre-code plans, designs, and local/unstaged diffs use two distinct non-host lineages.
- First-pass packets omit earlier review conclusions, strip author/host defensive rationale, and keep author scope or verification claims separate from binding requirements. Reviewers must return an evidence-backed `Ledger:` covering host assumptions, the five required seam traces, and diff code comments; untested seams get one isolated follow-up, and verified minor defects (dead branches, duplicate helpers, drifted stand-ins, fragile comments) stay in `Findings`. Reports account for every candidate and surface unresolved scope deferrals as open questions.
- Before accepting results, the host rechecks project context for drift and reports whether the work fits the project.
- Overlap with a pinned sibling PR remains coordination context when the reviewed PR needs no code, body, or scope change. Real duplication, unsafe blockers, or seams and other conflicts requiring a change in the reviewed PR become findings.
- The host checks the report in three quick passes. Each pass reads the previous revision and checks findings, severity, and proposed fixes against the reviewed code and contracts.
- On a standalone PR, the host previews the verdict, body, inline comments, and thread replies before asking whether to post. A clean review can recommend **Approve**. An edit, a new commit, a new base branch, or a changed diff needs a new decision. Plans, workflow sub-steps, and requests not to post never prompt.
- Verified recurring defects can reopen the premise within a bounded follow-up budget. A clean result is valid. Another bot comment is not a mandate to edit.

The skill consumes caller-provided diffs and source access. Large diffs can be saved as session artifacts with ordinary Git/gh commands. It does **not** ship a Git workspace manager, patch parser, archive extractor or cleanup utility. Installing it does not migrate a caller's independent review infrastructure.

## Install and use

```sh
apm install -g github/agent-config --skill adversarial-review
# Or:
gh skill install github/agent-config adversarial-review --scope user
```

Example: "Give this PR an adversarial review. Challenge whether the new cache belongs here, then check correctness. Review only. Don't edit or post comments."

The optional Ponytail lens supplements post-edit reviews without replacing a required reviewer. Its exact opt-in and pinned-content requirements live in [`references/ponytail.md`](references/ponytail.md). The manual pinned install command is in `SKILL.md`. An unpinned or project-scope copy is never used.

## Maintainer map

- [`SKILL.md`](SKILL.md): host orchestration, model selection, triage and boundaries.
- [`references/prompts.md`](references/prompts.md): one reviewer prompt.
- [`references/catches.md`](references/catches.md): optional work-type questions.
- [`references/posting.md`](references/posting.md): draft format, confirmation, and GitHub submission.
- [`references/ponytail.md`](references/ponytail.md): optional companion protocol.
- [`TEST.md`](TEST.md): behavioral scenarios, not a blind quality benchmark.

Changes to wording or passing these scenarios do not establish better bug-finding quality. Compare fixed inputs under the same evaluation protocol before making precision or recall claims.
