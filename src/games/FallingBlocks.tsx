import { useEffect, useState } from 'react'
import Tetris from '../vendor/react-tetris/components/Tetris'
import type { RenderFn } from '../vendor/react-tetris/components/Tetris'

type SessionProps = Parameters<RenderFn>[0]

function readBestScore(): number {
  try {
    const value = Number(localStorage.getItem('falling-blocks-best'))
    return Number.isSafeInteger(value) && value >= 0 ? value : 0
  } catch {
    return 0 // The game still works when browser storage is unavailable.
  }
}

function Session({ Gameboard, HeldPiece, PieceQueue, points, linesCleared, level, state, controller }: SessionProps) {
  const [best, setBest] = useState(readBestScore)
  const playing = state === 'PLAYING'
  const over = state === 'LOST'

  // A new high score belongs to this render; the effect only saves it externally.
  if (points > best) setBest(points)

  useEffect(() => {
    try { localStorage.setItem('falling-blocks-best', String(best)) } catch { /* Optional storage. */ }
  }, [best])

  useEffect(() => {
    // Switching tabs/apps should not silently lose the player's round.
    const onVisibility = () => { if (document.hidden) controller.pause() }
    document.addEventListener('visibilitychange', onVisibility)
    window.addEventListener('blur', controller.pause)
    return () => {
      document.removeEventListener('visibilitychange', onVisibility)
      window.removeEventListener('blur', controller.pause)
    }
  }, [controller])

  return (
    <section aria-label="Falling Blocks game">
      <div className="game-layout">
        <div className="board-panel">
          <div role="img" aria-label="Game board" className={playing ? '' : 'board-stopped'}>
            <Gameboard />
          </div>
          <p role="status" className="game-status">
            {over ? `Game over — final score ${points}` : playing ? 'Playing' : 'Paused'}
          </p>
        </div>
        <aside className="game-stats" aria-label="Game statistics">
          <label>Score<output aria-label="Score">{points}</output></label>
          <label>Best on this device<output aria-label="Best score">{best}</output></label>
          <label>Lines<output aria-label="Lines cleared">{linesCleared}</output></label>
          <label>Level<output aria-label="Level">{level}</output></label>
          <div className="preview"><span>Hold</span><HeldPiece /></div>
          <div className="preview next-preview"><span>Next</span><PieceQueue /></div>
        </aside>
      </div>

      {/* These buttons call the same upstream controller as the keyboard. */}
      <div className="game-controls" aria-label="Touch controls">
        <button onClick={controller.moveLeft} disabled={!playing}>← Left</button>
        <button onClick={controller.flipClockwise} disabled={!playing}>↻ Rotate</button>
        <button onClick={controller.moveRight} disabled={!playing}>Right →</button>
        <button onClick={controller.hold} disabled={!playing}>Hold</button>
        <button onClick={controller.moveDown} disabled={!playing}>↓ Down</button>
        <button onClick={controller.hardDrop} disabled={!playing}>Drop</button>
      </div>
      <div className="round-controls">
        <button onClick={playing ? controller.pause : controller.resume} disabled={over}>
          {playing ? 'Pause' : 'Resume'}
        </button>
        <button onClick={controller.restart}>Restart</button>
      </div>
    </section>
  )
}

export default function FallingBlocks() {
  const [started, setStarted] = useState(false)

  return (
    <main className="game-page">
      <p className="eyebrow">Standalone game test</p>
      <h1>Falling Blocks</h1>
      <p className="intro">Clear rows. Beat your best score. No messaging connected yet.</p>
      {started ? (
        // Mount the engine only after Start; its render prop exposes state and controls.
        <Tetris>{(game) => <Session {...game} />}</Tetris>
      ) : (
        <div className="start-panel">
          <p>Use your keyboard or the on-screen buttons.</p>
          <button className="primary" onClick={() => setStarted(true)}>Start game</button>
        </div>
      )}
      <p className="keyboard-help">
        ← → move · ↑ rotate · ↓ down · Space drop · C hold · P pause
      </p>
      <footer>
        Game engine: <a href="https://github.com/brandly/react-tetris">brandly/react-tetris</a>
        {' · '}<a href={`${import.meta.env.BASE_URL}third-party-notices.txt`}>MIT license / credits</a>
      </footer>
    </main>
  )
}
