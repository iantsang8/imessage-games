# Reused game source

Source: https://github.com/brandly/react-tetris
Commit: 2bd85b827d3a9c3772d093f7fd85991094459e64
License: MIT, copyright Matthew Brandly; full notice in LICENSE.
The game rules, collision/rotation logic, scoring, board and previews come from this source.

Local compatibility changes:
- React 19 JSX types and TypeScript type-only imports.
- Lazy reducer initialization to avoid generating discarded games on every render.
- A small DOM keyboard handler replaces keymaster and its global shift listener.
- The demo supplies its own layout and touch buttons using the existing controller.

This prototype retains upstream's simple scoring and rotation rules. It does not
yet implement seeded challenges, multiplayer, persistence of active rounds, or iMessage integration.
