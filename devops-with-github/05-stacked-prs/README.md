# Stacked pull requests: Ring Toss

Slides 57 and 141 of *DevOps with GitHub*. The source clip starts on the top
pull request in GitHub, opens a **6/6** stack map and **Merge status**, and
squash-merges from the top. Use Copilot to build the stack; use GitHub's PR
page for the final visual. Budget **3–4 minutes on stage** with a prepared
stack, or **at least 15–25 minutes** plus CI for a from-scratch rehearsal.

## Prepare before presenting

From this directory, with Git, Node.js 22.12+ (or a newer supported LTS), and
Python 3.11+:

```powershell
node setup.mjs
Set-Location .rehearsal\ring-toss
python server.py
```

Open `http://127.0.0.1:4175` to see the starter. Stop it and return to this
directory before resetting, starting the full API, or switching branches.
To inspect any intermediate state without Git, use `node setup.mjs --layer <n>`
(starter plus layers 1 to n as plain files, n = 0–6). The starter contains no
nested Git repo; `node reset.mjs --yes` discards only the marked local
rehearsal, including its database, generated files and any local fixture
commits. Save any changes you want to keep first.

## Prepared sandbox: `SandraAhlgrimm/devops-with-github-sandbox`

The prepared stack lives in the private repo
[SandraAhlgrimm/devops-with-github-sandbox](https://github.com/SandraAhlgrimm/devops-with-github-sandbox).
`main` is the stack trunk and holds the Ring Toss starter. Other demos (for
example Automations) add their own PRs on top of it, so **never rewrite
`main`**. Stack [#7](https://github.com/SandraAhlgrimm/devops-with-github-sandbox/stack/7)
holds six open PRs, [#1](https://github.com/SandraAhlgrimm/devops-with-github-sandbox/pull/1)
(bottom) to [#6](https://github.com/SandraAhlgrimm/devops-with-github-sandbox/pull/6)
(top). The numbers change after a reset.

```powershell
node sandbox.mjs publish        # seeds main only if missing, then pushes the 6 branches, opens 6 PRs, links the stack
node sandbox.mjs reset --yes    # after a rehearsal merge or to start over
```

`reset` touches only open PRs whose head is one of the six `ringtoss/*`
branches in this repo, and only a stack made up entirely of them. It unstacks
that stack, closes those PRs, deletes those six branches and publishes them
again on the current `main`. It never pushes `main`, merges, or closes other
PRs. If a rehearsal **merged** the stack, `main` now contains Ring Toss. Make
that merge only when you're ready to rebuild the sandbox, and coordinate
with the other demos that use it first. The script uses `gh` with the
[`gh stack`](https://docs.github.com/en/pull-requests/reference/stacked-prs-cli-commands)
extension (`gh extension install github/gh-stack`) and works in the
gitignored `.sandbox\` folder.

**Approval gate:** Do not create a repository, push branches, open PRs, or
register a stack until the user approves that work. Use the sandbox above (or
another disposable repository), **never** this source repository. For your
own disposable repo, seed its trunk with the contents of `starter\` only.
Do not copy the layers or the fixture's `.git` directory onto the trunk. Set
up that repository in a persistent Project in the GitHub Copilot app. Confirm
that GitHub supports native stacks for this repository, squash is enabled,
and your account can perform the intended actions. For an on-stage immediate
merge, use a repo without a merge queue; if a queue applies, explain that
queued is not merged. Rehearse with enough time for CI and actual required
reviews; don't bypass rules or assume you can approve your own PRs.

## Prompt: build the stack in Copilot

Paste this into the **Project coordinator** chat, not into a layer worktree.
Replace the placeholders before sending.

> In `<owner>/<disposable-demo-repo>` only, plan and build the Ring Toss feature
> as a native GitHub PR stack rooted at `<disposable-trunk>`. Use the app's
> PR stack skill and one app worktree/session per layer. Start from the seeded
> starter. Work bottom to top: validate, commit and push each layer and open
> its own app-native PR before creating the next session from that pushed
> branch. Each PR targets the branch immediately below it; all heads must
> belong to this same repository. Use these six PR titles and layer scopes:
>
> 1. **Add database schema and migrations** — a versioned SQLite migration for
>    ordered throws. Keep the starter runnable.
> 2. **Define backend data models** — Blue and Orange players, miss/outer/center
>    targets, and parameterized reads/writes. No HTTP changes.
> 3. **Implement REST API endpoints** — local Python server with `GET /api/game`
>    and `POST /api/throws`; return ordered history, validate requests,
>    and persist throws. No scoring calculation in this layer.
> 4. **Add scoring engine with streak bonuses** — 0/2/5 points for
>    miss/outer/center; +2 from the second consecutive center onward, tracked
>    per player; first to at least 21 wins. Return scores and winner and
>    reject further throws after a winner.
> 5. **Add React frontend game components** — player selector, three throw
>    buttons, live scores, and winner state. Use a local Vite proxy to the API.
> 6. **Add test suites and documentation** — pytest for streaks, winner
>    detection, migration, and HTTP behavior; document how to run it in
>    `RING_TOSS.md`.
>
> Stop after the plan until I approve commits, pushes, PR creation, and
> registration in that disposable repo. Once approved, register the open
> ready-for-review PRs as one native stack, verify ordered membership and
> trunk on GitHub, then give me the top PR URL. Do not merge any PR.

In the app, show the six coordinated sessions and open an intermediate PR from
its owning session. On GitHub, select **Files changed** on layer 4 and point
out that it shows scoring rather than migrations, API scaffolding or React.
Use the stack map to return to the top. Session order or a chain of PR bases
alone does **not** make this a native stack.

## Optional rehearsal beat: change a lower layer

After confirming the registered stack and only on the prepared demo stack:

> In the scoring-engine layer's owning session, change the streak bonus from
> 2 to 3, then update the top layer's score expectations and documentation
> to show **5 → 13 → 21**. Wait for my approval to commit and push these
> updates. Preserve native stack membership. Do not merge.

Apply the approved scoring edit first. On the top PR, show **Rebase stack**
when the merge box reports non-linear history, then have the presenter
authorize and trigger it. Do not edit Git from the coordinator's worktree;
refresh affected owner sessions from the rebased heads before applying the
top test/doc update. Recheck stack identity, all six ordered members, CI, and
the top-only diff. For this rules change, the four-center unit case becomes
three legal centers, and the API concurrency test seeds two, then races the
third. If GitHub cannot rebase cleanly, stop and repair from the owning
sessions; don't unstack and recreate. The source clip didn't show a rebase:
skip this optional beat in the timed recreation.

## Replay the closing shot

Open the top PR from its owning session in the app (for the prepared sandbox,
[#6](https://github.com/SandraAhlgrimm/devops-with-github-sandbox/pull/6)),
then show it on GitHub.com or in the app's browser canvas.

1. **0–3 seconds in the clip:** On the top *Add test suites and documentation*
   PR, open the **6/6** badge. Point out the six layers above the disposable
   trunk. Your repo's stack and PR numbers will differ from the recording.
2. **4–7 seconds:** Open **Merge status** (or the current merge box). Show
   readiness for all layers. If the stack is actually non-linear, resolve it
   before continuing; a stale-base advisory is not an instruction to rebase.
3. **7–15 seconds:** Only with explicit approval for this exact disposable repo
   and trunk, select **Squash and merge stack**, then confirm the six PRs.
   One stack operation lands them bottom to top; it creates one squash commit
   **per PR**, not one squash commit total. Confirm that all six PRs are
   merged, or describe the real state if still merging or queued.
4. **Without merge approval:** Stop at the merge status or confirmation
   without confirming. Close the dialog. If available, finish with a separate
   approved rehearsal recording of the completed state.

UI labels can vary by rollout; don't promise the recording's **Preview** badge
or merge duration. If the stack map is missing, verify native registration;
don't replace the demonstration with six individual merges.

## Fallback: pre-built local branches

```powershell
node reset.mjs --yes
node setup.mjs --branches
git -C .rehearsal\ring-toss log --oneline --decorate --all
```

This creates an isolated local repo, **no remotes**, with the starter on `main`
and these six branches, bottom to top:

| Branch | PR base |
|---|---|
| `ringtoss/db-schema` | `main` (local fixture trunk) |
| `ringtoss/game-models` | `ringtoss/db-schema` |
| `ringtoss/api-endpoints` | `ringtoss/game-models` |
| `ringtoss/scoring-engine` | `ringtoss/api-endpoints` |
| `ringtoss/frontend-ui` | `ringtoss/scoring-engine` |
| `ringtoss/tests-and-docs` | `ringtoss/frontend-ui` |

The top branch is checked out. Follow its `RING_TOSS.md` to start the API and
React app, or use `git diff <lower>...<higher>` in the fixture to show a
layer's local review. Reset is local only; it cannot clean up a rehearsal
on GitHub.

For an approved **remote** fallback, use a separate clone of the disposable
repo (not the no-remote fixture) to import the fixture commits. Run this from
the disposable repo's clone to import all six tips into local refs:

```powershell
git fetch '<full-path-to-the-local-fixture>' 'refs/heads/ringtoss/*:refs/remotes/ringtoss-fixture/ringtoss/*'
```

Have the Project coordinator use the same six-session prompt, but substitute
this implementation instruction:

> Use the six imported fixture tip commits instead of generating code.
> Resolve `refs/remotes/ringtoss-fixture/ringtoss/<layer>` for each layer and
> verify it points to that fixture layer's single commit. In the corresponding
> owner session, cherry-pick only that tip, not its ancestors, onto the
> pushed parent from the previous session. Then validate and use the same
> app-native PR and registration workflow. Do not modify the source fixture
> or merge anything.

This keeps the disposable repo's own trunk history and establishes the proper
chain even when its starter commit differs. Prepare the fallback stack before
showtime so the demo isn't waiting on PR creation or review. Without approval
or a working GitHub connection, the fixture proves the diffs and game behavior
locally, not the native GitHub stack map or merge flow.

## Reference

- [About stacked pull requests](https://docs.github.com/en/pull-requests/get-started/about-stacked-prs): same-repo only, trunk rules and CI apply to every layer, merging the top PR merges everything below (bottom up), server-side cascading rebase.
- [Reviewing, rebasing and merging stacked PRs](https://docs.github.com/en/pull-requests/how-tos/stacked-pull-requests)
- [`gh stack` extension commands](https://docs.github.com/en/pull-requests/reference/stacked-prs-cli-commands) (http://gh.io/gh-stack): `submit` can create/update PRs and stack metadata, `link` links existing PRs, and `rebase` cascades locally. These are CLI alternatives, not part of this app-native workflow. Don't run `submit` alongside the app.
- [Stack API and asynchronous merging](https://docs.github.com/en/pull-requests/reference/stacked-pull-requests-apis-and-webhooks): the app creates the PRs; native registration supplies the stack map. A scripted merge would require the async stack-aware operation, not an ordinary synchronous PR merge.
- [Universe recap](https://github.com/events/universe/recap#platform) · [Original clip](https://youtu.be/0WIGMOiG7LA)
