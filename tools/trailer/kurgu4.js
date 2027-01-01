// Dördüncü tanıtım videosu: "Bedeninden çık. Ama fazla oyalanma." Tek fikir: ruh bedenden ayrılır, beden savunmasız kalır.
// Açılışta Yutpa alp'i yutar ve kesilir; final aynı çekimin kaldığı yerden sürer: ruh karından çıkar, beden kusulur.
// Sıra: cek.sh -s sahne <çekimler>; yazi.gd; kurgu4.js zaman; muzik4.gd -- <kanal>; kurgu4.js [taslak | 4k] [en|tr]. ffmpeg gerekir.
// Çıktı build/tanitim/KUT-trailer-en.mp4 ve KUT-tanitim-tr.mp4; 4k: aynı adla -4k (ham çekimden tam kat, en yakın komşu; sesi hazır ses4.wav)
const { execFile, spawnSync } = require('child_process');
const fs = require('fs');
const D = 'build/tanitim/', HAM = D + 'ham4/', TMP = D + 'parca4/', FPS = 60, B = 0.5; // B: bir vuruş, sn (120 vuruş/dk)

// Çekimin içindeki anlar çekimin günlüğünden okunur: çekim yenilenince kurgu kaymaz
const marks = (id) => Object.fromEntries([...fs.readFileSync(`${HAM}${id}.log`, 'utf8').matchAll(/^AN (\S+) ([\d.]+)/gm)].map((m) => [m[1], +m[2]]).reverse());
const M = new Proxy({}, { get: (o, id) => (o[id] ??= marks(id)) });

// {id, from: kaynaktaki sn, beats: vuruş, v: hız, n: ad, k: kadraj [sol, üst, genişlik], r: renk, db: dünya sesi, in/out: kararma sn, ek: öncekinin devamı, ruh: [çıkış, dönüş] kaynaktaki sn}
const Y = M.yutma, K = M.kalkan, KE = M.kemer, BE = M.bedel, A = M.al_ruh;
const SHOTS = [
  { id: 'yutma', n: 'kanca', from: Y.basla + 0.1, beats: 5, db: 5 },
  { n: 'soz1', beats: 3 },
  { id: 'kalkan', from: K.seker + 0.02, beats: 8, db: 5, k: [120, 250, 1280], ruh: [K.ruh, K.don] },
  { id: 'kemer', from: KE.ruh - 0.5, beats: 5, db: 4, k: [300, 250, 1280], ruh: [KE.ruh, KE.don] },
  { id: 'bedel', from: BE.vuruldu - 2.55, beats: 6, db: 5, ruh: [BE.ruh, BE.vuruldu] },
  { n: 'soz2', beats: 3 },
  { id: 'bozkir', from: 3.3, beats: 6, in: 0.35, db: 2, r: 'eq=contrast=1.12:brightness=-0.05:saturation=1.2' },
  { id: 'kapma', from: M.kapma.isirdi - 1.1, beats: 2.2, db: 5 }, // Dişler müziğin vuruşunda geçer, çekiş sonrakinde başlar
  { id: 'kapma', n: 'kapma2', from: M.kapma.isirdi, beats: 1.8, v: 1.25, db: 5, ek: true },
  { id: 'sayim', from: M.sayim.koklar - 1.2, beats: 6, db: 6, k: [180, 190, 1440] },
  { id: 'al_ruh', n: 'al1', from: A.basla + 0.06, beats: 2, db: 4 },
  { id: 'al_ruh', n: 'al2', from: A.atildi - 0.36, beats: 6, db: 5, ruh: [A.ruh, A.don] },
  { id: 'kus', from: 11.2, beats: 3, db: 4, k: [290, 260, 1280], r: 'eq=brightness=0.05:contrast=1.15:saturation=1.15' },
  { id: 'sicrayis', from: M.sicrayis.indi - 0.65, beats: 3, db: 5 },
  { id: 'avuc', from: M.avuc.avuc - 0.55, beats: 2, db: 5 },
  { id: 'savus', from: 1.08, beats: 1, db: 5 },
  { id: 'cember', from: 2.9, beats: 1, db: 4, k: [260, 330, 1280] },
  { id: 'hortum', from: 2.9, beats: 1, db: 4, k: [400, 330, 1280] },
  { id: 'boz_kurt', from: 3.4, beats: 1, db: 4, k: [420, 360, 1280] },
  { id: 'yutma', n: 'son1', from: Y.ruh - 1.05, beats: 3, db: 3, ruh: [Y.ruh, 99] },
  { id: 'yutma', n: 'son2', from: Y.ruh + 0.45, beats: 2, v: Y.kopar - Y.ruh - 0.45, db: 2, ruh: [0, 99] },
  { id: 'yutma', n: 'son3', from: Y.kopar, beats: 5, db: 6, ruh: [0, Y.don] },
  { n: 'sus', beats: 1 },
  { id: 'logo', from: 0.6, beats: 11, in: 0.5, out: 0.8 },
];
const at = {}, spirit = []; let t = 0;
const cuts = SHOTS.map((s) => {
  const c = { ...s, n: s.n || s.id, start: t, dur: s.beats * B, v: s.v || 1 };
  t += c.dur; at[c.n] = c.start;
  if (s.ruh) {
    const [a, b] = s.ruh.map((x) => Math.min(Math.max(c.start + (x - s.from) / c.v, c.start), c.start + c.dur));
    if (b > a) spirit.push([a, b]);
  }
  return c;
});
const END = t;
const SAY = { // ad → [giriş, çıkış]
  soz1: [at.soz1 + 0.12, at.kalkan], soz2: [at.soz2 + 0.12, at.bozkir], tur: [at.bozkir + 0.45, at.kapma - 0.1], son: [at.logo + 0.7, END],
};
if (process.argv.includes('zaman')) {
  const src = (n, x) => { const c = cuts.find((q) => q.n === n); return c.start + (x - c.from) / c.v; };
  const hit = { // Görüntüdeki darbeler: müzik bunlara vurur
    yutma: src('kanca', Y.yuttu), koparma1: src('kalkan', K.kopar), bitirme: src('kalkan', K.don + 0.22), dugum: src('kemer', KE.kopar), isirik: src('bedel', BE.vuruldu),
    gozler: [20, 50, 71, 95].map((f) => at.kapma + f / FPS - 0.08), koklar: src('sayim', M.sayim.koklar), dokunus: src('sayim', M.sayim.koklar + 1.3),
    inis: src('sicrayis', M.sicrayis.indi), koparma2: src('al2', A.kopar), koparma3: at.son3, vurus: src('son3', Y.vurus + 0.42),
  };
  fs.writeFileSync(D + 'zaman4.json', JSON.stringify({ at, end: END, spirit, hit, cuts: cuts.filter((c) => !c.ek).map((c) => ({ n: c.n, start: c.start })) }, null, 1));
  console.log(END, JSON.stringify({ at, spirit, hit })); return;
}

const ff = (args) => new Promise((ok, no) => execFile('ffmpeg', ['-v', 'error', '-y', ...args.map(String)], { maxBuffer: 1 << 26 }, (e, _, err) => e ? no(err || e) : ok()));
const draft = process.argv.includes('taslak'), onlySound = process.argv.includes('ses');
const big = process.argv.includes('4k'), k4 = big ? 2 : 1, W = 1920 * k4, H = 1080 * k4, PARTS = big ? D + 'parca4k/' : TMP;
const langs = ['en', 'tr'].filter((l) => process.argv.includes(l)); if (!langs.length) langs.push('en', 'tr');
fs.mkdirSync(PARTS, { recursive: true });

// 1) Her çekim kendi parçası olur; değişmeyen yeniden işlenmez
async function part(c) {
  const out = `${PARTS}${c.n}.mkv`, n = Math.round(c.dur * FPS), src = c.id && `${HAM}${c.id}.avi`;
  const key = JSON.stringify([c.id, c.from, c.dur, c.v, c.k, c.r, c.db, c.in, c.out, src && fs.statSync(src).mtimeMs, 2]);
  if (fs.existsSync(out) && fs.existsSync(out + '.key') && fs.readFileSync(out + '.key', 'utf8') === key) return;
  const enc = ['-c:v', 'libx264', '-preset', 'ultrafast', '-crf', 8, '-threads', 3, '-c:a', 'pcm_s16le', '-frames:v', n, out];
  if (!c.id) await ff(['-f', 'lavfi', '-i', `color=black:s=${W}x${H}:r=60,format=yuv444p`, '-f', 'lavfi', '-i', 'anullsrc=r=48000:cl=stereo', '-t', c.dur, ...enc]);
  else {
    const v = ['scale=in_range=full:out_range=tv:out_color_matrix=bt709', 'format=yuv444p'];
    if (c.k) v.push(`crop=${c.k[2]}:${c.k[2] * 9 / 16}:${c.k[0]}:${c.k[1]},scale=${W}:${H}:flags=neighbor`);
    else if (big) v.push(`scale=${W}:${H}:flags=neighbor`);
    if (c.r) v.push(c.r);
    v.push(`setpts=(PTS-STARTPTS)/${c.v}`, 'fps=60', 'setsar=1', 'tpad=stop_mode=clone:stop_duration=1');
    if (c.in) v.push(`fade=t=in:d=${c.in}`);
    if (c.out) v.push(`fade=t=out:st=${c.dur - c.out}:d=${c.out}`);
    await ff(['-ss', c.from, '-t', c.dur * c.v + 0.3, '-i', src, '-vf', v.join(','),
      '-af', `aresample=48000,aformat=channel_layouts=stereo,${c.v !== 1 ? `atempo=${c.v},` : ''}volume=${c.db || 0}dB,apad,atrim=0:${c.dur},afade=t=in:d=${c.ek ? 0.002 : 0.02},afade=t=out:st=${c.dur - 0.04}:d=0.04`, ...enc]);
  }
  fs.writeFileSync(out + '.key', key);
}

// Müziğin yükselişi: [sn, dB]
const RISE = [[0, 0], [at.kalkan, -3.5], [at.kemer, -3.5], [at.bedel, -2.5], [at.soz2, -1], [at.bozkir, -1.5], [at.kapma, 0], [at.sayim - 0.02, 0.5], [at.sayim, -2], [at.al1 - 0.05, -1.5], [at.al1, -0.5], [at.kus, 0.5], [at.son1 - 0.05, 1.5], [at.son1, -2], [at.son3 - 0.02, 0], [at.son3, 1.5], [at.logo, -2], [END, -3]];
const rise = RISE.slice(1).reduceRight((rest, [t1, d1], i) => `if(lt(t,${t1}),${RISE[i][1]}+${d1 - RISE[i][1]}*(t-${RISE[i][0]})/${t1 - RISE[i][0]},${rest})`, '-3');

async function soundtrack() {
  const inputs = cuts.flatMap((c) => ['-i', `${TMP}${c.n}.mkv`]), k = cuts.length, f = [];
  f.push(`${cuts.map((_, i) => `[${i}:a]`).join('')}concat=n=${k}:v=0:a=1,volume=-2dB,asplit[d1][d2]`);
  for (const id of ['davul', 'kopuz_sol', 'kopuz_sag', 'hava']) inputs.push('-i', `${D}muzik4_${id}.wav`);
  f.push(`[${k}:a]aresample=48000,volume=-1dB,pan=stereo|c0=c0|c1=c0[s0]`, `[${k + 1}:a]aresample=48000,volume=-7dB,pan=stereo|c0=0.95*c0|c1=0.4*c0[s1]`,
    `[${k + 2}:a]aresample=48000,volume=-8dB,pan=stereo|c0=0.4*c0|c1=0.95*c0[s2]`, `[${k + 3}:a]aresample=48000,volume=-8dB,asplit[h1][h2]`, '[h2]adelay=17[h3]', '[h1][h3]join=inputs=2:channel_layout=stereo[s3]',
    `[s0][s1][s2][s3]amix=inputs=4:normalize=0,apad,atrim=0:${END},volume='pow(10,(${rise})/20)':eval=frame[m0]`,
    '[m0][d2]sidechaincompress=threshold=0.12:ratio=3:attack=8:release=200[m]', `[d1][m]amix=inputs=2:normalize=0,afade=t=out:st=${END - 1}:d=1,atrim=0:${END}[a]`);
  const wav = D + 'ses4.wav';
  await ff([...inputs, '-filter_complex', f.join(';'), '-map', '[a]', '-c:a', 'pcm_f32le', wav]);
  const log = spawnSync('ffmpeg', ['-hide_banner', '-nostats', '-i', wav, '-af', 'ebur128', '-f', 'null', '-']).stderr.toString();
  const loud = Number(log.match(/I:\s+(-?[\d.]+) LUFS/g).pop().match(/-?[\d.]+/)[0]);
  fs.writeFileSync(D + 'ses4.json', JSON.stringify(loud)); // 4K aynı sesi aynı gürlükte kullanır
  return [wav, loud];
}

async function picture(lang) {
  const inputs = cuts.flatMap((c) => ['-i', `${PARTS}${c.n}.mkv`]), k = cuts.length, out = `${D}goruntu4${big ? 'k' : ''}-${lang}.mp4`;
  const f = [`${cuts.map((_, i) => `[${i}:v]`).join('')}concat=n=${k}:v=1:a=0,settb=1/60,setpts=N[z0]`];
  Object.entries(SAY).forEach(([id, [a, b]], j) => {
    inputs.push('-loop', 1, '-framerate', 60, '-t', b - a, '-i', `${D}yazi/4${big ? 'k' : ''}_${id}_${lang}.png`);
    const quick = id.startsWith('soz');
    f.push(`[${k + j}:v]scale=out_range=tv:out_color_matrix=bt709,format=yuva444p,fade=t=in:d=${quick ? 0.15 : 0.5}:alpha=1${id === 'son' ? `,fade=t=out:st=${b - a - 0.8}:d=0.8:alpha=1` : `,fade=t=out:st=${b - a - 0.2}:d=0.2:alpha=1`},setpts=PTS+${a}/TB[y${j}]`,
      `[z${j}][y${j}]overlay=eof_action=pass:format=yuv444[z${j + 1}]`);
  });
  f.push(`[z${Object.keys(SAY).length}]trim=0:${END},format=yuv420p${draft ? ',scale=960:-2' : ''}[v]`);
  await ff([...inputs, '-filter_complex', f.join(';'), '-map', '[v]', '-c:v', 'libx264', '-preset', draft ? 'veryfast' : big ? 'fast' : 'medium', '-crf', draft ? 22 : 16, '-threads', big ? 0 : 4, '-r', 60,
    '-colorspace', 'bt709', '-color_primaries', 'bt709', '-color_trc', 'bt709', '-color_range', 'tv', out]);
  return out;
}

(async () => {
  const queue = [...cuts];
  await Promise.all([1, 2, 3].map(async () => { while (queue.length) await part(queue.shift()); }));
  const [[wav, loud], ...pictures] = await Promise.all([big ? [D + 'ses4.wav', JSON.parse(fs.readFileSync(D + 'ses4.json', 'utf8'))] : soundtrack(), ...langs.map((l) => onlySound ? `${D}goruntu4-${l}.mp4` : picture(l))]);
  await Promise.all(langs.map((l, i) => ff(['-i', pictures[i], '-i', wav, '-map', '0:v', '-map', '1:a', '-c:v', 'copy',
    '-af', `volume=${-14 - loud}dB,aresample=192000,alimiter=limit=0.8:attack=4:release=80:level=0,aresample=48000`, '-c:a', 'aac', '-b:a', '256k', '-movflags', '+faststart',
    D + (draft ? `taslak4-${l}.mp4` : `${l === 'en' ? 'KUT-trailer-en' : 'KUT-tanitim-tr'}${big ? '-4k' : ''}.mp4`)])));
  console.log('Süre', END, 'ham gürlük', loud);
})().catch((e) => { console.error(String(e).slice(0, 3000)); process.exit(1); });
