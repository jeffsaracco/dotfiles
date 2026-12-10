@RTK.md
@ENGINEERING.md


## Tests
- Tests must exercise behavior that changes over time or repeats, not only the initial state. Examples: move the player and assert the follower moved; trigger reset twice; disconnect mid-handshake.
- After writing a test, break the code on purpose and confirm the test fails. In GDScript, an unset parameter reads back as null, so an unset value does not count as breaking the code.
- New Godot test suites must free every node and object they create. Check for ObjectDB leak warnings before calling the work done.


## Pre-PR self-review checklist (do this before `gh pr create`)
- Frame-rate dependence: scale effects by delta.
- Sounds or effects that can fire after their owning event ends, such as a creak playing after the collapse.
- Hardcoded ports: use port 0 or a configurable port in tests.
- State leaks when a client disconnects mid-handshake.
- Wire compatibility with the previous released client version.
- Division by zero and empty collections.
- Symmetry or other invariants stated in the issue brief.

## Issues, versions and links
- Before posting commands or notes that include a version number, run `git fetch` and read the current version on origin/main.
- When a comment references follow-up issues, create those issues first and use their real numbers. Never post placeholder links.
- When the work for a ticket is done, push and open the PR without waiting to be asked, unless the user said to hold.
- Merge using this repo's merge style. Check `gh pr list --state merged` or the repo settings if unsure, and don't change the style on your own.

## Environment gotchas
- Godot screenshot or render recipes cannot run with --headless because they hang. Use a windowed run, or skip rendering and say so.
- Counterparts memory: only call session_end or save notes when asked. After /clear the server is still bound to the old session, so run /counterparts:doctor instead of retrying.
- Commands that need sudo cannot prompt for a password via the `!` prefix. Hand the exact command to the user.
