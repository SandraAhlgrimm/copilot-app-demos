# Slide 58 · Security canvas in the GitHub Copilot app

> *"Review what you and your agents just wrote alongside your repository's code scanning alerts in one Security canvas. Ask Copilot to explain and fix findings, then review each change."*

**Read-only presenter runbook.** The demo explains one code scanning alert that already exists. It changes no files, alerts, or settings.

## What the video shows (20 s)

| Time | On screen |
|---|---|
| 0:01–0:06 | Prompt `Open the security extension`. The Security canvas opens with **Security review** and **Code scanning findings**. |
| 0:07–0:10 | **Code scanning findings** lists CodeQL alerts. |
| 0:10–0:13 | A high-severity alert is opened and **Explain** is clicked. The chat receives "Explain the selected finding". |
| 0:13–0:19 | The agent explains the finding and recommends a fix. No files are edited. |

## Before the talk

- The **Security** canvas comes from the `github-security` plugin. Check that it's installed and enabled in **Customize**. You may need a new session before the canvas appears.
- Choose `<owner>/<repo>`: a repository you can read that **already has** open code scanning alerts. Start a session on it (**This computer → New worktree → Interactive**).
- Open the canvas once and confirm **Code scanning findings** lists the alerts. Note the high-severity alert you'll use: `<alert title>` in `<path>:<line>`.
- Explain uses AI credits. Browsing the list doesn't.

## On stage · 2–3 minutes

| Step | Do | Audience sees |
|---|---|---|
| 1 | In the session, type `Open the security extension` (or **+ → Canvas → Security**). | The Security canvas |
| 2 | Click **Code scanning findings**. Optionally filter to **High**. | Open CodeQL alerts by severity |
| 3 | Click `<alert title>`. | Rule, severity, status, location, and the code from your checkout |
| 4 | Click **Explain** and let it finish. | How data reaches the flagged line, why the rule fired, and a recommended fix |

**Say:** "Nothing in my code changed. I asked Copilot to explain a real alert, right next to the code it's about." Stop here to match the video.

Present the answer as an explanation of the alert, not as proof that it can be exploited.

If the button misbehaves, type instead:

```text
Explain the highest-severity open code scanning alert in this repository and suggest how I could fix it. Do not change any files.
```

## Good to know

- The canvas shows **code scanning** alerts only, not Dependabot or secret scanning.
- **Fix** edits only the local working copy. It doesn't commit, push, or close the alert. It's beyond the video and not part of this runbook.
- **Dismiss** changes the alert on GitHub. Don't use it on stage.
- Supported on GitHub.com and GHE.com, not GitHub Enterprise Server.

## If something goes wrong

| Symptom | Do |
|---|---|
| No **Security** canvas | Check the plugin is enabled, reload extensions, start a new session. |
| Findings list empty or asks to sign in | Update the app, and confirm you can see the repo's code scanning page in the browser. |
| Explain is slow | Talk through the alert while it runs, or use the typed prompt. |
| Nothing works | Play the original video and narrate it. |

Sources: [View and fix security alerts](https://docs.github.com/enterprise-cloud@latest/copilot/how-tos/github-copilot-app/view-and-fix-security-alerts), [github-security plugin](https://github.com/github/awesome-copilot/tree/main/plugins/github-security).
