// Small helpers shared by the Article Finder, Spec Library and Converter.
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
