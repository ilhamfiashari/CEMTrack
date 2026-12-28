// node phone_stills_shoot.mjs <baseUrl> <outDir>: screenshots the four
// pictures of tool/phone_stills_main.dart. Needs Node 22 and Google Chrome.
import { spawn } from 'node:child_process';
import { mkdirSync, rmSync, writeFileSync } from 'node:fs';

const [base, out] = process.argv.slice(2);
const chrome = process.env.CHROME ??
  '/Applications/Google Chrome.app/Contents/MacOS/Google Chrome';
const profile = `${out}/.chrome`;
mkdirSync(out, { recursive: true });
const proc = spawn(chrome, [
  '--headless=new', '--remote-debugging-port=9333', `--user-data-dir=${profile}`,
  '--use-angle=metal', '--enable-gpu', '--hide-scrollbars', '--no-first-run', 'about:blank',
], { stdio: 'ignore' });
const sleep = (ms) => new Promise((r) => setTimeout(r, ms));

let target;
for (let i = 0; i < 50 && !target; i++) {
  await sleep(200);
  try {
    const list = await (await fetch('http://127.0.0.1:9333/json/list')).json();
    target = list.find((t) => t.type === 'page');
  } catch {}
}
const ws = new WebSocket(target.webSocketDebuggerUrl);
await new Promise((r) => ws.addEventListener('open', r));
let id = 0;
const waiting = new Map();
ws.addEventListener('message', (e) => {
  const m = JSON.parse(e.data);
  if (m.id) waiting.get(m.id)?.(m);
  else if (m.method === 'Runtime.consoleAPICalled') console.log('page:', m.params.args.map((a) => a.value ?? a.description).join(' '));
  else if (m.method === 'Runtime.exceptionThrown') console.log('page error:', m.params.exceptionDetails.exception?.description);
});
const send = (method, params = {}) => new Promise((r) => {
  waiting.set(++id, r);
  ws.send(JSON.stringify({ id, method, params }));
});
await send('Runtime.enable');
await send('Emulation.setDeviceMetricsOverride', { width: 1075, height: 1011, deviceScaleFactor: 1, mobile: false });

for (const scene of ['roadside', 'reset']) {
  for (const day of [1, 0]) {
    await send('Page.navigate', { url: `${base}/?scene=${scene}&day=${day}` });
    // Long enough for boats and birds to leave their starting marks; on the
    // small lake the two boats have also passed each other by then.
    await sleep(scene === 'reset' ? 42000 : 20000);
    const shot = await send('Page.captureScreenshot', { format: 'png' });
    const file = `${out}/${scene}_${day ? 'day' : 'night'}.png`;
    writeFileSync(file, Buffer.from(shot.result.data, 'base64'));
    console.log(file);
  }
}
ws.close();
proc.kill();
await sleep(500);
rmSync(profile, { recursive: true, force: true });
