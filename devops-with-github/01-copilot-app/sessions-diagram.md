# Slide 38 · Three sessions, three spaces

```mermaid
flowchart LR
  base["Base branch<br/>shelter-api starter"]
  base --> A["Session A · Fix senior discount<br/>own worktree + branch<br/>fees.js, fees.test.js"]
  base --> B["Session B · Species filter<br/>own worktree + branch<br/>pets.js, server.js, tests"]
  base --> C["Session C · Adopter FAQ<br/>own worktree + branch<br/>docs/adopter-faq.md"]
  A --> RA["Review / PR A"]
  B --> RB["Review / PR B"]
  C --> RC["Review / PR C"]
```

Each session has its own conversation and task state. No two sessions change the same file.
