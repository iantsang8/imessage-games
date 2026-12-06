import { useEffect } from 'react'
import type { Dispatch } from 'react'
import type { Action } from '../models/Game'

export type KeyboardMap = Record<string, Action>

// Keep the upstream key-map API without adding the older keymaster dependency.
export function useKeyboardControls(map: KeyboardMap, dispatch: Dispatch<Action>) {
  useEffect(() => {
    function onKeyDown(event: KeyboardEvent) {
      const target = event.target
      if (
        event.ctrlKey || event.metaKey || event.altKey ||
        (target instanceof HTMLElement &&
          (target.isContentEditable || /^(INPUT|TEXTAREA|SELECT)$/.test(target.tagName)))
      ) return

      const key = event.key === ' ' ? 'space' : event.key.toLowerCase().replace('arrow', '')
      const action = map[key]
      if (!action) return
      event.preventDefault() // Arrow keys and Space should play, rather than scroll.
      if (event.repeat && !['MOVE_LEFT', 'MOVE_RIGHT', 'MOVE_DOWN'].includes(action)) return
      dispatch(action)
    }
    window.addEventListener('keydown', onKeyDown)
    return () => window.removeEventListener('keydown', onKeyDown)
  }, [map, dispatch])
}
