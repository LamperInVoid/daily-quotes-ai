const assert = require('node:assert/strict');
const { createServer } = require('node:http');
const { setTimeout: delay } = require('node:timers/promises');
const { initializeApp, deleteApp } = require('firebase-admin/app');
const { getFirestore } = require('firebase-admin/firestore');

const project = 'demo-daily-quotes';
const authUrl = 'http://127.0.0.1:9099/identitytoolkit.googleapis.com/v1/accounts:signUp?key=demo-key';
const documents = `http://127.0.0.1:8080/v1/projects/${project}/databases/(default)/documents`;
const commit = `${documents}:commit`;
const callable = `http://127.0.0.1:5001/${project}/us-central1/dailyQuote`;
const day = new Date().toISOString().slice(0, 10);
const calls = [];
const mock = createServer(async (request, response) => {
  let body = '';
  for await (const chunk of request) body += chunk;
  const prompt = JSON.parse(body).messages[0].content;
  calls.push(prompt);
  if (prompt.includes('Growth')) {
    response.writeHead(503).end();
    return;
  }
  if (prompt.includes('Calm')) await delay(2200);
  if (prompt.includes('Focus')) await delay(450);
  response.writeHead(200, {'Content-Type': 'application/json'}).end(JSON.stringify({
    choices: [{message: {content: 'A small step still moves you forward.'}}],
  }));
});

async function request(url, {token, body, method = 'GET'} = {}) {
  const response = await fetch(url, {
    method,
    headers: {...(token && {Authorization: `Bearer ${token}`}), 'Content-Type': 'application/json'},
    body: body === undefined ? undefined : JSON.stringify(body),
    signal: AbortSignal.timeout(30000),
  });
  assert.match(response.headers.get('content-type') || '', /application\/json/i,
    `Expected JSON from ${method} ${new URL(url).pathname} (HTTP ${response.status})`);
  return {status: response.status, data: await response.json()};
}

async function account(label) {
  const result = await request(authUrl, {
    method: 'POST', body: {email: `${label}@example.test`, password: 'Emulator-only-123', returnSecureToken: true},
  });
  assert.equal(result.status, 200);
  return result.data;
}

function generate(category, token) {
  return request(callable, {method: 'POST', token, body: {data: {category}}});
}

async function main() {
  assert.equal(process.env.FIRESTORE_EMULATOR_HOST, '127.0.0.1:8080');
  await new Promise((resolve, reject) => mock.once('error', reject).listen(5055, '127.0.0.1', resolve));
  const app = initializeApp({projectId: project});
  const db = getFirestore(app);
  try {
    const owner = await account('owner');
    const other = await account('other');
    const favorite = `users/${owner.localId}/favorites/example`;
    const write = {writes: [{
      update: {
        name: `projects/${project}/databases/(default)/documents/${favorite}`,
        fields: {quote: {stringValue: 'Test quote'}, category: {stringValue: 'Focus'}},
      },
      updateTransforms: [{fieldPath: 'createdAt', setToServerValue: 'REQUEST_TIME'}],
    }]};
    assert.equal((await request(commit, {method: 'POST', token: other.idToken, body: write})).status, 403);
    assert.equal((await request(commit, {method: 'POST', token: owner.idToken, body: write})).status, 200);
    assert.equal((await request(`${documents}/${favorite}`, {token: owner.idToken})).status, 200);
    assert.equal((await request(`${documents}/${favorite}`, {token: other.idToken})).status, 403);
    assert.equal((await request(`${documents}/${favorite}`, {token: other.idToken, method: 'DELETE'})).status, 403);
    assert.equal((await generate('Focus')).data.error.status, 'UNAUTHENTICATED');

    const concurrent = await Promise.all([generate('Focus', owner.idToken), generate('Focus', other.idToken)]);
    assert(concurrent.some(result => result.data.result?.quote));
    assert.equal(calls.filter(prompt => prompt.includes('Focus')).length, 1);
    assert.equal((await request(`${documents}/dailyQuotes/${day}_Focus`, {token: owner.idToken})).status, 403);
    assert.equal((await generate('Focus', owner.idToken)).status, 200);
    assert.equal(calls.filter(prompt => prompt.includes('Focus')).length, 1);

    await db.collection('generationQuota').doc(`${owner.localId}_${day}`).set({count: 4});
    assert.equal((await generate('Motivation', owner.idToken)).data.error.status, 'RESOURCE_EXHAUSTED');
    for (const category of ['Growth', 'Calm']) {
      assert.equal((await generate(category, other.idToken)).data.error.status, 'UNAVAILABLE');
      assert.equal((await db.collection('dailyQuotes').doc(`${day}_${category}`).get()).data().quote, undefined);
    }
    assert.equal((await request(`${documents}/${favorite}`, {token: owner.idToken, method: 'DELETE'})).status, 200);
    console.log('PASS: emulator auth, owner access, server cache, quota, concurrency, provider failure and timeout');
  } finally {
    mock.closeAllConnections();
    mock.close();
    await db.terminate();
    await deleteApp(app);
  }
}

main().catch(error => { console.error(error); process.exitCode = 1; });
