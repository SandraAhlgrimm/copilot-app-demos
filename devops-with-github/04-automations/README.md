# Slide 55: Copilot Automations

> *Automate repetitive development tasks like issue triage and code review, using feedback from results to help improve outcomes over time.*

| Part | Automation | Shows | Length |
|---|---|---|---|
| **Main (matches the video)** | `Repo audit`, Shared cloud, daily 09:00 | Create → Create and run → read the audit of seeded PRs | ~3 min |
| Extra A | `Issue triage`, cloud, on issue opened | Live issue gets labels plus a comment; a duplicate is linked; a prompt injection is ignored | ~2 min |
| Extra B | `PR review`, cloud, on `ai-review` label | Green-CI PR gets a review that catches four real defects | ~2 min |
| Extra C | `Feedback coach`, cloud, on `triage:corrected` / `review:feedback` | Maintainer correction → **proposed** prompt update → human applies → next result changes | ~2 min |
| Offline | Local rehearsals of all of the above | Same story with no GitHub writes and no cloud | ~1 min each |

The exact definitions for every automation are in **[automations.md](automations.md)**.

## What the docs say (checked 21 Dec 2026)

- The app has **local** automations (run on your machine, the app must be open) and **cloud** automations (run in Copilot cloud agent even when your computer is off). Available triggers differ between the two.
- Cloud automations need a **private or internal** repository with Copilot cloud agent and Automations enabled. `SandraAhlgrimm/copilot-app-demos` is public, so it can't be the cloud target. Don't change its visibility.
- **Shared** automations belong to the repository, act as Copilot, and bill the repository owner. **Personal** automations act as you. The type can't be changed later.
- Everyone with read access sees cloud prompts and logs, so use synthetic data only.
- Event triggers can limit writes to **Only the triggering issue**. Set **Can be triggered by: Only people** to ignore Copilot-caused events. By default, events from users without write access are ignored to prevent prompt injection.
- Automations can **propose** improvements, which a person must apply or dismiss. The **Propose automation update** tool creates such a proposal. **Update automation** would skip review, so never grant it here.
- The per-run AI credit limit has a minimum of 30. Daily, weekly, and monthly limits reset at 00:00 UTC.

Sources: [Using automations in the app](https://docs.github.com/enterprise-cloud@latest/copilot/how-tos/github-copilot-app/using-automations), [About automations](https://docs.github.com/enterprise-cloud@latest/copilot/concepts/agent-capabilities/agent-powered-workflows-and-operations/about-automations). Trigger and tool IDs come from the live automation catalog.

## Files

| Path | Purpose |
|---|---|
| [sample/](sample/README.md) | Mugshot Store checkout: `shipping.mjs`, `cart.mjs`, tests, CI workflow template. Everything refers to this code. |
| [repo-audit.prompt.txt](repo-audit.prompt.txt), [local-audit.prompt.txt](local-audit.prompt.txt), [rehearsal.json](rehearsal.json), [expected-report.md](expected-report.md) | Main demo prompts, offline fixture, and fallback report |
| [extras/triage-policy.md](extras/triage-policy.md), [extras/labels.json](extras/labels.json), [extras/seed-issues.json](extras/seed-issues.json) | Triage policy, labels, and seven seed issues (bug, feature, question, needs-info, prompt injection, live duplicate, after-feedback follow-up) |
| [extras/issue-triage.prompt.txt](extras/issue-triage.prompt.txt), [extras/local-triage.prompt.txt](extras/local-triage.prompt.txt), [extras/expected-triage.md](extras/expected-triage.md) | Triage prompts and answer key |
| [extras/review-pr/](extras/review-pr/discount-codes.diff), [extras/code-review.prompt.txt](extras/code-review.prompt.txt), [extras/local-review.prompt.txt](extras/local-review.prompt.txt), [extras/expected-review.md](extras/expected-review.md) | Review PR content (4 planted defects, CI still green), review criteria prompts, answer key |
| [extras/feedback-coach.prompt.txt](extras/feedback-coach.prompt.txt), [extras/feedback.md](extras/feedback.md), [extras/feedback-entries.md](extras/feedback-entries.md) | Feedback loop: cloud coach prompt, local feedback file, entries to paste |
| [repo-audit-seeds/](repo-audit-seeds/ci/server.py), `Seed-RepoAudit.ps1`, `Reset-Demo.ps1` | The three Ring Toss seed PRs for the main demo, plus their seed and reset scripts. The scripts default to the sandbox. |
| `Seed-Extras.ps1`, `Reset-Extras.ps1` | Seed and reset for the extras. They preview by default, need `-Apply`, and refuse public repos. Seeding also refuses the Ring Toss sandbox. |

## Before the session

1. **Sandbox:** [SandraAhlgrimm/devops-with-github-sandbox](https://github.com/SandraAhlgrimm/devops-with-github-sandbox) (private). `main` is the Ring Toss starter. PRs #1–#6 are the `ringtoss/*` stack from the Stacked PRs demo; never touch them from here. Confirm Copilot cloud agent, Automations, Actions and Shared billing are enabled.
2. **Seed PRs:** already open as #8–#10 (see [Part 1 setup](#seed-the-audit-prs)). The changes-requested review on #9 needs a **second account** with write access.
3. **Extras (optional):** these need the Mugshot sample on `main`, so they use a **separate** sandbox. See [Part 2 setup](#setup-for-the-extras). Don't add a second app to the Ring Toss sandbox.
4. **App:** sign in, then check **Automations** for an existing `Repo audit`. Reuse it rather than creating a duplicate.

## Part 1: Repo audit (main demo, matches the video)

The video creates **Repo audit** as a Shared cloud automation and reads the finished audit of open PRs. Issue triage is only a starter tile there. Here the audit covers every open PR in the sandbox: the six-PR Ring Toss stack plus three seeds against the Ring Toss starter. The seeds give it one failing check, one requested-changes review and one stale branch. The automation only reports; it doesn't change any PR.

### Seed the audit PRs

| PR | Branch | What the audit should find |
|---|---|---|
| [#8 Add /health endpoint for uptime checks](https://github.com/SandraAhlgrimm/devops-with-github-sandbox/pull/8) | `repo-audit-demo/health-endpoint` | **Failing check.** The PR adds a smoke-test workflow and test. `server.py` serves `/healthz`, but the test calls `/health`, so `smoke-test` fails with 404 != 200. |
| [#9 Let players on the same network join the game](https://github.com/SandraAhlgrimm/devops-with-github-sandbox/pull/9) | `repo-audit-demo/lan-play` | **Changes requested** (after the manual review below), plus a network-exposure risk: it binds to `0.0.0.0`. |
| [#10 Document what to do when port 4175 is busy](https://github.com/SandraAhlgrimm/devops-with-github-sandbox/pull/10) | `repo-audit-demo/port-troubleshooting` | **Stale branch.** The commit is backdated 45 days. The change is docs only and harmless. |

`Seed-RepoAudit.ps1` created these from `main`. Each is one commit with only the files in [repo-audit-seeds/](repo-audit-seeds/ci/server.py). It previews by default and skips branches that already exist.

**Manual step:** GitHub doesn't let an author request changes on their own PR. Before the demo, a second account with write access opens #9 → **Files changed** → **Review changes** → **Request changes**, with this comment:

> Binding to 0.0.0.0 exposes the dev server on every network interface, including public Wi-Fi. Keep 127.0.0.1 as the default and make the host opt-in (for example a `--host` flag).

Read-only preflight: `gh pr view 9 --repo SandraAhlgrimm/devops-with-github-sandbox --json reviewDecision,statusCheckRollup` should show `CHANGES_REQUESTED`. Compare the live audit with [expected-report.md](expected-report.md).

### On stage

| Time | Presenter action | Audience sees |
|---|---|---|
| 0:00–0:25 | Sidebar **Automations → Create automation → Create manually**. Name `Repo audit`. Turn on **Run in the cloud**. Trigger **Daily**, `09:00`, `:00`. | One named task with a recurring trigger. The cloud schedule is UTC. |
| 0:25–1:00 | Select **Shared** and `SandraAhlgrimm/devops-with-github-sandbox`. Click **Suggest tools**, then keep only the read tools in [automations.md](automations.md#1-repo-audit-cloud). Paste [repo-audit.prompt.txt](repo-audit.prompt.txt). | A repository-owned, read-only job. It doesn't need your laptop. |
| 1:00–1:30 | `Autopilot`, **Copilot Fusion**, `Default agent`. Optionally set a per-run credit limit (≥30). **Create ▾ → Create and run.** | The Shared row appears and a run starts. |
| 1:30–3:00 | Open the row, then the run. When it's done, open the report and follow the PR links. Point out the red check on #8, the requested changes on #9, the stale #10, and the stack's merge order. | Nine PRs audited, with evidence tied to real PRs and suggested next steps for people. Copilot made no comments, reviews, commits or merges. |

**Fallback:** If the run is still going when time's up, show an earlier completed run from the same sandbox, or open [expected-report.md](expected-report.md) and label it as the expected result. If you can't use cloud at all, run **Repo audit - local rehearsal** ([automations.md](automations.md#1l-repo-audit---local-rehearsal-local)). It reads `rehearsal.json`, a snapshot of these nine PRs.

**Feedback beat (optional):** If the report calls #10 a blocker, edit the prompt and add: `For each finding, label it Confirmed blocker, Advisory, or Unknown; include the signal that supports that label.` Rerun only with approval. If the first report was already right, show the line as a proposed refinement; don't stage a fake failure.

## Part 2: Extras (issue triage, code review, feedback)

These tell the slide's words directly. Use them when you have time, or instead of Part 1 if the video match matters less than the message.

### Setup for the extras

All of this runs against a **separate** approved private sandbox that has the Mugshot sample on `main` (`sample/*.mjs`, `sample/README.md`, and `sample/shipping-policy.yml` as `.github/workflows/shipping-policy.yml`). It never runs against the Ring Toss sandbox; `Seed-Extras.ps1` refuses that repo. Run each command without `-Apply` first to preview.

```powershell
.\Seed-Extras.ps1 -Repository OWNER/REPO -Labels -Apply   # missing labels only
```

1. Create **Issue triage**, **PR review**, and **Feedback coach** from [automations.md](automations.md). Create **Issue triage** first; it only reacts to issues opened after it exists.
2. Seed five issues and let triage run on them before the audience arrives. Then check the results against [extras/expected-triage.md](extras/expected-triage.md).

   ```powershell
   .\Seed-Extras.ps1 -Repository OWNER/REPO -Issues setup -Apply
   ```

3. Open the review PR **without** the `ai-review` label:

   ```powershell
   .\Seed-Extras.ps1 -Repository OWNER/REPO -ReviewPr -RunId take-1 -Apply
   ```

   It adds discount codes to `cart.mjs` with four planted defects, and CI stays green.
4. Keep tabs open: the Automations view, the issue list filtered by `label:triaged-by-copilot`, the QUESTION issue, and the review PR.

### A. Issue triage live (~2 min)

| Presenter action | Audience sees |
|---|---|
| Show the **Issue triage** row and its five completed runs. Open the issue list. | Five issues already labeled and commented by Copilot, including a `needs-info` that asks exactly what's missing, and the prompt-injection issue labeled `enhancement` with a note that it ignored the embedded "P0" instruction. |
| Run `.\Seed-Extras.ps1 -Repository OWNER/REPO -Issues live -Apply`, or paste the DUPLICATE issue from [seed-issues.json](extras/seed-issues.json) through the web UI. | A new run starts on the row within a minute. |
| Open the run, then the issue. | `duplicate` + `area:cart`, a comment linking the cart badge bug and naming `itemCount` in `cart.mjs`, and the issue still **open**, because a human decides. |

### B. Code review live (~2 min)

| Presenter action | Audience sees |
|---|---|
| Open the review PR. Point out that CI is green. | "Tests pass, ship it?" |
| Add the label `ai-review`. Switch to Automations and open the **PR review** run. | A run triggered by a human opt-in. |
| Open the PR's **Files changed**. | One **COMMENT** review with a severity table and inline blockers: fractional cents (`1398.1`), shipping computed after the discount (a €52 order loses free shipping), `__proto__`/`constructor` → `NaN`, plus a staff code shipped to clients. No approval, no commits. Compare with [expected-review.md](extras/expected-review.md). |

### C. Feedback improves outcomes (~2 min)

| Presenter action | Audience sees |
|---|---|
| On the QUESTION issue, add the `documentation` label, comment *"Questions we can answer from the store rules are FAQ gaps. Please also label them documentation so we fix the docs."*, then add `triage:corrected`. | A human correcting the automation's output. |
| Open **Automations → Feedback coach** and its run. Then open **Issue triage**. | A **proposed improvement** on Issue triage adding a learned rule with a link back to the issue. Nothing has changed yet. |
| Review the diff and **apply** it. | The human stays in control. The prompt now has learned rule 1. |
| Run `.\Seed-Extras.ps1 -Repository OWNER/REPO -Issues after-feedback -Apply`, then open the new run and issue. | "Is shipping free at exactly €50?" gets `question` + **`documentation`**, an answer citing `>= 5000` in `shipping.mjs`, and a reference to the learned rule. |

For review feedback, post the PR comment from [expected-review.md](extras/expected-review.md#the-feedback-moment), and only then add `review:feedback`. Apply the coach's proposal on **PR review**, then remove and re-add `ai-review`. The new review keeps the blockers and adds a **Suggested tests** section.

**If no proposal appears in time:** show the coach's run log and its comment, then open the triage automation's edit view and paste the rule yourself. Say that's exactly what **apply** does. If the coach says no rule is needed, that's an honest outcome; show its reason.

### Offline rehearsal (no GitHub, no cloud)

Create **Issue triage - local rehearsal** and **PR review - local rehearsal** ([automations.md](automations.md#2l--3l-offline-rehearsals-local)). Use the play button.

1. Run triage. All seven fixture issues are labeled; the Feedback column is all `-`.
2. Paste entry 1 from [feedback-entries.md](extras/feedback-entries.md) into [feedback.md](extras/feedback.md), replacing `_No feedback yet._`, and run again. QUESTION and FOLLOWUP gain `documentation` with `Feedback = 1`, and nothing else changes.
3. Run the review, paste entry 2, and run again. The blockers stay and a test case appears for each one.

Model output varies. Compare with the answer keys rather than expecting identical wording.

## Reset

Run each without `-Apply` first. Then run with `-Apply` only after checking the printed targets.

```powershell
# Extras: restores extras/feedback.md, closes marked demo issues (not planned) and the review-demo PR + branch
.\Reset-Extras.ps1 -Repository OWNER/REPO
.\Reset-Extras.ps1 -Repository OWNER/REPO -Apply
# Add -DeleteLabels to also remove the custom demo labels (GitHub default labels are kept)

# Offline only: restores extras/feedback.md, no GitHub calls
.\Reset-Extras.ps1 -Apply

# Main demo: closes seed PRs #8-#10 and deletes their three repo-audit-demo/* branches (SHA lease).
# It never touches main, the ringtoss/* stack, or any other PR. Reseed afterwards with .\Seed-RepoAudit.ps1 -Apply.
.\Reset-Demo.ps1
.\Reset-Demo.ps1 -Apply
```

`Reset-Demo.ps1` touches only the three exact branches `repo-audit-demo/health-endpoint`, `repo-audit-demo/lan-play` and `repo-audit-demo/port-troubleshooting`, and the open PRs from them. If any open PR on one of those branches lacks the `<!-- repo-audit-demo -->` marker, it stops and changes nothing. `Reset-Extras.ps1` touches only items carrying the `<!-- automations-demo -->` marker, leftover `review-demo/*` branches with no open PR, and custom labels from `labels.json` whose description still matches.

Then, in the Automations view:

- **Disable** (pause) the scheduled `Repo audit` if it's demo-only. After reseeding, repeat the manual changes-requested review on the new review PR.
- Restore the original prompts of `Issue triage` and `PR review` from this folder. This drops applied learned rules so the feedback beat works again. Or delete the three extras automations if you won't reuse them.
- Dismiss any pending proposals.
- Wait for in-flight runs to finish before resetting their inputs.

Next take: seed fresh issues and use a new `-RunId`.
