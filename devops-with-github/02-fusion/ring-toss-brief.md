# Ring Toss dark mode brief

A local brief for the optional Ring Toss path in the slide 45 demo. Paste it into the session; no GitHub issue is needed. It targets the `ringtoss/tests-and-docs` branch of the sandbox, where the React client (`frontend/src.jsx`, `frontend/style.css`) lives.

```markdown
Add a dark mode toggle to the Ring Toss site.

As a player, I want to choose Light, Dark or System so that Ring Toss is comfortable to use in different environments.

Acceptance criteria:
- Add a visible, keyboard-operable theme control to the React client in frontend/ with an accessible label, visible focus, and exposed selection state. The three options must be distinguishable without color alone.
- Default to System and follow OS preference changes while System is active. An explicit Light or Dark choice must not change when the OS changes.
- Remember the selected preference across reloads. If storage is blocked or invalid, still render the app and allow an in-memory choice.
- Apply the correct palette before the first paint, including after a reload with a saved preference. No flash of the light theme on load.
- Theme the whole client: text, backgrounds, buttons, scores, and focus states. Check WCAG AA text contrast in both themes.
- Client-only change: don't change the Python API and don't add dependencies.
- Keep npm run build in frontend/ and the existing pytest suite passing.
```
