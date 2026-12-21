# Slide 45 · Copilot Fusion

**Audience takeaway:** Choose an effort level rather than hand-selecting a model for each step. Fusion decides the models and workflow for each turn. In the video, the theme feature was built first, then **Copilot Fusion → High** handled the turn that prepared the change for review.

| Path | Where | Needs | Time |
|---|---|---|---|
| **Main** | [Acme Bank dashboard](src) in this folder (React/TypeScript, light only) | Node.js 22.12+, a worktree based on `sandraahlgrimm-app-fusion-projects-demos` | 4–5 min, pre-stage the long turn |
| Ring Toss option | `SandraAhlgrimm/devops-with-github-sandbox`, base branch `ringtoss/tests-and-docs` | Sandbox access, Node.js 22.12+, Python 3.11+ | 4–5 min |

Everything is GitHub-only and runs locally. Opening a PR is an optional presenter step.

## Preflight

- In the model picker, check that **Copilot Fusion → High** is available. The [Fusion docs](https://docs.github.com/en/copilot/concepts/models/copilot-fusion) describe Standard, High, and Max. High can use one pass or add review, depending on the turn. Account and policy can affect availability.
- Run `pwsh ./devops-with-github/02-fusion/reset.ps1` from the repository root. It runs `npm ci`, lint, tests, and build, and fails if theme code is already present.
- Read [the story](story-40.md). It's the same story the video used (User Story #40, "Add a dark mode toggle to the site"), as a local file.

## Live run · 4–5 minutes

1. **0:00–0:45:** In a terminal, `cd devops-with-github/02-fusion; npm run dev`, and open the printed URL in the browser pane. Show that it's light only. Open `story-40.md` and point out the three choices, keyboard access, persistence, and no flash on load.
2. **0:45–2:15:** **Sessions → +** → this repository → **This computer** → **New worktree** (base `sandraahlgrimm-app-fusion-projects-demos`) → **Interactive**. Use any model for this first turn. Paste:

   ```text
   Implement the theme preferences in devops-with-github/02-fusion/story-40.md in the adjacent React dashboard. Run npm ci first, then lint, tests, and build in that folder. Work locally; do not commit, push, create a PR, or update any remote system.
   ```

   This turn can take several minutes. For a talk, run it beforehand in a separate session and switch to it. Show the new control, the themed chart and table, the diff, and the passing checks. To see it in the browser, run `npm run dev` in the session's worktree. Pick Dark with the keyboard, reload, pick System, then change the emulated color scheme in the browser's developer tools. The page and chart should follow.

3. **2:15–3:00:** Open the model picker and select **Copilot Fusion → High**. Paste the Fusion turn:

   ```text
   Prepare the theme-toggle changes for review. Check keyboard interaction, persistence, the first paint, OS preference changes, and contrast in both themes against story-40.md. Fix defects you can verify, run the applicable checks, and draft the PR title and description here. Do not commit, push, open a PR, or update any remote system.
   ```

4. **3:00–4:30:** After the response, show the model timeline or hover the effort label to see which models handled the turn. In the recording, GPT-6.1 Sol was the main model, GPT-6 Luna reviewed, and Claude Opus 5.5 fixed. That was one run, not a routing guarantee, so say what this run actually used. Show any fixes from the review pass and the drafted PR description.

### Optional presenter step: open the PR

The video ended with a PR linked to the story. Do this only in a repository you're allowed to push to, with tool approval set to **Ask**. In this repository the session branch would be opened against `sandraahlgrimm-app-fusion-projects-demos`; agree that with the repository owner first. With **Copilot Fusion → High** selected:

```text
Create a PR for these changes using the title and description you drafted.
```

To reset, close the PR without merging and delete its branch.

## Ring Toss option

Use the sandbox's Ring Toss game instead of the Acme dashboard. The React client is only on the `ringtoss/tests-and-docs` branch (the top of the stacked PR demo), not on `main`.

1. **Sessions → +** → `SandraAhlgrimm/devops-with-github-sandbox` → **This computer** → **New worktree** → base branch `ringtoss/tests-and-docs` → **Interactive**. Leave the stack branches themselves alone.
2. Paste the brief from [Ring Toss dark mode brief](ring-toss-brief.md), prefixed with `Implement this brief. Work locally; do not commit, push, create a PR, or update any remote system.`
3. Select **Copilot Fusion → High** and paste the Fusion turn above, with `story-40.md` replaced by `the brief`.
4. To see it, follow `RING_TOSS.md` in the worktree to start the API and the Vite client.

## Fallbacks

- **Fusion High unavailable, or it used one pass:** say so and show the recording's model timeline. Don't simulate extra model passes.
- **First turn too slow on stage:** switch to the session you prepared beforehand.
- **A worktree doesn't contain `02-fusion`:** the base branch is wrong. Pick `sandraahlgrimm-app-fusion-projects-demos`.

## Reset

- Archive the demo sessions.
- Run `pwsh ./devops-with-github/02-fusion/reset.ps1`. `-Restore` discards local edits in this folder only, and refuses if the starter isn't committed.
- Clear the site data for the dev server's origin in the browser (or use a fresh profile) to see the default System behavior again.

## About the recording

The video read the story from Azure Boards and linked the PR back to it with this follow-up: `Create a PR for these changes and link the PR to User Story #40`. This folder uses the same story as a local file, so no Azure DevOps setup is needed.
