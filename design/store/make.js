// Draws the App Store pictures: node make.js <folder with screens> <folder for the results> [language, or "all"]
// The screens are full-size captures named lock, count, open, locked and moves (.png or .webp).
// Uses Playwright, and the Lexend files the app itself ships.
const { chromium } = require('playwright'), fs = require('fs'), path = require('path')
const [screens, out, wanted = 'en'] = process.argv.slice(2)
const captions = JSON.parse(fs.readFileSync(path.join(__dirname, 'captions.json')))
const fonts = path.join(__dirname, '../../App/Resources/Fonts')
const data = file => `data:image/${path.extname(file).slice(1)};base64,${fs.readFileSync(file).toString('base64')}`
const screen = name => data(['png', 'webp', 'jpg'].map(e => path.join(screens, `${name}.${e}`)).find(f => fs.existsSync(f)) ?? (() => { throw Error(`no screen called ${name}`) })())
const font = ['Regular', 'Medium', 'SemiBold'].map((w, i) => `@font-face{font-family:Lexend;font-weight:${[400, 500, 600][i]};src:url(data:font/ttf;base64,${fs.readFileSync(path.join(fonts, `Lexend-${w}.ttf`)).toString('base64')})}`).join('')
const phone = (name, width, left, top) => `<div class="phone" style="width:${width}px;height:${width * 2.165}px;left:${left}px;top:${top}px;border-radius:${width * .16}px;padding:${width * .022}px"><img src="${screen(name)}" style="border-radius:${width * .14}px"><i style="width:${width * .286}px;height:${width * .084}px;top:${width * .054}px;border-radius:${width}px"></i></div>`
const pictures = [
  () => phone('lock', 660, 50, 520) + phone('count', 710, 560, 1290),
  () => phone('open', 1000, 160, 620),
  () => phone('count', 1000, 160, 620),
  () => phone('locked', 1000, 160, 620),
  () => phone('moves', 1000, 160, 620),
]
// *Stars* mark the word that stands out.
const title = text => text.replace(/\*(.+?)\*/g, '<em>$1</em>').replace(/\n/g, '<br>')
;(async () => {
  const browser = await chromium.launch(), page = await browser.newPage({ viewport: { width: 1320, height: 2868 } })
  for (const language of wanted === 'all' ? Object.keys(captions) : [wanted]) {
    fs.mkdirSync(path.join(out, language), { recursive: true })
    for (const [i, draw] of pictures.entries()) {
      await page.setContent(`<!doctype html><html lang="${language}" dir="${language === 'ar' ? 'rtl' : 'ltr'}"><meta charset="utf-8"><style>${font}
        html{background:#0B0A14}        body{margin:0;width:1320px;height:2868px;overflow:hidden;position:relative;color:#fff;font-family:Lexend,'SF Arabic','Geeza Pro','Noto Sans CJK JP','Noto Sans CJK KR','Noto Sans CJK TC',sans-serif}
        h1{position:absolute;left:70px;right:70px;top:0;height:540px;margin:0;display:flex;align-items:center;justify-content:center;text-align:center;font-weight:600;font-size:128px;line-height:1.1;letter-spacing:-.04em;text-wrap:balance}
        p{position:absolute;left:0;right:0;top:505px;margin:0;text-align:center;font-size:44px;font-weight:500;color:#CFCDDE}
        html[lang=ar] h1{letter-spacing:0;line-height:1.3} /* Arabic letters are joined */
        em{font-style:normal;color:#B6FF3C;text-decoration:underline;text-decoration-thickness:10px;text-underline-offset:18px}
        .phone{position:absolute;box-sizing:border-box;background:#000;box-shadow:0 0 0 5px #55506f,0 40px 90px rgba(0,0,0,.6)}i{position:absolute;left:50%;transform:translateX(-50%);background:#000} /* the black pill, which a simulator leaves out of its pictures */
        img{display:block;width:100%;height:100%;object-fit:cover}</style><h1><span>${title(captions[language][i])}</span></h1>${i === 4 ? `<p>${captions[language][5]}</p>` : ''}${draw()}`)
      await page.evaluate(() => document.fonts.ready)
      const tooTall = await page.evaluate(() => { const h = document.querySelector('h1'), s = h.firstChild; let size = 128; while ((s.offsetHeight > 470 || s.scrollWidth > 1180) && size > 70) h.style.fontSize = (size -= 4) + 'px'; return s.offsetHeight > 470 })
      if (tooTall) throw Error(`caption ${i + 1} in ${language} doesn't fit`)
      // Apple's two iPhone sizes. Nearly the same shape, so the smaller one is drawn from the same page.
      await page.screenshot({ path: path.join(out, language, `${i + 1}.png`) })
      await page.evaluate(() => { document.body.style.zoom = 1206 / 1320 })
      await page.screenshot({ path: path.join(out, language, `${i + 1}-small.png`), clip: { x: 0, y: 0, width: 1206, height: 2622 } })
    }
  }
  await browser.close()
})()
