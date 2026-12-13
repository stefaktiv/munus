// Playwright: Sicherung speichern/einlesen, Löschen und Kalendereintrag der Web-App (web-online/app/).
// Aufruf: node tools/test/app_pwa_sicherung.js [Basisadresse]
const BASIS = (process.argv[2] || 'http://127.0.0.1:8088').replace(/\/$/, '') + '/';
const { chromium } = require('playwright');
(async () => {
  const b = await chromium.launch(); const ctx = await b.newContext({ viewport: { width: 400, height: 860 }, acceptDownloads: true });
  const page = await ctx.newPage(); const fehler = [];
  page.on('pageerror', e => fehler.push(String(e))); page.on('console', m => { if (m.type()==='error') fehler.push(m.text()); });
  page.on('dialog', d => d.accept());
  await page.goto(BASIS + 'app/#/person/neu');
  await page.fill('#f_vorname', 'Kim'); await page.fill('#f_nachname', 'Test'); await page.fill('#f_geburtsdatum', '2012-02-29');
  await page.click('button:text("Speichern")');
  await page.goto(BASIS + 'app/#/mehr');
  const [dl] = await Promise.all([page.waitForEvent('download'), page.click('text=Sicherung speichern')]);
  const pfad = require('os').tmpdir() + '/munus-sicherung.json'; await dl.saveAs(pfad);
  await page.click('button:text("Alle Angaben löschen")');
  await page.goto(BASIS + 'app/#/personen');
  console.log('nach Löschen:', await page.locator('a.karte .titel').allTextContents());
  await page.goto(BASIS + 'app/#/mehr');
  await page.setInputFiles('input[type=file]', pfad);
  await page.waitForTimeout(300);
  await page.goto(BASIS + 'app/#/personen');
  console.log('nach Einlesen:', await page.locator('a.karte .titel').allTextContents());
  await page.goto(BASIS + 'app/#/mehr'); await page.screenshot({ path: require('os').tmpdir() + '/munus-mehr.png', fullPage: true });
  // Kalender
  await page.goto(BASIS + 'app/#/verbaende'); await page.check('input[name=verband][value="1"]');
  await page.goto(BASIS + 'app/#/freizeit/1/1002');
  const [ics] = await Promise.all([page.waitForEvent('download'), page.click('text=In den Kalender')]);
  const fs = require('fs'); await ics.saveAs(require('os').tmpdir() + '/munus-termin.ics'); console.log(fs.readFileSync(require('os').tmpdir() + '/munus-termin.ics','utf8').split('\r\n').filter(l=>/DT|SUMM/.test(l)).join(' | '));
  console.log('Fehler:', fehler); await b.close();
})();
