<!--
▄▀█ █▀▄ █▀█
█▀█ █▄▀ █▀▄

Why: records why every file carries a Why line and comments stay short, and how that is enforced.
-->
# 0029. Every file has a Why; comments stay 1 to 3 lines; lint enforces both

- Status: accepted 2026-11-30 (review D62; Ahmed's D67); done in the Phase 7 area commits 31b8393 to a4fa0c5, rule in 195b035

## Context
The review praised "a banner and a Why line everywhere"; 104 files had none.
Comments had grown long and some contradicted the code.

## Decision
- Every tracked file has `Why:` (or a `"_why"` key in JSON) in its first 20 lines. Exemptions are listed in `scripts/lint` with a reason each (verbatim licences, files tools rewrite).
- Comments are 1 to 3 lines of plain language; a file-top Why may run longer when needed. A comment that contradicts the file is fixed or deleted.
- `scripts/lint` fails on a missing Why and warns on a comment block over 3 lines (language-aware; Markdown and stock `/etc` text skipped). CI runs the same script.

## Consequences
- New files cannot land without saying why they exist.
- The long-comment rule is a heuristic warning; review still decides.

## Evidence
- `scripts/lint` (section "comments"), `.github/workflows/lint.yml`
- Check: `scripts/lint` ends with `lint: ok`
