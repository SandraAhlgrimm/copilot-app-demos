import React, { useEffect, useState } from 'react';
import { createRoot } from 'react-dom/client';
import './style.css';

async function request(path, options) {
  const response = await fetch(path, options);
  const data = await response.json();
  if (!response.ok) throw new Error(data.error ?? `Request failed (${response.status})`);
  return data;
}

function App() {
  const [game, setGame] = useState(null);
  const [player, setPlayer] = useState('blue');
  const [busy, setBusy] = useState(false);
  const [error, setError] = useState('');
  useEffect(() => {
    request('/api/game').then(setGame, (failure) => setError(failure.message));
  }, []);

  async function toss(target) {
    setBusy(true);
    setError('');
    try {
      setGame(await request('/api/throws', {
        method: 'POST',
        headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify({ player, target }),
      }));
    } catch (failure) {
      setError(failure.message);
    } finally {
      setBusy(false);
    }
  }

  return <main>
    <h1>Ring Toss</h1>
    <p>First to 21 wins. Consecutive center throws earn a streak bonus.</p>
    <div className="scores" aria-live="polite">
      <div className="blue">Blue <strong>{game?.scores.blue ?? '-'}</strong></div>
      <div className="orange">Orange <strong>{game?.scores.orange ?? '-'}</strong></div>
    </div>
    {game?.winner && <p role="status" className="winner">{game.winner} wins!</p>}
    {error && <p role="alert">{error}</p>}
    <fieldset disabled={!game || busy || Boolean(game.winner)}>
      <legend>Record a throw</legend>
      <label>Player <select value={player} onChange={(event) => setPlayer(event.target.value)}>
        <option value="blue">Blue</option><option value="orange">Orange</option>
      </select></label>
      <div className="buttons">
        <button onClick={() => toss('miss')}>Miss</button>
        <button onClick={() => toss('outer')}>Outer ring</button>
        <button onClick={() => toss('center')}>Center ring</button>
      </div>
    </fieldset>
    <p>{game?.throws.length ?? 0} throws recorded</p>
  </main>;
}

createRoot(document.getElementById('root')).render(<App />);
