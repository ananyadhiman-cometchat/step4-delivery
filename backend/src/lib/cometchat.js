const COMETCHAT_APP_ID = process.env.COMETCHAT_APP_ID;
const COMETCHAT_REGION = process.env.COMETCHAT_REGION || 'us';
const COMETCHAT_REST_API_KEY = process.env.COMETCHAT_REST_API_KEY;

function configured() {
  return !!(COMETCHAT_APP_ID && COMETCHAT_REST_API_KEY);
}

async function ccFetch(method, path, body) {
  const url = `https://${COMETCHAT_APP_ID}.api-${COMETCHAT_REGION}.cometchat.io/v3${path}`;
  const res = await fetch(url, {
    method,
    headers: {
      'Content-Type': 'application/json',
      apikey: COMETCHAT_REST_API_KEY,
    },
    ...(body !== undefined && { body: JSON.stringify(body) }),
  });

  const json = await res.json().catch(() => ({}));

  if (!res.ok) {
    const err = new Error(`CometChat ${method} ${path}: ${json?.error?.code ?? res.status}`);
    err.ccCode = json?.error?.code ?? String(res.status);
    err.status = res.status;
    throw err;
  }

  return json;
}

async function createAuthToken(uid) {
  const data = await ccFetch('POST', `/users/${uid}/auth_tokens`, {});
  return data?.data?.authToken ?? null;
}

// Upsert user + return auth token. Creates on first call; falls back to update+token on duplicate.
async function provisionUser(uid, name, role, avatarUrl = null) {
  if (!configured()) return '';
  try {
    const body = { uid, name, tags: [role], withAuthToken: true };
    if (avatarUrl) body.avatar = avatarUrl;
    const data = await ccFetch('POST', '/users', body);
    return data?.data?.authToken ?? '';
  } catch (err) {
    // ERR_BAD_REQUEST is returned for duplicate UIDs
    if (err.status === 400 || err.ccCode === 'ERR_BAD_REQUEST') {
      const upd = { name, tags: [role] };
      if (avatarUrl) upd.avatar = avatarUrl;
      await ccFetch('PUT', `/users/${uid}`, upd).catch(() => {});
      return (await createAuthToken(uid)) ?? '';
    }
    console.error('[cometchat] provisionUser %s: %s', uid, err.message);
    return '';
  }
}

// Get a fresh auth token for an existing user; falls back to provisionUser if the user is missing.
async function getAuthToken(uid, name, role, avatarUrl = null) {
  if (!configured()) return '';
  try {
    return (await createAuthToken(uid)) ?? '';
  } catch (err) {
    if (err.ccCode === 'ERR_UID_NOT_FOUND' || err.status === 404) {
      return provisionUser(uid, name, role, avatarUrl);
    }
    console.error('[cometchat] getAuthToken %s: %s', uid, err.message);
    return '';
  }
}

// Send a text message on behalf of `fromUid` to `toUid` (user conversation). Creates the conversation if
// it doesn't exist — used to seed demo chats between the app's demo accounts so they have chats to open/call.
async function sendMessage(fromUid, toUid, text) {
  if (!configured()) return null;
  const url = `https://${COMETCHAT_APP_ID}.api-${COMETCHAT_REGION}.cometchat.io/v3/messages`;
  try {
    const res = await fetch(url, {
      method: 'POST',
      headers: {
        'Content-Type': 'application/json',
        apikey: COMETCHAT_REST_API_KEY,
        onBehalfOf: fromUid,
      },
      body: JSON.stringify({
        category: 'message', type: 'text',
        data: { text }, receiver: toUid, receiverType: 'user',
      }),
    });
    const json = await res.json().catch(() => ({}));
    if (!res.ok) {
      console.error('[cometchat] sendMessage %s->%s: %s', fromUid, toUid, json?.error?.code ?? res.status);
      return null;
    }
    return json?.data ?? null;
  } catch (err) {
    console.error('[cometchat] sendMessage %s->%s: %s', fromUid, toUid, err.message);
    return null;
  }
}

module.exports = { provisionUser, getAuthToken, sendMessage };
