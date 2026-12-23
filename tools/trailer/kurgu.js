// Tanıtım videosunun kurgusu: çekimleri keser, geçişleri, yazıları ve müziği ekler. Çalıştırma: node tools/trailer/kurgu.js [sessiz|ses]
// Önce: tools/trailer/cek.sh <çekimler>, yazi.gd, muzik.gd. ffmpeg gerekir. Çıktı build/tanitim/KUT-tanitim-v3.mp4
const { execFile, execFileSync } = require('child_process');
const fs = require('fs'), os = require('os');
const D = 'build/tanitim/', HAM = D + 'ham2/', TMP = D + 'parca/', FPS = 60;
const B = 0.5; // Müziğin bir vuruşu, sn (120 vuruş/dk). Bütün kesmeler yarım vuruşa oturur
const TAM = [0, 0, 1920]; // Kadraj: [sol, üst, genişlik], 16:9; kaynak 1920×1080
const KARARMA = ['fadeblack', 0.8], ERIME = ['fade', 0.5], SILME = ['smoothleft', 0.4]; // SILME: oyunun bölge geçişi gibi, gidiş yönünde
// ad, kaynağın başladığı sn, vuruş, {n: aynı çekim ikinci kez kullanılınca adı, r: renk süzgeci, k: kadraj, k2: varılan kadraj, g: girişteki geçiş, s: sinema şeridi, db: dünya sesi}
const SHOTS = [
  ['albasti', 1.9, 2, { n: 'on1' }], // Açılış: üç boss, üç vuruş
  ['tepegoz', 6.7, 2, { n: 'on2' }],
  ['karakus3', 13.2, 2, { n: 'on3' }],
  ['agac', 2.9, 8, { k: [380, 190, 1400], k2: [560, 285, 1130], g: KARARMA, s: 1 }],
  ['dusus', 2.4, 5, { k: [590, 235, 1300], k2: [620, 265, 1240], g: KARARMA, s: 1 }],
  ['dusus', 6.3, 5, { n: 'asena', k: [660, 350, 1090], k2: [680, 370, 1050], s: 1 }],
  ['oba', 2.9, 4, { g: KARARMA }],
  ['parry', 1.1, 3, { db: 4, k: [420, 180, 1280] }],
  ['ruh', 1.6, 5, { db: 4, k: [420, 200, 1280] }],
  ['albasti2', 4.7, 4, { db: 4, k: [320, 260, 1280] }],
  ['at_gece', 3.4, 5, { g: SILME }],
  ['yel', 2.4, 3, { db: 3, k: [560, 260, 1280] }],
  ['orman', 1.9, 3, { g: SILME }],
  ['yelbegen3', 13.6, 3, { db: 3 }],
  ['yelbegen2', 3.4, 3, { db: 4 }],
  ['yelbegen4', 16.2, 3],
  ['dag', 2.4, 4, { k: [330, 110, 1590], k2: [270, 60, 1650], g: SILME }],
  ['tepegoz2', 6.2, 4, { db: 4 }],
  ['at_sabah', 1.6, 4, { g: SILME }],
  ['kurt', 3.1, 3, { db: 4, k: [560, 300, 1280] }],
  ['kaz', 2.0, 5, { g: ERIME, r: 'eq=contrast=1.14:brightness=-0.03:saturation=1.15' }], // Soluk gökte kaz seçilsin
  ['karakus', 1.4, 2, { db: 5 }],
  ['karakus2', 2.85, 3],
  ['karakus3', 7.4, 5],
  ['tamu', 2.0, 4, { k: [260, 330, 1280], k2: [200, 290, 1400], g: KARARMA }],
  ['otag', 1.2, 6, { g: ERIME, s: 1 }],
  ['erlik', 0.7, 5, { g: ['fadeblack', 0.4] }],
  [null, 0, 1],
  ['logo', 0.6, 9, { g: KARARMA }],
];
const at = {}; let t = 0;
const cuts = SHOTS.map(([id, from, beats, o = {}], i) => {
  const s = t; t += beats * B; if (id) at[o.n || id] = s;
  const next = SHOTS[i + 1]?.[3]?.g; // Geçişte önceki çekim sürer
  return { id, from, o, start: s, dur: beats * B, len: beats * B + (next ? next[1] : 0) };
});
const END = t;
// [yazı, giriş, çıkış]
const TEXTS = [
  ['agac', at.agac + 2.0, at.agac + 3.9], ['kut', at.dusus + 0.9, at.asena], ['asena', at.asena + 0.3, at.asena + 2.4],
  ['erlik', at.otag + 0.6, at.otag + 2.8], ['son', at.logo + 1.2, END],
];
module.exports = { cuts, at, END, B };
if (require.main !== module) return;
if (process.argv.includes('zaman')) { // muzik.gd okur
  fs.writeFileSync(D + 'zaman.json', JSON.stringify({ at, end: END, cuts: cuts.map((c) => ({ id: c.o.n || c.id, start: c.start })) }));
  console.log(END, JSON.stringify(at)); return;
}

const ff = (args) => new Promise((ok, no) => execFile('ffmpeg', ['-v', 'error', '-y', ...args.map(String)], { maxBuffer: 1 << 26 }, (e, _, err) => e ? no(err || e) : ok()));
const sound = !process.argv.includes('sessiz');
// Müziğin yükselişi: [sn, dB]; aralar düz çizgi. Otomatik düzey ayarı kullanılmaz, sakin sahneyi dövüş kadar yükseltir
const RISE = [[0, -1], [at.agac - 0.05, -1], [at.agac, -8], [at.dusus, -8], [at.dusus + 0.68, -4], [at.asena, -6], [at.oba, -4.5], [at.parry, -3], [at.at_gece, -2], [at.orman, -4.5], [at.yelbegen3, -1.5], [at.dag, -4.5],
  [at.tepegoz2, -1], [at.at_sabah, -1], [at.kaz, -3.5], [at.karakus, 0], [at.karakus3, 1], [at.tamu - 0.05, 1], [at.tamu, -7], [at.otag, -6], [at.erlik - 0.05, -1], [at.erlik, 1], [at.logo, -3], [END, -3]];
const rise = RISE.slice(1).reduceRight((rest, [t1, d1], i) => `if(lt(t,${t1}),${RISE[i][1]}+${d1 - RISE[i][1]}*(t-${RISE[i][0]})/${t1 - RISE[i][0]},${rest})`, '-3');
fs.mkdirSync(TMP, { recursive: true });

// 1) Her çekim ayrı parça olur; değişmeyen parça yeniden işlenmez
async function part(c, i) {
  const out = `${TMP}${i}.mkv`, n = Math.round(c.len * FPS);
  const src = c.id && `${HAM}${c.id}.avi`;
  const texts = TEXTS.filter(([, a]) => c.id && a >= c.start && a < c.start + c.dur).map(([id, a, b]) => [id, a - c.start, Math.min(b - c.start, c.len + 1)]);
  const key = JSON.stringify(['tv', texts, texts.map(([id]) => fs.statSync(`${D}yazi/${id}.png`).size), c.id, c.from, c.len, c.o, src && fs.statSync(src).mtimeMs]);
  if (fs.existsSync(out) && fs.existsSync(out + '.key') && fs.readFileSync(out + '.key', 'utf8') === key) return;
  const enc = ['-c:v', 'libx264', '-preset', 'ultrafast', '-crf', 10, '-threads', 3, '-c:a', 'pcm_s16le', '-frames:v', n, out];
  if (!c.id) {
    await ff(['-f', 'lavfi', '-i', `color=black:s=1920x1080:r=60,format=yuv444p`, '-f', 'lavfi', '-i', 'anullsrc=r=48000:cl=stereo', '-t', c.len, ...enc]);
  } else {
    const a = c.o.k || TAM, b = c.o.k2 || a, v = [];
    if (a !== TAM && a === b && a[2] === 1280) v.push(`crop=1280:720:${a[0]}:${a[1]},scale=1920:1080:flags=neighbor`);
    else if (a !== TAM) { // Ağır yaklaşma: ara pikselli, titremez
      const e = `(0.5-0.5*cos(PI*min(on/${n},1)))`, m = (p, q) => `(${p}+${q - p}*${e})`;
      const x = m(a[0], b[0]), y = m(a[1], b[1]), w = m(a[2], b[2]), h = `(${w}*9/16)`;
      v.push(`perspective=x0='${x}':y0='${y}':x1='${x}+${w}':y1='${y}':x2='${x}':y2='${y}+${h}':x3='${x}+${w}':y3='${y}+${h}':interpolation=linear:sense=source:eval=frame`);
    }
    if (c.o.r) v.push(c.o.r);
    if (c.o.s) v.push('drawbox=0:0:1920:112:black:fill', 'drawbox=0:968:1920:112:black:fill');
    await ff(['-ss', c.from, '-t', c.len + 0.3, '-i', src, ...texts.flatMap(([id]) => ['-loop', 1, '-framerate', 60, '-t', c.len + 1, '-i', `${D}yazi/${id}.png`]), '-filter_complex', ['[0:v]scale=in_range=full:out_range=tv:out_color_matrix=bt709', 'format=yuv444p', ...v, 'setsar=1', 'fps=60', 'tpad=stop_mode=clone:stop_duration=1', 'setpts=PTS-STARTPTS[z0]'].join(',') + texts.map(([id, a, b], j) =>
        `;[${j + 1}:v]scale=out_range=tv:out_color_matrix=bt709,format=yuva444p,fade=t=in:st=${a}:d=0.5:alpha=1,fade=t=out:st=${b - 0.45}:d=0.45:alpha=1[y${j}];[z${j}][y${j}]overlay=format=yuv444[z${j + 1}]`).join(''),
      '-map', `[z${texts.length}]`, '-map', '0:a', '-af', `aresample=48000,aformat=channel_layouts=stereo,volume=${c.o.db || 0}dB,apad,atrim=0:${c.len},afade=t=in:d=0.03,afade=t=out:st=${c.len - 0.08}:d=0.08`, ...enc]);
  }
  fs.writeFileSync(out + '.key', key);
}

(async () => {
  const queue = cuts.map((c, i) => [c, i]);
  await Promise.all([1, 2, 3].map(async () => { while (queue.length) await part(...queue.shift()); }));
  // 2) Birleştirme
  const inputs = [], f = []; let k = 0;
  cuts.forEach((c, i) => {
    inputs.push('-i', `${TMP}${i}.mkv`); k++;
    f.push(`[${i}:v]settb=1/60,setpts=N,fps=60[v${i}]`, `[${i}:a]adelay=${Math.round(c.start * 1000)}:all=1[a${i}]`);
  });
  const groups = []; // Sert kesmeyle bağlananlar tek seferde birleşir, aralarına geçiş girer
  cuts.forEach((c, i) => c.o.g ? groups.push({ g: c.o.g, start: c.start, list: [i] }) : i ? groups.at(-1).list.push(i) : groups.push({ list: [0] }));
  let last = '';
  groups.forEach(({ g, start, list }, i) => {
    f.push(`${list.map((j) => `[v${j}]`).join('')}concat=n=${list.length}:v=1:a=0,settb=1/60[g${i}]`);
    if (g) f.push(`[${last}][g${i}]xfade=transition=${g[0]}:duration=${g[1]}:offset=${start},settb=1/60[x${i}]`);
    last = g ? `x${i}` : `g${i}`;
  });
  f.push(`[${last}]trim=0:${END},fade=t=out:st=${END - 1}:d=1,format=yuv420p[v]`);
  f.push(`${cuts.map((_, i) => `[a${i}]`).join('')}amix=inputs=${cuts.length}:normalize=0[dunya]`);
  if (sound) {
    for (const id of ['davul', 'kopuz_sol', 'kopuz_sag', 'hava']) inputs.push('-i', `${D}muzik_${id}.wav`);
    inputs.push('-i', 'assets/audio/sfx/uzak_balta.wav');
    const [dv, sol, sag, hv, balta] = [0, 1, 2, 3, 4].map((i) => k + i); k += 5;
    f.push(`[${dv}:a]aresample=48000,volume=-2dB,pan=stereo|c0=c0|c1=c0[s0]`, `[${sol}:a]aresample=48000,volume=-7dB,pan=stereo|c0=0.95*c0|c1=0.4*c0[s1]`,
      `[${sag}:a]aresample=48000,volume=-8dB,pan=stereo|c0=0.4*c0|c1=0.95*c0[s2]`, `[${hv}:a]aresample=48000,volume=-9dB,asplit[h1][h2]`,
      `[h2]adelay=17[h3]`, `[h1][h3]join=inputs=2:channel_layout=stereo[s3]`,
      `[${balta}:a]aresample=48000,aformat=channel_layouts=stereo,volume=2dB,asplit=2[b1][b2]`, `[b1]adelay=${Math.round(at.agac * 1000 - 150)}:all=1[s4]`, `[b2]adelay=${Math.round(at.agac * 1000 + 450)}:all=1[s5]`,
      `[s0][s1][s2][s3][s4][s5]amix=inputs=6:normalize=0,apad[mz]`);
    // Dünya sesi müziğin altında kalır; vuruşlarda müzik bir an çekilir
    f.push(`[dunya]volume=-2dB,asplit[d1][d2]`, `[mz]atrim=0:${END},volume='pow(10,(${rise})/20)':eval=frame[m0]`,
      `[m0][d2]sidechaincompress=threshold=0.1:ratio=3.5:attack=8:release=220[m]`,
      `[d1][m]amix=inputs=2:normalize=0,afade=t=out:st=${END - 1.2}:d=1.2,atrim=0:${END}[a]`);
  } else f.push(`[dunya]atrim=0:${END}[a]`);
  const audioOnly = f.filter((x) => !/:v\]|\[v\d|\[x\d|\[g\d|\[v\]/.test(x)), wav = D + 'ses.wav', out = D + (sound ? 'KUT-tanitim-v3.mp4' : 'taslak.mp4');
  const picture = D + (sound ? 'goruntu.mp4' : 'goruntu-taslak.mp4');
  await Promise.all([
    ff([...inputs, '-filter_complex', audioOnly.join(';'), '-map', '[a]', '-c:a', 'pcm_f32le', wav]),
    process.argv.includes('ses') ? 0 : ff([...inputs, '-filter_complex', f.filter((x) => !audioOnly.includes(x)).join(';'), '-map', '[v]', '-c:v', 'libx264', '-preset', sound ? 'fast' : 'veryfast', '-crf', sound ? 17 : 20,
      '-colorspace', 'bt709', '-color_primaries', 'bt709', '-color_trc', 'bt709', '-color_range', 'tv', picture]),
  ]);
  const log = require('child_process').spawnSync('ffmpeg', ['-hide_banner', '-nostats', '-i', wav, '-af', 'ebur128', '-f', 'null', '-']).stderr.toString();
  const loud = Number(log.match(/I:\s+(-?[\d.]+) LUFS/g).pop().match(/-?[\d.]+/)[0]);
  await ff(['-i', picture, '-i', wav, '-map', '0:v', '-map', '1:a', '-c:v', 'copy', '-af', `volume=${-14.5 - loud}dB,aresample=192000,alimiter=limit=0.8:attack=4:release=80:level=0,aresample=48000`, '-c:a', 'aac', '-b:a', '256k', '-movflags', '+faststart', out]);
  console.log('Süre', END, JSON.stringify(at));
})().catch((e) => { console.error(String(e).slice(0, 3000)); process.exit(1); });
