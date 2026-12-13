/*
 * Munus Freizeitanmeldung (PWA)
 *
 * Zeigt die Freizeiten der gewählten Verbände und öffnet deren Anmeldeformular
 * mit den auf dem Gerät gespeicherten Angaben eines Teilnehmers. Alle Angaben
 * bleiben im Browser dieses Geräts (localStorage); übertragen wird erst beim
 * Öffnen einer Anmeldeseite, und zwar per POST direkt an den Verband.
 *
 * Schnittstellen und Datenformate: docs/app.md
 */
"use strict";

const APP_VERSION = "1.0.1";
const SPEICHER_SCHLUESSEL = "munus-freizeitanmeldung";
const CACHE_DAUER_MS = 5 * 60 * 1000;
const HINWEIS_MAX = 250;
// Zeichen, die das Anmeldeformular nicht annimmt (MUNUS_VERBOTENE_ZEICHEN)
const VERBOTENE_ZEICHEN = /[&=§!%?<>\r\n]/g;

// ---------------------------------------------------------------------------
// Speicher
// ---------------------------------------------------------------------------

function leererStand() {
  return {
    format: "munus-app",
    version: 1,
    haushalt: {
      strasse: "", hausnummer: "", buchstabe: "", zusatz: "", plz: "", ort: "",
      email: "", tel_vorwahl: "", tel_nummer: "", handy_vorwahl: "", handy_nummer: "",
      erz1_name: "", erz1_tel: "", erz2_name: "", erz2_tel: "",
      notfall_name: "", notfall_tel: ""
    },
    personen: [],
    verbaende: [],          // gemerkte Verbände {id, name, kuerzel, freizeitliste}
    filter: { person: "", arten: [], von: "", bis: "", suche: "", abgelaufen: false, mitarbeiter: false },
    listen: {}              // zuletzt geladene Freizeitlisten {url: {zeit, daten}}
  };
}

let stand = laden();

function laden() {
  try {
    const roh = localStorage.getItem(SPEICHER_SCHLUESSEL);
    if (!roh) return leererStand();
    return zusammenfuehren(leererStand(), JSON.parse(roh));
  } catch (e) {
    console.error(e);
    return leererStand();
  }
}

/** Fehlende Felder aus der Vorlage ergänzen (ältere Speicherstände) */
function zusammenfuehren(vorlage, daten) {
  const ergebnis = Object.assign({}, vorlage, daten);
  ergebnis.haushalt = Object.assign({}, vorlage.haushalt, daten.haushalt || {});
  ergebnis.filter = Object.assign({}, vorlage.filter, daten.filter || {});
  ergebnis.personen = Array.isArray(daten.personen) ? daten.personen : [];
  ergebnis.verbaende = Array.isArray(daten.verbaende) ? daten.verbaende : [];
  ergebnis.listen = (daten.listen && typeof daten.listen === "object") ? daten.listen : {};
  return ergebnis;
}

function speichern() {
  try {
    localStorage.setItem(SPEICHER_SCHLUESSEL, JSON.stringify(stand));
  } catch (e) {
    meldung("Die Angaben konnten nicht gespeichert werden (Speicher voll oder gesperrt).");
  }
}

// Den Browser bitten, die Daten nicht bei Speichermangel zu löschen
if (navigator.storage && navigator.storage.persist) {
  navigator.storage.persist().catch(() => {});
}

// ---------------------------------------------------------------------------
// Hilfsfunktionen
// ---------------------------------------------------------------------------

/** Element erzeugen. Texte werden nie als HTML eingesetzt. */
function el(tag, attribute, ...kinder) {
  const e = document.createElement(tag);
  for (const [name, wert] of Object.entries(attribute || {})) {
    if (wert === null || wert === undefined || wert === false) continue;
    if (name.startsWith("on") && typeof wert === "function") e.addEventListener(name.slice(2), wert);
    else if (name === "text") e.textContent = wert;
    else if (wert === true) e.setAttribute(name, "");
    else e.setAttribute(name, String(wert));
  }
  for (const kind of kinder.flat(Infinity)) {
    if (kind === null || kind === undefined || kind === false) continue;
    e.append(kind instanceof Node ? kind : document.createTextNode(String(kind)));
  }
  return e;
}

function meldung(text) {
  const m = document.getElementById("meldung");
  m.textContent = text;
  m.hidden = false;
  clearTimeout(meldung.zeit);
  meldung.zeit = setTimeout(() => { m.hidden = true; }, 4000);
}

function metaWert(name) {
  const m = document.querySelector(`meta[name="${name}"]`);
  return m ? new URL(m.content, location.href).href : "";
}

function neueId() {
  if (crypto.randomUUID) return crypto.randomUUID();
  return Date.now().toString(36) + Math.random().toString(36).slice(2);
}

/** "2027-03-04" -> Date (lokale Zeit, ohne Zeitzonenverschiebung) */
function datum(text) {
  const m = /^(\d{4})-(\d{2})-(\d{2})/.exec(text || "");
  return m ? new Date(+m[1], +m[2] - 1, +m[3]) : null;
}

function datumText(text) {
  const d = datum(text);
  return d ? d.toLocaleDateString("de-DE", { day: "2-digit", month: "2-digit", year: "numeric" }) : "";
}

function zeitraumText(fz) {
  if (!fz.ende || fz.ende === fz.beginn) return datumText(fz.beginn);
  return datumText(fz.beginn) + " – " + datumText(fz.ende);
}

function preisText(betrag) {
  return Number(betrag).toLocaleString("de-DE", { style: "currency", currency: "EUR" });
}

/** Alter am Stichtag in ganzen Jahren */
function alterAm(geburtsdatum, stichtag) {
  const g = datum(geburtsdatum), s = stichtag instanceof Date ? stichtag : datum(stichtag);
  if (!g || !s) return null;
  let alter = s.getFullYear() - g.getFullYear();
  if (s.getMonth() < g.getMonth() || (s.getMonth() === g.getMonth() && s.getDate() < g.getDate())) alter--;
  return alter;
}

function altersText(fz) {
  const min = fz.alter_min, max = (fz.alter_max !== null && fz.alter_max < 99) ? fz.alter_max : null;
  if (min && max) return `${min} bis ${max} Jahre`;
  if (min) return `ab ${min} Jahren`;
  if (max) return `bis ${max} Jahre`;
  return "";
}

/** Passt die Person vom Alter her (am ersten Tag der Freizeit)? */
function altersPassend(person, fz) {
  const alter = alterAm(person.geburtsdatum, fz.beginn);
  if (alter === null) return true;
  if (fz.alter_min && alter < fz.alter_min) return false;
  if (fz.alter_max !== null && fz.alter_max < 99 && alter > fz.alter_max) return false;
  return true;
}

function personName(p) {
  return `${p.vorname} ${p.nachname}`.trim();
}

function anmeldeschlussVorbei(fz) {
  return !!fz.anmeldeschluss && new Date(fz.anmeldeschluss) < new Date();
}

/** Text für das Hinweisfeld bereinigen: keine Zeichen, die das Formular ablehnt */
function bereinigen(text) {
  return String(text || "").replace(VERBOTENE_ZEICHEN, " ").replace(/\s+/g, " ").trim();
}

// ---------------------------------------------------------------------------
// Daten aus dem Netz
// ---------------------------------------------------------------------------

async function holeJSON(url) {
  const steuerung = new AbortController();
  const zeit = setTimeout(() => steuerung.abort(), 15000);
  try {
    const antwort = await fetch(url, { signal: steuerung.signal, credentials: "omit", cache: "no-cache" });
    if (!antwort.ok) throw new Error("HTTP " + antwort.status);
    return await antwort.json();
  } finally {
    clearTimeout(zeit);
  }
}

let verbandslisteCache = null;

/** Zentrale Verbandsliste; ersatzweise nur die eigene Freizeitliste */
async function holeVerbandsliste() {
  if (verbandslisteCache) return verbandslisteCache;
  try {
    const daten = await holeJSON(metaWert("munus-verbandsliste"));
    if (daten.format !== "munus-verbandsliste" || !Array.isArray(daten.verbaende)) throw new Error("Format");
    verbandslisteCache = daten.verbaende;
  } catch (e) {
    const url = metaWert("munus-freizeitliste");
    const eigen = await holeJSON(url);
    verbandslisteCache = [{ id: eigen.verband.id, name: eigen.verband.name, kuerzel: eigen.verband.kuerzel, freizeitliste: url }];
  }
  return verbandslisteCache;
}

/** Freizeitliste eines Verbands; bei Netzfehlern die zuletzt geladene */
async function holeFreizeitliste(verband, erzwingen) {
  const url = verband.freizeitliste;
  const gemerkt = stand.listen[url];
  if (!erzwingen && gemerkt && Date.now() - gemerkt.zeit < CACHE_DAUER_MS) return { daten: gemerkt.daten, alt: false };
  try {
    const daten = await holeJSON(url);
    if (daten.format !== "munus-freizeitliste" || !Array.isArray(daten.freizeiten)) throw new Error("Format");
    stand.listen[url] = { zeit: Date.now(), daten };
    speichern();
    return { daten, alt: false };
  } catch (e) {
    if (gemerkt) return { daten: gemerkt.daten, alt: true };
    throw e;
  }
}

// ---------------------------------------------------------------------------
// Seiten
// ---------------------------------------------------------------------------

const seiten = {};
const inhalt = () => document.getElementById("inhalt");

function zeigeSeite(titel, ...kinder) {
  document.getElementById("seitentitel").textContent = titel;
  document.title = titel === "Munus Freizeitanmeldung" ? titel : titel + " – Munus Freizeitanmeldung";
  const main = inhalt();
  main.replaceChildren(...kinder.flat(Infinity).filter(Boolean));
  main.focus({ preventScroll: true });
  window.scrollTo(0, 0);
}

function feld(beschriftung, name, wert, typ = "text", extra = {}) {
  const id = "f_" + name;
  return el("div", {},
    el("label", { for: id, text: beschriftung }),
    el("input", Object.assign({ id, name, type: typ, value: wert || "" }, extra)));
}

function auswahlFeld(beschriftung, name, wert, optionen) {
  const id = "f_" + name;
  const sel = el("select", { id, name });
  for (const [w, t] of optionen) sel.append(el("option", { value: w, selected: w === wert, text: t }));
  return el("div", {}, el("label", { for: id, text: beschriftung }), sel);
}

function formularWerte(form) {
  const werte = {};
  for (const [k, v] of new FormData(form).entries()) werte[k] = String(v).trim();
  return werte;
}

// --- Freizeiten --------------------------------------------------------------

let geladeneFreizeiten = [];   // [{verband, fz}]

seiten.freizeiten = async function (erzwingen) {
  if (stand.verbaende.length === 0) {
    zeigeSeite("Freizeiten",
      el("div", { class: "hinweis" },
        el("p", { text: "Willkommen! Wähle zuerst die Verbände aus, deren Freizeiten du sehen möchtest." }),
        el("p", { text: "Unter „Personen“ kannst du die Angaben deiner Kinder oder von dir selbst speichern. Sie bleiben auf diesem Gerät und werden erst beim Anmelden an den Verband übertragen." })),
      el("div", { class: "knoepfe" }, el("a", { class: "knopf", href: "#/verbaende", text: "Verbände auswählen" })));
    return;
  }

  zeigeSeite("Freizeiten", el("p", { class: "leer", text: "Freizeiten werden geladen …" }));
  const fehler = [], veraltet = [];
  geladeneFreizeiten = [];
  await Promise.all(stand.verbaende.map(async (verband) => {
    try {
      const { daten, alt } = await holeFreizeitliste(verband, erzwingen);
      if (alt) veraltet.push(verband.name);
      for (const fz of daten.freizeiten || []) geladeneFreizeiten.push({ verband, info: daten, fz });
    } catch (e) {
      fehler.push(verband.name);
    }
  }));
  geladeneFreizeiten.sort((a, b) => (a.fz.beginn || "").localeCompare(b.fz.beginn || "") || a.fz.titel.localeCompare(b.fz.titel));
  zeigeFreizeitliste(fehler, veraltet);
};

function zeigeFreizeitliste(fehler = [], veraltet = []) {
  const f = stand.filter;
  const person = stand.personen.find((p) => p.id === f.person);

  // Filter
  const arten = [...new Map(geladeneFreizeiten.map(({ fz }) => [fz.art.wert, fz.art.text || "Art " + fz.art.wert])).entries()];
  const filterForm = el("form", { class: "filterform" },
    auswahlFeld("Passend für", "person", f.person,
      [["", "alle Freizeiten"], ...stand.personen.map((p) => [p.id, personName(p)])]),
    el("div", { class: "feldgruppe" },
      feld("Beginn ab", "von", f.von, "date"),
      feld("Beginn bis", "bis", f.bis, "date")),
    feld("Suche (Titel, Ort, Beschreibung)", "suche", f.suche, "search"),
    arten.length > 1 ? el("fieldset", { style: null },
      el("legend", { class: "leise", text: "Art" }),
      arten.map(([wert, text]) => el("label", { class: "auswahl" },
        el("input", { type: "checkbox", name: "art", value: wert, checked: f.arten.length === 0 || f.arten.includes(wert) }), text))) : null,
    el("label", { class: "auswahl" }, el("input", { type: "checkbox", name: "abgelaufen", checked: f.abgelaufen }),
      "auch Freizeiten mit abgelaufenem Anmeldeschluss"),
    el("label", { class: "auswahl" }, el("input", { type: "checkbox", name: "mitarbeiter", checked: f.mitarbeiter }),
      "nur Freizeiten mit Mitarbeiteranmeldung"));

  filterForm.addEventListener("change", () => {
    const fd = new FormData(filterForm);
    f.person = fd.get("person") || "";
    f.von = fd.get("von") || "";
    f.bis = fd.get("bis") || "";
    f.suche = (fd.get("suche") || "").trim();
    const gewaehlt = fd.getAll("art").map(Number);
    f.arten = gewaehlt.length === arten.length ? [] : gewaehlt;
    f.abgelaufen = fd.get("abgelaufen") !== null;
    f.mitarbeiter = fd.get("mitarbeiter") !== null;
    speichern();
    zeigeFreizeitliste(fehler, veraltet);
  });
  filterForm.addEventListener("submit", (e) => e.preventDefault());
  filterForm.querySelector("[name=suche]").addEventListener("input", (e) => {
    clearTimeout(filterForm.zeit);
    filterForm.zeit = setTimeout(() => filterForm.dispatchEvent(new Event("change")), 300);
  });

  const suche = f.suche.toLowerCase();
  const treffer = geladeneFreizeiten.filter(({ fz }) => {
    if (f.mitarbeiter ? !fz.mitarbeiteranmeldung : !fz.teilnehmeranmeldung && !fz.anmeldung_extern) return false;
    if (person && !f.mitarbeiter && !altersPassend(person, fz)) return false;
    if (f.arten.length && !f.arten.includes(fz.art.wert)) return false;
    if (f.von && fz.beginn < f.von) return false;
    if (f.bis && fz.beginn > f.bis) return false;
    if (!f.abgelaufen && anmeldeschlussVorbei(fz)) return false;
    if (suche) {
      const text = [fz.titel, fz.untertitel, fz.ort, fz.land, fz.beschreibung, fz.leitung].join(" ").toLowerCase();
      if (!text.includes(suche)) return false;
    }
    return true;
  });

  const aktiveFilter = [person ? "für " + personName(person) : "", f.arten.length ? "Art" : "", f.von || f.bis ? "Zeitraum" : "",
    f.suche ? "Suche" : "", f.mitarbeiter ? "Mitarbeiter" : ""].filter(Boolean).join(", ");

  // Fokus im Suchfeld nach dem Neuzeichnen behalten
  const hatteFokus = document.activeElement && document.activeElement.name === "suche";

  zeigeSeite("Freizeiten",
    fehler.length ? el("p", { class: "hinweis fehlertext", text: "Nicht erreichbar: " + fehler.join(", ") + ". Bitte später erneut versuchen." }) : null,
    veraltet.length ? el("p", { class: "hinweis", text: "Ohne Verbindung – gezeigt wird der zuletzt geladene Stand von: " + veraltet.join(", ") + "." }) : null,
    el("details", { class: "filter", open: !!aktiveFilter || null },
      el("summary", { text: "Filter" + (aktiveFilter ? ": " + aktiveFilter : "") }), filterForm),
    el("p", { class: "leise", text: treffer.length === 1 ? "1 Freizeit" : treffer.length + " Freizeiten" }),
    treffer.length === 0 ? el("p", { class: "leer", text: "Keine passenden Freizeiten gefunden." }) : null,
    treffer.map(({ verband, fz }) => freizeitKarte(verband, fz, person)),
    el("div", { class: "knoepfe" }, el("button", { class: "zweit", type: "button", onclick: () => seiten.freizeiten(true), text: "Neu laden" })));

  if (hatteFokus) {
    const s = filterForm.querySelector("[name=suche]");
    s.focus(); s.setSelectionRange(s.value.length, s.value.length);
  }
}

function freizeitKarte(verband, fz, person) {
  return el("a", { class: "karte", href: `#/freizeit/${verband.id}/${fz.id}` },
    el("div", { class: "titel", text: fz.titel }),
    fz.untertitel ? el("div", { class: "unter", text: fz.untertitel }) : null,
    el("div", { class: "zeile" },
      el("span", { text: zeitraumText(fz) }),
      fz.ort ? el("span", { text: fz.ort + (fz.land && fz.land !== "Deutschland" ? " (" + fz.land + ")" : "") }) : null,
      altersText(fz) ? el("span", { text: altersText(fz) }) : null,
      el("span", { text: preisText(fz.preis) })),
    el("div", { class: "zeile" },
      stand.verbaende.length > 1 ? el("span", { class: "marke", text: verband.kuerzel || verband.name }) : null,
      fz.art.text ? el("span", { class: "marke", text: fz.art.text }) : null,
      fz.status && fz.status.wert !== 1 && fz.status.text ? el("span", { class: "marke warnung", text: fz.status.text }) : null,
      anmeldeschlussVorbei(fz) ? el("span", { class: "marke warnung", text: "Anmeldeschluss vorbei" }) : null));
}

function findeFreizeit(verId, fzId) {
  return geladeneFreizeiten.find(({ verband, fz }) => String(verband.id) === verId && String(fz.id) === fzId);
}

async function freizeitLaden(verId, fzId) {
  let eintrag = findeFreizeit(verId, fzId);
  if (!eintrag) {
    const verband = stand.verbaende.find((v) => String(v.id) === verId);
    if (verband) {
      try {
        const { daten } = await holeFreizeitliste(verband, false);
        const fz = (daten.freizeiten || []).find((f) => String(f.id) === fzId);
        if (fz) {
          eintrag = { verband, info: daten, fz };
          geladeneFreizeiten.push(eintrag);
        }
      } catch (e) { /* unten: nicht gefunden */ }
    }
  }
  return eintrag;
}

seiten.freizeit = async function (verId, fzId) {
  const eintrag = await freizeitLaden(verId, fzId);
  if (!eintrag) {
    zeigeSeite("Freizeit", el("p", { class: "leer", text: "Diese Freizeit wurde nicht gefunden. Vielleicht ist sie nicht mehr online." }),
      el("a", { class: "knopf zweit", href: "#/freizeiten", text: "Zur Übersicht" }));
    return;
  }
  const { verband, info, fz } = eintrag;
  const daten = [
    ["Zeitraum", zeitraumText(fz)],
    ["Ort", [fz.ort, fz.land].filter(Boolean).join(", ")],
    ["Abfahrt", fz.abfahrtsort],
    ["Alter", altersText(fz)],
    ["Preis", preisText(fz.preis) + (fz.preis_info ? "\n" + fz.preis_info : "")],
    ["Frühbucher", fz.fruehbucher ? `${preisText(fz.fruehbucher.preis)} bei Anmeldung bis ${datumText(fz.fruehbucher.bis)}` : ""],
    ["Anmeldeschluss", fz.anmeldeschluss ? new Date(fz.anmeldeschluss).toLocaleDateString("de-DE", { day: "2-digit", month: "2-digit", year: "numeric" }) : ""],
    ["Status", fz.status ? fz.status.text : ""],
    ["Leitung", fz.leitung],
    ["Leistungen", fz.leistungen],
    ["Weitere Leistungen", fz.leistungen_extern],
    ["Veranstalter", info.verband.name]
  ].filter(([, w]) => w);

  const knoepfe = el("div", { class: "knoepfe" });
  if (fz.anmeldung_extern) {
    knoepfe.append(el("a", { class: "knopf", href: fz.anmeldung_extern, target: "_blank", rel: "noopener noreferrer", text: "Zur Anmeldung beim Veranstalter" }));
  } else if (fz.teilnehmeranmeldung) {
    knoepfe.append(el("a", { class: "knopf", href: `#/anmelden/${verband.id}/${fz.id}/tn`, text: "Anmelden" }));
  }
  if (fz.mitarbeiteranmeldung) {
    knoepfe.append(el("a", { class: "knopf zweit", href: `#/anmelden/${verband.id}/${fz.id}/ma`, text: "Als Mitarbeiter anmelden" }));
  }
  knoepfe.append(
    el("button", { class: "zweit", type: "button", onclick: () => kalenderdatei(fz, info), text: "In den Kalender" }),
    el("button", { class: "zweit", type: "button", onclick: () => teilen(fz), text: "Teilen" }));

  zeigeSeite(fz.titel,
    fz.untertitel ? el("p", { class: "unter", text: fz.untertitel }) : null,
    el("div", { class: "zeile" },
      fz.art.text ? el("span", { class: "marke", text: fz.art.text }) : null,
      anmeldeschlussVorbei(fz) ? el("span", { class: "marke warnung", text: "Anmeldeschluss vorbei" }) : null),
    el("dl", { class: "daten" }, daten.map(([k, w]) => [el("dt", { text: k }), el("dd", { text: w })])),
    fz.beschreibung ? el("p", { style: null, text: fz.beschreibung }) : null,
    knoepfe,
    el("p", { class: "leise" },
      info.verband.datenschutz ? el("a", { href: info.verband.datenschutz, target: "_blank", rel: "noopener noreferrer", text: "Datenschutzerklärung des Veranstalters" }) : null,
      info.verband.reisebedingungen ? [" · ", el("a", { href: info.verband.reisebedingungen, target: "_blank", rel: "noopener noreferrer", text: "Teilnahmebedingungen" })] : null),
    el("p", {}, el("a", { href: "#/freizeiten", text: "← Zur Übersicht" })));
};

function kalenderdatei(fz, info) {
  const tag = (d) => d.getFullYear() + String(d.getMonth() + 1).padStart(2, "0") + String(d.getDate()).padStart(2, "0");
  const ende = datum(fz.ende || fz.beginn);
  ende.setDate(ende.getDate() + 1);
  const esc = (t) => String(t || "").replace(/[\\;,]/g, (z) => "\\" + z).replace(/\r?\n/g, "\\n");
  const ics = [
    "BEGIN:VCALENDAR", "VERSION:2.0", "PRODID:-//Munus//Freizeitanmeldung//DE", "BEGIN:VEVENT",
    `UID:munus-${info.verband.id}-${fz.id}@${location.hostname || "munus"}`,
    "DTSTAMP:" + new Date().toISOString().replace(/[-:]/g, "").replace(/\.\d+/, ""),
    "DTSTART;VALUE=DATE:" + tag(datum(fz.beginn)),
    "DTEND;VALUE=DATE:" + tag(ende),
    "SUMMARY:" + esc(fz.titel),
    "LOCATION:" + esc([fz.ort, fz.land].filter(Boolean).join(", ")),
    "DESCRIPTION:" + esc((fz.beschreibung || "") + "\n" + info.verband.name),
    "URL:" + fz.anmeldung,
    "END:VEVENT", "END:VCALENDAR", ""].join("\r\n");
  const a = el("a", { href: URL.createObjectURL(new Blob([ics], { type: "text/calendar" })), download: "freizeit-" + fz.id + ".ics" });
  document.body.append(a); a.click(); a.remove();
}

async function teilen(fz) {
  const daten = { title: fz.titel, text: `${fz.titel} (${zeitraumText(fz)})`, url: fz.anmeldung_extern || fz.anmeldung };
  try {
    if (navigator.share) { await navigator.share(daten); return; }
    await navigator.clipboard.writeText(daten.text + " " + daten.url);
    meldung("Der Link wurde kopiert.");
  } catch (e) { /* abgebrochen */ }
}

// --- Anmelden -----------------------------------------------------------------

/** Angaben einer Person, ergänzt um die Angaben des Haushalts */
function angaben(person) {
  const h = stand.haushalt;
  const adr = person.eigene_adresse ? person : h;
  return {
    nachname: person.nachname, vorname: person.vorname, geburtsdatum: person.geburtsdatum,
    geschlecht: person.geschlecht, religion: person.religion,
    strasse: adr.strasse, hausnummer: adr.hausnummer, buchstabe: adr.buchstabe, zusatz: adr.zusatz, plz: adr.plz, ort: adr.ort,
    email: person.email || h.email,
    tel_vorwahl: person.tel_nummer ? person.tel_vorwahl : h.tel_vorwahl,
    tel_nummer: person.tel_nummer || h.tel_nummer,
    handy_vorwahl: person.handy_nummer ? person.handy_vorwahl : h.handy_vorwahl,
    handy_nummer: person.handy_nummer || h.handy_nummer,
    notfall_name: person.notfall_name || h.notfall_name,
    notfall_tel: person.notfall_name ? person.notfall_tel : h.notfall_tel
  };
}

/** Text für das Hinweisfeld: Notfallkontakt und (bei Minderjährigen) Erziehungsberechtigte */
function zusatzHinweis(person, fz) {
  if (!fz.zusatzangaben) return "";
  const a = angaben(person), h = stand.haushalt, teile = [];
  const kontakt = (name, tel) => bereinigen([name, tel].filter(Boolean).join(", "));
  if (a.notfall_name || a.notfall_tel) teile.push("Notfallkontakt: " + kontakt(a.notfall_name, a.notfall_tel));
  const alter = alterAm(person.geburtsdatum, fz.beginn);
  if (alter !== null && alter < 18) {
    const erz = [kontakt(h.erz1_name, h.erz1_tel), kontakt(h.erz2_name, h.erz2_tel)].filter(Boolean);
    if (erz.length) teile.push("Erziehungsberechtigt: " + erz.join("; "));
  }
  return bereinigen(teile.join(" / ")).slice(0, HINWEIS_MAX);
}

seiten.anmelden = async function (verId, fzId, art) {
  const eintrag = await freizeitLaden(verId, fzId);
  if (!eintrag) { location.hash = "#/freizeiten"; return; }
  const { info, fz } = eintrag;
  const mitarbeiter = art === "ma";

  if (stand.personen.length === 0) {
    zeigeSeite("Anmelden",
      el("p", { class: "hinweis", text: "Lege zuerst unter „Personen“ die Person an, die angemeldet werden soll." }),
      el("div", { class: "knoepfe" }, el("a", { class: "knopf", href: "#/person/neu", text: "Person anlegen" })));
    return;
  }

  const sortiert = [...stand.personen].sort((a, b) => Number(altersPassend(b, fz)) - Number(altersPassend(a, fz)));
  const vorwahl = sortiert.find((p) => p.id === stand.filter.person && altersPassend(p, fz)) || sortiert[0];

  const form = el("form", { novalidate: true });
  const personenFeld = el("fieldset", {}, el("legend", { text: mitarbeiter ? "Wer meldet sich als Mitarbeiter an?" : "Wen möchtest du anmelden?" }),
    sortiert.map((p) => {
      const alter = alterAm(p.geburtsdatum, fz.beginn);
      const passt = altersPassend(p, fz);
      return el("label", { class: "auswahl" },
        el("input", { type: "radio", name: "person", value: p.id, checked: p.id === vorwahl.id }),
        el("span", {}, personName(p), alter !== null ? el("span", { class: "leise", text: ` (${alter} Jahre bei Beginn)` }) : null,
          !passt && !mitarbeiter ? el("span", { class: "marke warnung", text: "Alter passt nicht" }) : null));
    }));
  const hinweisFeld = el("textarea", { id: "f_hinweis", name: "hinweis", maxlength: HINWEIS_MAX, rows: 3 });
  const zeichen = el("p", { class: "leise" });
  const codeFeld = mitarbeiter ? feld("Code der Mitarbeiteranmeldung (von der Freizeitleitung)", "mc", "", "text",
    { autocomplete: "off", autocapitalize: "characters", maxlength: 20 }) : null;

  function aktualisieren() {
    const person = stand.personen.find((p) => p.id === new FormData(form).get("person"));
    hinweisFeld.value = person ? zusatzHinweis(person, fz) : "";
    zaehlen();
  }
  function zaehlen() {
    zeichen.textContent = `${hinweisFeld.value.length} von ${HINWEIS_MAX} Zeichen`;
  }
  personenFeld.addEventListener("change", aktualisieren);
  hinweisFeld.addEventListener("input", zaehlen);

  form.append(...[personenFeld,
    codeFeld,
    el("label", { for: "f_hinweis", text: "Hinweis an den Veranstalter (wird ins Feld „Hinweise, Sonstiges“ übernommen)" }),
    hinweisFeld, zeichen,
    el("p", { class: "hinweis", text: `Mit „Weiter“ öffnet sich die Anmeldeseite des Veranstalters (${info.verband.name}). Die Angaben der gewählten Person werden dorthin übertragen und stehen im Formular. Dort prüfst du sie und schickst die Anmeldung ab.` }),
    el("div", { class: "knoepfe" },
      el("button", { type: "submit", text: "Weiter zur Anmeldeseite" }),
      el("a", { class: "knopf zweit", href: `#/freizeit/${verId}/${fzId}`, text: "Zurück" }))].filter(Boolean));

  form.addEventListener("submit", (e) => {
    e.preventDefault();
    const werte = formularWerte(form);
    const person = stand.personen.find((p) => p.id === werte.person);
    if (!person) { meldung("Bitte eine Person auswählen."); return; }
    anmeldeseiteOeffnen(fz, person, bereinigen(werte.hinweis).slice(0, HINWEIS_MAX), mitarbeiter, werte.mc || "");
  });

  zeigeSeite(mitarbeiter ? "Mitarbeiteranmeldung" : "Anmelden",
    el("p", { class: "titel", text: fz.titel + " · " + zeitraumText(fz) }), form);
  aktualisieren();
};

/** Anmeldeformular des Verbands per POST in einem neuen Fenster öffnen */
function anmeldeseiteOeffnen(fz, person, hinweis, mitarbeiter, code) {
  const a = angaben(person);
  const werte = {
    fz: fz.id, qi: "App",
    PNN: a.nachname, PVN: a.vorname,
    PGT: (a.geburtsdatum || "").replace(/-/g, ""),
    PGS: a.geschlecht, PRL: a.religion,
    AST: a.strasse, ANR: a.hausnummer, ABS: a.buchstabe, AZS: a.zusatz, APL: a.plz, AOR: a.ort,
    EMA: a.email, TVW: a.tel_vorwahl, TRN: a.tel_nummer, HVW: a.handy_vorwahl, HRN: a.handy_nummer,
    HIN: hinweis
  };
  if (mitarbeiter) { werte.sp = "ma"; werte.mc = code; }

  const form = el("form", { method: "post", action: fz.anmeldung, target: "_blank", rel: "noopener", hidden: true });
  for (const [name, wert] of Object.entries(werte)) {
    if (wert !== undefined && wert !== null && String(wert) !== "") {
      form.append(el("input", { type: "hidden", name, value: bereinigenFeld(String(wert)) }));
    }
  }
  document.body.append(form);
  form.submit();
  form.remove();
}

/** Zeilenumbrüche würde das Formular als Spam abweisen */
function bereinigenFeld(text) {
  return text.replace(/[\r\n]+/g, " ").trim();
}

// --- Personen und Haushalt -------------------------------------------------------

seiten.personen = function () {
  const h = stand.haushalt;
  const adresse = [[h.strasse, h.hausnummer + h.buchstabe].filter(Boolean).join(" "), [h.plz, h.ort].filter(Boolean).join(" ")].filter(Boolean).join(", ");
  zeigeSeite("Personen",
    el("p", { class: "leise", text: "Alle Angaben werden nur auf diesem Gerät gespeichert." }),
    el("a", { class: "karte", href: "#/haushalt" },
      el("div", { class: "titel", text: "Haushalt" }),
      el("div", { class: "unter", text: adresse || "Anschrift, Kontakt, Erziehungsberechtigte und Notfallkontakt eintragen" })),
    el("h2", { text: "Personen" }),
    stand.personen.length === 0 ? el("p", { class: "leer", text: "Noch keine Personen gespeichert." }) : null,
    stand.personen.map((p) => el("a", { class: "karte", href: "#/person/" + encodeURIComponent(p.id) },
      el("div", { class: "titel", text: personName(p) }),
      el("div", { class: "unter", text: p.geburtsdatum ? "geboren am " + datumText(p.geburtsdatum) + " · " + alterAm(p.geburtsdatum, new Date()) + " Jahre" : "" }))),
    el("div", { class: "knoepfe" }, el("a", { class: "knopf", href: "#/person/neu", text: "Person hinzufügen" })));
};

function adressFelder(q) {
  return [
    el("div", { class: "feldgruppe drei" },
      feld("Straße", "strasse", q.strasse, "text", { autocomplete: "address-line1" }),
      feld("Nr.", "hausnummer", q.hausnummer, "text", { inputmode: "numeric", pattern: "[0-9]*", maxlength: 5 }),
      feld("Buchst.", "buchstabe", q.buchstabe, "text", { maxlength: 1 })),
    feld("Adresszusatz", "zusatz", q.zusatz),
    el("div", { class: "feldgruppe" },
      feld("PLZ", "plz", q.plz, "text", { inputmode: "numeric", autocomplete: "postal-code", maxlength: 10 }),
      feld("Ort", "ort", q.ort, "text", { autocomplete: "address-level2" }))
  ];
}

function kontaktFelder(q, leerHinweis) {
  return [
    feld("E-Mail" + leerHinweis, "email", q.email, "email", { autocomplete: "email" }),
    el("div", { class: "feldgruppe" },
      feld("Telefon Vorwahl", "tel_vorwahl", q.tel_vorwahl, "tel", { maxlength: 6 }),
      feld("Telefon Rufnummer", "tel_nummer", q.tel_nummer, "tel", { maxlength: 10 })),
    el("div", { class: "feldgruppe" },
      feld("Handy Vorwahl", "handy_vorwahl", q.handy_vorwahl, "tel", { maxlength: 6 }),
      feld("Handy Rufnummer", "handy_nummer", q.handy_nummer, "tel", { maxlength: 10 }))
  ];
}

/** Prüfungen wie im Anmeldeformular, damit dort keine Fehler auftreten */
function pruefen(werte, pflicht) {
  const fehler = [];
  for (const [feldname, text] of pflicht) if (!werte[feldname]) fehler.push(`Bitte ${text} angeben.`);
  for (const [k, v] of Object.entries(werte)) {
    if (/[&=§!%?<>]/.test(v)) fehler.push(`Das Feld „${k}“ enthält ein Zeichen, das das Anmeldeformular nicht annimmt (& = § ! % ? < >).`);
  }
  if (werte.hausnummer && !/^\d+$/.test(werte.hausnummer)) fehler.push("Die Hausnummer darf nur Ziffern enthalten (Buchstaben ins Feld „Buchst.“).");
  for (const f of ["tel_vorwahl", "tel_nummer", "handy_vorwahl", "handy_nummer"]) {
    if (werte[f] && !/^\d+$/.test(werte[f])) fehler.push("Telefonnummern bitte nur mit Ziffern, ohne Leer- und Sonderzeichen.");
  }
  if (werte.email && !/^[^\s@]+@[^\s@]+\.[^\s@]+$/.test(werte.email)) fehler.push("Die E-Mail-Adresse ist nicht gültig.");
  return [...new Set(fehler)];
}

function fehlerAnzeigen(form, fehler) {
  let box = form.querySelector(".fehlerbox");
  if (!box) { box = el("div", { class: "hinweis fehlertext fehlerbox", role: "alert" }); form.prepend(box); }
  box.replaceChildren(...fehler.map((t) => el("p", { text: t })));
  box.scrollIntoView({ block: "center" });
}

seiten.haushalt = function () {
  const h = stand.haushalt;
  const form = el("form", { novalidate: true },
    el("p", { class: "leise", text: "Diese Angaben gelten für alle Personen, soweit bei einer Person nichts anderes eingetragen ist." }),
    el("h2", { text: "Anschrift" }), adressFelder(h),
    el("h2", { text: "Kontakt" }), kontaktFelder(h, ""),
    el("h2", { text: "Erziehungsberechtigte" }),
    el("p", { class: "leise", text: "Wird bei Freizeiten für minderjährige Teilnehmer im Hinweisfeld mitgeschickt." }),
    el("div", { class: "feldgruppe" }, feld("Name", "erz1_name", h.erz1_name), feld("Telefon", "erz1_tel", h.erz1_tel, "tel")),
    el("div", { class: "feldgruppe" }, feld("Name", "erz2_name", h.erz2_name), feld("Telefon", "erz2_tel", h.erz2_tel, "tel")),
    el("h2", { text: "Notfallkontakt während der Freizeit" }),
    el("div", { class: "feldgruppe" }, feld("Name", "notfall_name", h.notfall_name), feld("Telefon", "notfall_tel", h.notfall_tel, "tel")),
    el("div", { class: "knoepfe" }, el("button", { type: "submit", text: "Speichern" }), el("a", { class: "knopf zweit", href: "#/personen", text: "Abbrechen" })));
  form.addEventListener("submit", (e) => {
    e.preventDefault();
    const werte = formularWerte(form);
    const fehler = pruefen(werte, []);
    if (fehler.length) { fehlerAnzeigen(form, fehler); return; }
    Object.assign(stand.haushalt, werte);
    speichern();
    meldung("Gespeichert.");
    location.hash = "#/personen";
  });
  zeigeSeite("Haushalt", form);
};

seiten.person = function (id) {
  const neu = id === "neu";
  const alt = stand.personen.find((p) => p.id === id);
  if (!neu && !alt) { location.hash = "#/personen"; return; }
  const p = alt || { id: neueId(), vorname: "", nachname: "", geburtsdatum: "", geschlecht: "", religion: "", eigene_adresse: false };
  const religionen = religionsliste();
  const adresse = el("div", { hidden: !p.eigene_adresse }, adressFelder(p));

  const form = el("form", { novalidate: true },
    el("div", { class: "feldgruppe" },
      feld("Vorname", "vorname", p.vorname, "text", { autocomplete: "given-name", required: true }),
      feld("Nachname", "nachname", p.nachname || (neu && stand.personen[0] ? stand.personen[0].nachname : ""), "text", { autocomplete: "family-name", required: true })),
    feld("Geburtsdatum", "geburtsdatum", p.geburtsdatum, "date", { required: true, max: new Date().toISOString().slice(0, 10) }),
    auswahlFeld("Geschlecht", "geschlecht", p.geschlecht, [["", "bitte wählen"], ["männlich", "männlich"], ["weiblich", "weiblich"]]),
    religionen.length ? auswahlFeld("Religion / Gemeinde", "religion", p.religion, [["", "keine Angabe"], ...religionen.map((r) => [r, r])])
      : feld("Religion / Gemeinde", "religion", p.religion),
    el("h2", { text: "Abweichende Angaben" }),
    el("p", { class: "leise", text: "Leere Felder werden aus dem Haushalt übernommen." }),
    el("label", { class: "auswahl" }, el("input", { type: "checkbox", name: "eigene_adresse", value: "1", checked: !!p.eigene_adresse,
      onchange: (e) => { adresse.hidden = !e.target.checked; } }), "andere Anschrift als der Haushalt"),
    adresse,
    kontaktFelder(p, " (z. B. eigene Adresse)"),
    el("div", { class: "feldgruppe" }, feld("Notfallkontakt Name", "notfall_name", p.notfall_name), feld("Notfallkontakt Telefon", "notfall_tel", p.notfall_tel, "tel")),
    el("div", { class: "knoepfe" },
      el("button", { type: "submit", text: "Speichern" }),
      el("a", { class: "knopf zweit", href: "#/personen", text: "Abbrechen" }),
      neu ? null : el("button", { type: "button", class: "gefahr", text: "Löschen", onclick: () => {
        if (!confirm(personName(p) + " wirklich löschen?")) return;
        stand.personen = stand.personen.filter((x) => x.id !== p.id);
        if (stand.filter.person === p.id) stand.filter.person = "";
        speichern(); meldung("Gelöscht."); location.hash = "#/personen";
      } })));

  form.addEventListener("submit", (e) => {
    e.preventDefault();
    const werte = formularWerte(form);
    werte.eigene_adresse = werte.eigene_adresse === "1";
    if (!werte.eigene_adresse) for (const k of ["strasse", "hausnummer", "buchstabe", "zusatz", "plz", "ort"]) delete werte[k];
    const fehler = pruefen(Object.fromEntries(Object.entries(werte).filter(([, v]) => typeof v === "string")),
      [["vorname", "den Vornamen"], ["nachname", "den Nachnamen"], ["geburtsdatum", "das Geburtsdatum"]]);
    if (werte.geburtsdatum && (alterAm(werte.geburtsdatum, new Date()) < 0 || alterAm(werte.geburtsdatum, new Date()) > 120)) fehler.push("Das Geburtsdatum ist nicht plausibel.");
    if (fehler.length) { fehlerAnzeigen(form, fehler); return; }
    const person = Object.assign({ id: p.id }, werte);
    if (neu) stand.personen.push(person);
    else stand.personen[stand.personen.findIndex((x) => x.id === p.id)] = person;
    speichern();
    meldung("Gespeichert.");
    location.hash = "#/personen";
  });
  zeigeSeite(neu ? "Person hinzufügen" : personName(p), form);
};

/** Auswahl „Religion / Gemeinde“ aus einer geladenen Freizeitliste */
function religionsliste() {
  for (const { daten } of Object.values(stand.listen)) {
    if (daten && Array.isArray(daten.religionen) && daten.religionen.length) return daten.religionen;
  }
  return [];
}

// --- Verbände ----------------------------------------------------------------------

seiten.verbaende = async function () {
  zeigeSeite("Verbände", el("p", { class: "leer", text: "Verbandsliste wird geladen …" }));
  let liste;
  try {
    liste = await holeVerbandsliste();
  } catch (e) {
    zeigeSeite("Verbände", el("p", { class: "hinweis fehlertext", text: "Die Verbandsliste konnte nicht geladen werden. Bitte prüfe die Internetverbindung." }),
      el("button", { type: "button", onclick: () => seiten.verbaende(), text: "Erneut versuchen" }));
    return;
  }
  const gemerkt = new Set(stand.verbaende.map((v) => String(v.id)));
  const form = el("form", {},
    el("p", { class: "leise", text: "Wähle die Verbände, deren Freizeiten angezeigt werden sollen." }),
    liste.map((v) => el("label", { class: "auswahl karte" },
      el("input", { type: "checkbox", name: "verband", value: v.id, checked: gemerkt.has(String(v.id)) }),
      el("span", {}, el("span", { class: "titel", text: v.name }), v.art ? el("span", { class: "leise", text: " · " + v.art }) : null))));
  form.addEventListener("change", () => {
    const ids = new FormData(form).getAll("verband");
    stand.verbaende = liste.filter((v) => ids.includes(String(v.id)))
      .map((v) => ({ id: v.id, name: v.name, kuerzel: v.kuerzel || "", freizeitliste: v.freizeitliste }));
    geladeneFreizeiten = [];
    speichern();
  });
  zeigeSeite("Verbände", form,
    el("div", { class: "knoepfe" }, el("a", { class: "knopf", href: "#/freizeiten", text: "Freizeiten anzeigen" })));
};

// --- Mehr: Sicherung, Datenschutz, Info ------------------------------------------

seiten.mehr = function () {
  const datei = el("input", { type: "file", accept: "application/json,.json", hidden: true });
  datei.addEventListener("change", async () => {
    try {
      const daten = JSON.parse(await datei.files[0].text());
      if (daten.format !== "munus-app-sicherung") throw new Error("Format");
      if (!confirm("Die Angaben auf diesem Gerät werden durch die Sicherung ersetzt. Fortfahren?")) return;
      stand = zusammenfuehren(leererStand(), daten);
      stand.format = "munus-app";
      speichern();
      meldung("Sicherung eingelesen.");
      seiten.mehr();
    } catch (e) {
      meldung("Die Datei ist keine gültige Sicherung dieser App.");
    }
  });

  zeigeSeite("Mehr",
    el("h2", { text: "Datensicherung" }),
    el("p", { text: "Die Angaben liegen nur in diesem Browser. Für einen Gerätewechsel kannst du sie als Datei sichern und auf dem neuen Gerät wieder einlesen. Bewahre die Datei sicher auf; sie enthält persönliche Angaben." }),
    el("div", { class: "knoepfe" },
      el("button", { type: "button", onclick: sichern, text: "Sicherung speichern" }),
      el("button", { type: "button", class: "zweit", onclick: () => datei.click(), text: "Sicherung einlesen" }), datei),
    el("h2", { text: "Datenschutz" }),
    el("p", { text: "Diese App speichert alle Angaben ausschließlich im Speicher dieses Browsers. Es gibt kein Benutzerkonto, und die Angaben werden nicht an den Betreiber dieser App übertragen." }),
    el("p", { text: "Geladen werden nur die öffentlichen Freizeit- und Verbandslisten. Erst wenn du bei einer Freizeit auf „Weiter zur Anmeldeseite“ tippst, werden die Angaben der gewählten Person an die Anmeldeseite des jeweiligen Verbands übertragen. Was dort mit den Angaben geschieht, regelt die Datenschutzerklärung dieses Verbands." }),
    el("p", { text: "Mit „Alle Angaben löschen“ entfernst du alles, was diese App auf dem Gerät gespeichert hat." }),
    el("div", { class: "knoepfe" }, el("button", { type: "button", class: "gefahr", text: "Alle Angaben löschen", onclick: () => {
      if (!confirm("Wirklich alle Personen, Einstellungen und gespeicherten Listen löschen?")) return;
      localStorage.removeItem(SPEICHER_SCHLUESSEL);
      stand = leererStand();
      geladeneFreizeiten = [];
      meldung("Alle Angaben wurden gelöscht.");
      location.hash = "#/freizeiten";
    } })),
    el("h2", { text: "Über diese App" }),
    el("p", { text: `Munus Freizeitanmeldung, Version ${APP_VERSION}. Teil von Munus, der offenen Gemeindedatenbank.` }),
    el("p", {}, "Munus ist freie Software (AGPL-3.0). ",
      el("a", { href: "https://github.com/stefaktiv/munus", target: "_blank", rel: "noopener noreferrer", text: "Quelltext" })));
};

function sichern() {
  const daten = Object.assign({}, stand, { format: "munus-app-sicherung", gesichert: new Date().toISOString() });
  delete daten.listen;
  const a = el("a", {
    href: URL.createObjectURL(new Blob([JSON.stringify(daten, null, 2)], { type: "application/json" })),
    download: "munus-freizeitanmeldung-" + new Date().toISOString().slice(0, 10) + ".json"
  });
  document.body.append(a); a.click(); a.remove();
}

// ---------------------------------------------------------------------------
// Navigation
// ---------------------------------------------------------------------------

async function navigieren() {
  const teile = (location.hash.replace(/^#\/?/, "") || "freizeiten").split("/").map(decodeURIComponent);
  const name = teile[0];
  const reiter = { freizeit: "freizeiten", anmelden: "freizeiten", person: "personen", haushalt: "personen" }[name] || name;
  for (const a of document.querySelectorAll(".leiste a")) {
    a.classList.toggle("aktiv", a.dataset.seite === reiter);
    if (a.dataset.seite === reiter) a.setAttribute("aria-current", "page"); else a.removeAttribute("aria-current");
  }
  const seite = seiten[name] || seiten.freizeiten;
  try {
    if (name === "freizeiten" && geladeneFreizeiten.length && teile[1] !== "neu") zeigeFreizeitliste();
    else await seite(...teile.slice(1));
  } catch (e) {
    console.error(e);
    zeigeSeite("Fehler", el("p", { class: "hinweis fehlertext", text: "Es ist ein Fehler aufgetreten. Bitte lade die Seite neu." }));
  }
}

window.addEventListener("hashchange", navigieren);
window.addEventListener("DOMContentLoaded", navigieren);

if ("serviceWorker" in navigator && (location.protocol === "https:" || location.hostname === "localhost" || location.hostname === "127.0.0.1")) {
  navigator.serviceWorker.register("sw.js").catch((e) => console.warn("Service Worker:", e));
}
