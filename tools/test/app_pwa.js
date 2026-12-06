// Playwright-Durchlauf der Web-App (web-online/app/) gegen den lokalen Testserver.
// Aufruf: node tools/test/app_pwa.js [Basisadresse]
const BASIS = (process.argv[2] || 'http://127.0.0.1:8088').replace(/\/$/, '') + '/';
const { chromium } = require('playwright');
(async () => {
  const b = await chromium.launch();
  const ctx = await b.newContext({ viewport: { width: 400, height: 860 } });
  const page = await ctx.newPage();
  const fehler = [];
  page.on('console', m => { if (m.type() === 'error') fehler.push(m.text()); });
  page.on('pageerror', e => fehler.push(String(e)));
  const S = require('os').tmpdir() + '/';
  await page.goto(BASIS + 'app/');
  await page.screenshot({ path: S + 'p1.png' });
  await page.click('text=Verbände auswählen');
  await page.waitForSelector('input[name=verband]');
  await page.check('input[name=verband][value="1"]');
  await page.click('text=Freizeiten anzeigen');
  await page.waitForSelector('a.karte');
  console.log('Karten:', await page.locator('a.karte .titel').allTextContents());
  await page.screenshot({ path: S + 'p2.png', fullPage: true });
  // Haushalt
  await page.click('.leiste >> text=Personen');
  await page.click('text=Haushalt');
  await page.fill('#f_strasse', 'Lindenweg'); await page.fill('#f_hausnummer', '12'); await page.fill('#f_buchstabe', 'b');
  await page.fill('#f_plz', '77777'); await page.fill('#f_ort', 'Musterstadt'); await page.fill('#f_email', 'familie@example.org');
  await page.fill('#f_handy_vorwahl', '0171'); await page.fill('#f_handy_nummer', '1234567');
  await page.fill('#f_erz1_name', 'Pat Beispiel'); await page.fill('#f_erz1_tel', '0171 1234567');
  await page.fill('#f_notfall_name', 'Oma Beispiel'); await page.fill('#f_notfall_tel', '0777 98765');
  await page.click('button:text("Speichern")');
  // Person mit Fehler, dann korrekt
  await page.click('a.knopf:text("Person hinzufügen")');
  await page.fill('#f_vorname', 'Jona'); await page.click('button:text("Speichern")');
  console.log('Fehlermeldung:', await page.locator('.fehlerbox').innerText());
  await page.fill('#f_nachname', 'Beispiel'); await page.fill('#f_geburtsdatum', '2015-05-20');
  await page.selectOption('#f_geschlecht', 'weiblich');
  await page.selectOption('#f_religion', 'FEG - Freie evangelische Gemeinde');
  await page.click('button:text("Speichern")');
  await page.waitForTimeout(300);
  console.log('Nach Speichern:', page.url(), await page.locator('.fehlerbox').innerText().catch(()=>'-'));
  await page.click('a.knopf:text("Person hinzufügen")');
  await page.fill('#f_vorname', 'Alex'); await page.fill('#f_geburtsdatum', '1990-01-02'); await page.selectOption('#f_geschlecht', 'männlich');
  await page.click('button:text("Speichern")');
  await page.screenshot({ path: S + 'p3.png', fullPage: true });
  // Filter für Jona
  await page.click('.leiste >> text=Freizeiten');
  await page.click('summary');
  await page.selectOption('#f_person', { label: 'Jona Beispiel' });
  await page.waitForTimeout(200);
  console.log('Für Jona:', await page.locator('a.karte .titel').allTextContents());
  await page.screenshot({ path: S + 'p4.png', fullPage: true });
  await page.click('a.karte:has-text("Sommerfreizeit")');
  await page.screenshot({ path: S + 'p5.png', fullPage: true });
  await page.click('a:text("Anmelden")');
  console.log('Hinweis:', await page.inputValue('#f_hinweis'));
  await page.screenshot({ path: S + 'p6.png', fullPage: true });
  const [popup] = await Promise.all([ctx.waitForEvent('page'), page.click('text=Weiter zur Anmeldeseite')]);
  await popup.waitForLoadState();
  const w = async n => popup.inputValue(`[name=${n}]`).catch(() => '?');
  console.log('Formular:', popup.url(), await w('nachname'), await w('vorname'), await w('strasse'), await w('hausnummer'), await w('buchstabe'), await w('email'), await w('handy_rufnummer'), await w('hinweis'));
  console.log('Geburtstag:', await popup.inputValue('[name=geburtstag]').catch(()=>'?'), await popup.inputValue('[name=geburtsjahr]').catch(()=>'?'));
  console.log('Religion:', await popup.locator('select[name=religion] option:checked').innerText(), ' Geschlecht:', await popup.locator('select[name=geschlecht] option:checked').innerText());
  await popup.screenshot({ path: S + 'p7.png', fullPage: true });
  await popup.close();
  // Mitarbeiteranmeldung
  await page.goto(BASIS + 'app/#/freizeit/1/1001');
  await page.click('text=Als Mitarbeiter anmelden');
  await page.check('input[name=person] >> nth=1').catch(()=>{});
  await page.locator('label:has-text("Alex") input').check();
  console.log('Hinweis MA (erwachsen):', await page.inputValue('#f_hinweis'));
  await page.fill('#f_mc', 'muster23');
  const [p2] = await Promise.all([ctx.waitForEvent('page'), page.click('text=Weiter zur Anmeldeseite')]);
  await p2.waitForLoadState();
  console.log('MA-Formular Status:', await p2.locator('select[name=status]').innerText().catch(()=>'?'), 'ma_code:', await p2.inputValue('[name=ma_code]').catch(()=>'?'));
  await p2.close();
  console.log('Konsolenfehler:', fehler);
  await b.close();
})();
