// Adapted from brandly/react-tetris (MIT); see LICENSE and README.md here.
import React from 'react';
import { init } from './models/Game';
import type { Game } from './models/Game';
export const Context = React.createContext<Game>(init());
