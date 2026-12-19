const { createRequire } = require('node:module');
const { resolve, join } = require('node:path');
const { mkdtempSync, writeFileSync, rmSync } = require('node:fs');
const { tmpdir } = require('node:os');
const { execFileSync } = require('node:child_process');
const root = resolve(__dirname, '../..');
const site = process.env.SITE || resolve(root, '../jonathanjansson-dev');
const { chromium } = createRequire(join(site, 'package.json'))('playwright');

async function render(dir) {
  const browser = await chromium.launch({ channel: 'msedge' });
  try {
    const page = await browser.newPage({
      viewport: { width: 1200, height: 544 }, colorScheme: 'light', reducedMotion: 'no-preference'
    });
    await page.goto('https://jonathanjansson.dev/?previewTheme=light', { waitUntil: 'networkidle' });
    await page.evaluate(() => document.fonts.ready);
    const distance = await page.evaluate(() =>
      document.querySelector('#crossing').offsetHeight - document.querySelector('#view').offsetHeight);
    if (!(distance > 0)) throw new Error('No scrollable introduction found');
    // Keep moving through all three chapters, including the loop boundary.
    const frames = 250;
    await page.locator('#crossing .scene').evaluateAll(nodes => nodes.forEach(el => el.style.transition = 'none'));
    for (let i = 0; i < frames; i++) {
      const t = i / (frames - 1);
      const progress = t - 0.18 * Math.sin(4 * Math.PI * t) / (4 * Math.PI);
      await page.evaluate(async y => {
        scrollTo({ top: y, behavior: 'instant' });
        await new Promise(resolve => requestAnimationFrame(() => requestAnimationFrame(resolve)));
        // The site normally fades text in real time. Tie it to scroll for capture.
        const p = y / (document.querySelector('#crossing').offsetHeight - document.querySelector('#view').offsetHeight);
        for (const scene of document.querySelectorAll('#crossing .scene')) {
          const start = Number(scene.dataset.from) / 100;
          const end = Number(scene.dataset.to) / 100;
          const opacity = Math.min(1, start ? (p-start)/0.07 : 1, end < 1 ? (end-p)/0.07 : 1);
          scene.style.opacity = Math.max(0, opacity);
        }
      }, distance * progress);
      const frame = await page.screenshot({ animations: 'disabled' });
      writeFileSync(join(dir, i + '.png'), frame);
    }
  } finally {
    await browser.close();
  }
  // Keep the frame and caption fixed. Replace only the browser viewport.
  execFileSync('ffmpeg', ['-v','error','-y','-loop','1','-framerate','25','-i',join(root,'assets/card-site.png'),
    '-framerate','25','-i',join(dir,'%d.png'),'-filter_complex',[
      '[0:v]scale=450:400:flags=lanczos,format=rgb24[base]',
      '[1:v]scale=416:188:flags=lanczos,format=gbrp,split=3[start][body][end]',
      // Blend the last half-second into the opening while both shots move.
      '[start]trim=end_frame=13,setpts=PTS-STARTPTS[first]',
      '[body]trim=start_frame=13:end_frame=237,setpts=PTS-STARTPTS[mid]',
      '[end]trim=start_frame=237,setpts=PTS-STARTPTS[last]',
      "[last][first]blend=all_expr='A*(1-N/14)+B*N/14':shortest=1[loop]",
      '[mid][loop]concat=n=2:v=1:a=0,fps=25,format=rgb24[scene]',
      '[base][scene]overlay=17:43:format=rgb:shortest=1,split[a][b]',
      '[a]palettegen[p]',
      '[b][p]paletteuse=dither=bayer:bayer_scale=4:diff_mode=rectangle'
    ].join(';'), '-loop','0',join(root,'assets/card-site.gif')]);
}
const dir = mkdtempSync(join(tmpdir(), 'portfolio-scroll-'));
render(dir).finally(() => rmSync(dir, {recursive:true, force:true}));
