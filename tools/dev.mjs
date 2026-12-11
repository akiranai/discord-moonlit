#!/usr/bin/env node
// Talks to Discord (Vesktop) started with `--remote-debugging-port=9223`, for theme work only.
//   node tools/dev.mjs eval '<js expression>'     run a small read-only check in the window
//   node tools/dev.mjs shot <file.png>            picture of the window with all text shown as dots
//                                                 and every picture blurred (nothing private is kept)
//   node tools/dev.mjs hover 300,400              move a pretend pointer there (for the pointer-shift check)
//   node tools/dev.mjs css <file.css>             swap a style sheet in for a quick look (gone on reload)
import { readFileSync, writeFileSync } from 'node:fs';
const PORT = process.env.PORT ?? 9223;
const list = await (await fetch(`http://127.0.0.1:${PORT}/json/list`)).json();
const page = list.find((t) => t.type === 'page' && /discord\.com/.test(t.url));
if (!page) { console.error('Discord window not found on the inspection port.'); process.exit(1); }
const ws = new WebSocket(page.webSocketDebuggerUrl);
await new Promise((ok, no) => { ws.onopen = ok; ws.onerror = no; });
let id = 0; const wait = new Map();
ws.onmessage = (m) => { const d = JSON.parse(m.data); if (wait.has(d.id)) { wait.get(d.id)(d); wait.delete(d.id); } };
const send = (method, params = {}) => new Promise((ok) => { wait.set(++id, ok); ws.send(JSON.stringify({ id, method, params })); });
const evalJs = async (expression) => {
  const r = await send('Runtime.evaluate', { expression, returnByValue: true, awaitPromise: true });
  if (r.result?.exceptionDetails) throw new Error(r.result.exceptionDetails.exception?.description ?? 'error in the window');
  return r.result?.result?.value;
};
const [cmd, arg] = process.argv.slice(2);
const HIDE = `*{-webkit-text-security:disc!important}img,video,canvas,[style*="background-image"],[class*="avatar"] *,[class*="imageWrapper"],[class*="embed"]{filter:blur(18px)!important}`;
if (cmd === 'eval') console.log(JSON.stringify(await evalJs(arg), null, 1));
else if (cmd === 'css') await evalJs(`(()=>{let s=document.getElementById('moonlit-dev')||document.head.appendChild(Object.assign(document.createElement('style'),{id:'moonlit-dev'}));s.textContent=${JSON.stringify(readFileSync(arg, 'utf8'))};})()`);
else if (cmd === 'shot') {
  await evalJs(`document.head.appendChild(Object.assign(document.createElement('style'),{id:'moonlit-hide',textContent:${JSON.stringify(HIDE)}}));new Promise(r=>setTimeout(r,${Number(process.env.WAIT ?? 400)}))`);
  const r = await send('Page.captureScreenshot', { format: 'png' });
  await evalJs(`document.getElementById('moonlit-hide')?.remove()`);
  writeFileSync(arg, Buffer.from(r.result.data, 'base64'));
} else if (cmd === 'hover') {
  const [x, y] = arg.split(',').map(Number);
  await send('Input.dispatchMouseEvent', { type: 'mouseMoved', x, y });
} else console.error('eval | shot | css | hover x,y');
ws.close();
