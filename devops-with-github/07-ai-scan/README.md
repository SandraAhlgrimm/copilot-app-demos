# Slide 59 · AI Scan

> *"AI Scan for repositories (Public Preview). Run an on-demand, AI-powered scan to uncover vulnerabilities in existing code, including languages traditional scanning misses."*

**Read-only presenter runbook.** Everything shown already exists. Nothing is enabled, started, committed, or changed.

## What the video shows (8.5 s)

The video doesn't show a repository scan. It shows two things:

1. An enterprise **AI Scan** policy set to **Allowed**.
2. A pull request comment from `github-advanced-security`, labeled **AI**: reflected cross-site scripting in a PHP file, with a suggested change that adds HTML escaping and a **Commit suggestions** button. That's **AI Scan for pull requests**, a sibling of AI Scan for repositories.

## Before the talk

- **Part 1:** a pull request `<org>/<repo>#<pr>` you can read that already has an **AI**-labeled finding. A PHP or shell change works well, because CodeQL doesn't analyze those languages.
- **Part 2:** a repository `<org>/<repo>` you can read whose code scanning list already has **AI Scan** results.
- Use only repositories you're authorized to show, and check them the day before.

## On stage · 3–4 minutes

**Part 1 · The video (1–2 min)**

| Step | Do | Audience sees |
|---|---|---|
| 1 | Say where the policy lives: an enterprise owner can allow AI Scan, which only lets organizations turn it on. Show the first 3 s of the video or a screenshot. Don't change a policy for the talk. | The policy, as in the video |
| 2 | Open `<org>/<repo>#<pr>` → **Files changed**, and scroll to the AI-labeled comment. | The finding, its explanation, and the suggested fix |
| 3 | Point at **Commit suggestions**, but don't click it. | |

**Say:** "CodeQL doesn't analyze PHP. AI Scan for pull requests covers languages like PHP, Shell, Terraform, and Dockerfiles. Its findings are advisory."

**Part 2 · Repository scan results (1–2 min, beyond the video)**

| Step | Do | Audience sees |
|---|---|---|
| 1 | Open `<org>/<repo>` → **Security and quality → Code scanning**. | The alert list |
| 2 | Set the **Tool** filter to **AI Scan**. | AI findings next to CodeQL's |
| 3 | Open one finding, ideally a logic flaw such as missing authorization. | A finding that pattern-based rules typically miss |

**Say:** "These AI Scan alerts sit in the same backlog as CodeQL's. You can assign them, link issues, or add them to security campaigns."

## Good to know

- "AI Scan" covers separate features, each turned on separately: for repositories (default branch, on demand or weekly) and for pull requests.
- Viewing findings needs read access. Starting a scan needs write access and uses Code Security AI credits and Actions minutes; it's not part of this runbook.
- AI Scan doesn't promise to find everything. It works within a time budget and skips findings that match existing CodeQL alerts (best effort).

## If something goes wrong

| Symptom | Do |
|---|---|
| The PR or repository returns 404 | Your access changed. Play the original video and narrate it. |
| No AI-labeled comment on the PR | Use Part 2 instead. |

Sources: [About AI Scan](https://docs.github.com/enterprise-cloud@latest/code-security/concepts/code-scanning/ai-scan), [AI Scan for repositories](https://docs.github.com/en/enterprise-cloud@latest/code-security/concepts/code-scanning/ai-scan-for-repositories), [AI Scan for pull requests](https://docs.github.com/en/enterprise-cloud@latest/code-security/concepts/code-scanning/ai-powered-security-detections).
