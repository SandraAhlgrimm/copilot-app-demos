# User Story #40 · Add a dark mode toggle to the site

Local copy of the story the slide 45 video used. No Azure Boards access is needed.

As a treasury analyst, I want to choose Light, Dark or System so that the dashboard is comfortable to read in different environments.

- Provide a visible, keyboard-operable control with an accessible label, visible focus, and exposed selection state. All three options must be distinguishable without color alone.
- Default to System and respond to OS preference changes while System is active. Explicit Light/Dark choices must not change when the OS changes.
- Remember the selected preference across reloads. If storage is blocked or invalid, still render the dashboard and allow an in-memory selection.
- Apply the correct palette before the first paint, including after reload with a saved preference. Do not first paint Light and switch to Dark during application startup.
- Theme the header, summary cards, chart, table, badges, and focus treatment. Preserve data, layout, and accessible text equivalents for the chart; check WCAG AA text contrast and visibility of chart marks/focus in both modes.
- Add automated checks for theme resolution and persistence; exercise keyboard navigation, OS changes, and reload in a real browser. Keep the existing lint, build and test commands green.
