-- ===========================================================================
-- Munus - Onlinekomponente: Datenbankschema (Neuaufbau)
--
-- Legt alle Tabellen der Onlinekomponente neu an. VORHANDENE TABELLEN MIT
-- GLEICHEM NAMEN WERDEN GELÖSCHT (inklusive aller Daten).
--
-- Voraussetzungen: MySQL 5.7+ (getestet mit 8.0) oder MariaDB 10.3+, Zeichensatz utf8mb4.
-- Ausführen z.B. mit:  mysql -u BENUTZER -p DATENBANK < schema.sql
-- oder in phpMyAdmin im Reiter "SQL"/"Importieren".
--
-- Konventionen:
--   - Zeichensatz utf8mb4 / Sortierung utf8mb4_unicode_ci (alle Sprachen, Emoji)
--   - Tabellen- und Spaltennamen nur mit ASCII-Zeichen (ae/oe/ue/ss statt Umlauten)
--   - Spalten haben sinnvolle Standardwerte, optionale Datumswerte sind NULL
--     (keine ungültigen Datumswerte wie 0000-00-00)
--   - Kennzeichen (ja/nein) sind TINYINT: 0 = nein, -1 oder 1 = ja (wie in Access)
--
-- Herkunft der Werte: Spalten mit dem Zusatz "_intern"/"_online" vergibt die
-- Onlinekomponente, alle übrigen IDs stammen aus der Access-Datenbank.
-- ===========================================================================

SET NAMES utf8mb4;
SET FOREIGN_KEY_CHECKS = 0;

-- ---------------------------------------------------------------------------
-- Einstellungen und Kataloge (aus Access hochgeladen)
-- ---------------------------------------------------------------------------

DROP TABLE IF EXISTS `Datenbankeinstellungen`;
CREATE TABLE `Datenbankeinstellungen` (
  `DE_ID_online` INT NOT NULL AUTO_INCREMENT,
  `DE_ID` INT NOT NULL DEFAULT 0,
  `DE_VER_ID` INT NOT NULL DEFAULT 0,
  `DE_VER_Bezeichnung` VARCHAR(150) NOT NULL DEFAULT '' COMMENT 'Bezeichnung lang',
  `DE_VER_Bezeichnung_mittel` VARCHAR(100) NOT NULL DEFAULT '',
  `DE_VER_Bezeichnung_kurz` VARCHAR(50) NOT NULL DEFAULT '',
  `Adr_Strasse` VARCHAR(100) NOT NULL DEFAULT '',
  `Adr_Nr_von` INT NOT NULL DEFAULT 0,
  `Adr_Buchstabe` VARCHAR(10) NOT NULL DEFAULT '',
  `Adr_PLZ` VARCHAR(12) NOT NULL DEFAULT '',
  `Adr_Ort` VARCHAR(100) NOT NULL DEFAULT '',
  `Tel_Vorwahl` VARCHAR(10) NOT NULL DEFAULT '',
  `Tel_Rufnummer` VARCHAR(20) NOT NULL DEFAULT '',
  `Fax_Vorwahl` VARCHAR(10) NOT NULL DEFAULT '',
  `Fax_Rufnummer` VARCHAR(20) NOT NULL DEFAULT '',
  `Email_Adresse` VARCHAR(255) NOT NULL DEFAULT '',
  `Email_Adresse_Kassierer` VARCHAR(255) NOT NULL DEFAULT '',
  `DE_VER_URL` VARCHAR(255) NOT NULL DEFAULT '',
  `DE_Online_URL` VARCHAR(255) NOT NULL DEFAULT '',
  `DE_PersGmd_bestaetigen_URL` VARCHAR(255) NOT NULL DEFAULT '',
  `DE_NLS_URL` VARCHAR(255) NOT NULL DEFAULT '',
  `DE_Pers_Religion_Anzeige` TINYINT NOT NULL DEFAULT 0,
  `DE_Format_Bestaetigungsmails` INT NOT NULL DEFAULT 0,
  `DE_VER_Datenschutzerklaerung` VARCHAR(255) NOT NULL DEFAULT '',
  PRIMARY KEY (`DE_ID_online`),
  KEY `DE_ID` (`DE_ID`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

DROP TABLE IF EXISTS `Katalogwerte`;
CREATE TABLE `Katalogwerte` (
  `OKat_ID` INT NOT NULL AUTO_INCREMENT,
  `VER_ID` INT NOT NULL DEFAULT 0,
  `Kat_ID` INT NOT NULL DEFAULT 0,
  `Kat_Schluessel` INT NOT NULL DEFAULT 0 COMMENT 'Art des Katalogs, z.B. 2 = Freizeitart, 11 = Religion, 23 = Geschlecht',
  `Kat_Wert` INT NOT NULL DEFAULT 0,
  `Kat_Kuerzel` VARCHAR(20) NOT NULL DEFAULT '',
  `Kat_Klartext` VARCHAR(255) NOT NULL DEFAULT '',
  `Kat_Beschreibung` VARCHAR(255) NOT NULL DEFAULT '',
  `Kat_nicht_loeschbar` TINYINT NOT NULL DEFAULT 0,
  `Kat_inaktuell` TINYINT NOT NULL DEFAULT 0,
  `Kat_Anlagedatum` DATETIME NULL DEFAULT NULL,
  `Kat_angelegt_durch` INT NOT NULL DEFAULT 0,
  PRIMARY KEY (`OKat_ID`),
  KEY `Kat_ID` (`Kat_ID`),
  KEY `Schluessel_Wert` (`Kat_Schluessel`,`Kat_Wert`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;


-- ---------------------------------------------------------------------------
-- Freizeiten (aus Access hochgeladen)
-- ---------------------------------------------------------------------------

DROP TABLE IF EXISTS `Freizeiten`;
CREATE TABLE `Freizeiten` (
  `FZ_ID_intern` INT NOT NULL AUTO_INCREMENT,
  `FZ_Eintrag_intern` DATE NULL DEFAULT NULL,
  `FZ_IP_intern` VARCHAR(45) NOT NULL DEFAULT '',
  `FZ_Nutzer_intern` VARCHAR(100) NOT NULL DEFAULT '',
  `VER_ID` INT NOT NULL DEFAULT 0,
  `FZ_ID` INT NOT NULL,
  `FZ_Art` INT NOT NULL DEFAULT 0 COMMENT 'Katalogwert (Schlüssel 2)',
  `FZ_Ort` VARCHAR(100) NOT NULL DEFAULT '',
  `FZ_Abfahrtsort` VARCHAR(100) NOT NULL DEFAULT '',
  `FZ_Land` VARCHAR(100) NOT NULL DEFAULT '',
  `FZ_Alter_min` INT NOT NULL DEFAULT 0,
  `FZ_Alter_max` VARCHAR(3) NOT NULL DEFAULT '',
  `FZ_Beginn` DATE NULL DEFAULT NULL,
  `FZ_Ende` DATE NULL DEFAULT NULL,
  `FZ_Preis` DOUBLE NOT NULL DEFAULT 0 COMMENT 'Teilnahmegebühr',
  `FZ_Anzahlung` DOUBLE NOT NULL DEFAULT 0,
  `FZ_Mitarbeiterpreis` DOUBLE NOT NULL DEFAULT 0,
  `FZ_Fruehbucherrabatt` TINYINT NOT NULL DEFAULT 0,
  `FZ_Fruehbucherrabatt_Datum` DATE NULL DEFAULT NULL,
  `FZ_Fruehbucherrabatt_Preis` DOUBLE NOT NULL DEFAULT 0,
  `FZ_TN_max` INT NOT NULL DEFAULT 0,
  `FZ_TN_min` INT NOT NULL DEFAULT 0,
  `FZ_TN_max_maennlich` INT NOT NULL DEFAULT 0,
  `FZ_TN_max_weiblich` INT NOT NULL DEFAULT 0,
  `FZ_Titel` VARCHAR(100) NOT NULL DEFAULT '',
  `FZ_Titel_Geschlecht` VARCHAR(10) NOT NULL DEFAULT '',
  `FZ_Leitung` VARCHAR(100) NOT NULL DEFAULT '',
  `FZ_Beschreibung` TEXT NULL,
  `FZ_online_Mail_VER` TINYINT NOT NULL DEFAULT 0,
  `FZ_online_Mail_TN` TINYINT NOT NULL DEFAULT 0,
  `FZ_online_Status_Person` TINYINT NOT NULL DEFAULT 0,
  `FZ_online_Gruppe` TINYINT NOT NULL DEFAULT 0,
  `FZ_online_Pflichtfeldreduzierung` TINYINT NOT NULL DEFAULT 0,
  `FZ_online_Geschwisterrabatt` TINYINT NOT NULL DEFAULT 0,
  `FZ_online_Optionsfeld_1` TINYINT NOT NULL DEFAULT 0,
  `FZ_online_Optionsfeld_1_Beschr` VARCHAR(100) NOT NULL DEFAULT '',
  `FZ_online_Optionsfeld_2` TINYINT NOT NULL DEFAULT 0,
  `FZ_online_Optionsfeld_2_Beschr` VARCHAR(100) NOT NULL DEFAULT '',
  `FZ_online_Optionsfeld_3` TINYINT NOT NULL DEFAULT 0,
  `FZ_online_Optionsfeld_3_Beschr` VARCHAR(100) NOT NULL DEFAULT '',
  `FZ_online_Einzelanmeldung` TINYINT NOT NULL DEFAULT 0,
  `FZ_online_Gruppenanmeldung` TINYINT NOT NULL DEFAULT 0,
  `FZ_online_Fahrgemeinschaften` TINYINT NOT NULL DEFAULT 0,
  `FZ_online_MA_ZC` VARCHAR(32) NOT NULL DEFAULT '' COMMENT 'Zugangscode für Mitarbeiter (Teilnehmerlisten)',
  `FZ_online_MA_Code` VARCHAR(16) NOT NULL DEFAULT '' COMMENT 'Code für die Mitarbeiteranmeldung (leer = keine Mitarbeiteranmeldung)',
  `FZ_online_Zusatztext_1` VARCHAR(255) NOT NULL DEFAULT '',
  `FZ_online_Zusatztext_2` VARCHAR(255) NOT NULL DEFAULT '',
  `FZ_online_Zusatztext_3` VARCHAR(255) NOT NULL DEFAULT '',
  `FZ_online_Zusatztext_4` VARCHAR(255) NOT NULL DEFAULT '',
  `FZ_online_Zusatztext_5` VARCHAR(255) NOT NULL DEFAULT '',
  `FZ_online_Zusatztext_6` VARCHAR(255) NOT NULL DEFAULT '',
  `FZ_online_am` DATE NULL DEFAULT NULL,
  `FZ_online_durch` VARCHAR(100) NOT NULL DEFAULT '',
  `QF_Art` INT NOT NULL DEFAULT 0,
  `FZ_Status` INT NOT NULL DEFAULT 1,
  `FZ_Titel_Zusatz` VARCHAR(255) NULL DEFAULT NULL,
  `FZ_Anreise` VARCHAR(100) NULL DEFAULT NULL,
  `FZ_Leistungen` VARCHAR(255) NULL DEFAULT NULL,
  `FZ_Leistungen_extern` VARCHAR(255) NULL DEFAULT NULL,
  `FZ_Logo` INT NOT NULL DEFAULT 1,
  `FZ_Anmeldeschluss` DATETIME NULL DEFAULT NULL,
  `FZ_online_URL_extern` VARCHAR(255) NULL DEFAULT NULL,
  `FZ_weitere_Veranstalter` TINYINT NOT NULL DEFAULT 0,
  `FZ_Profil` INT NOT NULL DEFAULT 20,
  `FZ_separates_Konto` TINYINT NOT NULL DEFAULT 0,
  `FZ_Preis_Info` VARCHAR(255) NULL DEFAULT NULL,
  PRIMARY KEY (`FZ_ID_intern`),
  UNIQUE KEY `FZ_ID` (`FZ_ID`),
  KEY `FZ_Beginn_Status` (`FZ_Beginn`,`FZ_Status`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

DROP TABLE IF EXISTS `FZVER`;
CREATE TABLE `FZVER` (
  `FZVER_ID` INT NOT NULL AUTO_INCREMENT,
  `FZ_ID` INT NOT NULL DEFAULT 0,
  `VER_ID` INT NOT NULL DEFAULT 0,
  `FZVER_Anlagedatum` DATETIME NULL DEFAULT NULL,
  `FZVER_angelegt_durch` INT NOT NULL DEFAULT 0 COMMENT 'ID des Benutzers',
  PRIMARY KEY (`FZVER_ID`),
  KEY `FZ_ID` (`FZ_ID`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='Weitere Veranstalter einer Freizeit';

DROP TABLE IF EXISTS `Freizeitoptionen`;
CREATE TABLE `Freizeitoptionen` (
  `FZO_ID_Online` INT NOT NULL AUTO_INCREMENT,
  `FZO_ID` INT NOT NULL DEFAULT 0,
  `FZ_ID` INT NOT NULL DEFAULT 0,
  `FZO_Titel` VARCHAR(255) NOT NULL DEFAULT '',
  `FZO_Beschreibung` TEXT NULL,
  `FZO_Anzahl_pro_Person` INT NOT NULL DEFAULT 0,
  `FZO_Anzahl_Felder_online` INT NOT NULL DEFAULT 0,
  `FZO_oberste_Auswahl_als_Standard` TINYINT NOT NULL DEFAULT 0,
  `FZO_hochgeladen_durch` VARCHAR(100) NOT NULL DEFAULT '',
  `FZO_hochgeladen_am` DATE NULL DEFAULT NULL,
  PRIMARY KEY (`FZO_ID_Online`),
  KEY `FZO_ID` (`FZO_ID`),
  KEY `FZ_ID` (`FZ_ID`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

DROP TABLE IF EXISTS `Ressourcen`;
CREATE TABLE `Ressourcen` (
  `Res_ID_intern` INT NOT NULL AUTO_INCREMENT,
  `Res_Eintrag_intern` DATE NULL DEFAULT NULL,
  `Res_Nutzer_intern` VARCHAR(100) NOT NULL DEFAULT '',
  `FZO_ID` INT NOT NULL DEFAULT 0,
  `FZ_ID` INT NOT NULL DEFAULT 0,
  `Pers_ID` INT NOT NULL DEFAULT 0,
  `Pers_Emailadresse` VARCHAR(255) NOT NULL DEFAULT '',
  `Res_ID` INT NOT NULL DEFAULT 0,
  `Gmd_ID` INT NOT NULL DEFAULT 0,
  `XML_ID` INT NOT NULL DEFAULT 0,
  `Res_Sortierung` INT NOT NULL DEFAULT 0,
  `Res_Zielgruppe` INT NOT NULL DEFAULT 0,
  `Res_Zugangscode` VARCHAR(50) NOT NULL DEFAULT '',
  `Res_nur_maennlich` TINYINT NOT NULL DEFAULT 0,
  `Res_nur_weiblich` TINYINT NOT NULL DEFAULT 0,
  `Res_Kategorie` INT NOT NULL DEFAULT 0,
  `Res_Titel` VARCHAR(255) NOT NULL DEFAULT '',
  `Res_Buchung` TINYINT NOT NULL DEFAULT 0,
  `Res_Buchung_Betrag` DOUBLE NOT NULL DEFAULT 0,
  `Res_Beschreibung` TEXT NULL,
  `Res_importiert` TINYINT NOT NULL DEFAULT 0,
  PRIMARY KEY (`Res_ID_intern`),
  KEY `Res_ID` (`Res_ID`),
  KEY `FZ_ID` (`FZ_ID`),
  KEY `FZO_ID` (`FZO_ID`),
  KEY `Res_importiert` (`Res_importiert`,`Res_Kategorie`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='Gruppen, Auswahlmöglichkeiten von Freizeitoptionen u.a.';

DROP TABLE IF EXISTS `Dokumentenspeicher`;
CREATE TABLE `Dokumentenspeicher` (
  `DS_ID_intern` INT NOT NULL AUTO_INCREMENT,
  `DS_ID` INT NOT NULL DEFAULT 0,
  `VER_ID` INT NOT NULL DEFAULT 0,
  `FZ_ID` INT NOT NULL DEFAULT 0,
  `FZ_Versand` TINYINT NOT NULL DEFAULT 0,
  `PersFZ_ID` INT NOT NULL DEFAULT 0,
  `DS_Verwendungszweck` INT NOT NULL DEFAULT 0 COMMENT '310 = Titelbild, 311 = weiteres Bild, 320 = Flyer',
  `DS_Zielgruppe` INT NOT NULL DEFAULT 0,
  `DS_Dokument` MEDIUMBLOB NULL COMMENT 'Dateiinhalt (bis 16 MB)',
  `DS_Dateiname` VARCHAR(255) NOT NULL DEFAULT '',
  `DS_Dateiendung` VARCHAR(10) NOT NULL DEFAULT '',
  `DS_Copyright` VARCHAR(255) NOT NULL DEFAULT '',
  `DS_Copyright_Link` VARCHAR(255) NOT NULL DEFAULT '',
  `DS_Hashwert` VARCHAR(128) NOT NULL DEFAULT '',
  `DS_Anlagedatum` DATETIME NULL DEFAULT NULL,
  `DS_angelegt_durch` VARCHAR(100) NOT NULL DEFAULT '',
  `DS_Letzte_Aenderung` DATETIME NULL DEFAULT NULL,
  PRIMARY KEY (`DS_ID_intern`),
  KEY `DS_ID` (`DS_ID`),
  KEY `FZ_ID` (`FZ_ID`,`DS_Verwendungszweck`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;


-- ---------------------------------------------------------------------------
-- Online erfasste Daten (werden von Access abgeholt)
-- ---------------------------------------------------------------------------

DROP TABLE IF EXISTS `Anmeldung`;
CREATE TABLE `Anmeldung` (
  `Anmeldung_ID` INT NOT NULL AUTO_INCREMENT,
  `Anmeldung_ZC` VARCHAR(32) NOT NULL DEFAULT '' COMMENT 'Zufallscode gegen doppelte Anmeldungen',
  `Pers_Nachname` VARCHAR(100) NOT NULL DEFAULT '',
  `Pers_Vorname` VARCHAR(100) NOT NULL DEFAULT '',
  `Pers_Geburtsdatum` DATE NULL DEFAULT NULL,
  `Pers_Geschlecht` INT NOT NULL DEFAULT 0 COMMENT 'Katalogwert (Schlüssel 23)',
  `Pers_Religion` INT NOT NULL DEFAULT 0 COMMENT 'Katalogwert (Schlüssel 11)',
  `Adr_Strasse` VARCHAR(150) NOT NULL DEFAULT '',
  `Adr_Nr_von` INT NOT NULL DEFAULT 0,
  `Adr_Nr_bis` INT NOT NULL DEFAULT 0,
  `Adr_Buchstabe` VARCHAR(10) NOT NULL DEFAULT '',
  `Adr_Zusatz` VARCHAR(150) NOT NULL DEFAULT '',
  `Adr_PLZ` VARCHAR(10) NOT NULL DEFAULT '',
  `Adr_Ort` VARCHAR(100) NOT NULL DEFAULT '',
  `Email_Adresse` VARCHAR(255) NOT NULL DEFAULT '',
  `Tel_Landesvorwahl` VARCHAR(6) NOT NULL DEFAULT '',
  `Tel_Vorwahl` VARCHAR(10) NOT NULL DEFAULT '',
  `Tel_Rufnummer` VARCHAR(20) NOT NULL DEFAULT '',
  `Handy_Landesvorwahl` VARCHAR(6) NOT NULL DEFAULT '',
  `Handy_Vorwahl` VARCHAR(10) NOT NULL DEFAULT '',
  `Handy_Rufnummer` VARCHAR(20) NOT NULL DEFAULT '',
  `Fax_Landesvorwahl` VARCHAR(6) NOT NULL DEFAULT '',
  `Fax_Vorwahl` VARCHAR(10) NOT NULL DEFAULT '',
  `Fax_Rufnummer` VARCHAR(20) NOT NULL DEFAULT '',
  `FZ_ID` INT NOT NULL DEFAULT 0,
  `Anmeldung_Status_Person` INT NOT NULL DEFAULT 0,
  `Anmeldung_Zusatz` VARCHAR(255) NOT NULL DEFAULT '',
  `Anmeldung_Info_von` VARCHAR(255) NOT NULL DEFAULT '',
  `Anmeldung_Quellinfo` VARCHAR(255) NOT NULL DEFAULT '',
  `FZO_Anzahl` INT NOT NULL DEFAULT 0,
  `XML_Gruppe` VARCHAR(100) NOT NULL DEFAULT '',
  `XML_Gemeinde` VARCHAR(100) NOT NULL DEFAULT '',
  `XML_Mannschaft` VARCHAR(100) NOT NULL DEFAULT '',
  `XML_Geschwisterrabatt` TINYINT NOT NULL DEFAULT 0,
  `XML_Optionsfeld_1` VARCHAR(255) NOT NULL DEFAULT '',
  `XML_Optionsfeld_1_Beschr` VARCHAR(100) NOT NULL DEFAULT '',
  `XML_Optionsfeld_2` VARCHAR(255) NOT NULL DEFAULT '',
  `XML_Optionsfeld_2_Beschr` VARCHAR(100) NOT NULL DEFAULT '',
  `XML_Optionsfeld_3` VARCHAR(255) NOT NULL DEFAULT '',
  `XML_Optionsfeld_3_Beschr` VARCHAR(100) NOT NULL DEFAULT '',
  `XML_Gruppe_ID` INT NOT NULL DEFAULT 0,
  `XML_Gruppenleiter` TINYINT NOT NULL DEFAULT 0,
  `XML_Gruppenleiter_Code` VARCHAR(32) NOT NULL DEFAULT '',
  `XML_Gruppenleiter_ID` BIGINT NOT NULL DEFAULT 0,
  `Anmeldung_importiert` TINYINT NOT NULL DEFAULT 0,
  `Anmeldung_Datum` DATE NULL DEFAULT NULL,
  `Anmeldung_Zeit` TIME NULL DEFAULT NULL,
  `Anmeldung_IP` VARCHAR(45) NOT NULL DEFAULT '',
  `Anmeldung_Browser` VARCHAR(255) NOT NULL DEFAULT '',
  PRIMARY KEY (`Anmeldung_ID`),
  KEY `Anmeldung_importiert` (`Anmeldung_importiert`),
  KEY `FZ_ID` (`FZ_ID`),
  KEY `Anmeldung_ZC` (`Anmeldung_ZC`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='Online-Anmeldungen zu Freizeiten';

DROP TABLE IF EXISTS `Anmeldung_Res`;
CREATE TABLE `Anmeldung_Res` (
  `Anmeldung_Res_ID` INT NOT NULL AUTO_INCREMENT,
  `Anmeldung_ID` INT NOT NULL DEFAULT 0,
  `FZ_ID` INT NOT NULL DEFAULT 0,
  `FZO_ID` INT NOT NULL DEFAULT 0,
  `FZO_Titel` VARCHAR(255) NOT NULL DEFAULT '',
  `Res_ID` INT NOT NULL DEFAULT 0,
  `Res_Titel` VARCHAR(255) NOT NULL DEFAULT '',
  `Anmeldung_Res_importiert` TINYINT NOT NULL DEFAULT 0,
  PRIMARY KEY (`Anmeldung_Res_ID`),
  KEY `Anmeldung_ID` (`Anmeldung_ID`),
  KEY `Anmeldung_Res_importiert` (`Anmeldung_Res_importiert`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='Gewählte Freizeitoptionen einer Anmeldung';

DROP TABLE IF EXISTS `Anmeldebestaetigung`;
CREATE TABLE `Anmeldebestaetigung` (
  `AB_ID` INT NOT NULL AUTO_INCREMENT,
  `AB_IP` VARCHAR(45) NOT NULL DEFAULT '',
  `PersFZ_ID` INT NOT NULL DEFAULT 0,
  `PersFZ_Teilnahmebestaetigung_Datum` DATE NULL DEFAULT NULL,
  `AB_ZC` VARCHAR(32) NOT NULL DEFAULT '',
  `AB_bestaetigt` TINYINT NOT NULL DEFAULT 0,
  `AB_bestaetigt_Datum` DATE NULL DEFAULT NULL,
  `AB_bestaetigt_Zeit` TIME NULL DEFAULT NULL,
  `AB_bestaetigt_IP` VARCHAR(45) NOT NULL DEFAULT '',
  `AB_synchronisiert` TINYINT NOT NULL DEFAULT 0,
  `AB_Timestamp` TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`AB_ID`),
  KEY `PersFZ_ID` (`PersFZ_ID`,`AB_bestaetigt`),
  KEY `AB_synchronisiert` (`AB_synchronisiert`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='Bestätigung des Erhalts der Teilnahmebestätigung';

DROP TABLE IF EXISTS `Teilnehmerlistenanforderung`;
CREATE TABLE `Teilnehmerlistenanforderung` (
  `TLA_ID` INT NOT NULL AUTO_INCREMENT,
  `FZ_ID` INT NOT NULL DEFAULT 0,
  `Pers_ID` INT NOT NULL DEFAULT 0,
  `Email_ID` INT NOT NULL DEFAULT 0,
  `FZ_online_MA_ZC` VARCHAR(32) NOT NULL DEFAULT '',
  `TLA_Listenart` VARCHAR(10) NOT NULL DEFAULT '',
  `TLA_Datum` DATE NULL DEFAULT NULL,
  `TLA_Zeit` TIME NULL DEFAULT NULL,
  `TLA_IP` VARCHAR(45) NOT NULL DEFAULT '',
  `TLA_synchronisiert` TINYINT NOT NULL DEFAULT 0,
  `TLA_Timestamp` TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`TLA_ID`),
  KEY `TLA_synchronisiert` (`TLA_synchronisiert`),
  KEY `FZ_ID` (`FZ_ID`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;


-- ---------------------------------------------------------------------------
-- Newsletter
-- ---------------------------------------------------------------------------

DROP TABLE IF EXISTS `Newsletter`;
CREATE TABLE `Newsletter` (
  `NL_ID_intern` INT NOT NULL AUTO_INCREMENT,
  `NL_ID` INT NOT NULL DEFAULT 0,
  `VER_ID` INT NOT NULL DEFAULT 0,
  `NL_Titel` VARCHAR(255) NOT NULL DEFAULT '',
  `NL_Beschreibung` MEDIUMTEXT NULL,
  `NL_aktuell` TINYINT NOT NULL DEFAULT 0,
  `NL_Upload_durch` VARCHAR(100) NOT NULL DEFAULT '',
  `NL_Upload_am` DATE NULL DEFAULT NULL,
  `NL_Timestamp_intern` TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`NL_ID_intern`),
  KEY `NL_ID` (`NL_ID`),
  KEY `VER_ID` (`VER_ID`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

DROP TABLE IF EXISTS `Newsletterabos`;
CREATE TABLE `Newsletterabos` (
  `NLA_ID` INT NOT NULL AUTO_INCREMENT,
  `NL_ID` INT NOT NULL DEFAULT 0,
  `VER_ID` INT NOT NULL DEFAULT 0,
  `Email_Adresse` VARCHAR(255) NOT NULL DEFAULT '',
  `NLA_ZC` VARCHAR(32) NOT NULL DEFAULT '' COMMENT 'Bestätigungscode (Double-Opt-in)',
  `NLA_Datum` DATE NULL DEFAULT NULL,
  `NLA_Zeit` TIME NULL DEFAULT NULL,
  `NLA_IP` VARCHAR(45) NOT NULL DEFAULT '',
  `NLA_Browser` VARCHAR(255) NOT NULL DEFAULT '',
  `NLA_bestaetigt` TINYINT NOT NULL DEFAULT 0,
  `NLA_importiert` TINYINT NOT NULL DEFAULT 0,
  `NLA_importiert_am` DATE NULL DEFAULT NULL,
  `NLA_Timestamp` TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`NLA_ID`),
  KEY `NLA_ZC` (`NLA_ZC`),
  KEY `Email_Adresse` (`Email_Adresse`(100)),
  KEY `NLA_bestaetigt` (`NLA_bestaetigt`,`NLA_importiert`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

DROP TABLE IF EXISTS `Newslettersperre`;
CREATE TABLE `Newslettersperre` (
  `NLS_ID` INT NOT NULL AUTO_INCREMENT,
  `NLS_Email_Adresse` VARCHAR(255) NOT NULL DEFAULT '',
  `NLS_Datum` DATE NULL DEFAULT NULL,
  `NLS_Zeit` TIME NULL DEFAULT NULL,
  `NLS_IP` VARCHAR(45) NOT NULL DEFAULT '',
  `NLS_synchronisiert` TINYINT NOT NULL DEFAULT 0,
  `NLS_Fehlermail` TINYINT NOT NULL DEFAULT 0,
  `NLS_Timestamp` TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`NLS_ID`),
  KEY `NLS_Email_Adresse` (`NLS_Email_Adresse`(100)),
  KEY `NLS_synchronisiert` (`NLS_synchronisiert`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;


-- ---------------------------------------------------------------------------
-- Gemeindemitarbeiter (Abfrage, ob die Angaben noch aktuell sind)
-- ---------------------------------------------------------------------------

DROP TABLE IF EXISTS `Gemeindemitarbeiter`;
CREATE TABLE `Gemeindemitarbeiter` (
  `GM_ID` INT NOT NULL AUTO_INCREMENT,
  `Pers_ID` BIGINT NOT NULL DEFAULT 0,
  `Pers_Nachname` VARCHAR(100) NOT NULL DEFAULT '',
  `Pers_Geburtsname` VARCHAR(100) NOT NULL DEFAULT '',
  `Pers_Vorname` VARCHAR(100) NOT NULL DEFAULT '',
  `Pers_Vorname_Weitere` VARCHAR(100) NOT NULL DEFAULT '',
  `Pers_Geburtsdatum` DATE NULL DEFAULT NULL,
  `Pers_Geburtsort` VARCHAR(100) NOT NULL DEFAULT '',
  `Pers_Geschlecht` INT NOT NULL DEFAULT 0,
  `Pers_Religion` INT NOT NULL DEFAULT 0,
  `Adr_ID` BIGINT NOT NULL DEFAULT 0,
  `Adr_Strasse` VARCHAR(150) NOT NULL DEFAULT '',
  `Adr_Nr_von` INT NOT NULL DEFAULT 0,
  `Adr_Buchstabe` VARCHAR(10) NOT NULL DEFAULT '',
  `Adr_PLZ` VARCHAR(10) NOT NULL DEFAULT '',
  `Adr_Ort` VARCHAR(100) NOT NULL DEFAULT '',
  `Adr_Zusatz` VARCHAR(150) NOT NULL DEFAULT '',
  `Email_ID` BIGINT NOT NULL DEFAULT 0,
  `Email_Adresse` VARCHAR(255) NOT NULL DEFAULT '',
  `Tel_ID` BIGINT NOT NULL DEFAULT 0,
  `Tel_Landesvorwahl` VARCHAR(6) NOT NULL DEFAULT '',
  `Tel_Vorwahl` VARCHAR(10) NOT NULL DEFAULT '',
  `Tel_Rufnummer` VARCHAR(20) NOT NULL DEFAULT '',
  `Handy_ID` BIGINT NOT NULL DEFAULT 0,
  `Handy_Landesvorwahl` VARCHAR(6) NOT NULL DEFAULT '',
  `Handy_Vorwahl` VARCHAR(10) NOT NULL DEFAULT '',
  `Handy_Rufnummer` VARCHAR(20) NOT NULL DEFAULT '',
  `Fax_ID` BIGINT NOT NULL DEFAULT 0,
  `Fax_Landesvorwahl` VARCHAR(6) NOT NULL DEFAULT '',
  `Fax_Vorwahl` VARCHAR(10) NOT NULL DEFAULT '',
  `Fax_Rufnummer` VARCHAR(20) NOT NULL DEFAULT '',
  `Gmd_ID` BIGINT NOT NULL DEFAULT 0,
  `Gmd_Name` VARCHAR(150) NOT NULL DEFAULT '',
  `Gmd_Ort` VARCHAR(100) NOT NULL DEFAULT '',
  `Gmd_Konfession` VARCHAR(150) NOT NULL DEFAULT '',
  `PersGmd_ID` INT NOT NULL DEFAULT 0,
  `GM_Hinweistext` VARCHAR(1000) NOT NULL DEFAULT '',
  `GM_Link_ZC` VARCHAR(64) NOT NULL DEFAULT '' COMMENT 'Zugangscode im Rückmeldelink',
  `GM_Link_letzte_Abfrage` DATE NULL DEFAULT NULL,
  `GM_Link_letzte_Abfrage_durch` VARCHAR(100) NOT NULL DEFAULT '',
  `GM_Link_letzte_Abfrage_IP` VARCHAR(45) NOT NULL DEFAULT '',
  `GM_Link_bestaetigt_am` DATE NULL DEFAULT NULL,
  `GM_Link_bestaetigt_IP` VARCHAR(45) NOT NULL DEFAULT '',
  `GM_Link_inaktuell_am` DATE NULL DEFAULT NULL,
  `GM_Link_inaktuell_IP` VARCHAR(45) NOT NULL DEFAULT '',
  `GM_Status` INT NOT NULL DEFAULT 0 COMMENT '0 = offen, 1 = aktuell, 2 = geändert, 3 = inaktuell, 4 = keine Rückmeldung',
  `GM_importiert` TINYINT NOT NULL DEFAULT 0,
  `GM_importiert_am` DATE NULL DEFAULT NULL,
  `GM_importiert_durch` VARCHAR(100) NOT NULL DEFAULT '',
  `GM_Timestamp` TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`GM_ID`),
  KEY `PersGmd_ID` (`PersGmd_ID`),
  KEY `Pers_ID` (`Pers_ID`),
  KEY `GM_Link_ZC` (`GM_Link_ZC`),
  KEY `GM_Status` (`GM_importiert`,`GM_Status`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

DROP TABLE IF EXISTS `PersGmd_Mitarbeiter`;
CREATE TABLE `PersGmd_Mitarbeiter` (
  `PGMA_ID_online` INT NOT NULL AUTO_INCREMENT,
  `PGMA_ID` INT NOT NULL DEFAULT 0,
  `PersGmd_ID` INT NOT NULL DEFAULT 0,
  `PGMA_Art` INT NOT NULL DEFAULT 0,
  `PGMA_Funktion` INT NOT NULL DEFAULT 0,
  `PGMA_Funktion_Freitext` VARCHAR(100) NULL DEFAULT NULL,
  `PGMA_Beginn` DATE NULL DEFAULT NULL,
  `PGMA_Ende` DATE NULL DEFAULT NULL,
  `PGMA_inaktuell` TINYINT NOT NULL DEFAULT 0,
  `PGMA_Anlagedatum` DATE NULL DEFAULT NULL,
  `PGMA_online_angelegt_durch` VARCHAR(100) NOT NULL DEFAULT '',
  PRIMARY KEY (`PGMA_ID_online`),
  KEY `PGMA_ID` (`PGMA_ID`),
  KEY `PersGmd_ID` (`PersGmd_ID`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='Aufgaben einer Person in einer Gemeinde';


-- ---------------------------------------------------------------------------
-- Verbandsliste für die App (nur auf der zentralen Onlinekomponente gefüllt,
-- aus der Zentraldatei hochgeladen; öffentlicher Export: verbandsliste.php)
-- ---------------------------------------------------------------------------

DROP TABLE IF EXISTS `Verbandsliste`;
CREATE TABLE `Verbandsliste` (
  `VER_ID` INT NOT NULL COMMENT 'VER_ID aus Zentraldateien.dbo.Verbände',
  `VER_Name` VARCHAR(100) NOT NULL DEFAULT '',
  `VER_Kuerzel` VARCHAR(10) NOT NULL DEFAULT '',
  `VER_Art` VARCHAR(100) NOT NULL DEFAULT '' COMMENT 'Art des Verbands als Klartext (Katalog 42)',
  `VER_Webseite` VARCHAR(255) NOT NULL DEFAULT '',
  `VER_Online_URL` VARCHAR(255) NOT NULL DEFAULT '' COMMENT 'Adresse der Onlinekomponente des Verbands',
  `VER_Sortierung` INT NOT NULL DEFAULT 0,
  `VL_hochgeladen_am` DATETIME NULL DEFAULT NULL,
  `VL_hochgeladen_durch` INT NOT NULL DEFAULT 0 COMMENT 'Benutzer-ID in Munus',
  PRIMARY KEY (`VER_ID`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ---------------------------------------------------------------------------
-- Technik: Bremse für Fehlversuche (z.B. falscher Code der Mitarbeiteranmeldung)
-- ---------------------------------------------------------------------------

DROP TABLE IF EXISTS `Fehlversuche`;
CREATE TABLE `Fehlversuche` (
  `FV_ID` INT NOT NULL AUTO_INCREMENT,
  `FV_Art` VARCHAR(30) NOT NULL DEFAULT '',
  `FV_Schluessel` VARCHAR(64) NOT NULL DEFAULT '' COMMENT 'Prüfsumme der IP-Adresse',
  `FV_Zeit` INT UNSIGNED NOT NULL,
  PRIMARY KEY (`FV_ID`),
  KEY `Art_Schluessel_Zeit` (`FV_Art`, `FV_Schluessel`, `FV_Zeit`)
) ENGINE=InnoDB DEFAULT CHARSET=ascii COLLATE=ascii_bin;

-- ---------------------------------------------------------------------------
-- Technik: Wiederholungsschutz der signierten Aufrufe (docs/zugang-hmac.md)
-- ---------------------------------------------------------------------------

DROP TABLE IF EXISTS `Zugang_Nonce`;
CREATE TABLE `Zugang_Nonce` (
  `Nonce` VARCHAR(64) NOT NULL,
  `Zeit` INT UNSIGNED NOT NULL,
  PRIMARY KEY (`Nonce`),
  KEY `Zeit` (`Zeit`)
) ENGINE=InnoDB DEFAULT CHARSET=ascii COLLATE=ascii_bin;

SET FOREIGN_KEY_CHECKS = 1;
