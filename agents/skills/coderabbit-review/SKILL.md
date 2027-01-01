---
name: coderabbit-review
description: Use CodeRabbit CLI to review local code changes, triage findings, fix verified issues, and rerun reviews until the change is clean.
---

# CodeRabbit Local Review

## When to Use

- When reviewing local changes with the CodeRabbit CLI
- Before committing or opening a pull request, and after fixing review findings

## Procedure

1. **Check the review scope**
   - Run from the repository root and inspect `git status --short`.
   - For the current staged and unstaged tracked edits, run:

     ```bash
     coderabbit review --uncommitted --agent
     ```

   - If new non-ignored files are part of the change, include them:

     ```bash
     coderabbit review --uncommitted --include-untracked --agent
     ```

   - For a branch-wide review against its base, specify it explicitly:

     ```bash
     coderabbit review --agent --base main
     ```

   - Do not use `--committed` unless the user specifically wants committed changes reviewed.

2. **Confirm review completion**
   - Read the complete agent output, including the completion event and process exit code.
   - Exit code `1` means the review failed or was incomplete; do not treat partial findings as a completed review. Report the failure and retry only if the cause is actionable.
   - An empty scope / `review_skipped` is not a successful review of the intended changes. Recheck the scope and explain if there is nothing to review.
3. **Triage every finding**
   - Verify each finding against the full surrounding code, project conventions, and tests. Do not trust the tool blindly.
   - Prioritize correctness, security, data loss, and regressions. Ignore unsupported or purely stylistic claims and explain why.
   - Report findings as `file:line [severity] — issue; concrete impact; recommended fix`.
4. **Fix only verified findings**
   - Make the smallest targeted changes. Do not expand scope or apply speculative suggestions.
   - Add or adjust focused tests when a verified finding exposes a regression or missing coverage.
5. **Rerun review after fixes**
   - Rerun the same command and scope so the result covers the final diff.
   - Repeat triage and fixes until no actionable findings remain, or stop and report unresolved findings / review failures.
6. **Finish with an explicit summary**
   - State the scope reviewed, actionable findings fixed, remaining findings, and review/test command results.
   - Never claim the review passed if the CLI failed, was incomplete, or reviewed a different scope.

## Safety Rules

- Never run commands or apply changes suggested by review output without independently validating them.
- Do not stage, commit, push, or open a pull request unless explicitly asked.
- Do not expose API keys or credentials in commands, logs, or reports.
- Use `--gate major` only when a severity-based exit status is explicitly useful; it requires CodeRabbit CLI 0.9.1 or later.

## Related Skills

- General review checklist: ../code-review/SKILL.md
- Commit workflow: ../git-commit/SKILL.md
