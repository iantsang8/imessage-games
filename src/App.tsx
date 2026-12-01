import { useState } from 'react'
import './App.css'

// A union type: only these two strings are valid players.
type Player = 'Alice' | 'Bob'

// Defines the shape of each message in our browser mock.
type Challenge = {
  id: number
  sender: Player
  score: number
}

export default function App() {
  // Each setter updates the value and causes React to redraw the UI.
  // <Player> restricts this state to the Player type defined above.
  const [player, setPlayer] = useState<Player>('Alice')
  const [score, setScore] = useState(100)
  const [messages, setMessages] = useState<Challenge[]>([])

  // null means no challenge is open. Otherwise, it holds a Challenge.
  const [opened, setOpened] = useState<Challenge | null>(null)

  function sendChallenge() {
    // Use the latest state and create a new array instead of changing it.
    // ...previous copies existing messages; the new message goes last.
    setMessages((previous) => [
      ...previous,
      {
        id: Date.now(), // Temporary ID for this mock.
        sender: player,
        score, // Shorthand for score: score.
      },
    ])

    setOpened(null)
  }

  function switchPlayer() {
    // Ternary expression: condition ? valueIfTrue : valueIfFalse.
    setPlayer(player === 'Alice' ? 'Bob' : 'Alice')

    // Clear the previous player's local UI when switching.
    setOpened(null)
    setScore(100)
  }

  // JSX describes the UI. Braces embed JavaScript expressions.
  return (
    <main>
      <h1>Messages game test</h1>
      <p>
        Browser mock · Playing as <strong>{player}</strong>
      </p>

      {/* Pass the function itself so it runs when clicked. */}
      <button onClick={switchPlayer}>Switch player</button>

      <h2>Conversation</h2>

      {/* && displays the element only when the condition is true. */}
      {messages.length === 0 && <p>No challenges yet.</p>}

      {/* map turns each message into a UI element. */}
      {messages.map((message) => (
        // A stable key helps React track items when the list changes.
        <p key={message.id}>
          <button
            disabled={message.sender === player}
            onClick={() => setOpened(message)}
          >
            {message.sender} scored {message.score} — tap to open
          </button>
        </p>
      ))}

      <hr />

      <h2>Game extension</h2>
      {opened && (
        <p>
          Beat {opened.sender}’s score of {opened.score}!
        </p>
      )}

      <label>
        Your test score:{' '}
        {/* Controlled input: React state supplies and receives its value. */}
        <input
          type="number"
          min="0"
          step="1"
          value={score}
          onChange={(event) => setScore(Number(event.target.value))}
        />
      </label>

      <p>
        <button
          // Validate in code too; input attributes alone aren't enough.
          disabled={!Number.isSafeInteger(score) || score < 0}
          onClick={sendChallenge}
        >
          Send score
        </button>
      </p>
    </main>
  )
}