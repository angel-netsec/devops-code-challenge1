import React, { useCallback, useEffect, useState } from 'react';
import './App.css';
import config from './config';

function App() {
  const [id, setId] = useState();
  const [error, setError] = useState();

  const getId = useCallback(async () => {
    setId(undefined);
    setError(undefined);
    try {
      const resp = await fetch(config.backendUrl, { cache: 'no-store' });
      if (!resp.ok) throw new Error(`HTTP ${resp.status}`);
      setId((await resp.json()).id);
    } catch (e) {
      setError(e.message);
    }
  }, []);

  useEffect(() => { getId(); }, [getId]);

  return (
    <div className="App">
      <h2>Frontend → Backend check</h2>
      <p>Backend URL: <code>{config.backendUrl}</code></p>
      {!id && !error && <p>Fetching...</p>}
      {error && <p style={{ color: 'red' }}>FAILED: {error}</p>}
      {id && <p><b style={{ color: 'green' }}>SUCCESS:</b> {id}</p>}
      <button onClick={getId}>Retry</button>
    </div>
  );
}

export default App;

