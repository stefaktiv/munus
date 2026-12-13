/*****************************************************************************
 * Munus - Beispieldaten für die SQL-Server-Datenbank
 *
 * Einspielen nach munus_grunddaten.sql, nur in einer Test- oder Neuinstallation.
 * Alle Namen, Adressen und Rufnummern sind erfunden; Mailadressen auf
 * example.org. Die Termine werden beim Einspielen aus dem aktuellen Datum
 * berechnet und liegen in der Zukunft.
 *
 * Abgestimmt auf sql/testdaten.sql der Onlinekomponente: Freizeit 1001,
 * Freizeitoption 501 mit Ressourcen 5011-5013, Newsletter 1 und 2,
 * Person 4001 in Gemeinde 5001 (PersGmd 3001, Aufgaben 601/602).
 *****************************************************************************/
GO

USE [Munus]
GO
SET NOCOUNT ON
GO

-- --- Gemeinden (3) ---
SET IDENTITY_INSERT [dbo].[Gemeinden] ON
INSERT [dbo].[Gemeinden] ([Gmd_ID], [Gmd_Name], [Gmd_Ort], [Gmd_Konfession], [Gmd_Erwachsenenverband], [Gmd_Bezirk], [Gmd_Homepage], [Gmd_aktuell], [Gmd_Anlagedatum], [Gmd_angelegt_durch], [Gmd_Letzte_Änderung], [Gmd_geändert_durch]) VALUES (5001, N'Beispielgemeinde', N'Musterstadt', N'Freikirche', N'Musterland', N'Bezirk Nord', N'https://www.example.org', 1, CONVERT(date, GETDATE()), 1, CONVERT(date, GETDATE()), 1)
INSERT [dbo].[Gemeinden] ([Gmd_ID], [Gmd_Name], [Gmd_Ort], [Gmd_Konfession], [Gmd_Erwachsenenverband], [Gmd_Bezirk], [Gmd_Homepage], [Gmd_aktuell], [Gmd_Anlagedatum], [Gmd_angelegt_durch], [Gmd_Letzte_Änderung], [Gmd_geändert_durch]) VALUES (5002, N'Gemeinde am See', N'Musterhausen', N'Evangelisch-Lutherische Kirche', N'Musterland', N'Bezirk Nord', N'https://www.example.org', 1, CONVERT(date, GETDATE()), 1, CONVERT(date, GETDATE()), 1)
INSERT [dbo].[Gemeinden] ([Gmd_ID], [Gmd_Name], [Gmd_Ort], [Gmd_Konfession], [Gmd_Erwachsenenverband], [Gmd_Bezirk], [Gmd_Homepage], [Gmd_aktuell], [Gmd_Anlagedatum], [Gmd_angelegt_durch], [Gmd_Letzte_Änderung], [Gmd_geändert_durch]) VALUES (5003, N'Christusgemeinde', N'Beispieldorf', N'Freie evangelische Gemeinde', N'Musterland', N'Bezirk Süd', N'https://www.example.org', 1, CONVERT(date, GETDATE()), 1, CONVERT(date, GETDATE()), 1)
GO
SET IDENTITY_INSERT [dbo].[Gemeinden] OFF
GO

-- --- Benutzer (1) ---
SET IDENTITY_INSERT [dbo].[Benutzer] ON
INSERT [dbo].[Benutzer] ([Benutzer_ID], [VER_ID], [Benutzer_Vorname], [Benutzer_Nachname], [Benutzer_Funktion], [Benutzer_Emailadresse], [Benutzer_Ort], [Benutzer_Systemname], [Benutzer_Computername], [Benutzer_Hinweiston], [Benutzer_Kennwort], [Benutzer_Komplettliste], [Benutzer_Newsletter], [Benutzer_Geburtstagsmail], [Benutzer_Berechtigungen_setzen], [Benutzer_Katalogverwaltung], [Benutzer_Entwickler], [Benutzer_Datenimport], [Benutzer_Onlinerecht], [Benutzer_Freizeitdokumente], [Benutzer_Freizeitfinanzen], [Benutzer_Teilnehmergebühren], [Benutzer_Kassierer], [Benutzer_Buchhaltungsdaten_sehen], [Benutzer_Buchhaltungsdaten_schreiben], [Benutzer_Buchungskonten_schreiben], [Benutzer_Vorortanmeldung], [Benutzer_Datenänderung], [Benutzer_Datenlöschung], [Benutzer_Emailversand_über_DB], [Benutzer_Log_anzeigen], [Benutzer_Adressexport], [Benutzer_Führungszeugnis_sehen], [Benutzer_Führungszeugnis_schreiben], [Benutzer_Führungszeugnis_email], [Benutzer_Abrechnungsdaten_sehen], [Benutzer_Abrechnungsdaten_schreiben], [Benutzer_Programmpfad], [Benutzer_Speicherpfad], [Benutzer_inaktiv], [Benutzer_Anlagedatum], [Benutzer_angelegt_durch], [Benutzer_Letzte_Änderung], [Benutzer_geändert_durch], [Benutzer_Datenschutz], [Benutzer_Datenübernahme_Anmeldungen]) VALUES (2, 1, N'Mitarbeiter', N'Munus', N'Büro', N'buero@example.org', N'Musterstadt', N'BUERO', N'RECHNER2', 2, N'PBKDF2$100000$300FBC5B0DAF77690FF970A213F3C21D$285613159A8873BD3E6D27117E85C0BFD82234DABF0D296E6CF774FC00AAE8C0', 1, 0, 0, 0, 0, 0, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, N'C:\Munus\', N'C:\Munus\Dokumente\', 0, CONVERT(date, GETDATE()), 1, CONVERT(date, GETDATE()), 1, 1, 1)
GO
SET IDENTITY_INSERT [dbo].[Benutzer] OFF
GO

-- --- Personen (10) ---
SET IDENTITY_INSERT [dbo].[Personen] ON
INSERT [dbo].[Personen] ([Pers_ID], [Pers_Nachname], [Pers_Vorname], [Pers_Geburtsdatum], [Pers_Geburtsland], [Pers_Geschlecht], [Pers_Religion], [Pers_Anlagedatum], [Pers_angelegt_durch], [Pers_Letzte_Änderung], [Pers_geändert_durch], [Pers_Status]) VALUES (4001, N'Beispiel', N'Robin', CAST(N'1990-05-12T00:00:00.000' AS DateTime), 0, 30, 1, CONVERT(date, GETDATE()), 1, CONVERT(date, GETDATE()), 1, 1)
INSERT [dbo].[Personen] ([Pers_ID], [Pers_Nachname], [Pers_Vorname], [Pers_Geburtsdatum], [Pers_Geburtsland], [Pers_Geschlecht], [Pers_Religion], [Pers_Anlagedatum], [Pers_angelegt_durch], [Pers_Letzte_Änderung], [Pers_geändert_durch], [Pers_Status]) VALUES (4002, N'Beispiel', N'Alex', CAST(N'1985-03-03T00:00:00.000' AS DateTime), 0, 30, 1, CONVERT(date, GETDATE()), 1, CONVERT(date, GETDATE()), 1, 1)
INSERT [dbo].[Personen] ([Pers_ID], [Pers_Nachname], [Pers_Vorname], [Pers_Geburtsdatum], [Pers_Geburtsland], [Pers_Geschlecht], [Pers_Religion], [Pers_Anlagedatum], [Pers_angelegt_durch], [Pers_Letzte_Änderung], [Pers_geändert_durch], [Pers_Status]) VALUES (4003, N'Muster', N'Erika', CAST(N'1980-07-21T00:00:00.000' AS DateTime), 0, 20, 1, CONVERT(date, GETDATE()), 1, CONVERT(date, GETDATE()), 1, 1)
INSERT [dbo].[Personen] ([Pers_ID], [Pers_Nachname], [Pers_Vorname], [Pers_Geburtsdatum], [Pers_Geburtsland], [Pers_Geschlecht], [Pers_Religion], [Pers_Anlagedatum], [Pers_angelegt_durch], [Pers_Letzte_Änderung], [Pers_geändert_durch], [Pers_Status]) VALUES (4004, N'Muster', N'Max', CAST(N'1979-11-02T00:00:00.000' AS DateTime), 0, 10, 1, CONVERT(date, GETDATE()), 1, CONVERT(date, GETDATE()), 1, 1)
INSERT [dbo].[Personen] ([Pers_ID], [Pers_Nachname], [Pers_Vorname], [Pers_Geburtsdatum], [Pers_Geburtsland], [Pers_Geschlecht], [Pers_Religion], [Pers_Anlagedatum], [Pers_angelegt_durch], [Pers_Letzte_Änderung], [Pers_geändert_durch], [Pers_Status]) VALUES (4005, N'Muster', N'Lena', CAST(N'2014-04-15T00:00:00.000' AS DateTime), 0, 20, 1, CONVERT(date, GETDATE()), 1, CONVERT(date, GETDATE()), 1, 1)
INSERT [dbo].[Personen] ([Pers_ID], [Pers_Nachname], [Pers_Vorname], [Pers_Geburtsdatum], [Pers_Geburtsland], [Pers_Geschlecht], [Pers_Religion], [Pers_Anlagedatum], [Pers_angelegt_durch], [Pers_Letzte_Änderung], [Pers_geändert_durch], [Pers_Status]) VALUES (4006, N'Muster', N'Paul', CAST(N'2016-08-30T00:00:00.000' AS DateTime), 0, 10, 1, CONVERT(date, GETDATE()), 1, CONVERT(date, GETDATE()), 1, 1)
INSERT [dbo].[Personen] ([Pers_ID], [Pers_Nachname], [Pers_Vorname], [Pers_Geburtsdatum], [Pers_Geburtsland], [Pers_Geschlecht], [Pers_Religion], [Pers_Anlagedatum], [Pers_angelegt_durch], [Pers_Letzte_Änderung], [Pers_geändert_durch], [Pers_Status]) VALUES (4007, N'Probe', N'Mia', CAST(N'2013-01-09T00:00:00.000' AS DateTime), 0, 20, 1, CONVERT(date, GETDATE()), 1, CONVERT(date, GETDATE()), 1, 1)
INSERT [dbo].[Personen] ([Pers_ID], [Pers_Nachname], [Pers_Vorname], [Pers_Geburtsdatum], [Pers_Geburtsland], [Pers_Geschlecht], [Pers_Religion], [Pers_Anlagedatum], [Pers_angelegt_durch], [Pers_Letzte_Änderung], [Pers_geändert_durch], [Pers_Status]) VALUES (4008, N'Test', N'Jonas', CAST(N'2015-06-18T00:00:00.000' AS DateTime), 0, 10, 1, CONVERT(date, GETDATE()), 1, CONVERT(date, GETDATE()), 1, 1)
INSERT [dbo].[Personen] ([Pers_ID], [Pers_Nachname], [Pers_Vorname], [Pers_Geburtsdatum], [Pers_Geburtsland], [Pers_Geschlecht], [Pers_Religion], [Pers_Anlagedatum], [Pers_angelegt_durch], [Pers_Letzte_Änderung], [Pers_geändert_durch], [Pers_Status]) VALUES (4009, N'Vorlage', N'Sara', CAST(N'2000-02-02T00:00:00.000' AS DateTime), 0, 20, 1, CONVERT(date, GETDATE()), 1, CONVERT(date, GETDATE()), 1, 1)
INSERT [dbo].[Personen] ([Pers_ID], [Pers_Nachname], [Pers_Vorname], [Pers_Geburtsdatum], [Pers_Geburtsland], [Pers_Geschlecht], [Pers_Religion], [Pers_Anlagedatum], [Pers_angelegt_durch], [Pers_Letzte_Änderung], [Pers_geändert_durch], [Pers_Status]) VALUES (4010, N'Fiktiv', N'Tim', CAST(N'2004-09-09T00:00:00.000' AS DateTime), 0, 10, 1, CONVERT(date, GETDATE()), 1, CONVERT(date, GETDATE()), 1, 1)
GO
SET IDENTITY_INSERT [dbo].[Personen] OFF
GO

-- --- Adressen (6) ---
SET IDENTITY_INSERT [dbo].[Adressen] ON
INSERT [dbo].[Adressen] ([Adr_ID], [Adr_Straße], [Adr_Nr_von], [Adr_Buchstabe], [Adr_PLZ], [Adr_Ort], [Adr_Land], [Adr_aktuell], [Adr_Bundesland_Schlüssel], [Adr_Bundesland_Klartext], [Adr_Kreis_Schlüssel], [Adr_Kreis_Klartext], [Adr_Gemeinde_Schlüssel], [Adr_Gemeinde_Klartext], [Adr_Quelle], [Adr_Anlagedatum], [Adr_angelegt_durch], [Adr_Letzte_Änderung], [Adr_geändert_durch]) VALUES (6001, N'Kirchweg', 3, NULL, N'77777', N'Musterstadt', N'Deutschland', 1, N'08', N'Baden-Württemberg', N'08999', N'Musterkreis', N'08999001', N'Musterstadt', N'Beispieldaten', CONVERT(date, GETDATE()), 1, CONVERT(date, GETDATE()), 1)
INSERT [dbo].[Adressen] ([Adr_ID], [Adr_Straße], [Adr_Nr_von], [Adr_Buchstabe], [Adr_PLZ], [Adr_Ort], [Adr_Land], [Adr_aktuell], [Adr_Bundesland_Schlüssel], [Adr_Bundesland_Klartext], [Adr_Kreis_Schlüssel], [Adr_Kreis_Klartext], [Adr_Gemeinde_Schlüssel], [Adr_Gemeinde_Klartext], [Adr_Quelle], [Adr_Anlagedatum], [Adr_angelegt_durch], [Adr_Letzte_Änderung], [Adr_geändert_durch]) VALUES (6002, N'Am Seeufer', 12, NULL, N'77778', N'Musterhausen', N'Deutschland', 1, N'08', N'Baden-Württemberg', N'08999', N'Musterkreis', N'08999002', N'Musterhausen', N'Beispieldaten', CONVERT(date, GETDATE()), 1, CONVERT(date, GETDATE()), 1)
INSERT [dbo].[Adressen] ([Adr_ID], [Adr_Straße], [Adr_Nr_von], [Adr_Buchstabe], [Adr_PLZ], [Adr_Ort], [Adr_Land], [Adr_aktuell], [Adr_Bundesland_Schlüssel], [Adr_Bundesland_Klartext], [Adr_Kreis_Schlüssel], [Adr_Kreis_Klartext], [Adr_Gemeinde_Schlüssel], [Adr_Gemeinde_Klartext], [Adr_Quelle], [Adr_Anlagedatum], [Adr_angelegt_durch], [Adr_Letzte_Änderung], [Adr_geändert_durch]) VALUES (6003, N'Lindenallee', 5, N'b', N'77779', N'Beispieldorf', N'Deutschland', 1, N'08', N'Baden-Württemberg', N'08999', N'Musterkreis', N'08999003', N'Beispieldorf', N'Beispieldaten', CONVERT(date, GETDATE()), 1, CONVERT(date, GETDATE()), 1)
INSERT [dbo].[Adressen] ([Adr_ID], [Adr_Straße], [Adr_Nr_von], [Adr_Buchstabe], [Adr_PLZ], [Adr_Ort], [Adr_Land], [Adr_aktuell], [Adr_Bundesland_Schlüssel], [Adr_Bundesland_Klartext], [Adr_Kreis_Schlüssel], [Adr_Kreis_Klartext], [Adr_Gemeinde_Schlüssel], [Adr_Gemeinde_Klartext], [Adr_Quelle], [Adr_Anlagedatum], [Adr_angelegt_durch], [Adr_Letzte_Änderung], [Adr_geändert_durch]) VALUES (6004, N'Bahnhofstraße', 1, NULL, N'77780', N'Testingen', N'Deutschland', 1, N'08', N'Baden-Württemberg', N'08999', N'Musterkreis', N'08999004', N'Testingen', N'Beispieldaten', CONVERT(date, GETDATE()), 1, CONVERT(date, GETDATE()), 1)
INSERT [dbo].[Adressen] ([Adr_ID], [Adr_Straße], [Adr_Nr_von], [Adr_Buchstabe], [Adr_PLZ], [Adr_Ort], [Adr_Land], [Adr_aktuell], [Adr_Bundesland_Schlüssel], [Adr_Bundesland_Klartext], [Adr_Kreis_Schlüssel], [Adr_Kreis_Klartext], [Adr_Gemeinde_Schlüssel], [Adr_Gemeinde_Klartext], [Adr_Quelle], [Adr_Anlagedatum], [Adr_angelegt_durch], [Adr_Letzte_Änderung], [Adr_geändert_durch]) VALUES (6005, N'Gartenweg', 8, NULL, N'77777', N'Musterstadt', N'Deutschland', 1, N'08', N'Baden-Württemberg', N'08999', N'Musterkreis', N'08999001', N'Musterstadt', N'Beispieldaten', CONVERT(date, GETDATE()), 1, CONVERT(date, GETDATE()), 1)
INSERT [dbo].[Adressen] ([Adr_ID], [Adr_Straße], [Adr_Nr_von], [Adr_Buchstabe], [Adr_PLZ], [Adr_Ort], [Adr_Land], [Adr_aktuell], [Adr_Bundesland_Schlüssel], [Adr_Bundesland_Klartext], [Adr_Kreis_Schlüssel], [Adr_Kreis_Klartext], [Adr_Gemeinde_Schlüssel], [Adr_Gemeinde_Klartext], [Adr_Quelle], [Adr_Anlagedatum], [Adr_angelegt_durch], [Adr_Letzte_Änderung], [Adr_geändert_durch]) VALUES (6006, N'Ringstraße', 20, NULL, N'77778', N'Musterhausen', N'Deutschland', 1, N'08', N'Baden-Württemberg', N'08999', N'Musterkreis', N'08999002', N'Musterhausen', N'Beispieldaten', CONVERT(date, GETDATE()), 1, CONVERT(date, GETDATE()), 1)
GO
SET IDENTITY_INSERT [dbo].[Adressen] OFF
GO

-- --- Personen - Adressen (10) ---
SET IDENTITY_INSERT [dbo].[PersAdr] ON
INSERT [dbo].[PersAdr] ([PersAdr_ID], [Pers_ID], [Adr_ID], [PersAdr_Quelle], [PersAdr_Anlagedatum], [PersAdr_angelegt_durch], [PersAdr_Letzte_Änderung], [PersAdr_geändert_durch]) VALUES (1, 4001, 6001, N'Beispieldaten', CONVERT(date, GETDATE()), 1, CONVERT(date, GETDATE()), 1)
INSERT [dbo].[PersAdr] ([PersAdr_ID], [Pers_ID], [Adr_ID], [PersAdr_Quelle], [PersAdr_Anlagedatum], [PersAdr_angelegt_durch], [PersAdr_Letzte_Änderung], [PersAdr_geändert_durch]) VALUES (2, 4002, 6003, N'Beispieldaten', CONVERT(date, GETDATE()), 1, CONVERT(date, GETDATE()), 1)
INSERT [dbo].[PersAdr] ([PersAdr_ID], [Pers_ID], [Adr_ID], [PersAdr_Quelle], [PersAdr_Anlagedatum], [PersAdr_angelegt_durch], [PersAdr_Letzte_Änderung], [PersAdr_geändert_durch]) VALUES (3, 4003, 6002, N'Beispieldaten', CONVERT(date, GETDATE()), 1, CONVERT(date, GETDATE()), 1)
INSERT [dbo].[PersAdr] ([PersAdr_ID], [Pers_ID], [Adr_ID], [PersAdr_Quelle], [PersAdr_Anlagedatum], [PersAdr_angelegt_durch], [PersAdr_Letzte_Änderung], [PersAdr_geändert_durch]) VALUES (4, 4004, 6002, N'Beispieldaten', CONVERT(date, GETDATE()), 1, CONVERT(date, GETDATE()), 1)
INSERT [dbo].[PersAdr] ([PersAdr_ID], [Pers_ID], [Adr_ID], [PersAdr_Quelle], [PersAdr_Anlagedatum], [PersAdr_angelegt_durch], [PersAdr_Letzte_Änderung], [PersAdr_geändert_durch]) VALUES (5, 4005, 6002, N'Beispieldaten', CONVERT(date, GETDATE()), 1, CONVERT(date, GETDATE()), 1)
INSERT [dbo].[PersAdr] ([PersAdr_ID], [Pers_ID], [Adr_ID], [PersAdr_Quelle], [PersAdr_Anlagedatum], [PersAdr_angelegt_durch], [PersAdr_Letzte_Änderung], [PersAdr_geändert_durch]) VALUES (6, 4006, 6002, N'Beispieldaten', CONVERT(date, GETDATE()), 1, CONVERT(date, GETDATE()), 1)
INSERT [dbo].[PersAdr] ([PersAdr_ID], [Pers_ID], [Adr_ID], [PersAdr_Quelle], [PersAdr_Anlagedatum], [PersAdr_angelegt_durch], [PersAdr_Letzte_Änderung], [PersAdr_geändert_durch]) VALUES (7, 4007, 6004, N'Beispieldaten', CONVERT(date, GETDATE()), 1, CONVERT(date, GETDATE()), 1)
INSERT [dbo].[PersAdr] ([PersAdr_ID], [Pers_ID], [Adr_ID], [PersAdr_Quelle], [PersAdr_Anlagedatum], [PersAdr_angelegt_durch], [PersAdr_Letzte_Änderung], [PersAdr_geändert_durch]) VALUES (8, 4008, 6005, N'Beispieldaten', CONVERT(date, GETDATE()), 1, CONVERT(date, GETDATE()), 1)
INSERT [dbo].[PersAdr] ([PersAdr_ID], [Pers_ID], [Adr_ID], [PersAdr_Quelle], [PersAdr_Anlagedatum], [PersAdr_angelegt_durch], [PersAdr_Letzte_Änderung], [PersAdr_geändert_durch]) VALUES (9, 4009, 6006, N'Beispieldaten', CONVERT(date, GETDATE()), 1, CONVERT(date, GETDATE()), 1)
INSERT [dbo].[PersAdr] ([PersAdr_ID], [Pers_ID], [Adr_ID], [PersAdr_Quelle], [PersAdr_Anlagedatum], [PersAdr_angelegt_durch], [PersAdr_Letzte_Änderung], [PersAdr_geändert_durch]) VALUES (10, 4010, 6006, N'Beispieldaten', CONVERT(date, GETDATE()), 1, CONVERT(date, GETDATE()), 1)
GO
SET IDENTITY_INSERT [dbo].[PersAdr] OFF
GO

-- --- Rufnummern (6) ---
SET IDENTITY_INSERT [dbo].[Rufnummern] ON
INSERT [dbo].[Rufnummern] ([Tel_ID], [Tel_Landesvorwahl], [Tel_Vorwahl], [Tel_Rufnummer], [Tel_Privat], [Tel_Aktuell], [Tel_Anlagedatum], [Tel_angelegt_durch], [Tel_Letzte_Änderung], [Tel_geändert_durch]) VALUES (1, N'0049', N'0777', N'987654', 1, 1, CONVERT(date, GETDATE()), 1, CONVERT(date, GETDATE()), 1)
INSERT [dbo].[Rufnummern] ([Tel_ID], [Tel_Landesvorwahl], [Tel_Vorwahl], [Tel_Rufnummer], [Tel_Privat], [Tel_Aktuell], [Tel_Anlagedatum], [Tel_angelegt_durch], [Tel_Letzte_Änderung], [Tel_geändert_durch]) VALUES (2, N'0049', N'0777', N'555123', 1, 1, CONVERT(date, GETDATE()), 1, CONVERT(date, GETDATE()), 1)
INSERT [dbo].[Rufnummern] ([Tel_ID], [Tel_Landesvorwahl], [Tel_Vorwahl], [Tel_Rufnummer], [Tel_Privat], [Tel_Aktuell], [Tel_Anlagedatum], [Tel_angelegt_durch], [Tel_Letzte_Änderung], [Tel_geändert_durch]) VALUES (3, N'0049', N'0777', N'246810', 1, 1, CONVERT(date, GETDATE()), 1, CONVERT(date, GETDATE()), 1)
INSERT [dbo].[Rufnummern] ([Tel_ID], [Tel_Landesvorwahl], [Tel_Vorwahl], [Tel_Rufnummer], [Tel_Privat], [Tel_Aktuell], [Tel_Anlagedatum], [Tel_angelegt_durch], [Tel_Letzte_Änderung], [Tel_geändert_durch]) VALUES (4, N'0049', N'0777', N'112233', 1, 1, CONVERT(date, GETDATE()), 1, CONVERT(date, GETDATE()), 1)
INSERT [dbo].[Rufnummern] ([Tel_ID], [Tel_Landesvorwahl], [Tel_Vorwahl], [Tel_Rufnummer], [Tel_Privat], [Tel_Aktuell], [Tel_Anlagedatum], [Tel_angelegt_durch], [Tel_Letzte_Änderung], [Tel_geändert_durch]) VALUES (5, N'0049', N'0777', N'445566', 1, 1, CONVERT(date, GETDATE()), 1, CONVERT(date, GETDATE()), 1)
INSERT [dbo].[Rufnummern] ([Tel_ID], [Tel_Landesvorwahl], [Tel_Vorwahl], [Tel_Rufnummer], [Tel_Privat], [Tel_Aktuell], [Tel_Anlagedatum], [Tel_angelegt_durch], [Tel_Letzte_Änderung], [Tel_geändert_durch]) VALUES (6, N'0049', N'0777', N'778899', 1, 1, CONVERT(date, GETDATE()), 1, CONVERT(date, GETDATE()), 1)
GO
SET IDENTITY_INSERT [dbo].[Rufnummern] OFF
GO

-- --- Personen - Rufnummern (6) ---
SET IDENTITY_INSERT [dbo].[PersTel] ON
INSERT [dbo].[PersTel] ([PersTel_ID], [Pers_ID], [Tel_ID], [PersTel_Quelle], [PersTel_Anlagedatum], [PersTel_angelegt_durch], [PersTel_Letzte_Änderung], [PersTel_geändert_durch]) VALUES (1, 4001, 1, N'Beispieldaten', CONVERT(date, GETDATE()), 1, CONVERT(date, GETDATE()), 1)
INSERT [dbo].[PersTel] ([PersTel_ID], [Pers_ID], [Tel_ID], [PersTel_Quelle], [PersTel_Anlagedatum], [PersTel_angelegt_durch], [PersTel_Letzte_Änderung], [PersTel_geändert_durch]) VALUES (2, 4002, 2, N'Beispieldaten', CONVERT(date, GETDATE()), 1, CONVERT(date, GETDATE()), 1)
INSERT [dbo].[PersTel] ([PersTel_ID], [Pers_ID], [Tel_ID], [PersTel_Quelle], [PersTel_Anlagedatum], [PersTel_angelegt_durch], [PersTel_Letzte_Änderung], [PersTel_geändert_durch]) VALUES (3, 4003, 3, N'Beispieldaten', CONVERT(date, GETDATE()), 1, CONVERT(date, GETDATE()), 1)
INSERT [dbo].[PersTel] ([PersTel_ID], [Pers_ID], [Tel_ID], [PersTel_Quelle], [PersTel_Anlagedatum], [PersTel_angelegt_durch], [PersTel_Letzte_Änderung], [PersTel_geändert_durch]) VALUES (4, 4007, 4, N'Beispieldaten', CONVERT(date, GETDATE()), 1, CONVERT(date, GETDATE()), 1)
INSERT [dbo].[PersTel] ([PersTel_ID], [Pers_ID], [Tel_ID], [PersTel_Quelle], [PersTel_Anlagedatum], [PersTel_angelegt_durch], [PersTel_Letzte_Änderung], [PersTel_geändert_durch]) VALUES (5, 4008, 5, N'Beispieldaten', CONVERT(date, GETDATE()), 1, CONVERT(date, GETDATE()), 1)
INSERT [dbo].[PersTel] ([PersTel_ID], [Pers_ID], [Tel_ID], [PersTel_Quelle], [PersTel_Anlagedatum], [PersTel_angelegt_durch], [PersTel_Letzte_Änderung], [PersTel_geändert_durch]) VALUES (6, 4009, 6, N'Beispieldaten', CONVERT(date, GETDATE()), 1, CONVERT(date, GETDATE()), 1)
GO
SET IDENTITY_INSERT [dbo].[PersTel] OFF
GO

-- --- E-Mail-Adressen (8) ---
SET IDENTITY_INSERT [dbo].[Emailadressen] ON
INSERT [dbo].[Emailadressen] ([Email_ID], [Email_Adresse], [Email_Privat], [Email_Aktuell], [Email_Anlagedatum], [Email_angelegt_durch], [Email_Letzte_Änderung], [Email_geändert_durch]) VALUES (1, N'robin.beispiel@example.org', 1, 1, CONVERT(date, GETDATE()), 1, CONVERT(date, GETDATE()), 1)
INSERT [dbo].[Emailadressen] ([Email_ID], [Email_Adresse], [Email_Privat], [Email_Aktuell], [Email_Anlagedatum], [Email_angelegt_durch], [Email_Letzte_Änderung], [Email_geändert_durch]) VALUES (2, N'alex.beispiel@example.org', 1, 1, CONVERT(date, GETDATE()), 1, CONVERT(date, GETDATE()), 1)
INSERT [dbo].[Emailadressen] ([Email_ID], [Email_Adresse], [Email_Privat], [Email_Aktuell], [Email_Anlagedatum], [Email_angelegt_durch], [Email_Letzte_Änderung], [Email_geändert_durch]) VALUES (3, N'erika.muster@example.org', 1, 1, CONVERT(date, GETDATE()), 1, CONVERT(date, GETDATE()), 1)
INSERT [dbo].[Emailadressen] ([Email_ID], [Email_Adresse], [Email_Privat], [Email_Aktuell], [Email_Anlagedatum], [Email_angelegt_durch], [Email_Letzte_Änderung], [Email_geändert_durch]) VALUES (4, N'max.muster@example.org', 1, 1, CONVERT(date, GETDATE()), 1, CONVERT(date, GETDATE()), 1)
INSERT [dbo].[Emailadressen] ([Email_ID], [Email_Adresse], [Email_Privat], [Email_Aktuell], [Email_Anlagedatum], [Email_angelegt_durch], [Email_Letzte_Änderung], [Email_geändert_durch]) VALUES (5, N'familie.probe@example.org', 1, 1, CONVERT(date, GETDATE()), 1, CONVERT(date, GETDATE()), 1)
INSERT [dbo].[Emailadressen] ([Email_ID], [Email_Adresse], [Email_Privat], [Email_Aktuell], [Email_Anlagedatum], [Email_angelegt_durch], [Email_Letzte_Änderung], [Email_geändert_durch]) VALUES (6, N'familie.test@example.org', 1, 1, CONVERT(date, GETDATE()), 1, CONVERT(date, GETDATE()), 1)
INSERT [dbo].[Emailadressen] ([Email_ID], [Email_Adresse], [Email_Privat], [Email_Aktuell], [Email_Anlagedatum], [Email_angelegt_durch], [Email_Letzte_Änderung], [Email_geändert_durch]) VALUES (7, N'sara.vorlage@example.org', 1, 1, CONVERT(date, GETDATE()), 1, CONVERT(date, GETDATE()), 1)
INSERT [dbo].[Emailadressen] ([Email_ID], [Email_Adresse], [Email_Privat], [Email_Aktuell], [Email_Anlagedatum], [Email_angelegt_durch], [Email_Letzte_Änderung], [Email_geändert_durch]) VALUES (8, N'tim.fiktiv@example.org', 1, 1, CONVERT(date, GETDATE()), 1, CONVERT(date, GETDATE()), 1)
GO
SET IDENTITY_INSERT [dbo].[Emailadressen] OFF
GO

-- --- Personen - E-Mail-Adressen (8) ---
SET IDENTITY_INSERT [dbo].[PersEmail] ON
INSERT [dbo].[PersEmail] ([PersEmail_ID], [Pers_ID], [Email_ID], [PersEmail_Quelle], [PersEmail_Anlagedatum], [PersEmail_angelegt_durch], [PersEmail_Letzte_Änderung], [PersEmail_geändert_durch]) VALUES (1, 4001, 1, N'Beispieldaten', CONVERT(date, GETDATE()), 1, CONVERT(date, GETDATE()), 1)
INSERT [dbo].[PersEmail] ([PersEmail_ID], [Pers_ID], [Email_ID], [PersEmail_Quelle], [PersEmail_Anlagedatum], [PersEmail_angelegt_durch], [PersEmail_Letzte_Änderung], [PersEmail_geändert_durch]) VALUES (2, 4002, 2, N'Beispieldaten', CONVERT(date, GETDATE()), 1, CONVERT(date, GETDATE()), 1)
INSERT [dbo].[PersEmail] ([PersEmail_ID], [Pers_ID], [Email_ID], [PersEmail_Quelle], [PersEmail_Anlagedatum], [PersEmail_angelegt_durch], [PersEmail_Letzte_Änderung], [PersEmail_geändert_durch]) VALUES (3, 4003, 3, N'Beispieldaten', CONVERT(date, GETDATE()), 1, CONVERT(date, GETDATE()), 1)
INSERT [dbo].[PersEmail] ([PersEmail_ID], [Pers_ID], [Email_ID], [PersEmail_Quelle], [PersEmail_Anlagedatum], [PersEmail_angelegt_durch], [PersEmail_Letzte_Änderung], [PersEmail_geändert_durch]) VALUES (4, 4004, 4, N'Beispieldaten', CONVERT(date, GETDATE()), 1, CONVERT(date, GETDATE()), 1)
INSERT [dbo].[PersEmail] ([PersEmail_ID], [Pers_ID], [Email_ID], [PersEmail_Quelle], [PersEmail_Anlagedatum], [PersEmail_angelegt_durch], [PersEmail_Letzte_Änderung], [PersEmail_geändert_durch]) VALUES (5, 4007, 5, N'Beispieldaten', CONVERT(date, GETDATE()), 1, CONVERT(date, GETDATE()), 1)
INSERT [dbo].[PersEmail] ([PersEmail_ID], [Pers_ID], [Email_ID], [PersEmail_Quelle], [PersEmail_Anlagedatum], [PersEmail_angelegt_durch], [PersEmail_Letzte_Änderung], [PersEmail_geändert_durch]) VALUES (6, 4008, 6, N'Beispieldaten', CONVERT(date, GETDATE()), 1, CONVERT(date, GETDATE()), 1)
INSERT [dbo].[PersEmail] ([PersEmail_ID], [Pers_ID], [Email_ID], [PersEmail_Quelle], [PersEmail_Anlagedatum], [PersEmail_angelegt_durch], [PersEmail_Letzte_Änderung], [PersEmail_geändert_durch]) VALUES (7, 4009, 7, N'Beispieldaten', CONVERT(date, GETDATE()), 1, CONVERT(date, GETDATE()), 1)
INSERT [dbo].[PersEmail] ([PersEmail_ID], [Pers_ID], [Email_ID], [PersEmail_Quelle], [PersEmail_Anlagedatum], [PersEmail_angelegt_durch], [PersEmail_Letzte_Änderung], [PersEmail_geändert_durch]) VALUES (8, 4010, 8, N'Beispieldaten', CONVERT(date, GETDATE()), 1, CONVERT(date, GETDATE()), 1)
GO
SET IDENTITY_INSERT [dbo].[PersEmail] OFF
GO

-- --- Verbände (1) ---
SET IDENTITY_INSERT [dbo].[Verbände] ON
INSERT [dbo].[Verbände] ([VER_ID], [VER_Name], [VER_Kürzel], [VER_Homepage], [VER_Art], [VER_Zentralaustausch], [VER_Anlagedatum], [VER_angelegt_durch], [VER_Letzte_Änderung], [VER_geändert_durch]) VALUES (2, N'Mustererwachsenenverband', N'MEV', N'https://www.example.org', 20, 1, CONVERT(date, GETDATE()), 1, CONVERT(date, GETDATE()), 1)
GO
SET IDENTITY_INSERT [dbo].[Verbände] OFF
GO

-- --- Mitarbeit in Verbänden (Vorstand, ehrenamtlich, hauptamtlich) (4) ---
SET IDENTITY_INSERT [dbo].[PersVER] ON
INSERT [dbo].[PersVER] ([PersVER_ID], [VER_ID], [Pers_ID], [PersVER_Arbeitsbereich], [PersVER_Funktion], [PersVER_Vorstand], [PersVER_Hauptamtlich], [PersVER_Hauptamtlich_Stundenzahl], [PersVER_aktuell], [PersVER_aktuell_seit], [PersVER_gewählt], [PersVER_letzte_Wahl], [PersVER_Anlagedatum], [PersVER_angelegt_durch]) VALUES (1, 1, 4002, N'Jugend', N'Leiter', 1, DEFAULT, NULL, 1, CAST(N'2021-01-01T00:00:00.000' AS DateTime), DEFAULT, NULL, CONVERT(date, GETDATE()), 1)
INSERT [dbo].[PersVER] ([PersVER_ID], [VER_ID], [Pers_ID], [PersVER_Arbeitsbereich], [PersVER_Funktion], [PersVER_Vorstand], [PersVER_Hauptamtlich], [PersVER_Hauptamtlich_Stundenzahl], [PersVER_aktuell], [PersVER_aktuell_seit], [PersVER_gewählt], [PersVER_letzte_Wahl], [PersVER_Anlagedatum], [PersVER_angelegt_durch]) VALUES (2, 1, 4009, N'Kinder', N'Mitglied', DEFAULT, DEFAULT, NULL, 1, CAST(N'2023-01-01T00:00:00.000' AS DateTime), DEFAULT, NULL, CONVERT(date, GETDATE()), 1)
INSERT [dbo].[PersVER] ([PersVER_ID], [VER_ID], [Pers_ID], [PersVER_Arbeitsbereich], [PersVER_Funktion], [PersVER_Vorstand], [PersVER_Hauptamtlich], [PersVER_Hauptamtlich_Stundenzahl], [PersVER_aktuell], [PersVER_aktuell_seit], [PersVER_gewählt], [PersVER_letzte_Wahl], [PersVER_Anlagedatum], [PersVER_angelegt_durch]) VALUES (3, 1, 4001, N'Gesamtverband', N'Jugendpastor', 1, 1, 20, 1, CAST(N'2020-09-01T00:00:00.000' AS DateTime), DEFAULT, NULL, CONVERT(date, GETDATE()), 1)
INSERT [dbo].[PersVER] ([PersVER_ID], [VER_ID], [Pers_ID], [PersVER_Arbeitsbereich], [PersVER_Funktion], [PersVER_Vorstand], [PersVER_Hauptamtlich], [PersVER_Hauptamtlich_Stundenzahl], [PersVER_aktuell], [PersVER_aktuell_seit], [PersVER_gewählt], [PersVER_letzte_Wahl], [PersVER_Anlagedatum], [PersVER_angelegt_durch]) VALUES (4, 2, 4003, N'Gemeindeentwicklung', N'Stellvertreter', 1, DEFAULT, NULL, 1, CAST(N'2024-03-01T00:00:00.000' AS DateTime), 1, CAST(N'2024-03-01T00:00:00.000' AS DateTime), CONVERT(date, GETDATE()), 1)
GO
SET IDENTITY_INSERT [dbo].[PersVER] OFF
GO

-- --- Personen in Gemeinden (4) ---
SET IDENTITY_INSERT [dbo].[PersGmd] ON
INSERT [dbo].[PersGmd] ([PersGmd_ID], [Pers_ID], [Gmd_ID], [PersGmd_Mitglied], [PersGmd_Mitglied_seit], [PersGmd_Hauptamtlicher], [PersGmd_Pastor], [PersGmd_Mitarbeiter], [PersGmd_Jugendarbeit], [PersGmd_Kinderarbeit], [PersGmd_Musik], [PersGmd_Link_ZC], [PersGmd_Link_letzte_Abfrage], [PersGmd_Link_letzte_Abfrage_durch], [PersGmd_Quelle], [PersGmd_Anlagedatum], [PersGmd_angelegt_durch], [PersGmd_Letzte_Änderung], [PersGmd_geändert_durch]) VALUES (3001, 4001, 5001, 1, CAST(N'2015-01-01T00:00:00.000' AS DateTime), DEFAULT, DEFAULT, 1, 1, DEFAULT, 1, N'BEISPIELZUGANGSCODE1234567890', CONVERT(date, GETDATE()), 1, N'Beispieldaten', CONVERT(date, GETDATE()), 1, CONVERT(date, GETDATE()), 1)
INSERT [dbo].[PersGmd] ([PersGmd_ID], [Pers_ID], [Gmd_ID], [PersGmd_Mitglied], [PersGmd_Mitglied_seit], [PersGmd_Hauptamtlicher], [PersGmd_Pastor], [PersGmd_Mitarbeiter], [PersGmd_Jugendarbeit], [PersGmd_Kinderarbeit], [PersGmd_Musik], [PersGmd_Link_ZC], [PersGmd_Link_letzte_Abfrage], [PersGmd_Link_letzte_Abfrage_durch], [PersGmd_Quelle], [PersGmd_Anlagedatum], [PersGmd_angelegt_durch], [PersGmd_Letzte_Änderung], [PersGmd_geändert_durch]) VALUES (3002, 4002, 5003, 1, CAST(N'2015-01-01T00:00:00.000' AS DateTime), 1, 1, DEFAULT, DEFAULT, DEFAULT, DEFAULT, NULL, NULL, NULL, N'Beispieldaten', CONVERT(date, GETDATE()), 1, CONVERT(date, GETDATE()), 1)
INSERT [dbo].[PersGmd] ([PersGmd_ID], [Pers_ID], [Gmd_ID], [PersGmd_Mitglied], [PersGmd_Mitglied_seit], [PersGmd_Hauptamtlicher], [PersGmd_Pastor], [PersGmd_Mitarbeiter], [PersGmd_Jugendarbeit], [PersGmd_Kinderarbeit], [PersGmd_Musik], [PersGmd_Link_ZC], [PersGmd_Link_letzte_Abfrage], [PersGmd_Link_letzte_Abfrage_durch], [PersGmd_Quelle], [PersGmd_Anlagedatum], [PersGmd_angelegt_durch], [PersGmd_Letzte_Änderung], [PersGmd_geändert_durch]) VALUES (3003, 4003, 5002, 1, CAST(N'2015-01-01T00:00:00.000' AS DateTime), DEFAULT, DEFAULT, 1, DEFAULT, 1, DEFAULT, NULL, NULL, NULL, N'Beispieldaten', CONVERT(date, GETDATE()), 1, CONVERT(date, GETDATE()), 1)
INSERT [dbo].[PersGmd] ([PersGmd_ID], [Pers_ID], [Gmd_ID], [PersGmd_Mitglied], [PersGmd_Mitglied_seit], [PersGmd_Hauptamtlicher], [PersGmd_Pastor], [PersGmd_Mitarbeiter], [PersGmd_Jugendarbeit], [PersGmd_Kinderarbeit], [PersGmd_Musik], [PersGmd_Link_ZC], [PersGmd_Link_letzte_Abfrage], [PersGmd_Link_letzte_Abfrage_durch], [PersGmd_Quelle], [PersGmd_Anlagedatum], [PersGmd_angelegt_durch], [PersGmd_Letzte_Änderung], [PersGmd_geändert_durch]) VALUES (3004, 4009, 5001, 1, CAST(N'2015-01-01T00:00:00.000' AS DateTime), DEFAULT, DEFAULT, 1, DEFAULT, DEFAULT, 1, NULL, NULL, NULL, N'Beispieldaten', CONVERT(date, GETDATE()), 1, CONVERT(date, GETDATE()), 1)
GO
SET IDENTITY_INSERT [dbo].[PersGmd] OFF
GO

-- --- Aufgaben der Gemeindemitarbeiter (5) ---
SET IDENTITY_INSERT [dbo].[PersGmd_Mitarbeiter] ON
INSERT [dbo].[PersGmd_Mitarbeiter] ([PGMA_ID], [PersGmd_ID], [PGMA_Art], [PGMA_Funktion], [PGMA_Beginn], [PGMA_Anlagedatum], [PGMA_angelegt_durch], [PGMA_Letzte_Änderung], [PGMA_geändert_durch]) VALUES (601, 3001, 10, 10400, CAST(N'2020-09-01' AS Date), CONVERT(date, GETDATE()), 1, CONVERT(date, GETDATE()), 1)
INSERT [dbo].[PersGmd_Mitarbeiter] ([PGMA_ID], [PersGmd_ID], [PGMA_Art], [PGMA_Funktion], [PGMA_Beginn], [PGMA_Anlagedatum], [PGMA_angelegt_durch], [PGMA_Letzte_Änderung], [PGMA_geändert_durch]) VALUES (602, 3001, 10, 50100, CAST(N'2022-01-01' AS Date), CONVERT(date, GETDATE()), 1, CONVERT(date, GETDATE()), 1)
INSERT [dbo].[PersGmd_Mitarbeiter] ([PGMA_ID], [PersGmd_ID], [PGMA_Art], [PGMA_Funktion], [PGMA_Beginn], [PGMA_Anlagedatum], [PGMA_angelegt_durch], [PGMA_Letzte_Änderung], [PGMA_geändert_durch]) VALUES (603, 3003, 10, 10100, CAST(N'2019-03-01' AS Date), CONVERT(date, GETDATE()), 1, CONVERT(date, GETDATE()), 1)
INSERT [dbo].[PersGmd_Mitarbeiter] ([PGMA_ID], [PersGmd_ID], [PGMA_Art], [PGMA_Funktion], [PGMA_Beginn], [PGMA_Anlagedatum], [PGMA_angelegt_durch], [PGMA_Letzte_Änderung], [PGMA_geändert_durch]) VALUES (604, 3004, 10, 50100, CAST(N'2023-05-01' AS Date), CONVERT(date, GETDATE()), 1, CONVERT(date, GETDATE()), 1)
INSERT [dbo].[PersGmd_Mitarbeiter] ([PGMA_ID], [PersGmd_ID], [PGMA_Art], [PGMA_Funktion], [PGMA_Beginn], [PGMA_Anlagedatum], [PGMA_angelegt_durch], [PGMA_Letzte_Änderung], [PGMA_geändert_durch]) VALUES (605, 3002, 20, 30100, CAST(N'2018-08-01' AS Date), CONVERT(date, GETDATE()), 1, CONVERT(date, GETDATE()), 1)
GO
SET IDENTITY_INSERT [dbo].[PersGmd_Mitarbeiter] OFF
GO

-- --- Freizeiten (3) ---
SET IDENTITY_INSERT [dbo].[Freizeiten] ON
INSERT [dbo].[Freizeiten] ([FZ_ID], [VER_ID], [BUK_ID_Einnahmen], [BUK_ID_Ausgaben], [FZ_Art], [FZ_Ort], [FZ_Land], [FZ_Abfahrtsort], [FZ_Altersgruppe], [FZ_Alter_min], [FZ_Alter_max], [FZ_Beginn], [FZ_Ende], [FZ_Preis], [FZ_Anzahlung], [FZ_Mitarbeiterpreis], [FZ_Frühbucherrabatt], [FZ_Frühbucherrabatt_Datum], [FZ_Frühbucherrabatt_Preis], [FZ_TN_max], [FZ_TN_min], [FZ_TN_Geschlecht_egal], [FZ_Titel], [FZ_Titel_Geschlecht], [FZ_Leitung], [FZ_Beschreibung], [FZ_Bestätigungsart], [FZ_Gruppen], [FZ_Schwimmbadbesuch], [FZ_Führungszeugnis_erforderlich], [FZ_online], [FZ_online_am], [FZ_online_durch], [FZ_online_Mail_VER], [FZ_online_Mail_TN], [FZ_online_Status_Person], [FZ_online_Gruppe], [FZ_online_Optionsfeld_1], [FZ_online_Optionsfeld_1_Beschr], [FZ_online_Einzelanmeldung], [FZ_online_Gruppenanmeldung], [FZ_online_MA_ZC], [FZ_online_MA_Code], [QF_Art], [FZ_Status], [FZ_Logo], [FZ_Anmeldeschluss], [FZ_weitere_Veranstalter], [FZ_Profil], [FZ_separates_Konto], [FZ_Anlagedatum], [FZ_angelegt_durch], [FZ_Letzte_Änderung], [FZ_geändert_durch]) VALUES (1001, 1, 3, 13, 1000, N'Musterhausen', N'Deutschland', N'Musterstadt', N'10 bis 14 Jahre', 10, 14, DATEADD(DAY, 90, CONVERT(date, GETDATE())), DATEADD(DAY, 97, CONVERT(date, GETDATE())), 290, 50, 150, 1, DATEADD(DAY, 30, CONVERT(date, GETDATE())), 260, 40, 15, 1, N'Sommerfreizeit am See', N'die', N'Alex Beispiel', N'Eine Woche Zeltlager mit Spielen, Baden, Lagerfeuer und Andachten.', 203, 1, 1, NULL, 1, CONVERT(date, GETDATE()), 1, 1, 1, 1, 1, 1, N'Ich bin Vegetarier', 1, 1, N'BEISPIELCODE1234', N'MUSTER23', DEFAULT, 1, 2, DATEADD(DAY, 60, CONVERT(date, GETDATE())), 1, 20, 1, CONVERT(date, GETDATE()), 1, CONVERT(date, GETDATE()), 1)
INSERT [dbo].[Freizeiten] ([FZ_ID], [VER_ID], [BUK_ID_Einnahmen], [BUK_ID_Ausgaben], [FZ_Art], [FZ_Ort], [FZ_Land], [FZ_Abfahrtsort], [FZ_Altersgruppe], [FZ_Alter_min], [FZ_Alter_max], [FZ_Beginn], [FZ_Ende], [FZ_Preis], [FZ_Anzahlung], [FZ_Mitarbeiterpreis], [FZ_Frühbucherrabatt], [FZ_Frühbucherrabatt_Datum], [FZ_Frühbucherrabatt_Preis], [FZ_TN_max], [FZ_TN_min], [FZ_TN_Geschlecht_egal], [FZ_Titel], [FZ_Titel_Geschlecht], [FZ_Leitung], [FZ_Beschreibung], [FZ_Bestätigungsart], [FZ_Gruppen], [FZ_Schwimmbadbesuch], [FZ_Führungszeugnis_erforderlich], [FZ_online], [FZ_online_am], [FZ_online_durch], [FZ_online_Mail_VER], [FZ_online_Mail_TN], [FZ_online_Status_Person], [FZ_online_Gruppe], [FZ_online_Optionsfeld_1], [FZ_online_Optionsfeld_1_Beschr], [FZ_online_Einzelanmeldung], [FZ_online_Gruppenanmeldung], [FZ_online_MA_ZC], [FZ_online_MA_Code], [QF_Art], [FZ_Status], [FZ_Logo], [FZ_Anmeldeschluss], [FZ_weitere_Veranstalter], [FZ_Profil], [FZ_separates_Konto], [FZ_Anlagedatum], [FZ_angelegt_durch], [FZ_Letzte_Änderung], [FZ_geändert_durch]) VALUES (1002, 1, 3, 13, 2000, N'Beispieldorf', N'Deutschland', NULL, NULL, 8, 12, DATEADD(DAY, 45, CONVERT(date, GETDATE())), DATEADD(DAY, 45, CONVERT(date, GETDATE())), 15, DEFAULT, DEFAULT, DEFAULT, NULL, DEFAULT, 60, NULL, 1, N'Jungschartag', N'der', N'Sara Vorlage', N'Ein Tag mit Geländespiel, Basteln und Grillen.', 203, DEFAULT, DEFAULT, NULL, 1, CONVERT(date, GETDATE()), 1, 1, 1, DEFAULT, DEFAULT, DEFAULT, DEFAULT, 1, DEFAULT, NULL, NULL, DEFAULT, 1, 3, DATEADD(DAY, 35, CONVERT(date, GETDATE())), DEFAULT, 20, DEFAULT, CONVERT(date, GETDATE()), 1, CONVERT(date, GETDATE()), 1)
INSERT [dbo].[Freizeiten] ([FZ_ID], [VER_ID], [BUK_ID_Einnahmen], [BUK_ID_Ausgaben], [FZ_Art], [FZ_Ort], [FZ_Land], [FZ_Abfahrtsort], [FZ_Altersgruppe], [FZ_Alter_min], [FZ_Alter_max], [FZ_Beginn], [FZ_Ende], [FZ_Preis], [FZ_Anzahlung], [FZ_Mitarbeiterpreis], [FZ_Frühbucherrabatt], [FZ_Frühbucherrabatt_Datum], [FZ_Frühbucherrabatt_Preis], [FZ_TN_max], [FZ_TN_min], [FZ_TN_Geschlecht_egal], [FZ_Titel], [FZ_Titel_Geschlecht], [FZ_Leitung], [FZ_Beschreibung], [FZ_Bestätigungsart], [FZ_Gruppen], [FZ_Schwimmbadbesuch], [FZ_Führungszeugnis_erforderlich], [FZ_online], [FZ_online_am], [FZ_online_durch], [FZ_online_Mail_VER], [FZ_online_Mail_TN], [FZ_online_Status_Person], [FZ_online_Gruppe], [FZ_online_Optionsfeld_1], [FZ_online_Optionsfeld_1_Beschr], [FZ_online_Einzelanmeldung], [FZ_online_Gruppenanmeldung], [FZ_online_MA_ZC], [FZ_online_MA_Code], [QF_Art], [FZ_Status], [FZ_Logo], [FZ_Anmeldeschluss], [FZ_weitere_Veranstalter], [FZ_Profil], [FZ_separates_Konto], [FZ_Anlagedatum], [FZ_angelegt_durch], [FZ_Letzte_Änderung], [FZ_geändert_durch]) VALUES (1003, 1, 3, 13, 3000, N'Musterstadt', N'Deutschland', NULL, NULL, 15, DEFAULT, DATEADD(DAY, 120, CONVERT(date, GETDATE())), DATEADD(DAY, 122, CONVERT(date, GETDATE())), 80, DEFAULT, DEFAULT, DEFAULT, NULL, DEFAULT, 20, NULL, 1, N'Grundkurs Mitarbeiter', N'der', N'Alex Beispiel', N'Wochenendschulung für neue Mitarbeiter in Kinder- und Jugendarbeit.', 203, DEFAULT, DEFAULT, 0, 1, CONVERT(date, GETDATE()), 1, 1, 1, DEFAULT, DEFAULT, DEFAULT, DEFAULT, 1, DEFAULT, NULL, NULL, 1010, 1, 5, DATEADD(DAY, 100, CONVERT(date, GETDATE())), DEFAULT, 20, DEFAULT, CONVERT(date, GETDATE()), 1, CONVERT(date, GETDATE()), 1)
GO
SET IDENTITY_INSERT [dbo].[Freizeiten] OFF
GO

-- --- Freizeitoptionen (1) ---
SET IDENTITY_INSERT [dbo].[Freizeitoptionen] ON
INSERT [dbo].[Freizeitoptionen] ([FZO_ID], [FZ_ID], [FZO_Titel], [FZO_Beschreibung], [FZO_Anzahl_pro_Person], [FZO_Online], [FZO_Anzahl_Felder_online], [FZO_oberste_Auswahl_als_Standard], [FZO_aktuell], [FZO_Anlagedatum], [FZO_angelegt_durch], [FZO_Letzte_Änderung], [FZO_geändert_durch]) VALUES (501, 1001, N'T-Shirt-Größe', N'Jeder Teilnehmer erhält ein Freizeit-T-Shirt.', 1, 1, 1, 1, 1, CONVERT(date, GETDATE()), 1, CONVERT(date, GETDATE()), 1)
GO
SET IDENTITY_INSERT [dbo].[Freizeitoptionen] OFF
GO

-- --- Auswahlmöglichkeiten (Ressourcen) (3) ---
SET IDENTITY_INSERT [dbo].[Ressourcen] ON
INSERT [dbo].[Ressourcen] ([Res_ID], [FZO_ID], [FZ_ID], [Res_Sortierung], [Res_Zielgruppe], [Res_Geschlecht_egal], [Res_Kategorie], [Res_Titel], [Res_aktuell], [Res_Anlagedatum], [Res_angelegt_durch], [Res_Letzte_Änderung], [Res_geändert_durch]) VALUES (5011, 501, 1001, 1, 7, 1, 200, N'Größe S', 1, CONVERT(date, GETDATE()), 1, CONVERT(date, GETDATE()), 1)
INSERT [dbo].[Ressourcen] ([Res_ID], [FZO_ID], [FZ_ID], [Res_Sortierung], [Res_Zielgruppe], [Res_Geschlecht_egal], [Res_Kategorie], [Res_Titel], [Res_aktuell], [Res_Anlagedatum], [Res_angelegt_durch], [Res_Letzte_Änderung], [Res_geändert_durch]) VALUES (5012, 501, 1001, 2, 7, 1, 200, N'Größe M', 1, CONVERT(date, GETDATE()), 1, CONVERT(date, GETDATE()), 1)
INSERT [dbo].[Ressourcen] ([Res_ID], [FZO_ID], [FZ_ID], [Res_Sortierung], [Res_Zielgruppe], [Res_Geschlecht_egal], [Res_Kategorie], [Res_Titel], [Res_aktuell], [Res_Anlagedatum], [Res_angelegt_durch], [Res_Letzte_Änderung], [Res_geändert_durch]) VALUES (5013, 501, 1001, 3, 7, 1, 200, N'Größe L', 1, CONVERT(date, GETDATE()), 1, CONVERT(date, GETDATE()), 1)
GO
SET IDENTITY_INSERT [dbo].[Ressourcen] OFF
GO

-- --- Anmeldungen (7) ---
SET IDENTITY_INSERT [dbo].[PersFZ] ON
INSERT [dbo].[PersFZ] ([PersFZ_ID], [Pers_ID], [FZ_ID], [PersFZ_Status_Person], [PersFZ_Freizeitleiter], [PersFZ_Küche], [PersFZ_Anmeldedatum], [PersFZ_Quelle], [PersFZ_Optionsfeld_1_Titel], [PersFZ_Optionsfeld_1_Inhalt], [PersFZ_Anlagedatum], [PersFZ_angelegt_durch], [PersFZ_Letzte_Änderung], [PersFZ_geändert_durch]) VALUES (7001, 4005, 1001, 100, 0, 0, DATEADD(DAY, -20, CONVERT(date, GETDATE())), N'Beispieldaten', N'Ich bin Vegetarier', N'Nein', CONVERT(date, GETDATE()), 1, CONVERT(date, GETDATE()), 1)
INSERT [dbo].[PersFZ] ([PersFZ_ID], [Pers_ID], [FZ_ID], [PersFZ_Status_Person], [PersFZ_Freizeitleiter], [PersFZ_Küche], [PersFZ_Anmeldedatum], [PersFZ_Quelle], [PersFZ_Optionsfeld_1_Titel], [PersFZ_Optionsfeld_1_Inhalt], [PersFZ_Anlagedatum], [PersFZ_angelegt_durch], [PersFZ_Letzte_Änderung], [PersFZ_geändert_durch]) VALUES (7002, 4006, 1001, 100, 0, 0, DATEADD(DAY, -20, CONVERT(date, GETDATE())), N'Beispieldaten', N'Ich bin Vegetarier', N'Nein', CONVERT(date, GETDATE()), 1, CONVERT(date, GETDATE()), 1)
INSERT [dbo].[PersFZ] ([PersFZ_ID], [Pers_ID], [FZ_ID], [PersFZ_Status_Person], [PersFZ_Freizeitleiter], [PersFZ_Küche], [PersFZ_Anmeldedatum], [PersFZ_Quelle], [PersFZ_Optionsfeld_1_Titel], [PersFZ_Optionsfeld_1_Inhalt], [PersFZ_Anlagedatum], [PersFZ_angelegt_durch], [PersFZ_Letzte_Änderung], [PersFZ_geändert_durch]) VALUES (7003, 4007, 1001, 100, 0, 0, DATEADD(DAY, -12, CONVERT(date, GETDATE())), N'Beispieldaten', N'Ich bin Vegetarier', N'Ja', CONVERT(date, GETDATE()), 1, CONVERT(date, GETDATE()), 1)
INSERT [dbo].[PersFZ] ([PersFZ_ID], [Pers_ID], [FZ_ID], [PersFZ_Status_Person], [PersFZ_Freizeitleiter], [PersFZ_Küche], [PersFZ_Anmeldedatum], [PersFZ_Quelle], [PersFZ_Optionsfeld_1_Titel], [PersFZ_Optionsfeld_1_Inhalt], [PersFZ_Anlagedatum], [PersFZ_angelegt_durch], [PersFZ_Letzte_Änderung], [PersFZ_geändert_durch]) VALUES (7004, 4008, 1001, 100, 0, 0, DATEADD(DAY, -5, CONVERT(date, GETDATE())), N'Beispieldaten', N'Ich bin Vegetarier', N'Nein', CONVERT(date, GETDATE()), 1, CONVERT(date, GETDATE()), 1)
INSERT [dbo].[PersFZ] ([PersFZ_ID], [Pers_ID], [FZ_ID], [PersFZ_Status_Person], [PersFZ_Freizeitleiter], [PersFZ_Küche], [PersFZ_Anmeldedatum], [PersFZ_Quelle], [PersFZ_Optionsfeld_1_Titel], [PersFZ_Optionsfeld_1_Inhalt], [PersFZ_Anlagedatum], [PersFZ_angelegt_durch], [PersFZ_Letzte_Änderung], [PersFZ_geändert_durch]) VALUES (7005, 4002, 1001, 300, 1, 0, DATEADD(DAY, -30, CONVERT(date, GETDATE())), N'Beispieldaten', N'Ich bin Vegetarier', N'Nein', CONVERT(date, GETDATE()), 1, CONVERT(date, GETDATE()), 1)
INSERT [dbo].[PersFZ] ([PersFZ_ID], [Pers_ID], [FZ_ID], [PersFZ_Status_Person], [PersFZ_Freizeitleiter], [PersFZ_Küche], [PersFZ_Anmeldedatum], [PersFZ_Quelle], [PersFZ_Optionsfeld_1_Titel], [PersFZ_Optionsfeld_1_Inhalt], [PersFZ_Anlagedatum], [PersFZ_angelegt_durch], [PersFZ_Letzte_Änderung], [PersFZ_geändert_durch]) VALUES (7006, 4009, 1001, 300, 0, 1, DATEADD(DAY, -25, CONVERT(date, GETDATE())), N'Beispieldaten', N'Ich bin Vegetarier', N'Nein', CONVERT(date, GETDATE()), 1, CONVERT(date, GETDATE()), 1)
INSERT [dbo].[PersFZ] ([PersFZ_ID], [Pers_ID], [FZ_ID], [PersFZ_Status_Person], [PersFZ_Freizeitleiter], [PersFZ_Küche], [PersFZ_Anmeldedatum], [PersFZ_Quelle], [PersFZ_Optionsfeld_1_Titel], [PersFZ_Optionsfeld_1_Inhalt], [PersFZ_Anlagedatum], [PersFZ_angelegt_durch], [PersFZ_Letzte_Änderung], [PersFZ_geändert_durch]) VALUES (7007, 4010, 1003, 100, 0, 0, DATEADD(DAY, -3, CONVERT(date, GETDATE())), N'Beispieldaten', NULL, NULL, CONVERT(date, GETDATE()), 1, CONVERT(date, GETDATE()), 1)
GO
SET IDENTITY_INSERT [dbo].[PersFZ] OFF
GO

-- --- Gewählte T-Shirt-Größen (6) ---
SET IDENTITY_INSERT [dbo].[PersFZRes] ON
INSERT [dbo].[PersFZRes] ([PersFZRes_ID], [Res_ID], [PersFZ_ID], [PersFZRes_Anlagedatum], [PersFZRes_angelegt_durch], [PersFZRes_Letzte_Änderung], [PersFZRes_geändert_durch]) VALUES (1, 5011, 7001, CONVERT(date, GETDATE()), 1, CONVERT(date, GETDATE()), 1)
INSERT [dbo].[PersFZRes] ([PersFZRes_ID], [Res_ID], [PersFZ_ID], [PersFZRes_Anlagedatum], [PersFZRes_angelegt_durch], [PersFZRes_Letzte_Änderung], [PersFZRes_geändert_durch]) VALUES (2, 5011, 7002, CONVERT(date, GETDATE()), 1, CONVERT(date, GETDATE()), 1)
INSERT [dbo].[PersFZRes] ([PersFZRes_ID], [Res_ID], [PersFZ_ID], [PersFZRes_Anlagedatum], [PersFZRes_angelegt_durch], [PersFZRes_Letzte_Änderung], [PersFZRes_geändert_durch]) VALUES (3, 5012, 7003, CONVERT(date, GETDATE()), 1, CONVERT(date, GETDATE()), 1)
INSERT [dbo].[PersFZRes] ([PersFZRes_ID], [Res_ID], [PersFZ_ID], [PersFZRes_Anlagedatum], [PersFZRes_angelegt_durch], [PersFZRes_Letzte_Änderung], [PersFZRes_geändert_durch]) VALUES (4, 5012, 7004, CONVERT(date, GETDATE()), 1, CONVERT(date, GETDATE()), 1)
INSERT [dbo].[PersFZRes] ([PersFZRes_ID], [Res_ID], [PersFZ_ID], [PersFZRes_Anlagedatum], [PersFZRes_angelegt_durch], [PersFZRes_Letzte_Änderung], [PersFZRes_geändert_durch]) VALUES (5, 5013, 7005, CONVERT(date, GETDATE()), 1, CONVERT(date, GETDATE()), 1)
INSERT [dbo].[PersFZRes] ([PersFZRes_ID], [Res_ID], [PersFZ_ID], [PersFZRes_Anlagedatum], [PersFZRes_angelegt_durch], [PersFZRes_Letzte_Änderung], [PersFZRes_geändert_durch]) VALUES (6, 5012, 7006, CONVERT(date, GETDATE()), 1, CONVERT(date, GETDATE()), 1)
GO
SET IDENTITY_INSERT [dbo].[PersFZRes] OFF
GO

-- --- Buchungen zur Sommerfreizeit (13) ---
SET IDENTITY_INSERT [dbo].[Buchungen] ON
INSERT [dbo].[Buchungen] ([BU_ID], [BUA_ID], [PersFZ_ID], [Pers_ID], [FZ_ID], [BU_Datum], [BU_Betrag], [BU_Text], [BU_Anlagedatum], [BU_angelegt_durch], [BU_Letzte_Änderung], [BU_geändert_durch]) VALUES (1, 51, 7001, 4005, 1001, DATEADD(DAY, -20, CONVERT(date, GETDATE())), 290, N'Teilnehmergebühr Sommerfreizeit', CONVERT(date, GETDATE()), 1, CONVERT(date, GETDATE()), 1)
INSERT [dbo].[Buchungen] ([BU_ID], [BUA_ID], [PersFZ_ID], [Pers_ID], [FZ_ID], [BU_Datum], [BU_Betrag], [BU_Text], [BU_Anlagedatum], [BU_angelegt_durch], [BU_Letzte_Änderung], [BU_geändert_durch]) VALUES (2, 51, 7002, 4006, 1001, DATEADD(DAY, -20, CONVERT(date, GETDATE())), 290, N'Teilnehmergebühr Sommerfreizeit', CONVERT(date, GETDATE()), 1, CONVERT(date, GETDATE()), 1)
INSERT [dbo].[Buchungen] ([BU_ID], [BUA_ID], [PersFZ_ID], [Pers_ID], [FZ_ID], [BU_Datum], [BU_Betrag], [BU_Text], [BU_Anlagedatum], [BU_angelegt_durch], [BU_Letzte_Änderung], [BU_geändert_durch]) VALUES (3, 51, 7003, 4007, 1001, DATEADD(DAY, -20, CONVERT(date, GETDATE())), 290, N'Teilnehmergebühr Sommerfreizeit', CONVERT(date, GETDATE()), 1, CONVERT(date, GETDATE()), 1)
INSERT [dbo].[Buchungen] ([BU_ID], [BUA_ID], [PersFZ_ID], [Pers_ID], [FZ_ID], [BU_Datum], [BU_Betrag], [BU_Text], [BU_Anlagedatum], [BU_angelegt_durch], [BU_Letzte_Änderung], [BU_geändert_durch]) VALUES (4, 51, 7004, 4008, 1001, DATEADD(DAY, -20, CONVERT(date, GETDATE())), 290, N'Teilnehmergebühr Sommerfreizeit', CONVERT(date, GETDATE()), 1, CONVERT(date, GETDATE()), 1)
INSERT [dbo].[Buchungen] ([BU_ID], [BUA_ID], [PersFZ_ID], [Pers_ID], [FZ_ID], [BU_Datum], [BU_Betrag], [BU_Text], [BU_Anlagedatum], [BU_angelegt_durch], [BU_Letzte_Änderung], [BU_geändert_durch]) VALUES (5, 54, 7005, 4002, 1001, DATEADD(DAY, -20, CONVERT(date, GETDATE())), 150, N'Mitarbeitergebühr Sommerfreizeit', CONVERT(date, GETDATE()), 1, CONVERT(date, GETDATE()), 1)
INSERT [dbo].[Buchungen] ([BU_ID], [BUA_ID], [PersFZ_ID], [Pers_ID], [FZ_ID], [BU_Datum], [BU_Betrag], [BU_Text], [BU_Anlagedatum], [BU_angelegt_durch], [BU_Letzte_Änderung], [BU_geändert_durch]) VALUES (6, 54, 7006, 4009, 1001, DATEADD(DAY, -20, CONVERT(date, GETDATE())), 150, N'Mitarbeitergebühr Sommerfreizeit', CONVERT(date, GETDATE()), 1, CONVERT(date, GETDATE()), 1)
INSERT [dbo].[Buchungen] ([BU_ID], [BUA_ID], [PersFZ_ID], [Pers_ID], [FZ_ID], [BU_Datum], [BU_Betrag], [BU_Text], [BU_Anlagedatum], [BU_angelegt_durch], [BU_Letzte_Änderung], [BU_geändert_durch]) VALUES (7, 11, 7001, 4005, 1001, DATEADD(DAY, -15, CONVERT(date, GETDATE())), 290, N'Überweisung Familie Muster (Lena)', CONVERT(date, GETDATE()), 1, CONVERT(date, GETDATE()), 1)
INSERT [dbo].[Buchungen] ([BU_ID], [BUA_ID], [PersFZ_ID], [Pers_ID], [FZ_ID], [BU_Datum], [BU_Betrag], [BU_Text], [BU_Anlagedatum], [BU_angelegt_durch], [BU_Letzte_Änderung], [BU_geändert_durch]) VALUES (8, 11, 7002, 4006, 1001, DATEADD(DAY, -15, CONVERT(date, GETDATE())), 290, N'Überweisung Familie Muster (Paul)', CONVERT(date, GETDATE()), 1, CONVERT(date, GETDATE()), 1)
INSERT [dbo].[Buchungen] ([BU_ID], [BUA_ID], [PersFZ_ID], [Pers_ID], [FZ_ID], [BU_Datum], [BU_Betrag], [BU_Text], [BU_Anlagedatum], [BU_angelegt_durch], [BU_Letzte_Änderung], [BU_geändert_durch]) VALUES (9, 11, 7003, 4007, 1001, DATEADD(DAY, -8, CONVERT(date, GETDATE())), 50, N'Anzahlung Mia Probe', CONVERT(date, GETDATE()), 1, CONVERT(date, GETDATE()), 1)
INSERT [dbo].[Buchungen] ([BU_ID], [BUA_ID], [PersFZ_ID], [Pers_ID], [FZ_ID], [BU_Datum], [BU_Betrag], [BU_Text], [BU_Anlagedatum], [BU_angelegt_durch], [BU_Letzte_Änderung], [BU_geändert_durch]) VALUES (10, 11, 7005, 4002, 1001, DATEADD(DAY, -10, CONVERT(date, GETDATE())), 150, N'Überweisung Alex Beispiel', CONVERT(date, GETDATE()), 1, CONVERT(date, GETDATE()), 1)
INSERT [dbo].[Buchungen] ([BU_ID], [BUA_ID], [PersFZ_ID], [Pers_ID], [FZ_ID], [BU_Datum], [BU_Betrag], [BU_Text], [BU_Anlagedatum], [BU_angelegt_durch], [BU_Letzte_Änderung], [BU_geändert_durch]) VALUES (11, 101, NULL, NULL, 1001, DATEADD(DAY, -40, CONVERT(date, GETDATE())), -2400, N'Miete Zeltplatz', CONVERT(date, GETDATE()), 1, CONVERT(date, GETDATE()), 1)
INSERT [dbo].[Buchungen] ([BU_ID], [BUA_ID], [PersFZ_ID], [Pers_ID], [FZ_ID], [BU_Datum], [BU_Betrag], [BU_Text], [BU_Anlagedatum], [BU_angelegt_durch], [BU_Letzte_Änderung], [BU_geändert_durch]) VALUES (12, 101, NULL, NULL, 1001, DATEADD(DAY, -7, CONVERT(date, GETDATE())), -350, N'Lebensmittel Vorbestellung', CONVERT(date, GETDATE()), 1, CONVERT(date, GETDATE()), 1)
INSERT [dbo].[Buchungen] ([BU_ID], [BUA_ID], [PersFZ_ID], [Pers_ID], [FZ_ID], [BU_Datum], [BU_Betrag], [BU_Text], [BU_Anlagedatum], [BU_angelegt_durch], [BU_Letzte_Änderung], [BU_geändert_durch]) VALUES (13, 1, NULL, NULL, 1001, DATEADD(DAY, -14, CONVERT(date, GETDATE())), 500, N'Zuschuss Kreisjugendring', CONVERT(date, GETDATE()), 1, CONVERT(date, GETDATE()), 1)
GO
SET IDENTITY_INSERT [dbo].[Buchungen] OFF
GO

-- --- Newsletter (2) ---
SET IDENTITY_INSERT [dbo].[Newsletter] ON
INSERT [dbo].[Newsletter] ([NL_ID], [VER_ID], [NL_Titel], [NL_Beschreibung], [NL_aktuell], [NL_Anlagedatum], [NL_angelegt_durch], [NL_Letzte_Änderung], [NL_geändert_durch]) VALUES (1, 1, N'Freizeitinfo', N'Informationen zu neuen Freizeiten und Veranstaltungen.', 1, CONVERT(date, GETDATE()), 1, CONVERT(date, GETDATE()), 1)
INSERT [dbo].[Newsletter] ([NL_ID], [VER_ID], [NL_Titel], [NL_Beschreibung], [NL_aktuell], [NL_Anlagedatum], [NL_angelegt_durch], [NL_Letzte_Änderung], [NL_geändert_durch]) VALUES (2, 1, N'Mitarbeiter', N'Neuigkeiten für ehrenamtliche Mitarbeiter.', 1, CONVERT(date, GETDATE()), 1, CONVERT(date, GETDATE()), 1)
GO
SET IDENTITY_INSERT [dbo].[Newsletter] OFF
GO

-- --- Personen (Stufe 2) (1) ---
SET IDENTITY_INSERT [dbo].[Personen] ON
INSERT [dbo].[Personen] ([Pers_ID], [Pers_Nachname], [Pers_Vorname], [Pers_Geburtsdatum], [Pers_Geburtsland], [Pers_Geschlecht], [Pers_Religion], [Pers_Anlagedatum], [Pers_angelegt_durch], [Pers_Letzte_Änderung], [Pers_geändert_durch], [Pers_Status]) VALUES (4011, N'Muster', N'Noah', CAST(N'2010-05-05T00:00:00.000' AS DateTime), 0, 10, 1, CONVERT(date, GETDATE()), 1, CONVERT(date, GETDATE()), 1, 1)
GO
SET IDENTITY_INSERT [dbo].[Personen] OFF
GO

-- --- Personen - Adressen (Stufe 2) (1) ---
SET IDENTITY_INSERT [dbo].[PersAdr] ON
INSERT [dbo].[PersAdr] ([PersAdr_ID], [Pers_ID], [Adr_ID], [PersAdr_Quelle], [PersAdr_Anlagedatum], [PersAdr_angelegt_durch], [PersAdr_Letzte_Änderung], [PersAdr_geändert_durch]) VALUES (1011, 4011, 6002, N'Beispieldaten', CONVERT(date, GETDATE()), 1, CONVERT(date, GETDATE()), 1)
GO
SET IDENTITY_INSERT [dbo].[PersAdr] OFF
GO

-- --- E-Mail-Adressen (Stufe 2) (3) ---
SET IDENTITY_INSERT [dbo].[Emailadressen] ON
INSERT [dbo].[Emailadressen] ([Email_ID], [Email_Adresse], [Email_Privat], [Email_Aktuell], [Email_Anlagedatum], [Email_angelegt_durch], [Email_Letzte_Änderung], [Email_geändert_durch]) VALUES (9101, N'lena.muster@example.org', 1, 1, CONVERT(date, GETDATE()), 1, CONVERT(date, GETDATE()), 1)
INSERT [dbo].[Emailadressen] ([Email_ID], [Email_Adresse], [Email_Privat], [Email_Aktuell], [Email_Anlagedatum], [Email_angelegt_durch], [Email_Letzte_Änderung], [Email_geändert_durch]) VALUES (9102, N'paul.muster@example.org', 1, 1, CONVERT(date, GETDATE()), 1, CONVERT(date, GETDATE()), 1)
INSERT [dbo].[Emailadressen] ([Email_ID], [Email_Adresse], [Email_Privat], [Email_Aktuell], [Email_Anlagedatum], [Email_angelegt_durch], [Email_Letzte_Änderung], [Email_geändert_durch]) VALUES (9103, N'noah.muster@example.org', 1, 1, CONVERT(date, GETDATE()), 1, CONVERT(date, GETDATE()), 1)
GO
SET IDENTITY_INSERT [dbo].[Emailadressen] OFF
GO

-- --- Personen - E-Mail-Adressen (Stufe 2) (3) ---
SET IDENTITY_INSERT [dbo].[PersEmail] ON
INSERT [dbo].[PersEmail] ([PersEmail_ID], [Pers_ID], [Email_ID], [PersEmail_Quelle], [PersEmail_Anlagedatum], [PersEmail_angelegt_durch], [PersEmail_Letzte_Änderung], [PersEmail_geändert_durch]) VALUES (9101, 4005, 9101, N'Beispieldaten', CONVERT(date, GETDATE()), 1, CONVERT(date, GETDATE()), 1)
INSERT [dbo].[PersEmail] ([PersEmail_ID], [Pers_ID], [Email_ID], [PersEmail_Quelle], [PersEmail_Anlagedatum], [PersEmail_angelegt_durch], [PersEmail_Letzte_Änderung], [PersEmail_geändert_durch]) VALUES (9102, 4006, 9102, N'Beispieldaten', CONVERT(date, GETDATE()), 1, CONVERT(date, GETDATE()), 1)
INSERT [dbo].[PersEmail] ([PersEmail_ID], [Pers_ID], [Email_ID], [PersEmail_Quelle], [PersEmail_Anlagedatum], [PersEmail_angelegt_durch], [PersEmail_Letzte_Änderung], [PersEmail_geändert_durch]) VALUES (9103, 4011, 9103, N'Beispieldaten', CONVERT(date, GETDATE()), 1, CONVERT(date, GETDATE()), 1)
GO
SET IDENTITY_INSERT [dbo].[PersEmail] OFF
GO

-- --- Adressen (Stufe 2) (1) ---
SET IDENTITY_INSERT [dbo].[Adressen] ON
INSERT [dbo].[Adressen] ([Adr_ID], [Adr_Straße], [Adr_Nr_von], [Adr_Buchstabe], [Adr_PLZ], [Adr_Ort], [Adr_Land], [Adr_aktuell], [Adr_Bundesland_Schlüssel], [Adr_Bundesland_Klartext], [Adr_Kreis_Schlüssel], [Adr_Kreis_Klartext], [Adr_Gemeinde_Schlüssel], [Adr_Gemeinde_Klartext], [Adr_Quelle], [Adr_Anlagedatum], [Adr_angelegt_durch], [Adr_Letzte_Änderung], [Adr_geändert_durch]) VALUES (6007, N'Musterstraße', 7, N'a', N'77777', N'Musterstadt', N'Deutschland', 1, N'08', N'Baden-Württemberg', N'08999', N'Musterkreis', N'08999001', N'Musterstadt', N'Beispieldaten', CONVERT(date, GETDATE()), 1, CONVERT(date, GETDATE()), 1)
GO
SET IDENTITY_INSERT [dbo].[Adressen] OFF
GO

-- --- Datenbankeinstellungen - Adresse (Stufe 2) (1) ---
SET IDENTITY_INSERT [dbo].[PersAdr] ON
INSERT [dbo].[PersAdr] ([PersAdr_ID], [DE_ID], [Adr_ID], [PersAdr_Quelle], [PersAdr_Anlagedatum], [PersAdr_angelegt_durch], [PersAdr_Letzte_Änderung], [PersAdr_geändert_durch]) VALUES (1012, 1, 6007, N'Beispieldaten', CONVERT(date, GETDATE()), 1, CONVERT(date, GETDATE()), 1)
GO
SET IDENTITY_INSERT [dbo].[PersAdr] OFF
GO

-- --- Freizeiten (Stufe 2) (3) ---
SET IDENTITY_INSERT [dbo].[Freizeiten] ON
INSERT [dbo].[Freizeiten] ([FZ_ID], [VER_ID], [BUK_ID_Einnahmen], [BUK_ID_Ausgaben], [FZ_Art], [FZ_Ort], [FZ_Land], [FZ_Alter_min], [FZ_Alter_max], [FZ_Beginn], [FZ_Ende], [FZ_Preis], [FZ_Anzahlung], [FZ_Mitarbeiterpreis], [FZ_TN_max], [FZ_TN_Geschlecht_egal], [FZ_Titel], [FZ_Titel_Geschlecht], [FZ_Leitung], [FZ_Beschreibung], [FZ_Bestätigungsart], [FZ_online], [FZ_online_am], [FZ_online_durch], [FZ_online_Mail_VER], [FZ_online_Mail_TN], [FZ_online_Einzelanmeldung], [FZ_Status], [FZ_Logo], [FZ_Anmeldeschluss], [FZ_Profil], [FZ_Anlagedatum], [FZ_angelegt_durch], [FZ_Letzte_Änderung], [FZ_geändert_durch]) VALUES (1004, 1, 3, 13, 1000, N'Beispieldorf', N'Deutschland', 8, 17, DATEADD(DAY, 40, CONVERT(date, GETDATE())), DATEADD(DAY, 45, CONVERT(date, GETDATE())), 190, 50, 90, 30, 1, N'Herbstfreizeit', N'die', N'Sara Vorlage', N'Fünf Tage im Freizeitheim mit Werkstätten und Ausflügen.', 203, 1, CONVERT(date, GETDATE()), 1, 1, 1, 1, 1, 2, DATEADD(DAY, 20, CONVERT(date, GETDATE())), 20, CONVERT(date, GETDATE()), 1, CONVERT(date, GETDATE()), 1)
INSERT [dbo].[Freizeiten] ([FZ_ID], [VER_ID], [BUK_ID_Einnahmen], [BUK_ID_Ausgaben], [FZ_Art], [FZ_Ort], [FZ_Land], [FZ_Alter_min], [FZ_Alter_max], [FZ_Beginn], [FZ_Ende], [FZ_Preis], [FZ_Anzahlung], [FZ_Mitarbeiterpreis], [FZ_TN_max], [FZ_TN_Geschlecht_egal], [FZ_Titel], [FZ_Titel_Geschlecht], [FZ_Leitung], [FZ_Beschreibung], [FZ_Bestätigungsart], [FZ_online], [FZ_online_am], [FZ_online_durch], [FZ_online_Mail_VER], [FZ_online_Mail_TN], [FZ_online_Einzelanmeldung], [FZ_Status], [FZ_Logo], [FZ_Anmeldeschluss], [FZ_Profil], [FZ_Anlagedatum], [FZ_angelegt_durch], [FZ_Letzte_Änderung], [FZ_geändert_durch]) VALUES (1005, 1, 3, 13, 1000, N'Testingen', N'Deutschland', 8, 17, DATEADD(DAY, 10, CONVERT(date, GETDATE())), DATEADD(DAY, 12, CONVERT(date, GETDATE())), 120, 30, 60, 25, 1, N'Wochenendfreizeit', N'die', N'Alex Beispiel', N'Ein Wochenende im Zeltlager.', 203, 1, CONVERT(date, GETDATE()), 1, 1, 1, 1, 1, 2, DATEADD(DAY, 3, CONVERT(date, GETDATE())), 20, CONVERT(date, GETDATE()), 1, CONVERT(date, GETDATE()), 1)
INSERT [dbo].[Freizeiten] ([FZ_ID], [VER_ID], [BUK_ID_Einnahmen], [BUK_ID_Ausgaben], [FZ_Art], [FZ_Ort], [FZ_Land], [FZ_Alter_min], [FZ_Alter_max], [FZ_Beginn], [FZ_Ende], [FZ_Preis], [FZ_Anzahlung], [FZ_Mitarbeiterpreis], [FZ_TN_max], [FZ_TN_Geschlecht_egal], [FZ_Titel], [FZ_Titel_Geschlecht], [FZ_Leitung], [FZ_Beschreibung], [FZ_Bestätigungsart], [FZ_online], [FZ_online_am], [FZ_online_durch], [FZ_online_Mail_VER], [FZ_online_Mail_TN], [FZ_online_Einzelanmeldung], [FZ_Status], [FZ_Logo], [FZ_Anmeldeschluss], [FZ_Profil], [FZ_Anlagedatum], [FZ_angelegt_durch], [FZ_Letzte_Änderung], [FZ_geändert_durch]) VALUES (1006, 1, 3, 13, 2000, N'Musterstadt', N'Deutschland', DEFAULT, DEFAULT, DATEADD(DAY, 30, CONVERT(date, GETDATE())), DATEADD(DAY, 30, CONVERT(date, GETDATE())), 10, DEFAULT, DEFAULT, 100, 1, N'Familientag', N'der', N'Erika Muster', N'Ein Tag für die ganze Familie, Bezahlung vor Ort.', 209, 1, CONVERT(date, GETDATE()), 1, 1, 1, 1, 1, 3, DATEADD(DAY, 25, CONVERT(date, GETDATE())), 20, CONVERT(date, GETDATE()), 1, CONVERT(date, GETDATE()), 1)
GO
SET IDENTITY_INSERT [dbo].[Freizeiten] OFF
GO

-- --- Anmeldungen (Stufe 2) (10) ---
SET IDENTITY_INSERT [dbo].[PersFZ] ON
INSERT [dbo].[PersFZ] ([PersFZ_ID], [Pers_ID], [FZ_ID], [PersFZ_Status_Person], [PersFZ_Freizeitleiter], [PersFZ_Warteliste], [PersFZ_Elternbestätigung_angefordert_am], [PersFZ_Anmeldedatum], [PersFZ_Absage_Grund], [PersFZ_Stornierung], [PersFZ_Stornierung_am], [PersFZ_Quelle], [PersFZ_Hinweistext], [PersFZ_Anlagedatum], [PersFZ_angelegt_durch], [PersFZ_Letzte_Änderung], [PersFZ_geändert_durch]) VALUES (7008, 4007, 1001, 100, DEFAULT, 1, NULL, DATEADD(DAY, -10, CONVERT(date, GETDATE())), NULL, DEFAULT, NULL, N'Beispieldaten', N'Testfall: Warteliste', CONVERT(date, GETDATE()), 1, CONVERT(date, GETDATE()), 1)
INSERT [dbo].[PersFZ] ([PersFZ_ID], [Pers_ID], [FZ_ID], [PersFZ_Status_Person], [PersFZ_Freizeitleiter], [PersFZ_Warteliste], [PersFZ_Elternbestätigung_angefordert_am], [PersFZ_Anmeldedatum], [PersFZ_Absage_Grund], [PersFZ_Stornierung], [PersFZ_Stornierung_am], [PersFZ_Quelle], [PersFZ_Hinweistext], [PersFZ_Anlagedatum], [PersFZ_angelegt_durch], [PersFZ_Letzte_Änderung], [PersFZ_geändert_durch]) VALUES (7009, 4008, 1001, 100, DEFAULT, DEFAULT, NULL, DATEADD(DAY, -10, CONVERT(date, GETDATE())), N'Krankheit', 1, DATEADD(DAY, -2, CONVERT(date, GETDATE())), N'Beispieldaten', N'Testfall: Storno mit offenen Stornokosten', CONVERT(date, GETDATE()), 1, CONVERT(date, GETDATE()), 1)
INSERT [dbo].[PersFZ] ([PersFZ_ID], [Pers_ID], [FZ_ID], [PersFZ_Status_Person], [PersFZ_Freizeitleiter], [PersFZ_Warteliste], [PersFZ_Elternbestätigung_angefordert_am], [PersFZ_Anmeldedatum], [PersFZ_Absage_Grund], [PersFZ_Stornierung], [PersFZ_Stornierung_am], [PersFZ_Quelle], [PersFZ_Hinweistext], [PersFZ_Anlagedatum], [PersFZ_angelegt_durch], [PersFZ_Letzte_Änderung], [PersFZ_geändert_durch]) VALUES (7010, 4005, 1004, 100, DEFAULT, DEFAULT, NULL, DATEADD(DAY, -10, CONVERT(date, GETDATE())), NULL, DEFAULT, NULL, N'Beispieldaten', N'Testfall: Anzahlung und Zahlungserinnerung offen', CONVERT(date, GETDATE()), 1, CONVERT(date, GETDATE()), 1)
INSERT [dbo].[PersFZ] ([PersFZ_ID], [Pers_ID], [FZ_ID], [PersFZ_Status_Person], [PersFZ_Freizeitleiter], [PersFZ_Warteliste], [PersFZ_Elternbestätigung_angefordert_am], [PersFZ_Anmeldedatum], [PersFZ_Absage_Grund], [PersFZ_Stornierung], [PersFZ_Stornierung_am], [PersFZ_Quelle], [PersFZ_Hinweistext], [PersFZ_Anlagedatum], [PersFZ_angelegt_durch], [PersFZ_Letzte_Änderung], [PersFZ_geändert_durch]) VALUES (7011, 4006, 1005, 100, DEFAULT, DEFAULT, NULL, DATEADD(DAY, -10, CONVERT(date, GETDATE())), NULL, DEFAULT, NULL, N'Beispieldaten', N'Testfall: Zahlungsaufforderung kurz vor Beginn', CONVERT(date, GETDATE()), 1, CONVERT(date, GETDATE()), 1)
INSERT [dbo].[PersFZ] ([PersFZ_ID], [Pers_ID], [FZ_ID], [PersFZ_Status_Person], [PersFZ_Freizeitleiter], [PersFZ_Warteliste], [PersFZ_Elternbestätigung_angefordert_am], [PersFZ_Anmeldedatum], [PersFZ_Absage_Grund], [PersFZ_Stornierung], [PersFZ_Stornierung_am], [PersFZ_Quelle], [PersFZ_Hinweistext], [PersFZ_Anlagedatum], [PersFZ_angelegt_durch], [PersFZ_Letzte_Änderung], [PersFZ_geändert_durch]) VALUES (7012, 4007, 1002, 100, DEFAULT, DEFAULT, NULL, DATEADD(DAY, -10, CONVERT(date, GETDATE())), NULL, DEFAULT, NULL, N'Beispieldaten', N'Testfall: Event mit Überweisung, minderjährig', CONVERT(date, GETDATE()), 1, CONVERT(date, GETDATE()), 1)
INSERT [dbo].[PersFZ] ([PersFZ_ID], [Pers_ID], [FZ_ID], [PersFZ_Status_Person], [PersFZ_Freizeitleiter], [PersFZ_Warteliste], [PersFZ_Elternbestätigung_angefordert_am], [PersFZ_Anmeldedatum], [PersFZ_Absage_Grund], [PersFZ_Stornierung], [PersFZ_Stornierung_am], [PersFZ_Quelle], [PersFZ_Hinweistext], [PersFZ_Anlagedatum], [PersFZ_angelegt_durch], [PersFZ_Letzte_Änderung], [PersFZ_geändert_durch]) VALUES (7013, 4008, 1006, 100, DEFAULT, DEFAULT, NULL, DATEADD(DAY, -10, CONVERT(date, GETDATE())), NULL, DEFAULT, NULL, N'Beispieldaten', N'Testfall: Event mit Barzahlung', CONVERT(date, GETDATE()), 1, CONVERT(date, GETDATE()), 1)
INSERT [dbo].[PersFZ] ([PersFZ_ID], [Pers_ID], [FZ_ID], [PersFZ_Status_Person], [PersFZ_Freizeitleiter], [PersFZ_Warteliste], [PersFZ_Elternbestätigung_angefordert_am], [PersFZ_Anmeldedatum], [PersFZ_Absage_Grund], [PersFZ_Stornierung], [PersFZ_Stornierung_am], [PersFZ_Quelle], [PersFZ_Hinweistext], [PersFZ_Anlagedatum], [PersFZ_angelegt_durch], [PersFZ_Letzte_Änderung], [PersFZ_geändert_durch]) VALUES (7014, 4007, 1004, 100, DEFAULT, DEFAULT, DATEADD(DAY, -5, CONVERT(date, GETDATE())), DATEADD(DAY, -10, CONVERT(date, GETDATE())), NULL, DEFAULT, NULL, N'Beispieldaten', N'Testfall: Elternbestätigung angefordert, nicht zurück', CONVERT(date, GETDATE()), 1, CONVERT(date, GETDATE()), 1)
INSERT [dbo].[PersFZ] ([PersFZ_ID], [Pers_ID], [FZ_ID], [PersFZ_Status_Person], [PersFZ_Freizeitleiter], [PersFZ_Warteliste], [PersFZ_Elternbestätigung_angefordert_am], [PersFZ_Anmeldedatum], [PersFZ_Absage_Grund], [PersFZ_Stornierung], [PersFZ_Stornierung_am], [PersFZ_Quelle], [PersFZ_Hinweistext], [PersFZ_Anlagedatum], [PersFZ_angelegt_durch], [PersFZ_Letzte_Änderung], [PersFZ_geändert_durch]) VALUES (7015, 4010, 1005, 300, DEFAULT, DEFAULT, NULL, DATEADD(DAY, -10, CONVERT(date, GETDATE())), NULL, DEFAULT, NULL, N'Beispieldaten', N'Testfall: Mitarbeiter mit offener Zahlung kurz vor Beginn', CONVERT(date, GETDATE()), 1, CONVERT(date, GETDATE()), 1)
INSERT [dbo].[PersFZ] ([PersFZ_ID], [Pers_ID], [FZ_ID], [PersFZ_Status_Person], [PersFZ_Freizeitleiter], [PersFZ_Warteliste], [PersFZ_Elternbestätigung_angefordert_am], [PersFZ_Anmeldedatum], [PersFZ_Absage_Grund], [PersFZ_Stornierung], [PersFZ_Stornierung_am], [PersFZ_Quelle], [PersFZ_Hinweistext], [PersFZ_Anlagedatum], [PersFZ_angelegt_durch], [PersFZ_Letzte_Änderung], [PersFZ_geändert_durch]) VALUES (7016, 4011, 1001, 300, DEFAULT, DEFAULT, DATEADD(DAY, -3, CONVERT(date, GETDATE())), DATEADD(DAY, -10, CONVERT(date, GETDATE())), NULL, DEFAULT, NULL, N'Beispieldaten', N'Testfall: minderjähriger Mitarbeiter', CONVERT(date, GETDATE()), 1, CONVERT(date, GETDATE()), 1)
INSERT [dbo].[PersFZ] ([PersFZ_ID], [Pers_ID], [FZ_ID], [PersFZ_Status_Person], [PersFZ_Freizeitleiter], [PersFZ_Warteliste], [PersFZ_Elternbestätigung_angefordert_am], [PersFZ_Anmeldedatum], [PersFZ_Absage_Grund], [PersFZ_Stornierung], [PersFZ_Stornierung_am], [PersFZ_Quelle], [PersFZ_Hinweistext], [PersFZ_Anlagedatum], [PersFZ_angelegt_durch], [PersFZ_Letzte_Änderung], [PersFZ_geändert_durch]) VALUES (7017, 4009, 1004, 300, 1, DEFAULT, NULL, DATEADD(DAY, -10, CONVERT(date, GETDATE())), NULL, DEFAULT, NULL, N'Beispieldaten', N'Testfall: Mitarbeiter mit offener Zahlung, Freizeitleiterin', CONVERT(date, GETDATE()), 1, CONVERT(date, GETDATE()), 1)
GO
SET IDENTITY_INSERT [dbo].[PersFZ] OFF
GO

-- --- Buchungen (Stufe 2) (13) ---
SET IDENTITY_INSERT [dbo].[Buchungen] ON
INSERT [dbo].[Buchungen] ([BU_ID], [BUA_ID], [PersFZ_ID], [Pers_ID], [FZ_ID], [BU_Datum], [BU_Betrag], [BU_Text], [BU_Anlagedatum], [BU_angelegt_durch], [BU_Letzte_Änderung], [BU_geändert_durch]) VALUES (101, 51, 7008, 4007, 1001, DATEADD(DAY, -10, CONVERT(date, GETDATE())), 290, N'Teilnehmergebühr', CONVERT(date, GETDATE()), 1, CONVERT(date, GETDATE()), 1)
INSERT [dbo].[Buchungen] ([BU_ID], [BUA_ID], [PersFZ_ID], [Pers_ID], [FZ_ID], [BU_Datum], [BU_Betrag], [BU_Text], [BU_Anlagedatum], [BU_angelegt_durch], [BU_Letzte_Änderung], [BU_geändert_durch]) VALUES (102, 51, 7009, 4008, 1001, DATEADD(DAY, -10, CONVERT(date, GETDATE())), 290, N'Teilnehmergebühr', CONVERT(date, GETDATE()), 1, CONVERT(date, GETDATE()), 1)
INSERT [dbo].[Buchungen] ([BU_ID], [BUA_ID], [PersFZ_ID], [Pers_ID], [FZ_ID], [BU_Datum], [BU_Betrag], [BU_Text], [BU_Anlagedatum], [BU_angelegt_durch], [BU_Letzte_Änderung], [BU_geändert_durch]) VALUES (103, 51, 7010, 4005, 1004, DATEADD(DAY, -10, CONVERT(date, GETDATE())), 190, N'Teilnehmergebühr', CONVERT(date, GETDATE()), 1, CONVERT(date, GETDATE()), 1)
INSERT [dbo].[Buchungen] ([BU_ID], [BUA_ID], [PersFZ_ID], [Pers_ID], [FZ_ID], [BU_Datum], [BU_Betrag], [BU_Text], [BU_Anlagedatum], [BU_angelegt_durch], [BU_Letzte_Änderung], [BU_geändert_durch]) VALUES (104, 51, 7011, 4006, 1005, DATEADD(DAY, -10, CONVERT(date, GETDATE())), 120, N'Teilnehmergebühr', CONVERT(date, GETDATE()), 1, CONVERT(date, GETDATE()), 1)
INSERT [dbo].[Buchungen] ([BU_ID], [BUA_ID], [PersFZ_ID], [Pers_ID], [FZ_ID], [BU_Datum], [BU_Betrag], [BU_Text], [BU_Anlagedatum], [BU_angelegt_durch], [BU_Letzte_Änderung], [BU_geändert_durch]) VALUES (105, 51, 7012, 4007, 1002, DATEADD(DAY, -10, CONVERT(date, GETDATE())), 15, N'Teilnehmergebühr', CONVERT(date, GETDATE()), 1, CONVERT(date, GETDATE()), 1)
INSERT [dbo].[Buchungen] ([BU_ID], [BUA_ID], [PersFZ_ID], [Pers_ID], [FZ_ID], [BU_Datum], [BU_Betrag], [BU_Text], [BU_Anlagedatum], [BU_angelegt_durch], [BU_Letzte_Änderung], [BU_geändert_durch]) VALUES (106, 51, 7013, 4008, 1006, DATEADD(DAY, -10, CONVERT(date, GETDATE())), 10, N'Teilnehmergebühr', CONVERT(date, GETDATE()), 1, CONVERT(date, GETDATE()), 1)
INSERT [dbo].[Buchungen] ([BU_ID], [BUA_ID], [PersFZ_ID], [Pers_ID], [FZ_ID], [BU_Datum], [BU_Betrag], [BU_Text], [BU_Anlagedatum], [BU_angelegt_durch], [BU_Letzte_Änderung], [BU_geändert_durch]) VALUES (107, 51, 7014, 4007, 1004, DATEADD(DAY, -10, CONVERT(date, GETDATE())), 190, N'Teilnehmergebühr', CONVERT(date, GETDATE()), 1, CONVERT(date, GETDATE()), 1)
INSERT [dbo].[Buchungen] ([BU_ID], [BUA_ID], [PersFZ_ID], [Pers_ID], [FZ_ID], [BU_Datum], [BU_Betrag], [BU_Text], [BU_Anlagedatum], [BU_angelegt_durch], [BU_Letzte_Änderung], [BU_geändert_durch]) VALUES (108, 54, 7015, 4010, 1005, DATEADD(DAY, -10, CONVERT(date, GETDATE())), 60, N'Mitarbeitergebühr', CONVERT(date, GETDATE()), 1, CONVERT(date, GETDATE()), 1)
INSERT [dbo].[Buchungen] ([BU_ID], [BUA_ID], [PersFZ_ID], [Pers_ID], [FZ_ID], [BU_Datum], [BU_Betrag], [BU_Text], [BU_Anlagedatum], [BU_angelegt_durch], [BU_Letzte_Änderung], [BU_geändert_durch]) VALUES (109, 54, 7016, 4011, 1001, DATEADD(DAY, -10, CONVERT(date, GETDATE())), 150, N'Mitarbeitergebühr', CONVERT(date, GETDATE()), 1, CONVERT(date, GETDATE()), 1)
INSERT [dbo].[Buchungen] ([BU_ID], [BUA_ID], [PersFZ_ID], [Pers_ID], [FZ_ID], [BU_Datum], [BU_Betrag], [BU_Text], [BU_Anlagedatum], [BU_angelegt_durch], [BU_Letzte_Änderung], [BU_geändert_durch]) VALUES (110, 54, 7017, 4009, 1004, DATEADD(DAY, -10, CONVERT(date, GETDATE())), 90, N'Mitarbeitergebühr', CONVERT(date, GETDATE()), 1, CONVERT(date, GETDATE()), 1)
INSERT [dbo].[Buchungen] ([BU_ID], [BUA_ID], [PersFZ_ID], [Pers_ID], [FZ_ID], [BU_Datum], [BU_Betrag], [BU_Text], [BU_Anlagedatum], [BU_angelegt_durch], [BU_Letzte_Änderung], [BU_geändert_durch]) VALUES (111, 53, 7009, 4008, 1001, DATEADD(DAY, -2, CONVERT(date, GETDATE())), 50, N'Stornogebühr', CONVERT(date, GETDATE()), 1, CONVERT(date, GETDATE()), 1)
INSERT [dbo].[Buchungen] ([BU_ID], [BUA_ID], [PersFZ_ID], [Pers_ID], [FZ_ID], [BU_Datum], [BU_Betrag], [BU_Text], [BU_Anlagedatum], [BU_angelegt_durch], [BU_Letzte_Änderung], [BU_geändert_durch]) VALUES (112, 11, 7014, 4007, 1004, DATEADD(DAY, -4, CONVERT(date, GETDATE())), 190, N'Überweisung Elternbestätigung-Testfall', CONVERT(date, GETDATE()), 1, CONVERT(date, GETDATE()), 1)
INSERT [dbo].[Buchungen] ([BU_ID], [BUA_ID], [PersFZ_ID], [Pers_ID], [FZ_ID], [BU_Datum], [BU_Betrag], [BU_Text], [BU_Anlagedatum], [BU_angelegt_durch], [BU_Letzte_Änderung], [BU_geändert_durch]) VALUES (113, 11, 7016, 4011, 1001, DATEADD(DAY, -4, CONVERT(date, GETDATE())), 150, N'Überweisung Mitarbeitergebühr', CONVERT(date, GETDATE()), 1, CONVERT(date, GETDATE()), 1)
GO
SET IDENTITY_INSERT [dbo].[Buchungen] OFF
GO

-- --- Jugendringe (2) ---
SET IDENTITY_INSERT [dbo].[Jugendringe] ON
INSERT [dbo].[Jugendringe] ([JUR_ID], [JUR_Art], [JUR_Ort], [JUR_Bezirk], [JUR_Homepage], [JUR_aktuell], [JUR_Anlagedatum], [JUR_angelegt_durch], [JUR_Letzte_Änderung], [JUR_geändert_durch]) VALUES (801, N'Kreisjugendring', N'Musterkreis', N'Nord', N'https://www.example.org', 1, CONVERT(date, GETDATE()), 1, CONVERT(date, GETDATE()), 1)
INSERT [dbo].[Jugendringe] ([JUR_ID], [JUR_Art], [JUR_Ort], [JUR_Bezirk], [JUR_Homepage], [JUR_aktuell], [JUR_Anlagedatum], [JUR_angelegt_durch], [JUR_Letzte_Änderung], [JUR_geändert_durch]) VALUES (802, N'Stadtjugendring', N'Musterstadt', N'Süd', N'https://www.example.org', 1, CONVERT(date, GETDATE()), 1, CONVERT(date, GETDATE()), 1)
GO
SET IDENTITY_INSERT [dbo].[Jugendringe] OFF
GO

-- --- Personen in Jugendringen (1) ---
SET IDENTITY_INSERT [dbo].[PersJUR] ON
INSERT [dbo].[PersJUR] ([PersJUR_ID], [Pers_ID], [JUR_ID], [PersJUR_Funktion], [PersJUR_VER_Vertreter], [PersJUR_aktuell], [PersJUR_Vertreter_seit], [PersJUR_Anlagedatum], [PersJUR_angelegt_durch], [PersJUR_Letzte_Änderung], [PersJUR_geändert_durch]) VALUES (801, 4002, 801, N'Delegierter', 1, 1, CAST(N'2023-01-01T00:00:00.000' AS DateTime), CONVERT(date, GETDATE()), 1, CONVERT(date, GETDATE()), 1)
GO
SET IDENTITY_INSERT [dbo].[PersJUR] OFF
GO

-- --- Gemeinden in Jugendringen (1) ---
SET IDENTITY_INSERT [dbo].[GmdJUR] ON
INSERT [dbo].[GmdJUR] ([GmdJUR_ID], [JUR_ID], [Gmd_ID], [GmdJUR_ist_Mitglied], [GmdJUR_ist_Mitglied_seit], [GmdJUR_Anlagedatum], [GmdJUR_angelegt_durch], [GmdJUR_Letzte_Änderung], [GmdJUR_geändert_durch]) VALUES (801, 801, 5001, 1, CAST(N'2018-01-01T00:00:00.000' AS DateTime), CONVERT(date, GETDATE()), 1, CONVERT(date, GETDATE()), 1)
GO
SET IDENTITY_INSERT [dbo].[GmdJUR] OFF
GO

-- --- Organisationen (2) ---
SET IDENTITY_INSERT [dbo].[Organisationen] ON
INSERT [dbo].[Organisationen] ([Org_ID], [Org_Name], [Org_Rechtsform], [Org_Art], [Org_Homepage], [Org_aktuell], [Org_Anlagedatum], [Org_angelegt_durch], [Org_Letzte_Änderung], [Org_geändert_durch]) VALUES (901, N'Musterstiftung', 3, 1, N'https://www.example.org', 1, CONVERT(date, GETDATE()), 1, CONVERT(date, GETDATE()), 1)
INSERT [dbo].[Organisationen] ([Org_ID], [Org_Name], [Org_Rechtsform], [Org_Art], [Org_Homepage], [Org_aktuell], [Org_Anlagedatum], [Org_angelegt_durch], [Org_Letzte_Änderung], [Org_geändert_durch]) VALUES (902, N'Beispiel-Busreisen', 1, 1, N'https://www.example.org', 1, CONVERT(date, GETDATE()), 1, CONVERT(date, GETDATE()), 1)
GO
SET IDENTITY_INSERT [dbo].[Organisationen] OFF
GO

-- --- Personen in Organisationen (1) ---
SET IDENTITY_INSERT [dbo].[OrgVerknüpfung] ON
INSERT [dbo].[OrgVerknüpfung] ([OrgVer_ID], [Org_ID], [Pers_ID], [OrgVer_Art], [OrgVer_aktuell], [OrgVer_Anlagedatum], [OrgVer_angelegt_durch], [OrgVer_Letzte_Änderung], [OrgVer_geändert_durch]) VALUES (901, 901, 4003, 3, 1, CONVERT(date, GETDATE()), 1, CONVERT(date, GETDATE()), 1)
GO
SET IDENTITY_INSERT [dbo].[OrgVerknüpfung] OFF
GO

-- --- Kalender (4) ---
SET IDENTITY_INSERT [dbo].[Kalender] ON
INSERT [dbo].[Kalender] ([Kal_ID], [Kal_UID], [Kal_Titel], [Kal_Typ], [Kal_Ort], [Kal_Beginn_Datum], [Kal_Beginn_Zeit], [Kal_Ende_Datum], [Kal_Ende_Zeit], [Kal_Ganzer_Tag], [Kal_Serie], [Kal_Serienmuster], [Kal_Serienmuster_Anzahl], [Kal_Serienmuster_Tage], [Kal_Serienende_Datum], [Kal_Beschreibung], [Kal_aktuell], [Kal_Anlagedatum], [Kal_angelegt_durch], [Kal_Letzte_Änderung], [Kal_geändert_durch]) VALUES (951, N'munus-test-951@example.org', N'Mitarbeitertreffen', 50, N'Gemeindehaus Musterstadt', DATEADD(DAY, 20, CONVERT(date, GETDATE())), CAST(N'19:00' AS time), DATEADD(DAY, 20, CONVERT(date, GETDATE())), CAST(N'21:00' AS time), DEFAULT, DEFAULT, NULL, NULL, NULL, NULL, N'Planung der Herbstfreizeit.', 1, CONVERT(date, GETDATE()), 1, CONVERT(date, GETDATE()), 1)
INSERT [dbo].[Kalender] ([Kal_ID], [Kal_UID], [Kal_Titel], [Kal_Typ], [Kal_Ort], [Kal_Beginn_Datum], [Kal_Beginn_Zeit], [Kal_Ende_Datum], [Kal_Ende_Zeit], [Kal_Ganzer_Tag], [Kal_Serie], [Kal_Serienmuster], [Kal_Serienmuster_Anzahl], [Kal_Serienmuster_Tage], [Kal_Serienende_Datum], [Kal_Beschreibung], [Kal_aktuell], [Kal_Anlagedatum], [Kal_angelegt_durch], [Kal_Letzte_Änderung], [Kal_geändert_durch]) VALUES (952, N'munus-test-952@example.org', N'Vorstandssitzung', 50, NULL, DATEADD(DAY, 35, CONVERT(date, GETDATE())), NULL, DATEADD(DAY, 35, CONVERT(date, GETDATE())), NULL, 1, DEFAULT, NULL, NULL, NULL, NULL, NULL, 1, CONVERT(date, GETDATE()), 1, CONVERT(date, GETDATE()), 1)
INSERT [dbo].[Kalender] ([Kal_ID], [Kal_UID], [Kal_Titel], [Kal_Typ], [Kal_Ort], [Kal_Beginn_Datum], [Kal_Beginn_Zeit], [Kal_Ende_Datum], [Kal_Ende_Zeit], [Kal_Ganzer_Tag], [Kal_Serie], [Kal_Serienmuster], [Kal_Serienmuster_Anzahl], [Kal_Serienmuster_Tage], [Kal_Serienende_Datum], [Kal_Beschreibung], [Kal_aktuell], [Kal_Anlagedatum], [Kal_angelegt_durch], [Kal_Letzte_Änderung], [Kal_geändert_durch]) VALUES (953, N'munus-test-953@example.org', N'Gruppenstunde', 50, N'Jugendraum', DATEADD(DAY, -14, CONVERT(date, GETDATE())), CAST(N'17:00' AS time), DATEADD(DAY, -14, CONVERT(date, GETDATE())), CAST(N'18:30' AS time), DEFAULT, 1, 20, 1, 18, DATEADD(DAY, 56, CONVERT(date, GETDATE())), NULL, 1, CONVERT(date, GETDATE()), 1, CONVERT(date, GETDATE()), 1)
INSERT [dbo].[Kalender] ([Kal_ID], [Kal_UID], [Kal_Titel], [Kal_Typ], [Kal_Ort], [Kal_Beginn_Datum], [Kal_Beginn_Zeit], [Kal_Ende_Datum], [Kal_Ende_Zeit], [Kal_Ganzer_Tag], [Kal_Serie], [Kal_Serienmuster], [Kal_Serienmuster_Anzahl], [Kal_Serienmuster_Tage], [Kal_Serienende_Datum], [Kal_Beschreibung], [Kal_aktuell], [Kal_Anlagedatum], [Kal_angelegt_durch], [Kal_Letzte_Änderung], [Kal_geändert_durch]) VALUES (954, N'munus-test-954@example.org', N'Jahresfest', 60, NULL, DATEADD(DAY, -355, CONVERT(date, GETDATE())), NULL, DATEADD(DAY, -355, CONVERT(date, GETDATE())), NULL, 1, 1, 40, 1, NULL, NULL, NULL, 1, CONVERT(date, GETDATE()), 1, CONVERT(date, GETDATE()), 1)
GO
SET IDENTITY_INSERT [dbo].[Kalender] OFF
GO

-- --- Kalender - Verknüpfungen (4) ---
SET IDENTITY_INSERT [dbo].[KalVerknüpfung] ON
INSERT [dbo].[KalVerknüpfung] ([KalPers_ID], [Pers_ID], [VER_ID], [Kal_ID], [KalVer_inaktuell], [KalVer_Anlagedatum], [KalVer_angelegt_durch], [KalVer_Letzte_Änderung], [KalVer_geändert_durch]) VALUES (951, NULL, 1, 951, 0, CONVERT(date, GETDATE()), 1, CONVERT(date, GETDATE()), 1)
INSERT [dbo].[KalVerknüpfung] ([KalPers_ID], [Pers_ID], [VER_ID], [Kal_ID], [KalVer_inaktuell], [KalVer_Anlagedatum], [KalVer_angelegt_durch], [KalVer_Letzte_Änderung], [KalVer_geändert_durch]) VALUES (952, NULL, 1, 952, 0, CONVERT(date, GETDATE()), 1, CONVERT(date, GETDATE()), 1)
INSERT [dbo].[KalVerknüpfung] ([KalPers_ID], [Pers_ID], [VER_ID], [Kal_ID], [KalVer_inaktuell], [KalVer_Anlagedatum], [KalVer_angelegt_durch], [KalVer_Letzte_Änderung], [KalVer_geändert_durch]) VALUES (953, 4001, NULL, 951, 0, CONVERT(date, GETDATE()), 1, CONVERT(date, GETDATE()), 1)
INSERT [dbo].[KalVerknüpfung] ([KalPers_ID], [Pers_ID], [VER_ID], [Kal_ID], [KalVer_inaktuell], [KalVer_Anlagedatum], [KalVer_angelegt_durch], [KalVer_Letzte_Änderung], [KalVer_geändert_durch]) VALUES (954, 4001, NULL, 953, 0, CONVERT(date, GETDATE()), 1, CONVERT(date, GETDATE()), 1)
GO
SET IDENTITY_INSERT [dbo].[KalVerknüpfung] OFF
GO

-- --- Konten (3) ---
SET IDENTITY_INSERT [dbo].[Konten] ON
INSERT [dbo].[Konten] ([Kto_ID], [Kto_Nr], [Kto_IBAN], [Kto_Bank], [Kto_Bank_Ort], [Kto_BLZ], [Kto_Barkonto], [Kto_Onlinebanking], [Kto_aktuell], [Kto_Zusatz], [Kto_Anlagedatum], [Kto_angelegt_durch], [Kto_Letzte_Änderung], [Kto_geändert_durch], [Kto_Inhaber]) VALUES (701, NULL, NULL, N'Barkasse', NULL, NULL, 1, DEFAULT, 1, N'Barkasse der Geschäftsstelle', CONVERT(date, GETDATE()), 1, CONVERT(date, GETDATE()), 1, N'Musterjugendverband e.V.')
INSERT [dbo].[Konten] ([Kto_ID], [Kto_Nr], [Kto_IBAN], [Kto_Bank], [Kto_Bank_Ort], [Kto_BLZ], [Kto_Barkonto], [Kto_Onlinebanking], [Kto_aktuell], [Kto_Zusatz], [Kto_Anlagedatum], [Kto_angelegt_durch], [Kto_Letzte_Änderung], [Kto_geändert_durch], [Kto_Inhaber]) VALUES (702, N'0532013000', N'DE89370400440532013000', N'Beispielbank', N'Musterstadt', N'37040044', DEFAULT, 1, 1, NULL, CONVERT(date, GETDATE()), 1, CONVERT(date, GETDATE()), 1, N'Musterjugendverband e.V.')
INSERT [dbo].[Konten] ([Kto_ID], [Kto_Nr], [Kto_IBAN], [Kto_Bank], [Kto_Bank_Ort], [Kto_BLZ], [Kto_Barkonto], [Kto_Onlinebanking], [Kto_aktuell], [Kto_Zusatz], [Kto_Anlagedatum], [Kto_angelegt_durch], [Kto_Letzte_Änderung], [Kto_geändert_durch], [Kto_Inhaber]) VALUES (703, N'0000123456', N'DE64370400440000123456', N'Beispielbank', N'Musterstadt', N'37040044', DEFAULT, DEFAULT, 1, NULL, CONVERT(date, GETDATE()), 1, CONVERT(date, GETDATE()), 1, N'Max Muster')
GO
SET IDENTITY_INSERT [dbo].[Konten] OFF
GO

-- --- Konten - Verknüpfungen (4) ---
SET IDENTITY_INSERT [dbo].[PersKto] ON
INSERT [dbo].[PersKto] ([PersKto_ID], [Pers_ID], [VER_ID], [DE_ID], [Kto_ID], [PersKto_Anlagedatum], [PersKto_angelegt_durch], [PersKto_Letzte_Änderung], [PersKto_geändert_durch]) VALUES (701, NULL, 1, NULL, 701, CONVERT(date, GETDATE()), 1, CONVERT(date, GETDATE()), 1)
INSERT [dbo].[PersKto] ([PersKto_ID], [Pers_ID], [VER_ID], [DE_ID], [Kto_ID], [PersKto_Anlagedatum], [PersKto_angelegt_durch], [PersKto_Letzte_Änderung], [PersKto_geändert_durch]) VALUES (702, NULL, 1, NULL, 702, CONVERT(date, GETDATE()), 1, CONVERT(date, GETDATE()), 1)
INSERT [dbo].[PersKto] ([PersKto_ID], [Pers_ID], [VER_ID], [DE_ID], [Kto_ID], [PersKto_Anlagedatum], [PersKto_angelegt_durch], [PersKto_Letzte_Änderung], [PersKto_geändert_durch]) VALUES (703, 4004, NULL, NULL, 703, CONVERT(date, GETDATE()), 1, CONVERT(date, GETDATE()), 1)
INSERT [dbo].[PersKto] ([PersKto_ID], [Pers_ID], [VER_ID], [DE_ID], [Kto_ID], [PersKto_Anlagedatum], [PersKto_angelegt_durch], [PersKto_Letzte_Änderung], [PersKto_geändert_durch]) VALUES (704, NULL, NULL, 1, 702, CONVERT(date, GETDATE()), 1, CONVERT(date, GETDATE()), 1)
GO
SET IDENTITY_INSERT [dbo].[PersKto] OFF
GO

-- --- Umsätze (3) ---
SET IDENTITY_INSERT [dbo].[Umsätze] ON
INSERT [dbo].[Umsätze] ([Ums_ID], [Kto_ID], [Ums_Kontonummer], [Ums_BLZ], [Ums_Betrag], [Ums_Währung], [Ums_Buchungsdatum], [Ums_Auftraggeber], [Ums_Verwendungszweck], [Ums_letzte_Änderung], [Ums_ID_extern]) VALUES (7101, 702, N'0532013000', N'37040044', 290, N'EUR', DATEADD(DAY, -15, CONVERT(date, GETDATE())), N'Max Muster', N'Sommerfreizeit Lena Muster', CONVERT(date, GETDATE()), 7101)
INSERT [dbo].[Umsätze] ([Ums_ID], [Kto_ID], [Ums_Kontonummer], [Ums_BLZ], [Ums_Betrag], [Ums_Währung], [Ums_Buchungsdatum], [Ums_Auftraggeber], [Ums_Verwendungszweck], [Ums_letzte_Änderung], [Ums_ID_extern]) VALUES (7102, 702, N'0532013000', N'37040044', 50, N'EUR', DATEADD(DAY, -8, CONVERT(date, GETDATE())), N'Familie Probe', N'Anzahlung Mia Probe', CONVERT(date, GETDATE()), 7102)
INSERT [dbo].[Umsätze] ([Ums_ID], [Kto_ID], [Ums_Kontonummer], [Ums_BLZ], [Ums_Betrag], [Ums_Währung], [Ums_Buchungsdatum], [Ums_Auftraggeber], [Ums_Verwendungszweck], [Ums_letzte_Änderung], [Ums_ID_extern]) VALUES (7103, 702, N'0532013000', N'37040044', -2400, N'EUR', DATEADD(DAY, -40, CONVERT(date, GETDATE())), N'Zeltplatz Beispielsee', N'Miete Zeltplatz', CONVERT(date, GETDATE()), 7103)
GO
SET IDENTITY_INSERT [dbo].[Umsätze] OFF
GO

-- --- Online-Anmeldung zum Einlesen (1) ---
SET IDENTITY_INSERT [dbo].[XML] ON
INSERT [dbo].[XML] ([ID], [XML_ID], [XML_Freizeit], [XML_FZ_ID], [XML_Status_Person], [XML_Nachname], [XML_Vorname], [XML_Geburtstag], [XML_Geschlecht], [XML_Straße], [XML_Nr_von], [XML_PLZ], [XML_Ort], [XML_Emailadresse], [XML_Tel_Landesvorwahl], [XML_Tel_Vorwahl], [XML_Telefon], [XML_Anmeldedatum], [XML_Anmeldezeit], [XML_Konfession], [XML_Hinweis], [XML_Aufmerksam], [XML_Anlagedatum], [XML_angelegt_durch], [XML_Letzte_Änderung], [XML_geändert_durch]) VALUES (901, 901, 1001, 1001, 100, N'Neu', N'Kim', CAST(N'2012-03-04T00:00:00.000' AS DateTime), 20, N'Gartenweg', 9, N'77777', N'Musterstadt', N'kim.neu@example.org', N'0049', N'0777', N'135790', DATEADD(DAY, -1, CONVERT(date, GETDATE())), N'18:30', 1, N'Testfall für das Import Menü', 80, CONVERT(date, GETDATE()), 1, CONVERT(date, GETDATE()), 1)
GO
SET IDENTITY_INSERT [dbo].[XML] OFF
GO

-- --- Konten (Handbuch) (1) ---
SET IDENTITY_INSERT [dbo].[Konten] ON
INSERT [dbo].[Konten] ([Kto_ID], [Kto_Nr], [Kto_IBAN], [Kto_Bank], [Kto_Bank_Ort], [Kto_BLZ], [Kto_aktuell], [Kto_Anlagedatum], [Kto_angelegt_durch], [Kto_Letzte_Änderung], [Kto_geändert_durch], [Kto_Inhaber]) VALUES (705, N'0000654321', N'DE11370400440000654321', N'Beispielbank', N'Musterstadt', N'37040044', 1, CONVERT(date, GETDATE()), 1, CONVERT(date, GETDATE()), 1, N'Robin Beispiel')
GO
SET IDENTITY_INSERT [dbo].[Konten] OFF
GO

-- --- Konten - Verknüpfungen (Handbuch) (1) ---
SET IDENTITY_INSERT [dbo].[PersKto] ON
INSERT [dbo].[PersKto] ([PersKto_ID], [Pers_ID], [Kto_ID], [PersKto_Anlagedatum], [PersKto_angelegt_durch], [PersKto_Letzte_Änderung], [PersKto_geändert_durch]) VALUES (705, 4001, 705, CONVERT(date, GETDATE()), 1, CONVERT(date, GETDATE()), 1)
GO
SET IDENTITY_INSERT [dbo].[PersKto] OFF
GO

-- --- Beziehungen (Handbuch) (1) ---
SET IDENTITY_INSERT [dbo].[PersPers] ON
INSERT [dbo].[PersPers] ([PersPers_ID], [Pers_ID], [Pers_ID_Bezugsperson], [PersPers_Beziehung], [PersPers_Hinweistext], [PersPers_Anlagedatum], [PersPers_angelegt_durch], [PersPers_Letzte_Änderung], [PersPers_geändert_durch]) VALUES (801, 4001, 4005, 203, N'Beispieldaten für das Handbuch', CONVERT(date, GETDATE()), 1, CONVERT(date, GETDATE()), 1)
GO
SET IDENTITY_INSERT [dbo].[PersPers] OFF
GO

-- --- Qualifikationen (Handbuch) (1) ---
SET IDENTITY_INSERT [dbo].[Qualifikationen] ON
INSERT [dbo].[Qualifikationen] ([QF_ID], [Pers_ID], [VER_ID], [QF_Status], [QF_Art], [QF_beschränkte_Gültigkeit], [QF_gültig_von], [QF_gültig_bis], [QF_Hinweistext], [QF_Anlagedatum], [QF_angelegt_durch], [QF_Letzte_Änderung], [QF_geändert_durch]) VALUES (801, 4001, 1, 1, 1100, 1, DATEADD(DAY, -200, CONVERT(date, GETDATE())), DATEADD(DAY, 900, CONVERT(date, GETDATE())), N'Beispieldaten für das Handbuch', CONVERT(date, GETDATE()), 1, CONVERT(date, GETDATE()), 1)
GO
SET IDENTITY_INSERT [dbo].[Qualifikationen] OFF
GO

-- --- Führungszeugnisse (Handbuch) (1) ---
SET IDENTITY_INSERT [dbo].[Führungszeugnisse] ON
INSERT [dbo].[Führungszeugnisse] ([FÜZ_ID], [Pers_ID], [VER_ID], [FÜZ_Status], [FÜZ_Ausstellungsdatum], [FÜZ_eingesehen_am], [FÜZ_eingesehen_durch], [FÜZ_72a_Abs1_SGB_8], [FÜZ_ohne_Einträge], [FÜZ_Hinweistext], [FÜZ_Anlagedatum], [FÜZ_angelegt_durch], [FÜZ_Letzte_Änderung], [FÜZ_geändert_durch]) VALUES (801, 4001, 1, 1, DATEADD(DAY, -40, CONVERT(date, GETDATE())), DATEADD(DAY, -30, CONVERT(date, GETDATE())), N'Admin Munus', 1, 1, N'Beispieldaten für das Handbuch', CONVERT(date, GETDATE()), 1, CONVERT(date, GETDATE()), 1)
GO
SET IDENTITY_INSERT [dbo].[Führungszeugnisse] OFF
GO

-- --- Freizeitgruppen (Handbuch) (1) ---
SET IDENTITY_INSERT [dbo].[Ressourcen] ON
INSERT [dbo].[Ressourcen] ([Res_ID], [FZ_ID], [Res_Sortierung], [Res_Zielgruppe], [Res_Zugangscode], [Res_Geschlecht_egal], [Res_Kategorie], [Res_Titel], [Res_aktuell], [Res_Anlagedatum], [Res_angelegt_durch], [Res_Letzte_Änderung], [Res_geändert_durch]) VALUES (5021, 1001, 1, 0, N'GRUPPE1', 1, 100, N'Gruppe Adler', 1, CONVERT(date, GETDATE()), 1, CONVERT(date, GETDATE()), 1)
GO
SET IDENTITY_INSERT [dbo].[Ressourcen] OFF
GO

-- --- Jugendring - Mitarbeiter (Handbuch) (1) ---
SET IDENTITY_INSERT [dbo].[PersJUR] ON
INSERT [dbo].[PersJUR] ([PersJUR_ID], [Pers_ID], [JUR_ID], [PersJUR_Hauptamtlich], [PersJUR_Funktion], [PersJUR_VER_Vertreter], [PersJUR_aktuell], [PersJUR_Zusatz], [PersJUR_Anlagedatum], [PersJUR_angelegt_durch], [PersJUR_Letzte_Änderung], [PersJUR_geändert_durch]) VALUES (802, 4003, 801, 1, N'Geschäftsführer', 0, 1, N'Beispieldaten für das Handbuch', CONVERT(date, GETDATE()), 1, CONVERT(date, GETDATE()), 1)
GO
SET IDENTITY_INSERT [dbo].[PersJUR] OFF
GO

-- --- Jugendring - Adresse (Handbuch) (1) ---
SET IDENTITY_INSERT [dbo].[Adressen] ON
INSERT [dbo].[Adressen] ([Adr_ID], [Adr_Straße], [Adr_Nr_von], [Adr_PLZ], [Adr_Ort], [Adr_Land], [Adr_aktuell], [Adr_Bundesland_Schlüssel], [Adr_Bundesland_Klartext], [Adr_Kreis_Schlüssel], [Adr_Kreis_Klartext], [Adr_Gemeinde_Schlüssel], [Adr_Gemeinde_Klartext], [Adr_Quelle], [Adr_Anlagedatum], [Adr_angelegt_durch], [Adr_Letzte_Änderung], [Adr_geändert_durch]) VALUES (6801, N'Jugendweg', 1, N'77777', N'Musterstadt', N'Deutschland', 1, N'08', N'Baden-Württemberg', N'08999', N'Musterkreis', N'08999001', N'Musterstadt', N'Beispieldaten', CONVERT(date, GETDATE()), 1, CONVERT(date, GETDATE()), 1)
GO
SET IDENTITY_INSERT [dbo].[Adressen] OFF
GO

-- --- Jugendring - Adresse verknüpfen (Handbuch) (1) ---
SET IDENTITY_INSERT [dbo].[PersAdr] ON
INSERT [dbo].[PersAdr] ([PersAdr_ID], [JUR_ID], [Adr_ID], [PersAdr_Quelle], [PersAdr_Hinweistext], [PersAdr_Anlagedatum], [PersAdr_angelegt_durch], [PersAdr_Letzte_Änderung], [PersAdr_geändert_durch]) VALUES (801, 801, 6801, N'Beispieldaten', N'Beispieldaten für das Handbuch', CONVERT(date, GETDATE()), 1, CONVERT(date, GETDATE()), 1)
GO
SET IDENTITY_INSERT [dbo].[PersAdr] OFF
GO

-- --- Jugendring - Rufnummer (Handbuch) (1) ---
SET IDENTITY_INSERT [dbo].[Rufnummern] ON
INSERT [dbo].[Rufnummern] ([Tel_ID], [Tel_Landesvorwahl], [Tel_Vorwahl], [Tel_Rufnummer], [Tel_Dienstlich], [Tel_Aktuell], [Tel_Anlagedatum], [Tel_angelegt_durch], [Tel_Letzte_Änderung], [Tel_geändert_durch]) VALUES (801, N'0049', N'0777', N'123450', 1, 1, CONVERT(date, GETDATE()), 1, CONVERT(date, GETDATE()), 1)
GO
SET IDENTITY_INSERT [dbo].[Rufnummern] OFF
GO

-- --- Jugendring - Rufnummer verknüpfen (Handbuch) (1) ---
SET IDENTITY_INSERT [dbo].[PersTel] ON
INSERT [dbo].[PersTel] ([PersTel_ID], [JUR_ID], [Tel_ID], [PersTel_Quelle], [PersTel_Hinweistext], [PersTel_Anlagedatum], [PersTel_angelegt_durch], [PersTel_Letzte_Änderung], [PersTel_geändert_durch]) VALUES (801, 801, 801, N'Beispieldaten', N'Beispieldaten für das Handbuch', CONVERT(date, GETDATE()), 1, CONVERT(date, GETDATE()), 1)
GO
SET IDENTITY_INSERT [dbo].[PersTel] OFF
GO

-- --- Jugendring - E-Mail-Adresse (Handbuch) (1) ---
SET IDENTITY_INSERT [dbo].[Emailadressen] ON
INSERT [dbo].[Emailadressen] ([Email_ID], [Email_Adresse], [Email_Dienstlich], [Email_Aktuell], [Email_Anlagedatum], [Email_angelegt_durch], [Email_Letzte_Änderung], [Email_geändert_durch]) VALUES (801, N'kreisjugendring@example.org', 1, 1, CONVERT(date, GETDATE()), 1, CONVERT(date, GETDATE()), 1)
GO
SET IDENTITY_INSERT [dbo].[Emailadressen] OFF
GO

-- --- Jugendring - E-Mail verknüpfen (Handbuch) (1) ---
SET IDENTITY_INSERT [dbo].[PersEmail] ON
INSERT [dbo].[PersEmail] ([PersEmail_ID], [JUR_ID], [Email_ID], [PersEmail_Quelle], [PersEmail_Hinweistext], [PersEmail_Anlagedatum], [PersEmail_angelegt_durch], [PersEmail_Letzte_Änderung], [PersEmail_geändert_durch]) VALUES (801, 801, 801, N'Beispieldaten', N'Beispieldaten für das Handbuch', CONVERT(date, GETDATE()), 1, CONVERT(date, GETDATE()), 1)
GO
SET IDENTITY_INSERT [dbo].[PersEmail] OFF
GO

-- --- Freizeit - weitere Veranstalter (Handbuch) (1) ---
SET IDENTITY_INSERT [dbo].[FZVER] ON
INSERT [dbo].[FZVER] ([FZVER_ID], [FZ_ID], [VER_ID], [FZVER_Anlagedatum], [FZVER_angelegt_durch]) VALUES (801, 1001, 2, CONVERT(date, GETDATE()), 1)
GO
SET IDENTITY_INSERT [dbo].[FZVER] OFF
GO

-- --- Freizeit - Konto (Handbuch) (1) ---
SET IDENTITY_INSERT [dbo].[Konten] ON
INSERT [dbo].[Konten] ([Kto_ID], [Kto_Nr], [Kto_IBAN], [Kto_Bank], [Kto_Bank_Ort], [Kto_BLZ], [Kto_aktuell], [Kto_Zusatz], [Kto_Anlagedatum], [Kto_angelegt_durch], [Kto_Letzte_Änderung], [Kto_geändert_durch], [Kto_Inhaber]) VALUES (706, N'0000777001', N'DE07370400440000777001', N'Beispielbank', N'Musterstadt', N'37040044', 1, N'Beispieldaten für das Handbuch', CONVERT(date, GETDATE()), 1, CONVERT(date, GETDATE()), 1, N'Sommerfreizeit am See')
GO
SET IDENTITY_INSERT [dbo].[Konten] OFF
GO

-- --- Freizeit - Konto verknüpfen (Handbuch) (1) ---
SET IDENTITY_INSERT [dbo].[PersKto] ON
INSERT [dbo].[PersKto] ([PersKto_ID], [FZ_ID], [Kto_ID], [PersKto_Anlagedatum], [PersKto_angelegt_durch], [PersKto_Letzte_Änderung], [PersKto_geändert_durch]) VALUES (706, 1001, 706, CONVERT(date, GETDATE()), 1, CONVERT(date, GETDATE()), 1)
GO
SET IDENTITY_INSERT [dbo].[PersKto] OFF
GO

-- --- Freizeit - Dokumente (Handbuch) (3) ---
SET IDENTITY_INSERT [dbo].[Dokumentenspeicher] ON
INSERT [dbo].[Dokumentenspeicher] ([DS_ID], [FZ_ID], [FZ_Versand], [DS_Verwendungszweck], [DS_Dokument], [DS_Dateiname], [DS_Dateiendung], [DS_Anlagedatum], [DS_angelegt_durch], [DS_Letzte_Änderung], [DS_geändert_durch]) VALUES (801, 1001, 1, 200, 0x426569737069656C646F6B756D656E74205061636B6C6973746520536F6D6D6572667265697A656974, N'Packliste Sommerfreizeit', N'pdf', CONVERT(date, GETDATE()), 1, CONVERT(date, GETDATE()), 1)
INSERT [dbo].[Dokumentenspeicher] ([DS_ID], [FZ_ID], [FZ_Versand], [DS_Verwendungszweck], [DS_Dokument], [DS_Dateiname], [DS_Dateiendung], [DS_Anlagedatum], [DS_angelegt_durch], [DS_Letzte_Änderung], [DS_geändert_durch]) VALUES (802, 1001, 1, 200, 0x426569737069656C646F6B756D656E74205465696C6E65686D657273636872656962656E, N'Teilnehmerschreiben', N'pdf', CONVERT(date, GETDATE()), 1, CONVERT(date, GETDATE()), 1)
INSERT [dbo].[Dokumentenspeicher] ([DS_ID], [FZ_ID], [FZ_Versand], [DS_Verwendungszweck], [DS_Dokument], [DS_Dateiname], [DS_Dateiendung], [DS_Anlagedatum], [DS_angelegt_durch], [DS_Letzte_Änderung], [DS_geändert_durch]) VALUES (803, 1001, 0, 100, 0x426569737069656C646F6B756D656E7420546974656C62696C6420536F6D6D6572667265697A656974, N'Titelbild Sommerfreizeit', N'jpg', CONVERT(date, GETDATE()), 1, CONVERT(date, GETDATE()), 1)
GO
SET IDENTITY_INSERT [dbo].[Dokumentenspeicher] OFF
GO

-- --- Gemeinde/Organisation - Adressen (Handbuch) (2) ---
SET IDENTITY_INSERT [dbo].[Adressen] ON
INSERT [dbo].[Adressen] ([Adr_ID], [Adr_Straße], [Adr_Nr_von], [Adr_PLZ], [Adr_Ort], [Adr_Land], [Adr_aktuell], [Adr_Bundesland_Schlüssel], [Adr_Bundesland_Klartext], [Adr_Kreis_Schlüssel], [Adr_Kreis_Klartext], [Adr_Gemeinde_Schlüssel], [Adr_Gemeinde_Klartext], [Adr_Quelle], [Adr_Anlagedatum], [Adr_angelegt_durch], [Adr_Letzte_Änderung], [Adr_geändert_durch]) VALUES (6802, N'Kirchplatz', 2, N'77777', N'Musterstadt', N'Deutschland', 1, N'08', N'Baden-Württemberg', N'08999', N'Musterkreis', N'08999001', N'Musterstadt', N'Beispieldaten', CONVERT(date, GETDATE()), 1, CONVERT(date, GETDATE()), 1)
INSERT [dbo].[Adressen] ([Adr_ID], [Adr_Straße], [Adr_Nr_von], [Adr_PLZ], [Adr_Ort], [Adr_Land], [Adr_aktuell], [Adr_Bundesland_Schlüssel], [Adr_Bundesland_Klartext], [Adr_Kreis_Schlüssel], [Adr_Kreis_Klartext], [Adr_Gemeinde_Schlüssel], [Adr_Gemeinde_Klartext], [Adr_Quelle], [Adr_Anlagedatum], [Adr_angelegt_durch], [Adr_Letzte_Änderung], [Adr_geändert_durch]) VALUES (6803, N'Stiftungsweg', 3, N'77777', N'Musterstadt', N'Deutschland', 1, N'08', N'Baden-Württemberg', N'08999', N'Musterkreis', N'08999001', N'Musterstadt', N'Beispieldaten', CONVERT(date, GETDATE()), 1, CONVERT(date, GETDATE()), 1)
GO
SET IDENTITY_INSERT [dbo].[Adressen] OFF
GO

-- --- Gemeinde/Organisation - Adressen verknüpfen (Handbuch) (2) ---
SET IDENTITY_INSERT [dbo].[PersAdr] ON
INSERT [dbo].[PersAdr] ([PersAdr_ID], [Gmd_ID], [Org_ID], [Adr_ID], [PersAdr_Quelle], [PersAdr_Hinweistext], [PersAdr_Anlagedatum], [PersAdr_angelegt_durch], [PersAdr_Letzte_Änderung], [PersAdr_geändert_durch]) VALUES (802, 5001, NULL, 6802, N'Beispieldaten', N'Beispieldaten für das Handbuch', CONVERT(date, GETDATE()), 1, CONVERT(date, GETDATE()), 1)
INSERT [dbo].[PersAdr] ([PersAdr_ID], [Gmd_ID], [Org_ID], [Adr_ID], [PersAdr_Quelle], [PersAdr_Hinweistext], [PersAdr_Anlagedatum], [PersAdr_angelegt_durch], [PersAdr_Letzte_Änderung], [PersAdr_geändert_durch]) VALUES (803, NULL, 901, 6803, N'Beispieldaten', N'Beispieldaten für das Handbuch', CONVERT(date, GETDATE()), 1, CONVERT(date, GETDATE()), 1)
GO
SET IDENTITY_INSERT [dbo].[PersAdr] OFF
GO

-- --- Gemeinde/Organisation/Verband - Rufnummern (Handbuch) (3) ---
SET IDENTITY_INSERT [dbo].[Rufnummern] ON
INSERT [dbo].[Rufnummern] ([Tel_ID], [Tel_Landesvorwahl], [Tel_Vorwahl], [Tel_Rufnummer], [Tel_Dienstlich], [Tel_Aktuell], [Tel_Anlagedatum], [Tel_angelegt_durch], [Tel_Letzte_Änderung], [Tel_geändert_durch]) VALUES (802, N'0049', N'0777', N'234560', 1, 1, CONVERT(date, GETDATE()), 1, CONVERT(date, GETDATE()), 1)
INSERT [dbo].[Rufnummern] ([Tel_ID], [Tel_Landesvorwahl], [Tel_Vorwahl], [Tel_Rufnummer], [Tel_Dienstlich], [Tel_Aktuell], [Tel_Anlagedatum], [Tel_angelegt_durch], [Tel_Letzte_Änderung], [Tel_geändert_durch]) VALUES (803, N'0049', N'0777', N'345670', 1, 1, CONVERT(date, GETDATE()), 1, CONVERT(date, GETDATE()), 1)
INSERT [dbo].[Rufnummern] ([Tel_ID], [Tel_Landesvorwahl], [Tel_Vorwahl], [Tel_Rufnummer], [Tel_Dienstlich], [Tel_Aktuell], [Tel_Anlagedatum], [Tel_angelegt_durch], [Tel_Letzte_Änderung], [Tel_geändert_durch]) VALUES (804, N'0049', N'0777', N'456780', 1, 1, CONVERT(date, GETDATE()), 1, CONVERT(date, GETDATE()), 1)
GO
SET IDENTITY_INSERT [dbo].[Rufnummern] OFF
GO

-- --- Gemeinde/Organisation/Verband - Rufnummern verknüpfen (Handbuch) (3) ---
SET IDENTITY_INSERT [dbo].[PersTel] ON
INSERT [dbo].[PersTel] ([PersTel_ID], [Gmd_ID], [VER_ID], [Org_ID], [Tel_ID], [PersTel_Quelle], [PersTel_Hinweistext], [PersTel_Anlagedatum], [PersTel_angelegt_durch], [PersTel_Letzte_Änderung], [PersTel_geändert_durch]) VALUES (802, 5001, NULL, NULL, 802, N'Beispieldaten', N'Beispieldaten für das Handbuch', CONVERT(date, GETDATE()), 1, CONVERT(date, GETDATE()), 1)
INSERT [dbo].[PersTel] ([PersTel_ID], [Gmd_ID], [VER_ID], [Org_ID], [Tel_ID], [PersTel_Quelle], [PersTel_Hinweistext], [PersTel_Anlagedatum], [PersTel_angelegt_durch], [PersTel_Letzte_Änderung], [PersTel_geändert_durch]) VALUES (803, NULL, NULL, 901, 803, N'Beispieldaten', N'Beispieldaten für das Handbuch', CONVERT(date, GETDATE()), 1, CONVERT(date, GETDATE()), 1)
INSERT [dbo].[PersTel] ([PersTel_ID], [Gmd_ID], [VER_ID], [Org_ID], [Tel_ID], [PersTel_Quelle], [PersTel_Hinweistext], [PersTel_Anlagedatum], [PersTel_angelegt_durch], [PersTel_Letzte_Änderung], [PersTel_geändert_durch]) VALUES (804, NULL, 1, NULL, 804, N'Beispieldaten', N'Beispieldaten für das Handbuch', CONVERT(date, GETDATE()), 1, CONVERT(date, GETDATE()), 1)
GO
SET IDENTITY_INSERT [dbo].[PersTel] OFF
GO

-- --- Gemeinde/Organisation/Verband - E-Mail-Adressen (Handbuch) (3) ---
SET IDENTITY_INSERT [dbo].[Emailadressen] ON
INSERT [dbo].[Emailadressen] ([Email_ID], [Email_Adresse], [Email_Dienstlich], [Email_Aktuell], [Email_Anlagedatum], [Email_angelegt_durch], [Email_Letzte_Änderung], [Email_geändert_durch]) VALUES (802, N'gemeinde.muster@example.org', 1, 1, CONVERT(date, GETDATE()), 1, CONVERT(date, GETDATE()), 1)
INSERT [dbo].[Emailadressen] ([Email_ID], [Email_Adresse], [Email_Dienstlich], [Email_Aktuell], [Email_Anlagedatum], [Email_angelegt_durch], [Email_Letzte_Änderung], [Email_geändert_durch]) VALUES (803, N'stiftung@example.org', 1, 1, CONVERT(date, GETDATE()), 1, CONVERT(date, GETDATE()), 1)
INSERT [dbo].[Emailadressen] ([Email_ID], [Email_Adresse], [Email_Dienstlich], [Email_Aktuell], [Email_Anlagedatum], [Email_angelegt_durch], [Email_Letzte_Änderung], [Email_geändert_durch]) VALUES (804, N'verband@example.org', 1, 1, CONVERT(date, GETDATE()), 1, CONVERT(date, GETDATE()), 1)
GO
SET IDENTITY_INSERT [dbo].[Emailadressen] OFF
GO

-- --- Gemeinde/Organisation/Verband - E-Mail verknüpfen (Handbuch) (3) ---
SET IDENTITY_INSERT [dbo].[PersEmail] ON
INSERT [dbo].[PersEmail] ([PersEmail_ID], [Gmd_ID], [VER_ID], [Org_ID], [Email_ID], [PersEmail_Quelle], [PersEmail_Hinweistext], [PersEmail_Anlagedatum], [PersEmail_angelegt_durch], [PersEmail_Letzte_Änderung], [PersEmail_geändert_durch]) VALUES (802, 5001, NULL, NULL, 802, N'Beispieldaten', N'Beispieldaten für das Handbuch', CONVERT(date, GETDATE()), 1, CONVERT(date, GETDATE()), 1)
INSERT [dbo].[PersEmail] ([PersEmail_ID], [Gmd_ID], [VER_ID], [Org_ID], [Email_ID], [PersEmail_Quelle], [PersEmail_Hinweistext], [PersEmail_Anlagedatum], [PersEmail_angelegt_durch], [PersEmail_Letzte_Änderung], [PersEmail_geändert_durch]) VALUES (803, NULL, NULL, 901, 803, N'Beispieldaten', N'Beispieldaten für das Handbuch', CONVERT(date, GETDATE()), 1, CONVERT(date, GETDATE()), 1)
INSERT [dbo].[PersEmail] ([PersEmail_ID], [Gmd_ID], [VER_ID], [Org_ID], [Email_ID], [PersEmail_Quelle], [PersEmail_Hinweistext], [PersEmail_Anlagedatum], [PersEmail_angelegt_durch], [PersEmail_Letzte_Änderung], [PersEmail_geändert_durch]) VALUES (804, NULL, 1, NULL, 804, N'Beispieldaten', N'Beispieldaten für das Handbuch', CONVERT(date, GETDATE()), 1, CONVERT(date, GETDATE()), 1)
GO
SET IDENTITY_INSERT [dbo].[PersEmail] OFF
GO

-- --- Gemeinde/Organisation - Konten (Handbuch) (2) ---
SET IDENTITY_INSERT [dbo].[Konten] ON
INSERT [dbo].[Konten] ([Kto_ID], [Kto_Nr], [Kto_IBAN], [Kto_Bank], [Kto_Bank_Ort], [Kto_BLZ], [Kto_aktuell], [Kto_Zusatz], [Kto_Anlagedatum], [Kto_angelegt_durch], [Kto_Letzte_Änderung], [Kto_geändert_durch], [Kto_Inhaber]) VALUES (707, N'0000777002', N'DE77370400440000777002', N'Beispielbank', N'Musterstadt', N'37040044', 1, N'Beispieldaten für das Handbuch', CONVERT(date, GETDATE()), 1, CONVERT(date, GETDATE()), 1, N'Beispielgemeinde')
INSERT [dbo].[Konten] ([Kto_ID], [Kto_Nr], [Kto_IBAN], [Kto_Bank], [Kto_Bank_Ort], [Kto_BLZ], [Kto_aktuell], [Kto_Zusatz], [Kto_Anlagedatum], [Kto_angelegt_durch], [Kto_Letzte_Änderung], [Kto_geändert_durch], [Kto_Inhaber]) VALUES (708, N'0000777003', N'DE50370400440000777003', N'Beispielbank', N'Musterstadt', N'37040044', 1, N'Beispieldaten für das Handbuch', CONVERT(date, GETDATE()), 1, CONVERT(date, GETDATE()), 1, N'Musterstiftung')
GO
SET IDENTITY_INSERT [dbo].[Konten] OFF
GO

-- --- Gemeinde/Organisation - Konten verknüpfen (Handbuch) (2) ---
SET IDENTITY_INSERT [dbo].[PersKto] ON
INSERT [dbo].[PersKto] ([PersKto_ID], [Gmd_ID], [Org_ID], [Kto_ID], [PersKto_Anlagedatum], [PersKto_angelegt_durch], [PersKto_Letzte_Änderung], [PersKto_geändert_durch]) VALUES (707, 5001, NULL, 707, CONVERT(date, GETDATE()), 1, CONVERT(date, GETDATE()), 1)
INSERT [dbo].[PersKto] ([PersKto_ID], [Gmd_ID], [Org_ID], [Kto_ID], [PersKto_Anlagedatum], [PersKto_angelegt_durch], [PersKto_Letzte_Änderung], [PersKto_geändert_durch]) VALUES (708, NULL, 901, 708, CONVERT(date, GETDATE()), 1, CONVERT(date, GETDATE()), 1)
GO
SET IDENTITY_INSERT [dbo].[PersKto] OFF
GO

-- --- Gemeinde/Organisation - Spenden (Handbuch) (2) ---
SET IDENTITY_INSERT [dbo].[Buchungen] ON
INSERT [dbo].[Buchungen] ([BU_ID], [BUA_ID], [Gmd_ID], [Org_ID], [BU_Datum], [BU_Betrag], [BU_Text], [BU_Anlagedatum], [BU_angelegt_durch], [BU_Letzte_Änderung], [BU_geändert_durch]) VALUES (8002, 21, 5001, NULL, DATEADD(DAY, -30, CONVERT(date, GETDATE())), 200, N'Spende Beispielgemeinde', CONVERT(date, GETDATE()), 1, CONVERT(date, GETDATE()), 1)
INSERT [dbo].[Buchungen] ([BU_ID], [BUA_ID], [Gmd_ID], [Org_ID], [BU_Datum], [BU_Betrag], [BU_Text], [BU_Anlagedatum], [BU_angelegt_durch], [BU_Letzte_Änderung], [BU_geändert_durch]) VALUES (8003, 21, NULL, 901, DATEADD(DAY, -30, CONVERT(date, GETDATE())), 300, N'Spende Musterstiftung', CONVERT(date, GETDATE()), 1, CONVERT(date, GETDATE()), 1)
GO
SET IDENTITY_INSERT [dbo].[Buchungen] OFF
GO

-- --- Person - Jugendring (Handbuch) (1) ---
SET IDENTITY_INSERT [dbo].[PersJUR] ON
INSERT [dbo].[PersJUR] ([PersJUR_ID], [Pers_ID], [JUR_ID], [PersJUR_Hauptamtlich], [PersJUR_Funktion], [PersJUR_VER_Vertreter], [PersJUR_aktuell], [PersJUR_Vertreter_seit], [PersJUR_Zusatz], [PersJUR_Anlagedatum], [PersJUR_angelegt_durch], [PersJUR_Letzte_Änderung], [PersJUR_geändert_durch]) VALUES (803, 4001, 802, 0, N'Delegierter', 1, 1, DATEADD(DAY, -400, CONVERT(date, GETDATE())), N'Beispieldaten für das Handbuch', CONVERT(date, GETDATE()), 1, CONVERT(date, GETDATE()), 1)
GO
SET IDENTITY_INSERT [dbo].[PersJUR] OFF
GO

-- --- Person - Spende (Handbuch) (1) ---
SET IDENTITY_INSERT [dbo].[Buchungen] ON
INSERT [dbo].[Buchungen] ([BU_ID], [BUA_ID], [Pers_ID], [BU_Datum], [BU_Betrag], [BU_Text], [BU_Anlagedatum], [BU_angelegt_durch], [BU_Letzte_Änderung], [BU_geändert_durch]) VALUES (8010, 21, 4001, DATEADD(DAY, -20, CONVERT(date, GETDATE())), 50, N'Spende Robin Beispiel', CONVERT(date, GETDATE()), 1, CONVERT(date, GETDATE()), 1)
GO
SET IDENTITY_INSERT [dbo].[Buchungen] OFF
GO

