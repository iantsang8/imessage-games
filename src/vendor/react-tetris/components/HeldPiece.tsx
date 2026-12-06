// Adapted from brandly/react-tetris (MIT); see LICENSE and README.md here.
import React from 'react';
import PieceView from './PieceView';
import { Context } from '../context';

export default function HeldPiece(): React.JSX.Element {
  const { heldPiece } = React.useContext(Context);
  return <PieceView piece={heldPiece?.piece} />;
}
