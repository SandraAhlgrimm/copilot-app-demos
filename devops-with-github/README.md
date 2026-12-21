# DevOps with GitHub · Demo index

Presenter runbooks for the seven product demos in the *DevOps with GitHub* deck, in slide order. All demos are GitHub-only; none need Azure DevOps.

| # | Slide | Demo | Runbook | Base / target | Start with |
|---|---|---|---|---|---|
| 1 | 38 | GitHub Copilot app sessions | [01-copilot-app](01-copilot-app/README.md) | This repo, base branch `sandraahlgrimm-app-fusion-projects-demos` | `pwsh ./devops-with-github/01-copilot-app/reset.ps1`, then three new worktree sessions |
| 2 | 45 | Copilot Fusion | [02-fusion](02-fusion/README.md) | This repo, base branch `sandraahlgrimm-app-fusion-projects-demos` (Ring Toss option: sandbox `ringtoss/tests-and-docs`) | `pwsh ./devops-with-github/02-fusion/reset.ps1`, then `npm run dev` in `02-fusion` |
| 3 | 55 | Copilot Automations | [04-automations](04-automations/README.md) | Sandbox `main`, seed PRs #8–#10 | Check the seed PRs and the manual review on #9, then **Automations → Create automation** |
| 4 | 56 | GitHub Copilot Projects | [03-projects](03-projects/README.md) | Sandbox `main` (local fallback: this repo's branch above) | **+** beside **Projects**, select the sandbox |
| 5 | 57 | Stacked pull requests | [05-stacked-prs](05-stacked-prs/README.md) | Sandbox stack `ringtoss/*` on `main` | Open the top PR of the stack |
| 6 | 58 | Security canvas | [06-security-extension](06-security-extension/README.md) | A repository you can read with existing code scanning alerts | `Open the security extension` in a session |
| 7 | 59 | AI Scan | [07-ai-scan](07-ai-scan/README.md) | A PR and a repository you can read with existing AI Scan findings | Open the PR's **Files changed** |

Folder numbers follow build order, not slide order: Automations (slide 55) is `04-automations` and comes before Projects (slide 56, `03-projects`) on stage.

**Sandbox:** the private repository `SandraAhlgrimm/devops-with-github-sandbox`. Its `main` holds the Ring Toss starter. The `ringtoss/*` stack belongs to slide 57 and the `repo-audit-demo/*` PRs belong to slide 55, so other demos shouldn't change them.

**Before the talk:** run each runbook's preflight, use a fresh session per demo, and pre-run any turn that takes minutes. Live GitHub writes, such as creating issues or opening PRs, are marked as optional presenter steps.
