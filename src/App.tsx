import { useState } from 'react'
import FallingBlocks from './games/FallingBlocks'
import MessagingMock from './dev/MessagingMock'
import './App.css'

export default function App() {
  const [screen, setScreen] = useState<'game' | 'messages'>('game')

  return (
    <>
      <nav className="test-nav" aria-label="Test screens">
        <button aria-pressed={screen === 'game'} onClick={() => setScreen('game')}>Game test</button>
        <button aria-pressed={screen === 'messages'} onClick={() => setScreen('messages')}>Messaging mock</button>
      </nav>
      {/* Leaving the game cleans up its timer and keyboard listeners. */}
      {screen === 'game' ? <FallingBlocks /> : <MessagingMock />}
    </>
  )
}
