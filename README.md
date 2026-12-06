# Message Games prototype

React + TypeScript browser games, with a separate Swift iMessage extension.

## Run the standalone game

```powershell
git pull --ff-only
npm.cmd ci
npm.cmd run dev
```

Open the Local URL printed by Vite. Select **Start game**.

- Arrow keys move, soft drop, and rotate; Space hard drops.
- C or Shift holds a piece; P toggles pause.
- On-screen buttons provide the same controls on touch devices.
- Pause/Resume and Restart are available during a round.
- Clearing rows earns points; the best score is stored locally when possible.
- Switching browser tabs/apps pauses the round; press Resume to continue.

The game is a standalone browser test. Scores are not sent through iMessage yet,
and piece sequences are not seeded for multiplayer challenges.

The **Messaging mock** tab retains the original two-player UI experiment. The
working native score-card demo remains under `ios/`.

## Reused code

The falling-block engine and board/preview components come from
[brandly/react-tetris](https://github.com/brandly/react-tetris), under MIT.
See [source and compatibility notes](src/vendor/react-tetris/README.md),
[the original license](src/vendor/react-tetris/LICENSE), and
[distributed notices](public/third-party-notices.txt).

App-specific layout, touch buttons, and local best-score tracking are in
`src/games/FallingBlocks.tsx`. The reused source is isolated under
`src/vendor/react-tetris/` so it can be replaced independently later.

## Checks

```powershell
npm.cmd run lint
npm.cmd run build
```

GitHub Actions runs web checks for browser changes. iOS changes run the separate
native simulator workflow; it can also be started manually from Actions.
