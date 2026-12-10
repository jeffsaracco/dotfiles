---
name: copilot-fix
description: Fix all Copilot review findings on a PR test-first and resolve threads
---
1. Fetch ALL review threads, including outdated ones: `gh api graphql -f query='{repository(owner:"OWNER",name:"REPO"){pullRequest(number:$ARGUMENTS){reviewThreads(first:100){nodes{id isResolved isOutdated path line comments(first:5){nodes{body}}}}}}}'`
2. List each unresolved finding with file:line. If one can't be located, say so explicitly. Don't skip it silently.
3. For each finding: write a failing test, fix the code, confirm the test is green.
4. Run the full suite, commit, and push.
5. Reply to each thread with the commit SHA, then resolve it via the resolveReviewThread mutation.
6. Report the fixed, deferred and disputed findings.
