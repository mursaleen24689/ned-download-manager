const crypto = require('node:crypto');
const fs = require('node:fs');
const path = require('node:path');

const MAX_FREE_DOWNLOADS = 3;
const SECRET = 'NED-METALLURGY-ZIA-UL-MURSALEEN-2026-KEY-V1';

function computeSignature(idHex) {
  return crypto
    .createHmac('sha256', SECRET)
    .update(idHex.toUpperCase())
    .digest('hex')
    .slice(0, 8)
    .toUpperCase();
}

function normalizeKey(rawKey) {
  return String(rawKey || '').trim().toUpperCase().replace(/\s+/g, '');
}

function verifyKey(rawKey) {
  const key = normalizeKey(rawKey);
  const match = /^NEDDM-([A-F0-9]{4})-([A-F0-9]{4})-([A-F0-9]{4})-([A-F0-9]{4})$/.exec(key);
  if (!match) return false;
  const idHex = match[1] + match[2];
  const sigHex = match[3] + match[4];
  const expected = computeSignature(idHex);
  const a = Buffer.from(sigHex, 'utf8');
  const b = Buffer.from(expected, 'utf8');
  if (a.length !== b.length) return false;
  return crypto.timingSafeEqual(a, b);
}

function createLicenseManager(dataDirectory) {
  const filePath = path.join(dataDirectory, 'license.json');
  let state = {
    activated: false,
    key: null,
    freeDownloadsUsed: 0,
    activatedAt: null,
  };

  function load() {
    try {
      const raw = JSON.parse(fs.readFileSync(filePath, 'utf8'));
      state = {
        activated: Boolean(raw.activated && verifyKey(raw.key)),
        key: raw.key || null,
        freeDownloadsUsed: Math.max(0, Number(raw.freeDownloadsUsed) || 0),
        activatedAt: raw.activatedAt || null,
      };
    } catch {
      // Fresh install or missing file keeps default trial state.
    }
  }

  function save() {
    fs.mkdirSync(dataDirectory, { recursive: true });
    fs.writeFileSync(filePath, JSON.stringify(state, null, 2), 'utf8');
  }

  load();

  return {
    MAX_FREE_DOWNLOADS,
    getStatus() {
      const remaining = state.activated ? Infinity : Math.max(0, MAX_FREE_DOWNLOADS - state.freeDownloadsUsed);
      return {
        activated: state.activated,
        key: state.activated ? state.key : null,
        freeDownloadsUsed: state.freeDownloadsUsed,
        maxFreeDownloads: MAX_FREE_DOWNLOADS,
        remainingFreeDownloads: remaining,
        activatedAt: state.activatedAt,
      };
    },
    isActivated() {
      return state.activated;
    },
    canDownload() {
      return state.activated || state.freeDownloadsUsed < MAX_FREE_DOWNLOADS;
    },
    recordDownload() {
      if (state.activated) return;
      state.freeDownloadsUsed += 1;
      save();
    },
    activate(rawKey) {
      const key = normalizeKey(rawKey);
      if (!verifyKey(key)) {
        return { ok: false, error: 'Invalid activation key. Please check the key and try again.' };
      }
      state.activated = true;
      state.key = key;
      state.activatedAt = new Date().toISOString();
      save();
      return { ok: true, status: this.getStatus() };
    },
  };
}

module.exports = { createLicenseManager, verifyKey, computeSignature, MAX_FREE_DOWNLOADS };
