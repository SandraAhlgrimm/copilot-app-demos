# Slide 56 · GitHub Copilot Projects

**Audience takeaway:** Start with a goal and a repository. The Project keeps independent workstreams visible together, including work that does not change code.

Everything is GitHub-only. The repository is the private sandbox **`SandraAhlgrimm/devops-with-github-sandbox`**, in place of the video's `fernflare/mona-security`. Its `main` branch holds the Ring Toss starter: `README.md` and a placeholder `server.py` (Python standard library only). Leave the sandbox's other branches and its stacked PRs alone; they belong to the slide 57 demo.

## Preflight

- Check that **Projects** appears in the app (public preview) and that the app's account can open the sandbox.
- For the extension, check whether this Project can start **cloud** sessions for the sandbox under your account and policies. If not, use a local checkout of the sandbox (see Fallbacks).
- Nothing in the onboarding writes to GitHub. The extension's prompt forbids pushes, PRs, and issues.

## Replay the promo · 30–45 seconds

| Beat | Action and audience cue |
|---|---|
| 0:00–0:08 | Click **+** beside **Projects**, not **Sessions**. |
| 0:08–0:18 | If the onboarding wizard appears, choose **Fix or build something**. |
| 0:18–0:30 | Choose `SandraAhlgrimm/devops-with-github-sandbox` and click **Start coding**. In the current **New project** form, the equivalent is selecting the repo and clicking **Add repositories**. Use whichever UI you actually see. |
| 0:30–0:45 | Show "Repository access is ready. What would you like to work on?" if it appears; otherwise show the selected repo on **New project**. Stop here for the video-faithful replay. If your version only creates the Project once a prompt is sent, the configured form is the closest match, and the prompt belongs to the extension below. |

The video records no prompt, delegated sessions, PR, or output.

## Beyond the video · two independent children (3–4 minutes)

**Not in the video.** This shows what a Project does next. Paste in the **Project** conversation, not a repository session:

```text
Coordinate a quick readiness pass on the Ring Toss starter in SandraAhlgrimm/devops-with-github-sandbox, main branch. Start exactly two separate child sessions and name them "Server smoke tests" and "First-run guide". Start both without waiting for either result.

Server smoke tests: Add a test_server.py next to server.py that uses only the Python standard library (unittest, urllib, threading). Start the existing Handler on 127.0.0.1 with port 0 in the test, check that GET / returns 200 with "Ring Toss" in the body, and that an unknown path returns 404. Don't change server.py. Run python -m unittest -v and show the result. Leave the change in the child session.

First-run guide: Don't edit the repository. Read README.md and server.py, then return a short brief in your own session: how to run the starter, what a first visitor sees, two gaps a new contributor will hit (with file references), and one open question.

Keep the two results separate in Overview. Do not push, open pull requests, create issues, schedule automations, or deploy. Report what is blocked rather than claiming success.
```

1. **0:00–0:50:** Send the prompt. Switch to **Overview** and show two named children under **Working** (a fast one may already show **Done**). Open each to show it has its own context.
2. **0:50–2:00:** In "Server smoke tests", show its branch, the new `test_server.py`, and `Ran 2 tests … OK`. `server.py` is unchanged.
3. **2:00–3:30:** Open "First-run guide" in its child conversation or the Project inbox: non-coding work tracked next to the code. Expect references to `README.md` and `server.py` (for example the hard-coded port 4175 and the single `/` route). Return to **Overview** to show both. Optionally steer the coding child with `Also check the Content-Type header.` while the brief keeps running.

## Fallbacks

- **Cloud sessions not allowed:** clone the sandbox locally, add the clone to the app, and change the prompt's first paragraph to `Start two independent local child sessions named "Server smoke tests" and "First-run guide" against my local checkout of the sandbox's main branch.` Call it **local** on stage, not cloud. Python 3.11+ is needed for the test.
- **Sandbox unavailable:** use this folder's local starter with `SandraAhlgrimm/copilot-app-demos` as the Project's repository and `sandraahlgrimm-app-fusion-projects-demos` as the base branch. It's a dependency-free Node.js CLI that summarizes fictional checkout events (`node activity.mjs`, `node --test`), plus customer comments in [feedback.md](feedback.md). Paste in the Project conversation:

  ```text
  Start two independent local child sessions named "Activity date filter" and "Checkout feedback brief", based on the sandraahlgrimm-app-fusion-projects-demos branch. Start both without waiting for either result.

  Activity date filter: In devops-with-github/03-projects only, implement an optional --since=YYYY-MM-DD argument for activity.mjs. Include events on the UTC cutoff date. Reject invalid dates and duplicate or unexpected arguments with a short error and a nonzero exit code. Keep the existing no-argument text output unchanged. Add focused node --test cases and leave changes in the child session.

  Checkout feedback brief: Read only devops-with-github/03-projects/feedback.md. Return a short launch brief in your own session: the top two themes with supporting entry IDs, one recommended action, and one unanswered question. Do not edit the repository or look up external data.

  Keep the two results separate in Overview. Do not commit, push, create issues or PRs, schedule automations, or deploy. Report what is blocked rather than claiming success.
  ```

  Expected: with no filter, 5 events (3 successful, 2 failed). `node activity.mjs --since=2026-12-19` reports 3 (2 successful, 1 failed), and `2026-02-30` is rejected. The brief should surface discoverability and reporting-time themes, citing entry IDs.

## Reset

- Archive the Project and its child sessions in the app. Nothing was pushed, so the sandbox is unchanged.
- For the local starter, run `pwsh ./devops-with-github/03-projects/reset.ps1` from the repository root. It checks the 5-event baseline, runs the tests, and fails if `--since` is already implemented. `-Restore` discards local edits in this folder only, and refuses if the starter isn't committed.

Sources: [Working with Projects](https://docs.github.com/en/copilot/how-tos/github-copilot-app/working-with-projects), [App sessions](https://docs.github.com/en/copilot/how-tos/github-copilot-app/agent-sessions), [About cloud sandboxes](https://docs.github.com/en/copilot/concepts/security-governance-and-network-settings/about-cloud-sandboxes).
