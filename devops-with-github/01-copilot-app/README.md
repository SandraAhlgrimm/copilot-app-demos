# Slide 38 · GitHub Copilot app: separate sessions, separate spaces

> "Each session has its own space: branch, files, conversation, and task state. Work stays separated, even when you have more than one thing in motion."

**Audience takeaway:** Three unrelated tasks (a bug fix, a feature, and a non-coding doc) run at the same time in three sessions. Each session gets its own worktree, branch, diff, and conversation, and none of them changes another's files.

| Part | What it shows | Needs | Time |
|---|---|---|---|
| **A. Three sessions side by side** (main demo) | Slide 38's claim, live, using the [`shelter-api`](shelter-api) starter | Local only: the app, Node.js 22+, a worktree based on `sandraahlgrimm-app-fusion-projects-demos` | 6–7 min |
| **B. Maintenance triage in one session** (GitHub-native version of the video's flow) | One session reads local maintenance records and drafts a GitHub parent issue with two sub-issues | Local only. Creating the issues is an optional presenter step | 3 min |

Everything is GitHub-only, and nothing remote is needed. The recorded video used an organization's security campaign and Azure Boards; this folder deliberately doesn't. See [About the recording](#about-the-recording).

## Part A · Three sessions side by side

### Sample: Tailspin Shelter adoption API

A dependency-free Node.js API (`GET /pets`, `GET /pets/:id/fee`) with 7 passing tests and three task cards. Each card touches **different files**, so all three can run at once without conflicts:

| Session | Task card | Kind | Files it may change |
|---|---|---|---|
| A · `Fix senior discount` | [TS-12](shelter-api/tasks/TS-12-senior-discount-bug.md): pets get the senior discount on 1 January instead of on their birthday | Bug fix | `src/fees.js`, `test/fees.test.js` |
| B · `Species filter` | [TS-15](shelter-api/tasks/TS-15-species-filter.md): `GET /pets?species=dog` | Feature | `src/pets.js`, `src/server.js`, `test/pets.test.js`, `test/server.test.js` |
| C · `Adopter FAQ` | [TS-18](shelter-api/tasks/TS-18-adopter-faq.md): a printable FAQ for volunteers | Docs (no code) | `docs/adopter-faq.md` (new) |

The bug is real. `GET /pets/p-102/fee` returns `45` on 2026-12-21, but Juniper doesn't turn 8 until 2026-12-30, so she should pay `90`. The live endpoint uses today's date, so the browser check only shows the bug in the days just before a pet's birthday. The task card and tests use fixed dates and work on any day. To show the bug live on another date, change `p-102`'s `born` in `data/pets.json` to a date eight years ago minus a few days, and update the card to match, on your own branch.

### Setup · 10 minutes, the day before

1. **Base branch.** A new worktree only contains committed files. The starter is on `sandraahlgrimm-app-fusion-projects-demos` in `SandraAhlgrimm/copilot-app-demos`. Use that as the base branch for every session (fetch it first if your local checkout doesn't have it).
2. In the app, connect this repository (**Sessions → + → Start session in → Add GitHub repository** or **Open local folder**).
3. Run `pwsh ./devops-with-github/01-copilot-app/reset.ps1` from the repository root. It should end with `Starter is clean: TS-12 bug present, no species filter, no FAQ.`
4. Set tool permissions so all three sessions can run tests without a prompt for every `npm test`. Use your normal allow setting and keep manual approval for anything that leaves the machine. The prompts below forbid commits, pushes, and PRs.
5. Optional: start the API in a terminal (`cd devops-with-github/01-copilot-app/shelter-api; npm start`) and open `http://localhost:3000/pets/p-102/fee` to show the bug before you begin.

### Starting each session

For each session: **Sessions → +**, then under **Start session in** pick this repository. Set **Environment → This computer**, **Workspace → New worktree**, and the **base branch** to `sandraahlgrimm-app-fusion-projects-demos`. Pick **Autopilot** so it runs without waiting on you, plus any model and effort. Paste the prompt.

Session A · `Fix senior discount`:

```text
Fix the bug described in devops-with-github/01-copilot-app/shelter-api/tasks/TS-12-senior-discount-bug.md. Work only inside devops-with-github/01-copilot-app/shelter-api and change only the files the task card allows. Add the regression tests it asks for, then run npm test in that folder and show me the result. Finish by printing the output of git branch --show-current and git status --short. Do not commit, push, or open a pull request.
```

Session B · `Species filter`:

```text
Implement the feature in devops-with-github/01-copilot-app/shelter-api/tasks/TS-15-species-filter.md. Work only inside devops-with-github/01-copilot-app/shelter-api and change only the files the task card allows. Add tests for every acceptance criterion, run npm test in that folder, and show me the result. Finish by printing the output of git branch --show-current and git status --short. Do not commit, push, or open a pull request.
```

Session C · `Adopter FAQ`:

```text
Write the adopter FAQ described in devops-with-github/01-copilot-app/shelter-api/tasks/TS-18-adopter-faq.md. Read the code for the facts but do not change any code; the only file you may create is docs/adopter-faq.md inside that folder. Finish by printing the output of git branch --show-current and git status --short. Do not commit, push, or open a pull request.
```

If the app offers to rename a session, use the names above. They make the sidebar easy to read.

### Live run · 6–7 minutes

| Time | Do | Audience should see |
|---|---|---|
| 0:00–0:45 | Show slide 38's quote. Optionally show the bug in the browser: `p-102` fee is `45`. | The problem in one number. |
| 0:45–2:00 | Start sessions A, B, and C back to back, as above. Don't wait for one to finish before starting the next. | Three sessions appear in the sidebar under the same repository, all working at once. |
| 2:00–3:00 | Click between the three sessions while they run. | Each has its **own conversation** and plan. A talks about birthdays, B about query strings, C about fees and wording. None mentions the others. |
| 3:00–4:30 | Open the changes or diff view in each session. | **Separate files:** A changes only `fees.js` and its test, B changes `pets.js`, `server.js`, and their tests, and C adds only `docs/adopter-faq.md`. |
| 4:30–5:30 | Scroll to the end of each session. | **Separate branch and worktree:** each session prints a different `git branch --show-current` and only its own files in `git status`. A and B each show `npm test` passing in their own worktree. |
| 5:30–6:30 | Steer one session mid-flight, for example in B: `Also return the count of matching pets in an X-Total-Count response header, with a test.` | **Separate task state:** only B picks up the new requirement. A and C carry on with their own work. |
| 6:30–7:00 | Close: "Three things in motion, nothing tangled." | The sidebar shows three finished sessions, each ready for its own review or PR. |

Expected results, for checking quickly on stage:

- **A:** `adoptionFee({species:'cat', born:'2018-12-30'}, '2026-12-21')` → `90`; on `'2026-12-30'` → `45`. A leap-day birthday test is added.
- **B:** `/pets?species=dog` → `p-104, p-101, p-106`; `?species=Cat` → `p-102`; `?species=iguana` → `400`.
- **C:** `docs/adopter-faq.md` lists $150 / $90 / $45 and the 50% senior discount, plus a "Questions we can't answer yet" section.

### Fallbacks

- **A worktree doesn't contain `shelter-api`:** the base branch is wrong. Pick `sandraahlgrimm-app-fusion-projects-demos`. Don't run two sessions in the same checkout and call it isolation.
- **A session is slow:** keep talking over the other two; isolation is the point, not speed. If one stalls, open its conversation, stop it, and show that the other two weren't affected.
- **An agent strays outside its files:** call it out as a teaching moment. It changed only its own worktree, so the other sessions are untouched. Reply: `Revert any change outside the files TS-xx allows.`
- **No time for live runs:** pre-run all three sessions before the talk and walk through the finished sessions in the sidebar using the same table.

### Reset

1. In the app, archive the three demo sessions. Archiving removes their worktrees (history is kept).
2. Delete their branches if you don't want them. Get the names from `git worktree list` or the sessions' final output before archiving.
3. Run `pwsh ./devops-with-github/01-copilot-app/reset.ps1`. It lists leftover worktrees, runs the tests, and fails if the starter isn't in its clean state. Add `-Restore` to discard local edits under `devops-with-github/01-copilot-app` only (requires the starter to be committed; it refuses otherwise rather than deleting files).

---

## Part B · Maintenance triage in one session

This follows the shape of the video, using GitHub only. One **Interactive** session in its own worktree reads records, then organizes the follow-up work as a parent item with two linked children. There are no code changes. The input is [maintenance-log.md](shelter-api/maintenance-log.md): three benign, fictional upkeep notes, two of them open.

| In the video | Here |
|---|---|
| Look up a security campaign and its two alerts | Read the maintenance log and its two open records |
| Create a Feature linked to the campaign, under an Epic | Draft a parent issue linked to the log |
| Create two child User Stories, each linked to its alert | Draft two sub-issues, each citing its record |

### Live run · 3 minutes

1. **0:00–0:30:** **Sessions → +** → this repository → **This computer** → **New worktree** (base `sandraahlgrimm-app-fusion-projects-demos`) → **Interactive**. Name it `Maintenance triage`. Point at the worktree banner and empty conversation: this session's own space.
2. **0:30–1:15:** Paste:

   ```text
   Read devops-with-github/01-copilot-app/shelter-api/maintenance-log.md. Which records are still open? For each one, list its ID, the files it mentions, and the suggested follow-up. Don't change anything.
   ```

   Expected: MR-7 and MR-9 are open, and MR-11 is closed.

3. **1:15–2:30:** Paste:

   ```text
   Draft GitHub issues for the open records, but don't create them. Write one parent issue titled "Shelter API upkeep, December" that summarizes the work and references the maintenance log. Then write one sub-issue per open record, with a title, a body that cites its record ID and files, and acceptance criteria. Show them as Markdown, with the parent first and each sub-issue marked as a child of it. Don't change any files or contact GitHub.
   ```

4. **2:30–3:00:** Scroll through the draft. Point out the parent → two children structure, each child citing its own record, and that nothing outside this session changed. Close: "Its own space: branch, files, conversation, and task state."

### Optional presenter step: create the issues

Only on a repository you own, with tool approval set to **Ask**. This writes to GitHub.

```text
Create the parent issue and the two sub-issues from your draft in <owner>/<repo>, and add both as sub-issues of the parent. Don't create anything else. Finish with the three issue URLs.
```

Open the parent on GitHub and show the **Sub-issues** list. To reset, close the three issues as **not planned**.

### Fallback

If the session is slow, show [the expected structure](rehearsal.md) and walk through it.

---

## About the recording

The product video shows a single Interactive session in a worktree. It looks up an organization's security campaign with two code scanning alerts, then uses an Azure DevOps MCP server to create a Feature under an existing Epic, plus two linked User Stories. Those depend on private organization data and Azure DevOps, so this folder recreates the shape with GitHub only. The two prompts the video recorded were:

> Are there any security campaigns that include this repo?

> For security campaign 14, create an Azure Boards feature (add a link to the security campaign on the feature). Make AB#10 the parent of that feature. Create child user stories for each of the code scanning alerts in the security campaign. Each user story should have a link to the specific alert and a link to the security campaign.

Sources: [App sessions](https://docs.github.com/en/copilot/how-tos/github-copilot-app/agent-sessions), [Sub-issues](https://docs.github.com/en/issues/tracking-your-work-with-issues/using-issues/adding-sub-issues).
