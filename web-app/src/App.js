import React from 'react';

function App() {
  // 환경변수 예시 (Azure Web App에서 설정됨)
  const apiUrl = process.env.REACT_APP_API_URL || 'http://localhost:7071';
  const environment = process.env.REACT_APP_ENVIRONMENT || 'development';

  return (
    <div style={{ textAlign: 'center', marginTop: '50px' }}>
      <h1>Hello World from Azure Web App!</h1>
      <p>Environment: {environment}</p>
      <p>API URL: {apiUrl}</p>
    </div>
  );
}

export default App;
