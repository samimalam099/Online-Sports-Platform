async function test() {
  const accounts = [
    { id: 'admin@playxera.com', p: 'Admin@123456', role: 'ADMIN' },
    { id: 'player@playxera.com', p: 'Player@123456', role: 'PLAYER' },
    { id: 'groundowner@playxera.com', p: 'Ground@123456', role: 'GROUND_OWNER' },
    { id: 'coach@playxera.com', p: 'Coach@123456', role: 'COACH' },
    { id: 'academy.owner@playxera.com', p: 'Admin@123456', role: 'ORGANIZER' },
  ];

  for (const acc of accounts) {
    const res = await fetch('http://127.0.0.1:3000/api/v1/auth/login', {
      method: 'POST',
      headers: { 'Content-Type': 'application/json' },
      body: JSON.stringify({ identifier: acc.id, password: acc.p }),
    });
    const data = await res.json();
    console.log(`${acc.role} (${acc.id}): HTTP ${res.status} => Success: ${data.success}`);
  }
}
test();
