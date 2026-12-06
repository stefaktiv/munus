-- ===========================================================================
-- Munus - neutrale Beispieldaten zum Ausprobieren der Onlinekomponente
--
-- Einspielen NACH sql/schema.sql, nur in einer Test- oder Neuinstallation:
--   mysql -u BENUTZER -p DATENBANK < sql/testdaten.sql
--
-- Alle Namen und Adressen sind erfunden. Die Termine liegen immer in der
-- Zukunft, weil sie beim Einspielen aus dem aktuellen Datum berechnet werden.
-- Im Echtbetrieb kommen diese Daten aus der Access-Datenbank.
--
-- Danach z.B. aufrufen:
--   formular.php?fz=1001            Anmeldung zur Beispielfreizeit
--   formular.php?fz=1001&ga=1       Gruppenanmeldung
--   formular.php?fz=1001&sp=ma      Mitarbeiteranmeldung (Code MUSTER23)
--   freizeitliste.php               Freizeitliste für die App
--   verbandsliste.php               Verbandsliste für die App
--   newsletterauswahl.php           Newsletter abonnieren
-- ===========================================================================

SET NAMES utf8mb4;

-- --- Einstellungen der Organisation ----------------------------------------
INSERT INTO Datenbankeinstellungen
  (DE_ID, DE_VER_ID, DE_VER_Bezeichnung, DE_VER_Bezeichnung_mittel, DE_VER_Bezeichnung_kurz,
   Adr_Strasse, Adr_Nr_von, Adr_Buchstabe, Adr_PLZ, Adr_Ort, Tel_Vorwahl, Tel_Rufnummer,
   Email_Adresse, Email_Adresse_Kassierer, DE_VER_URL, DE_Online_URL, DE_Pers_Religion_Anzeige,
   DE_Format_Bestaetigungsmails, DE_VER_Datenschutzerklaerung)
VALUES
  (1, 1, 'Musterjugendverband e.V.', 'Musterjugendverband', 'MJV',
   'Musterstraße', 7, 'a', '77777', 'Musterstadt', '0777', '12345678',
   'info@example.org', 'kasse@example.org', 'https://www.example.org', 'https://anmeldung.example.org', 1,
   1, 'https://www.example.org/datenschutz');

-- --- Katalogwerte ----------------------------------------------------------
-- Schlüssel 2 = Freizeitart, 11 = Religion/Gemeinde, 23 = Geschlecht,
-- 25 = Status der Freizeit, 26 = Zielgruppe (Logo), 27 = Kategorie (Profil)
INSERT INTO Katalogwerte (VER_ID, Kat_ID, Kat_Schluessel, Kat_Wert, Kat_Kuerzel, Kat_Klartext, Kat_Anlagedatum) VALUES
  (1, 201, 2, 1000, '', 'Freizeit',  NOW()),
  (1, 202, 2, 2000, '', 'Event',     NOW()),
  (1, 203, 2, 3000, '', 'Schulung',  NOW()),

  (1, 1101, 11,  1, 'EFG', 'EFG - Evangelisch-Freikirchliche Gemeinde', NOW()),
  (1, 1102, 11,  2, 'BFP', 'BFP - Freikirchliche Pfingstgemeinde',      NOW()),
  (1, 1103, 11,  3, 'EMK', 'EMK - Evangelisch-methodistische Gemeinde', NOW()),
  (1, 1104, 11,  4, 'EL',  'EL - Evangelisch-Lutherische Kirche',       NOW()),
  (1, 1105, 11,  5, 'FEG', 'FEG - Freie evangelische Gemeinde',         NOW()),
  (1, 1106, 11,  6, 'ICF', 'ICF - International Christian Fellowship',  NOW()),
  (1, 1107, 11,  7, 'LKG', 'LKG - Landeskirchliche Gemeinschaft',       NOW()),
  (1, 1108, 11,  8, 'RK',  'RK - Römisch-katholische Kirche',           NOW()),
  (1, 1109, 11,  9, '',    'Andere Freikirche',                         NOW()),
  (1, 1110, 11, 10, '',    'Hinduist',                                  NOW()),
  (1, 1111, 11, 11, '',    'Muslim',                                    NOW()),
  (1, 1112, 11, 12, '',    'Jude',                                      NOW()),
  (1, 1113, 11, 13, '',    'Ohne Religion',                             NOW()),

  (1, 2310, 23, 10, 'm', 'männlich', NOW()),
  (1, 2320, 23, 20, 'w', 'weiblich', NOW()),
  (1, 2330, 23, 30, 'd', 'divers',   NOW()),

  (1, 2501, 25, 1, '', 'Anmeldung möglich',  NOW()),
  (1, 2504, 25, 4, '', 'Warteliste',         NOW()),

  (1, 2601, 26, 1, '', 'Kinder und Teenager', NOW()),

  (1, 2720, 27, 20, '', 'Freizeit', NOW());

-- --- Beispielfreizeit ------------------------------------------------------
INSERT INTO Freizeiten
  (FZ_Eintrag_intern, FZ_Nutzer_intern, VER_ID, FZ_ID, FZ_Art, FZ_Ort, FZ_Abfahrtsort, FZ_Land,
   FZ_Alter_min, FZ_Alter_max, FZ_Beginn, FZ_Ende, FZ_Preis, FZ_Anzahlung, FZ_Mitarbeiterpreis,
   FZ_Fruehbucherrabatt, FZ_Fruehbucherrabatt_Datum, FZ_Fruehbucherrabatt_Preis,
   FZ_TN_max, FZ_TN_min, FZ_Titel, FZ_Titel_Geschlecht, FZ_Leitung, FZ_Beschreibung,
   FZ_online_Mail_VER, FZ_online_Mail_TN, FZ_online_Status_Person, FZ_online_Gruppe,
   FZ_online_Einzelanmeldung, FZ_online_Gruppenanmeldung,
   FZ_online_Optionsfeld_1, FZ_online_Optionsfeld_1_Beschr,
   FZ_online_MA_ZC, FZ_online_MA_Code, FZ_online_am, FZ_online_durch, FZ_Status, FZ_Anmeldeschluss, FZ_Profil)
VALUES
  (CURDATE(), 'Beispieldaten', 1, 1001, 1000, 'Musterhausen', 'Musterstadt', 'Deutschland',
   10, '14', DATE_ADD(CURDATE(), INTERVAL 90 DAY), DATE_ADD(CURDATE(), INTERVAL 97 DAY), 290, 50, 150,
   -1, DATE_ADD(CURDATE(), INTERVAL 30 DAY), 260,
   40, 15, 'Sommerfreizeit am See', 'die', 'Alex Beispiel',
   'Eine Woche Zeltlager mit Spielen, Baden, Lagerfeuer und Andachten.',
   -1, -1, -1, -1,
   -1, -1,
   -1, 'Ich bin Vegetarier',
   'BEISPIELCODE1234', 'MUSTER23', CURDATE(), 'Beispieldaten', 1, DATE_ADD(CURDATE(), INTERVAL 60 DAY), 20),
  (CURDATE(), 'Beispieldaten', 1, 1002, 2000, 'Musterstadt', '', 'Deutschland',
   13, '', DATE_ADD(CURDATE(), INTERVAL 40 DAY), DATE_ADD(CURDATE(), INTERVAL 41 DAY), 25, 0, 0,
   0, NULL, 0,
   200, 0, 'Jugendtag', 'der', 'Kim Beispiel',
   'Ein Tag mit Musik, Workshops und Gottesdienst für alle ab 13 Jahren.',
   -1, -1, 0, 0,
   -1, -1,
   0, '',
   '', '', CURDATE(), 'Beispieldaten', 1, NULL, 20),
  (CURDATE(), 'Beispieldaten', 1, 1003, 3000, 'Beispieldorf', '', 'Deutschland',
   16, '99', DATE_ADD(CURDATE(), INTERVAL 120 DAY), DATE_ADD(CURDATE(), INTERVAL 123 DAY), 120, 0, 0,
   0, NULL, 0,
   20, 8, 'Grundkurs für Gruppenleiter', 'den', 'Sam Beispiel',
   'Schulung für neue Mitarbeiter in der Kinder- und Jugendarbeit.',
   -1, -1, 0, 0,
   -1, 0,
   0, '',
   '', 'KURS4567', CURDATE(), 'Beispieldaten', 1, DATE_ADD(CURDATE(), INTERVAL 100 DAY), 40);

-- Freizeitoption mit drei Auswahlmöglichkeiten (Auswahl als Ressourcen).
-- Res_Zielgruppe ist eine Bitmaske: 1 = Teilnehmer, 2 = Begleitpersonen, 4 = Mitarbeiter
INSERT INTO Freizeitoptionen (FZO_ID, FZ_ID, FZO_Titel, FZO_Beschreibung, FZO_Anzahl_pro_Person,
                              FZO_Anzahl_Felder_online, FZO_oberste_Auswahl_als_Standard, FZO_hochgeladen_durch, FZO_hochgeladen_am)
VALUES (501, 1001, 'T-Shirt-Größe', 'Jeder Teilnehmer erhält ein Freizeit-T-Shirt.', 1, 1, -1, 'Beispieldaten', CURDATE());

INSERT INTO Ressourcen (Res_Eintrag_intern, Res_Nutzer_intern, FZO_ID, FZ_ID, Res_ID, Res_Sortierung, Res_Zielgruppe, Res_Kategorie, Res_Titel, Res_importiert)
VALUES
  (CURDATE(), 'Beispieldaten', 501, 1001, 5011, 1, 7, 0, 'Größe S', -1),
  (CURDATE(), 'Beispieldaten', 501, 1001, 5012, 2, 7, 0, 'Größe M', -1),
  (CURDATE(), 'Beispieldaten', 501, 1001, 5013, 3, 7, 0, 'Größe L', -1);

-- --- Newsletter ------------------------------------------------------------
INSERT INTO Newsletter (NL_ID, VER_ID, NL_Titel, NL_Beschreibung, NL_aktuell, NL_Upload_durch, NL_Upload_am) VALUES
  (1, 1, 'Freizeitinfo',  'Informationen zu neuen Freizeiten und Veranstaltungen.', -1, 'Beispieldaten', CURDATE()),
  (2, 1, 'Mitarbeiter',   'Neuigkeiten für ehrenamtliche Mitarbeiter.',            -1, 'Beispieldaten', CURDATE());

-- --- Gemeindemitarbeiter -------------------------------------------------------
-- Kataloge für Aufgaben wie in der Access-Datenbank (sql-server/daten/munus_grunddaten.sql):
-- 35 = Art der Gemeindemitarbeit, 36 = Funktion. Passend dazu in config/verbandinfo.php:
--   $VER_Kat_PGMA_Art = 35;  $VER_Kat_PGMA_Funktion = 36;   (Standard der Vorlage)
INSERT INTO Katalogwerte (VER_ID, Kat_ID, Kat_Schluessel, Kat_Wert, Kat_Klartext, Kat_Anlagedatum) VALUES
  (1, 3510, 35, 10, 'Ehrenamtlicher Mitarbeiter', NOW()),
  (1, 3520, 35, 20, 'Hauptamtlicher Mitarbeiter', NOW()),
  (1, 3530, 35, 30, 'Externer Mitarbeiter', NOW()),
  (1, 36101, 36, 10100, 'Kinderarbeit', NOW()),
  (1, 36104, 36, 10400, 'Jugendarbeit', NOW()),
  (1, 36301, 36, 30100, 'Pastor', NOW()),
  (1, 36403, 36, 40300, 'Technik', NOW()),
  (1, 36501, 36, 50100, 'Musik', NOW());

-- Katalog 44 "Aufmerksam geworden durch" (Auswahl im Anmeldeformular)
INSERT INTO Katalogwerte (VER_ID, Kat_ID, Kat_Schluessel, Kat_Wert, Kat_Klartext, Kat_Anlagedatum) VALUES
  (1, 4410, 44, 10, 'Werbung auf einer Veranstaltung des Verbands', NOW()),
  (1, 4420, 44, 20, 'Internetseite des Verbands', NOW()),
  (1, 4430, 44, 30, 'Newsletter des Verbands', NOW()),
  (1, 4440, 44, 40, 'Flyer des Verbands', NOW()),
  (1, 4450, 44, 50, 'Jahresprogramm des Verbands', NOW()),
  (1, 4460, 44, 60, 'Meine Gemeinde', NOW()),
  (1, 4470, 44, 70, 'Meine Familie', NOW()),
  (1, 4480, 44, 80, 'Freunde / Bekannte', NOW()),
  (1, 4490, 44, 90, 'Internetsuche', NOW()),
  (1, 4500, 44, 100, 'Zufall', NOW());

-- Aufruf der Rückmeldung danach z.B.:
--   persgmdrueckmeldung.php?ha=BEISPIELZUGANGSCODE1234567890&pgid=3001&pid=4001&gid=5001&rm=2
INSERT INTO Gemeindemitarbeiter
  (Pers_ID, Pers_Nachname, Pers_Vorname, Pers_Geschlecht, Pers_Religion, Adr_Strasse, Adr_Nr_von, Adr_PLZ, Adr_Ort,
   Email_Adresse, Tel_Landesvorwahl, Tel_Vorwahl, Tel_Rufnummer, Gmd_ID, Gmd_Name, Gmd_Ort, Gmd_Konfession,
   PersGmd_ID, GM_Link_ZC, GM_Link_letzte_Abfrage, GM_Link_letzte_Abfrage_durch)
VALUES
  (4001, 'Beispiel', 'Robin', 30, 1, 'Kirchweg', 3, '77777', 'Musterstadt',
   'robin.beispiel@example.org', '0049', '0777', '987654', 5001, 'Beispielgemeinde', 'Musterstadt', 'Freikirche',
   3001, 'BEISPIELZUGANGSCODE1234567890', CURDATE(), 'Beispieldaten');

INSERT INTO PersGmd_Mitarbeiter (PGMA_ID, PersGmd_ID, PGMA_Art, PGMA_Funktion, PGMA_Beginn, PGMA_Anlagedatum, PGMA_online_angelegt_durch) VALUES
  (601, 3001, 10, 10400, '2020-09-01', CURDATE(), 'Beispieldaten'),
  (602, 3001, 10, 50100, '2022-01-01', CURDATE(), 'Beispieldaten');

-- --- Verbandsliste für die App ----------------------------------------------
-- Nur auf der zentralen Onlinekomponente; im Echtbetrieb aus der Zentraldatei hochgeladen.
INSERT INTO Verbandsliste (VER_ID, VER_Name, VER_Kuerzel, VER_Art, VER_Webseite, VER_Online_URL, VER_Sortierung, VL_hochgeladen_am) VALUES
  (1, 'Musterjugendverband e.V.', 'MJV', 'Jugendverband', 'https://www.example.org', 'https://anmeldung.example.org', 1, NOW()),
  (2, 'Beispieljugendverband Nord',  'BJN', 'Jugendverband', 'https://nord.example.org', 'https://anmeldung-nord.example.org', 2, NOW());
