// Adapted from brandly/react-tetris (MIT); see LICENSE and README.md here.
import React from 'react';
import PieceView from './PieceView';
import { Context } from '../context';

export default function PieceQueue(): React.JSX.Element {
  const { queue } = React.useContext(Context);
  return (
    <div>
      {queue.queue.map((piece, i) => (
        <PieceView piece={piece} key={i} />
      ))}
    </div>
  );
}
