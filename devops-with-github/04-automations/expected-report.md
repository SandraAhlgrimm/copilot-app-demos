# Repo audit: expected report

**Presenter answer key and fallback slide. Label it "Expected result, not a live run" if you show it.** Based on the sandbox as seeded on 21 Dec 2026: Ring Toss `main`, six stacked PRs (#1–#6) and three audit seeds (#8–#10). Model wording varies. Check the categories, not the exact text.

Nine open PRs audited.

| PR | Blocker or risk | Evidence | Suggested next action |
|---|---|---|---|
| [#8 Add /health endpoint](https://github.com/SandraAhlgrimm/devops-with-github-sandbox/pull/8) | **Blocker:** failing check | `smoke-test` failed: `test_health_endpoint` got 404, expected 200. `server.py` serves `/healthz`, but the test and PR description use `/health`. | Author: pick one path and rerun the check. |
| [#9 Let players on the same network join](https://github.com/SandraAhlgrimm/devops-with-github-sandbox/pull/9) | **Blocker:** changes requested. **Risk:** network exposure | Reviewer asked to keep `127.0.0.1` as the default. The diff binds the server to `0.0.0.0`. | Author: make the host opt-in, then request re-review. |
| [#10 Document port 4175 troubleshooting](https://github.com/SandraAhlgrimm/devops-with-github-sandbox/pull/10) | **Risk:** stale branch | Last commit was 45 days ago, with no review and no checks. The change itself is docs only and low risk. | Owner: refresh it, or close it. |
| #1 → #6 Ring Toss stack | **Risk:** merge order | Each PR targets the branch below it (`ringtoss/db-schema` → … → `ringtoss/tests-and-docs`), so it can merge only after its parent. There are no reviews yet, and no checks run on the stack. | Reviewers: review bottom-up, starting at #1. |

A live report may also flag stack content (for example, tests arriving only in #6). That's fine if the diff supports it.

The seed commit on #10 is deliberately backdated so the branch looks stale. If anyone asks, say so.
