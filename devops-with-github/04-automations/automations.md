# Automation definitions (copy into the Copilot app)

Each automation is created through **Automations → Create automation → Create manually**. Field names match the app form as documented on 21 December 2026. Paste prompts from the linked files exactly. Automations aren't stored in Git, so this file is their source of truth.

The main demo runs in `SandraAhlgrimm/devops-with-github-sandbox`. The extras need a separate sandbox with the Mugshot sample on `main`. Cloud automations need a **private or internal** sandbox with Copilot cloud agent and Automations enabled. They aren't available in public repositories, which includes `SandraAhlgrimm/copilot-app-demos`. Don't create anything until the sandbox is approved.

## Main demo (matches the video)

### 1. Repo audit (cloud)

| Field | Value |
|---|---|
| Name | `Repo audit` |
| Run in the cloud | On |
| Trigger | **Schedule → Daily**, `09:00`, minute `:00` (cloud schedules are UTC: `hour_utc 9`, `minute_utc 0`) |
| Type | **Shared** (repository-owned, Copilot identity, repository owner billed) |
| Repository | `SandraAhlgrimm/devops-with-github-sandbox` (private) |
| Tools | Read only: **List PRs** (`github/list_pull_requests`), **Read PR** (`github/pull_request_read`), **List commits** (`github/list_commits`, for branch age), **Get job logs** (`github/get_job_logs`, to name the failing test). Optionally use **Suggest tools**, then remove any write tool. |
| Prompt | [repo-audit.prompt.txt](repo-audit.prompt.txt). The first sentence is the video's prompt. |
| Composer | `Autopilot`, **Copilot Fusion** (as in the video; otherwise the default model), `Default agent` |
| AI credit limits | Optional per run, minimum 30 |
| Save | **Create ▾ → Create and run** |

### 1L. Repo audit - local rehearsal (local)

| Field | Value |
|---|---|
| Name | `Repo audit - local rehearsal` |
| Run in the cloud | Off |
| Trigger | Manual (or Daily 09:00 local time for a recurring rehearsal) |
| Folder | this directory, `devops-with-github/04-automations` |
| Prompt | [local-audit.prompt.txt](local-audit.prompt.txt) (reads `rehearsal.json`, a snapshot of the sandbox's nine open PRs, and makes no GitHub calls) |

## Optional extras: issue triage, code review, feedback (separate sandbox)

### 2. Issue triage (cloud)

| Field | Value |
|---|---|
| Name | `Issue triage` |
| Run in the cloud | On |
| Trigger | **Issue opened** (`issues`, type `opened`). Leave the Issue query empty. |
| When triggered, this automation can change | **Only the triggering issue** |
| Can be triggered by | **Only people** |
| Require write access to trigger | On (default) |
| Type | **Shared** (labels and comments appear as Copilot) |
| Tools | **Read issue** (`github/issue_read`), **Search issues** (`github/search_issues`), **List labels** (`github/list_label`), **Get file** (`github/get_file_contents`), **Update issue or PR labels** (`github/update_issue_labels`), **Add PR or issue comment** (`github/add_issue_comment`) |
| Prompt | [extras/issue-triage.prompt.txt](extras/issue-triage.prompt.txt). The policy is inlined; [extras/triage-policy.md](extras/triage-policy.md) is the human-readable copy. |
| Composer | `Autopilot`, same model as Repo audit, `Default agent` |
| Save | **Create**. Issues trigger it; there's no scheduled run. |

### 3. PR review (cloud)

| Field | Value |
|---|---|
| Name | `PR review` |
| Run in the cloud | On |
| Trigger | **Pull request labeled** (`pull_request_labeled`, type `labeled`), **Added label** `ai-review`, Path filter `*.mjs` |
| When triggered, this automation can change | **Only the triggering issue** (the PR) |
| Can be triggered by | **Only people** |
| Require write access to trigger | On |
| Type | **Shared** |
| Tools | **Read PR** (`github/pull_request_read`), **Get file** (`github/get_file_contents`), **Search code** (`github/search_code`), **Create review** (`github/create_pull_request_review`, which submits the verdict and inline comments in one call) |
| Prompt | [extras/code-review.prompt.txt](extras/code-review.prompt.txt). It always posts a **COMMENT** review and never approves or requests changes. |
| Save | **Create** |

Why a label and not **Pull request opened**? The opt-in keeps humans in control, gives you a visible on-stage trigger, and stops the Repo audit seed PRs from being reviewed. For everyday use, switch to **Pull request opened** with the same path filter.

### 4. Feedback coach (cloud)

| Field | Value |
|---|---|
| Name | `Feedback coach` |
| Run in the cloud | On |
| Trigger 1 | **Issue labeled** (`issue_labeled`), **Added label** `triage:corrected` |
| Trigger 2 | **Add another trigger → Pull request labeled** (`pull_request_labeled`), **Added label** `review:feedback` |
| When triggered, this automation can change | **Only the triggering issue**. If the proposal step fails with a scope error, switch to **Anything in this repository**; the tool list stays narrow. |
| Can be triggered by | **Only people**, so Copilot's own labels never wake it |
| Type | **Shared** (same type as the automations it improves) |
| Tools | **Read issue** (`github/issue_read`), **Read PR** (`github/pull_request_read`), **List automations** (`github/list_automations`), **Get automation** (`github/get_automation`), **Propose automation update** (`propose_automation_update`), **Add PR or issue comment** (`github/add_issue_comment`). **Don't** grant **Update automation** (`github/update_automation`). |
| Prompt | [extras/feedback-coach.prompt.txt](extras/feedback-coach.prompt.txt) |

**Propose automation update** creates a proposal that a person must review and apply. The app notifies you and shows it on the target automation, where you choose **apply** or **dismiss**. That's the "uses feedback to improve outcomes, developers stay in control" story without any automation silently changing itself.

Optional: put automations 2–4 in one **automation group** so they share persistent artifact storage. The fastest way is **Create automation → Start session** with Copilot, described in the docs as the way to build self-improving groups. The demo doesn't need a group.

### 2L / 3L. Offline rehearsals (local)

| Name | Folder | Trigger | Prompt |
|---|---|---|---|
| `Issue triage - local rehearsal` | `devops-with-github/04-automations` | Manual | [extras/local-triage.prompt.txt](extras/local-triage.prompt.txt) |
| `PR review - local rehearsal` | `devops-with-github/04-automations` | Manual | [extras/local-review.prompt.txt](extras/local-review.prompt.txt) |

Run in the cloud stays **off**. Both read only files in this folder and post their report into the run's session. Feedback works by pasting an entry from [extras/feedback-entries.md](extras/feedback-entries.md) into [extras/feedback.md](extras/feedback.md) and running again.

## Labels

Create them with `Seed-Extras.ps1 -Labels`, or by hand from [extras/labels.json](extras/labels.json): `needs-info`, `area:cart`, `area:shipping`, `area:checkout`, `priority:p1`–`p3`, `triaged-by-copilot`, `triage:corrected`, `ai-review`, `review:feedback`, plus GitHub's defaults `bug`, `enhancement`, `question`, `duplicate`, and `documentation`.
