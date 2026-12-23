// Small helpers shared by the Article Finder, Spec Library, Leak Tracker, Title Generator and Converter.
const $ = s => document.querySelector(s);
const esc = s => String(s ?? '').replace(/[&<>"']/g, c => ({ '&': '&amp;', '<': '&lt;', '>': '&gt;', '"': '&quot;', "'": '&#39;' }[c]));
const store = { get(k) { try { return JSON.parse(localStorage.getItem(k)) || {}; } catch (e) { return {}; } }, set(k, v) { try { localStorage.setItem(k, JSON.stringify(v)); } catch (e) {} } };
let toastTimer;
function toast(m) { let e = $('#toast'); if (!e) { e = document.createElement('div'); e.id = 'toast'; e.className = 'toast'; e.setAttribute('role', 'status'); document.body.append(e); } requestAnimationFrame(() => { e.textContent = m; e.classList.add('on'); }); clearTimeout(toastTimer); toastTimer = setTimeout(() => e.classList.remove('on'), 2800); }
// Copies text, plus a formatted version when html is given. Shows "Copied" on the button.
async function copy(btn, text, html) {
  try {
    if (html && window.ClipboardItem) await navigator.clipboard.write([new ClipboardItem({ 'text/plain': new Blob([text], { type: 'text/plain' }), 'text/html': new Blob([html], { type: 'text/html' }) })]);
    else await navigator.clipboard.writeText(text);
    if (btn && !btn.classList.contains('done')) { const o = btn.textContent; btn.textContent = 'Copied'; btn.classList.add('done'); setTimeout(() => { btn.textContent = o; btn.classList.remove('done'); }, 1500); }
    return true;
  } catch (e) { toast('Your browser blocked copying. Select the text and copy it instead.'); return false; }
}

/* ---------- Google Sheets, read as CSV (Spec Library and Leak Tracker) ---------- */
function csv(t) { const rows = []; let row = [], f = '', q = false; for (let i = 0; i < t.length; i++) { const c = t[i]; if (q) { if (c === '"') { if (t[i + 1] === '"') { f += '"'; i++; } else q = false; } else f += c; } else if (c === '"') q = true; else if (c === ',') { row.push(f); f = ''; } else if (c === '\n') { row.push(f); rows.push(row); row = []; f = ''; } else if (c !== '\r') f += c; } if (f || row.length) { row.push(f); rows.push(row); } return rows; }
function parseLink(s) { s = s.trim(); const m = s.match(/\/d\/([\w-]{25,})/) || s.match(/^([\w-]{25,})$/), g = s.match(/[#&?]gid=(\d+)/); return m ? { id: m[1], gid: g ? g[1] : '0' } : null; }
// A copied sheet link often has no tab number, and tab 0 may not exist: then read the first tab.
async function getCsv(id, gid) {
  const base = `https://docs.google.com/spreadsheets/d/${encodeURIComponent(id)}/export?format=csv`;
  const get = async u => { const r = await fetch(u, { cache: 'no-store' }); if (!r.ok) throw new Error(r.status); const t = await r.text(); if (/^\s*</.test(t)) throw new Error('not csv'); return t; };
  try { return await get(`${base}&gid=${encodeURIComponent(gid)}`); } catch (e) { if (gid !== '0') throw e; return get(base); }
}
