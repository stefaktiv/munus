/*****************************************************************************
 * Munus - Testdaten Stufe 2 nachtragen (bestehende Datenbank)
 *
 * Gleiche Daten wie im zweiten Teil von munus_testdaten.sql: weitere Freizeiten,
 * Anmeldungen für alle Formbriefe, Jugendringe, Organisationen, Kalender, Konten
 * mit Umsätzen, eine Online-Anmeldung zum Einlesen. Erfundene Werte, Mailadressen
 * auf example.org. Jede Zeile wird nur eingefügt, wenn ihre ID noch fehlt.
 * Kann mehrfach ausgeführt werden.
 *****************************************************************************/
GO

USE [Munus]
GO
SET NOCOUNT ON
GO

-- --- Personen (Stufe 2) (1) ---
SET IDENTITY_INSERT [dbo].[Personen] ON
IF NOT EXISTS (SELECT 1 FROM [dbo].[Personen] WHERE [Pers_ID] = 4011) INSERT [dbo].[Personen] ([Pers_ID], [Pers_Nachname], [Pers_Vorname], [Pers_Geburtsdatum], [Pers_Geburtsland], [Pers_Geschlecht], [Pers_Religion], [Pers_Anlagedatum], [Pers_angelegt_durch], [Pers_Letzte_Änderung], [Pers_geändert_durch], [Pers_Status]) VALUES (4011, N'Muster', N'Noah', CAST(N'2010-05-05T00:00:00.000' AS DateTime), 0, 10, 1, CONVERT(date, GETDATE()), 1, CONVERT(date, GETDATE()), 1, 1)
GO
SET IDENTITY_INSERT [dbo].[Personen] OFF
GO

-- --- Personen - Adressen (Stufe 2) (1) ---
SET IDENTITY_INSERT [dbo].[PersAdr] ON
IF NOT EXISTS (SELECT 1 FROM [dbo].[PersAdr] WHERE [PersAdr_ID] = 1011) INSERT [dbo].[PersAdr] ([PersAdr_ID], [Pers_ID], [Adr_ID], [PersAdr_Quelle], [PersAdr_Anlagedatum], [PersAdr_angelegt_durch], [PersAdr_Letzte_Änderung], [PersAdr_geändert_durch]) VALUES (1011, 4011, 6002, N'Beispieldaten', CONVERT(date, GETDATE()), 1, CONVERT(date, GETDATE()), 1)
GO
SET IDENTITY_INSERT [dbo].[PersAdr] OFF
GO

-- --- E-Mail-Adressen (Stufe 2) (3) ---
SET IDENTITY_INSERT [dbo].[Emailadressen] ON
IF NOT EXISTS (SELECT 1 FROM [dbo].[Emailadressen] WHERE [Email_ID] = 9101) INSERT [dbo].[Emailadressen] ([Email_ID], [Email_Adresse], [Email_Privat], [Email_Aktuell], [Email_Anlagedatum], [Email_angelegt_durch], [Email_Letzte_Änderung], [Email_geändert_durch]) VALUES (9101, N'lena.muster@example.org', 1, 1, CONVERT(date, GETDATE()), 1, CONVERT(date, GETDATE()), 1)
IF NOT EXISTS (SELECT 1 FROM [dbo].[Emailadressen] WHERE [Email_ID] = 9102) INSERT [dbo].[Emailadressen] ([Email_ID], [Email_Adresse], [Email_Privat], [Email_Aktuell], [Email_Anlagedatum], [Email_angelegt_durch], [Email_Letzte_Änderung], [Email_geändert_durch]) VALUES (9102, N'paul.muster@example.org', 1, 1, CONVERT(date, GETDATE()), 1, CONVERT(date, GETDATE()), 1)
IF NOT EXISTS (SELECT 1 FROM [dbo].[Emailadressen] WHERE [Email_ID] = 9103) INSERT [dbo].[Emailadressen] ([Email_ID], [Email_Adresse], [Email_Privat], [Email_Aktuell], [Email_Anlagedatum], [Email_angelegt_durch], [Email_Letzte_Änderung], [Email_geändert_durch]) VALUES (9103, N'noah.muster@example.org', 1, 1, CONVERT(date, GETDATE()), 1, CONVERT(date, GETDATE()), 1)
GO
SET IDENTITY_INSERT [dbo].[Emailadressen] OFF
GO

-- --- Personen - E-Mail-Adressen (Stufe 2) (3) ---
SET IDENTITY_INSERT [dbo].[PersEmail] ON
IF NOT EXISTS (SELECT 1 FROM [dbo].[PersEmail] WHERE [PersEmail_ID] = 9101) INSERT [dbo].[PersEmail] ([PersEmail_ID], [Pers_ID], [Email_ID], [PersEmail_Quelle], [PersEmail_Anlagedatum], [PersEmail_angelegt_durch], [PersEmail_Letzte_Änderung], [PersEmail_geändert_durch]) VALUES (9101, 4005, 9101, N'Beispieldaten', CONVERT(date, GETDATE()), 1, CONVERT(date, GETDATE()), 1)
IF NOT EXISTS (SELECT 1 FROM [dbo].[PersEmail] WHERE [PersEmail_ID] = 9102) INSERT [dbo].[PersEmail] ([PersEmail_ID], [Pers_ID], [Email_ID], [PersEmail_Quelle], [PersEmail_Anlagedatum], [PersEmail_angelegt_durch], [PersEmail_Letzte_Änderung], [PersEmail_geändert_durch]) VALUES (9102, 4006, 9102, N'Beispieldaten', CONVERT(date, GETDATE()), 1, CONVERT(date, GETDATE()), 1)
IF NOT EXISTS (SELECT 1 FROM [dbo].[PersEmail] WHERE [PersEmail_ID] = 9103) INSERT [dbo].[PersEmail] ([PersEmail_ID], [Pers_ID], [Email_ID], [PersEmail_Quelle], [PersEmail_Anlagedatum], [PersEmail_angelegt_durch], [PersEmail_Letzte_Änderung], [PersEmail_geändert_durch]) VALUES (9103, 4011, 9103, N'Beispieldaten', CONVERT(date, GETDATE()), 1, CONVERT(date, GETDATE()), 1)
GO
SET IDENTITY_INSERT [dbo].[PersEmail] OFF
GO

-- --- Adressen (Stufe 2) (1) ---
SET IDENTITY_INSERT [dbo].[Adressen] ON
IF NOT EXISTS (SELECT 1 FROM [dbo].[Adressen] WHERE [Adr_ID] = 6007) INSERT [dbo].[Adressen] ([Adr_ID], [Adr_Straße], [Adr_Nr_von], [Adr_Buchstabe], [Adr_PLZ], [Adr_Ort], [Adr_Land], [Adr_aktuell], [Adr_Bundesland_Schlüssel], [Adr_Bundesland_Klartext], [Adr_Kreis_Schlüssel], [Adr_Kreis_Klartext], [Adr_Gemeinde_Schlüssel], [Adr_Gemeinde_Klartext], [Adr_Quelle], [Adr_Anlagedatum], [Adr_angelegt_durch], [Adr_Letzte_Änderung], [Adr_geändert_durch]) VALUES (6007, N'Musterstraße', 7, N'a', N'77777', N'Musterstadt', N'Deutschland', 1, N'08', N'Baden-Württemberg', N'08999', N'Musterkreis', N'08999001', N'Musterstadt', N'Beispieldaten', CONVERT(date, GETDATE()), 1, CONVERT(date, GETDATE()), 1)
GO
SET IDENTITY_INSERT [dbo].[Adressen] OFF
GO

-- --- Datenbankeinstellungen - Adresse (Stufe 2) (1) ---
SET IDENTITY_INSERT [dbo].[PersAdr] ON
IF NOT EXISTS (SELECT 1 FROM [dbo].[PersAdr] WHERE [PersAdr_ID] = 1012) INSERT [dbo].[PersAdr] ([PersAdr_ID], [DE_ID], [Adr_ID], [PersAdr_Quelle], [PersAdr_Anlagedatum], [PersAdr_angelegt_durch], [PersAdr_Letzte_Änderung], [PersAdr_geändert_durch]) VALUES (1012, 1, 6007, N'Beispieldaten', CONVERT(date, GETDATE()), 1, CONVERT(date, GETDATE()), 1)
GO
SET IDENTITY_INSERT [dbo].[PersAdr] OFF
GO

-- --- Freizeiten (Stufe 2) (3) ---
SET IDENTITY_INSERT [dbo].[Freizeiten] ON
IF NOT EXISTS (SELECT 1 FROM [dbo].[Freizeiten] WHERE [FZ_ID] = 1004) INSERT [dbo].[Freizeiten] ([FZ_ID], [VER_ID], [BUK_ID_Einnahmen], [BUK_ID_Ausgaben], [FZ_Art], [FZ_Ort], [FZ_Land], [FZ_Alter_min], [FZ_Alter_max], [FZ_Beginn], [FZ_Ende], [FZ_Preis], [FZ_Anzahlung], [FZ_Mitarbeiterpreis], [FZ_TN_max], [FZ_TN_Geschlecht_egal], [FZ_Titel], [FZ_Titel_Geschlecht], [FZ_Leitung], [FZ_Beschreibung], [FZ_Bestätigungsart], [FZ_online], [FZ_online_am], [FZ_online_durch], [FZ_online_Mail_VER], [FZ_online_Mail_TN], [FZ_online_Einzelanmeldung], [FZ_Status], [FZ_Logo], [FZ_Anmeldeschluss], [FZ_Profil], [FZ_Anlagedatum], [FZ_angelegt_durch], [FZ_Letzte_Änderung], [FZ_geändert_durch]) VALUES (1004, 1, 3, 13, 1000, N'Beispieldorf', N'Deutschland', 8, 17, DATEADD(DAY, 40, CONVERT(date, GETDATE())), DATEADD(DAY, 45, CONVERT(date, GETDATE())), 190, 50, 90, 30, 1, N'Herbstfreizeit', N'die', N'Sara Vorlage', N'Fünf Tage im Freizeitheim mit Werkstätten und Ausflügen.', 203, 1, CONVERT(date, GETDATE()), 1, 1, 1, 1, 1, 2, DATEADD(DAY, 20, CONVERT(date, GETDATE())), 20, CONVERT(date, GETDATE()), 1, CONVERT(date, GETDATE()), 1)
IF NOT EXISTS (SELECT 1 FROM [dbo].[Freizeiten] WHERE [FZ_ID] = 1005) INSERT [dbo].[Freizeiten] ([FZ_ID], [VER_ID], [BUK_ID_Einnahmen], [BUK_ID_Ausgaben], [FZ_Art], [FZ_Ort], [FZ_Land], [FZ_Alter_min], [FZ_Alter_max], [FZ_Beginn], [FZ_Ende], [FZ_Preis], [FZ_Anzahlung], [FZ_Mitarbeiterpreis], [FZ_TN_max], [FZ_TN_Geschlecht_egal], [FZ_Titel], [FZ_Titel_Geschlecht], [FZ_Leitung], [FZ_Beschreibung], [FZ_Bestätigungsart], [FZ_online], [FZ_online_am], [FZ_online_durch], [FZ_online_Mail_VER], [FZ_online_Mail_TN], [FZ_online_Einzelanmeldung], [FZ_Status], [FZ_Logo], [FZ_Anmeldeschluss], [FZ_Profil], [FZ_Anlagedatum], [FZ_angelegt_durch], [FZ_Letzte_Änderung], [FZ_geändert_durch]) VALUES (1005, 1, 3, 13, 1000, N'Testingen', N'Deutschland', 8, 17, DATEADD(DAY, 10, CONVERT(date, GETDATE())), DATEADD(DAY, 12, CONVERT(date, GETDATE())), 120, 30, 60, 25, 1, N'Wochenendfreizeit', N'die', N'Alex Beispiel', N'Ein Wochenende im Zeltlager.', 203, 1, CONVERT(date, GETDATE()), 1, 1, 1, 1, 1, 2, DATEADD(DAY, 3, CONVERT(date, GETDATE())), 20, CONVERT(date, GETDATE()), 1, CONVERT(date, GETDATE()), 1)
IF NOT EXISTS (SELECT 1 FROM [dbo].[Freizeiten] WHERE [FZ_ID] = 1006) INSERT [dbo].[Freizeiten] ([FZ_ID], [VER_ID], [BUK_ID_Einnahmen], [BUK_ID_Ausgaben], [FZ_Art], [FZ_Ort], [FZ_Land], [FZ_Alter_min], [FZ_Alter_max], [FZ_Beginn], [FZ_Ende], [FZ_Preis], [FZ_Anzahlung], [FZ_Mitarbeiterpreis], [FZ_TN_max], [FZ_TN_Geschlecht_egal], [FZ_Titel], [FZ_Titel_Geschlecht], [FZ_Leitung], [FZ_Beschreibung], [FZ_Bestätigungsart], [FZ_online], [FZ_online_am], [FZ_online_durch], [FZ_online_Mail_VER], [FZ_online_Mail_TN], [FZ_online_Einzelanmeldung], [FZ_Status], [FZ_Logo], [FZ_Anmeldeschluss], [FZ_Profil], [FZ_Anlagedatum], [FZ_angelegt_durch], [FZ_Letzte_Änderung], [FZ_geändert_durch]) VALUES (1006, 1, 3, 13, 2000, N'Musterstadt', N'Deutschland', DEFAULT, DEFAULT, DATEADD(DAY, 30, CONVERT(date, GETDATE())), DATEADD(DAY, 30, CONVERT(date, GETDATE())), 10, DEFAULT, DEFAULT, 100, 1, N'Familientag', N'der', N'Erika Muster', N'Ein Tag für die ganze Familie, Bezahlung vor Ort.', 209, 1, CONVERT(date, GETDATE()), 1, 1, 1, 1, 1, 3, DATEADD(DAY, 25, CONVERT(date, GETDATE())), 20, CONVERT(date, GETDATE()), 1, CONVERT(date, GETDATE()), 1)
GO
SET IDENTITY_INSERT [dbo].[Freizeiten] OFF
GO

-- --- Anmeldungen (Stufe 2) (10) ---
SET IDENTITY_INSERT [dbo].[PersFZ] ON
IF NOT EXISTS (SELECT 1 FROM [dbo].[PersFZ] WHERE [PersFZ_ID] = 7008) INSERT [dbo].[PersFZ] ([PersFZ_ID], [Pers_ID], [FZ_ID], [PersFZ_Status_Person], [PersFZ_Freizeitleiter], [PersFZ_Warteliste], [PersFZ_Elternbestätigung_angefordert_am], [PersFZ_Anmeldedatum], [PersFZ_Absage_Grund], [PersFZ_Stornierung], [PersFZ_Stornierung_am], [PersFZ_Quelle], [PersFZ_Hinweistext], [PersFZ_Anlagedatum], [PersFZ_angelegt_durch], [PersFZ_Letzte_Änderung], [PersFZ_geändert_durch]) VALUES (7008, 4007, 1001, 100, DEFAULT, 1, NULL, DATEADD(DAY, -10, CONVERT(date, GETDATE())), NULL, DEFAULT, NULL, N'Beispieldaten', N'Testfall: Warteliste', CONVERT(date, GETDATE()), 1, CONVERT(date, GETDATE()), 1)
IF NOT EXISTS (SELECT 1 FROM [dbo].[PersFZ] WHERE [PersFZ_ID] = 7009) INSERT [dbo].[PersFZ] ([PersFZ_ID], [Pers_ID], [FZ_ID], [PersFZ_Status_Person], [PersFZ_Freizeitleiter], [PersFZ_Warteliste], [PersFZ_Elternbestätigung_angefordert_am], [PersFZ_Anmeldedatum], [PersFZ_Absage_Grund], [PersFZ_Stornierung], [PersFZ_Stornierung_am], [PersFZ_Quelle], [PersFZ_Hinweistext], [PersFZ_Anlagedatum], [PersFZ_angelegt_durch], [PersFZ_Letzte_Änderung], [PersFZ_geändert_durch]) VALUES (7009, 4008, 1001, 100, DEFAULT, DEFAULT, NULL, DATEADD(DAY, -10, CONVERT(date, GETDATE())), N'Krankheit', 1, DATEADD(DAY, -2, CONVERT(date, GETDATE())), N'Beispieldaten', N'Testfall: Storno mit offenen Stornokosten', CONVERT(date, GETDATE()), 1, CONVERT(date, GETDATE()), 1)
IF NOT EXISTS (SELECT 1 FROM [dbo].[PersFZ] WHERE [PersFZ_ID] = 7010) INSERT [dbo].[PersFZ] ([PersFZ_ID], [Pers_ID], [FZ_ID], [PersFZ_Status_Person], [PersFZ_Freizeitleiter], [PersFZ_Warteliste], [PersFZ_Elternbestätigung_angefordert_am], [PersFZ_Anmeldedatum], [PersFZ_Absage_Grund], [PersFZ_Stornierung], [PersFZ_Stornierung_am], [PersFZ_Quelle], [PersFZ_Hinweistext], [PersFZ_Anlagedatum], [PersFZ_angelegt_durch], [PersFZ_Letzte_Änderung], [PersFZ_geändert_durch]) VALUES (7010, 4005, 1004, 100, DEFAULT, DEFAULT, NULL, DATEADD(DAY, -10, CONVERT(date, GETDATE())), NULL, DEFAULT, NULL, N'Beispieldaten', N'Testfall: Anzahlung und Zahlungserinnerung offen', CONVERT(date, GETDATE()), 1, CONVERT(date, GETDATE()), 1)
IF NOT EXISTS (SELECT 1 FROM [dbo].[PersFZ] WHERE [PersFZ_ID] = 7011) INSERT [dbo].[PersFZ] ([PersFZ_ID], [Pers_ID], [FZ_ID], [PersFZ_Status_Person], [PersFZ_Freizeitleiter], [PersFZ_Warteliste], [PersFZ_Elternbestätigung_angefordert_am], [PersFZ_Anmeldedatum], [PersFZ_Absage_Grund], [PersFZ_Stornierung], [PersFZ_Stornierung_am], [PersFZ_Quelle], [PersFZ_Hinweistext], [PersFZ_Anlagedatum], [PersFZ_angelegt_durch], [PersFZ_Letzte_Änderung], [PersFZ_geändert_durch]) VALUES (7011, 4006, 1005, 100, DEFAULT, DEFAULT, NULL, DATEADD(DAY, -10, CONVERT(date, GETDATE())), NULL, DEFAULT, NULL, N'Beispieldaten', N'Testfall: Zahlungsaufforderung kurz vor Beginn', CONVERT(date, GETDATE()), 1, CONVERT(date, GETDATE()), 1)
IF NOT EXISTS (SELECT 1 FROM [dbo].[PersFZ] WHERE [PersFZ_ID] = 7012) INSERT [dbo].[PersFZ] ([PersFZ_ID], [Pers_ID], [FZ_ID], [PersFZ_Status_Person], [PersFZ_Freizeitleiter], [PersFZ_Warteliste], [PersFZ_Elternbestätigung_angefordert_am], [PersFZ_Anmeldedatum], [PersFZ_Absage_Grund], [PersFZ_Stornierung], [PersFZ_Stornierung_am], [PersFZ_Quelle], [PersFZ_Hinweistext], [PersFZ_Anlagedatum], [PersFZ_angelegt_durch], [PersFZ_Letzte_Änderung], [PersFZ_geändert_durch]) VALUES (7012, 4007, 1002, 100, DEFAULT, DEFAULT, NULL, DATEADD(DAY, -10, CONVERT(date, GETDATE())), NULL, DEFAULT, NULL, N'Beispieldaten', N'Testfall: Event mit Überweisung, minderjährig', CONVERT(date, GETDATE()), 1, CONVERT(date, GETDATE()), 1)
IF NOT EXISTS (SELECT 1 FROM [dbo].[PersFZ] WHERE [PersFZ_ID] = 7013) INSERT [dbo].[PersFZ] ([PersFZ_ID], [Pers_ID], [FZ_ID], [PersFZ_Status_Person], [PersFZ_Freizeitleiter], [PersFZ_Warteliste], [PersFZ_Elternbestätigung_angefordert_am], [PersFZ_Anmeldedatum], [PersFZ_Absage_Grund], [PersFZ_Stornierung], [PersFZ_Stornierung_am], [PersFZ_Quelle], [PersFZ_Hinweistext], [PersFZ_Anlagedatum], [PersFZ_angelegt_durch], [PersFZ_Letzte_Änderung], [PersFZ_geändert_durch]) VALUES (7013, 4008, 1006, 100, DEFAULT, DEFAULT, NULL, DATEADD(DAY, -10, CONVERT(date, GETDATE())), NULL, DEFAULT, NULL, N'Beispieldaten', N'Testfall: Event mit Barzahlung', CONVERT(date, GETDATE()), 1, CONVERT(date, GETDATE()), 1)
IF NOT EXISTS (SELECT 1 FROM [dbo].[PersFZ] WHERE [PersFZ_ID] = 7014) INSERT [dbo].[PersFZ] ([PersFZ_ID], [Pers_ID], [FZ_ID], [PersFZ_Status_Person], [PersFZ_Freizeitleiter], [PersFZ_Warteliste], [PersFZ_Elternbestätigung_angefordert_am], [PersFZ_Anmeldedatum], [PersFZ_Absage_Grund], [PersFZ_Stornierung], [PersFZ_Stornierung_am], [PersFZ_Quelle], [PersFZ_Hinweistext], [PersFZ_Anlagedatum], [PersFZ_angelegt_durch], [PersFZ_Letzte_Änderung], [PersFZ_geändert_durch]) VALUES (7014, 4007, 1004, 100, DEFAULT, DEFAULT, DATEADD(DAY, -5, CONVERT(date, GETDATE())), DATEADD(DAY, -10, CONVERT(date, GETDATE())), NULL, DEFAULT, NULL, N'Beispieldaten', N'Testfall: Elternbestätigung angefordert, nicht zurück', CONVERT(date, GETDATE()), 1, CONVERT(date, GETDATE()), 1)
IF NOT EXISTS (SELECT 1 FROM [dbo].[PersFZ] WHERE [PersFZ_ID] = 7015) INSERT [dbo].[PersFZ] ([PersFZ_ID], [Pers_ID], [FZ_ID], [PersFZ_Status_Person], [PersFZ_Freizeitleiter], [PersFZ_Warteliste], [PersFZ_Elternbestätigung_angefordert_am], [PersFZ_Anmeldedatum], [PersFZ_Absage_Grund], [PersFZ_Stornierung], [PersFZ_Stornierung_am], [PersFZ_Quelle], [PersFZ_Hinweistext], [PersFZ_Anlagedatum], [PersFZ_angelegt_durch], [PersFZ_Letzte_Änderung], [PersFZ_geändert_durch]) VALUES (7015, 4010, 1005, 300, DEFAULT, DEFAULT, NULL, DATEADD(DAY, -10, CONVERT(date, GETDATE())), NULL, DEFAULT, NULL, N'Beispieldaten', N'Testfall: Mitarbeiter mit offener Zahlung kurz vor Beginn', CONVERT(date, GETDATE()), 1, CONVERT(date, GETDATE()), 1)
IF NOT EXISTS (SELECT 1 FROM [dbo].[PersFZ] WHERE [PersFZ_ID] = 7016) INSERT [dbo].[PersFZ] ([PersFZ_ID], [Pers_ID], [FZ_ID], [PersFZ_Status_Person], [PersFZ_Freizeitleiter], [PersFZ_Warteliste], [PersFZ_Elternbestätigung_angefordert_am], [PersFZ_Anmeldedatum], [PersFZ_Absage_Grund], [PersFZ_Stornierung], [PersFZ_Stornierung_am], [PersFZ_Quelle], [PersFZ_Hinweistext], [PersFZ_Anlagedatum], [PersFZ_angelegt_durch], [PersFZ_Letzte_Änderung], [PersFZ_geändert_durch]) VALUES (7016, 4011, 1001, 300, DEFAULT, DEFAULT, DATEADD(DAY, -3, CONVERT(date, GETDATE())), DATEADD(DAY, -10, CONVERT(date, GETDATE())), NULL, DEFAULT, NULL, N'Beispieldaten', N'Testfall: minderjähriger Mitarbeiter', CONVERT(date, GETDATE()), 1, CONVERT(date, GETDATE()), 1)
IF NOT EXISTS (SELECT 1 FROM [dbo].[PersFZ] WHERE [PersFZ_ID] = 7017) INSERT [dbo].[PersFZ] ([PersFZ_ID], [Pers_ID], [FZ_ID], [PersFZ_Status_Person], [PersFZ_Freizeitleiter], [PersFZ_Warteliste], [PersFZ_Elternbestätigung_angefordert_am], [PersFZ_Anmeldedatum], [PersFZ_Absage_Grund], [PersFZ_Stornierung], [PersFZ_Stornierung_am], [PersFZ_Quelle], [PersFZ_Hinweistext], [PersFZ_Anlagedatum], [PersFZ_angelegt_durch], [PersFZ_Letzte_Änderung], [PersFZ_geändert_durch]) VALUES (7017, 4009, 1004, 300, 1, DEFAULT, NULL, DATEADD(DAY, -10, CONVERT(date, GETDATE())), NULL, DEFAULT, NULL, N'Beispieldaten', N'Testfall: Mitarbeiter mit offener Zahlung, Freizeitleiterin', CONVERT(date, GETDATE()), 1, CONVERT(date, GETDATE()), 1)
GO
SET IDENTITY_INSERT [dbo].[PersFZ] OFF
GO

-- --- Buchungen (Stufe 2) (13) ---
SET IDENTITY_INSERT [dbo].[Buchungen] ON
IF NOT EXISTS (SELECT 1 FROM [dbo].[Buchungen] WHERE [BU_ID] = 101) INSERT [dbo].[Buchungen] ([BU_ID], [BUA_ID], [PersFZ_ID], [Pers_ID], [FZ_ID], [BU_Datum], [BU_Betrag], [BU_Text], [BU_Anlagedatum], [BU_angelegt_durch], [BU_Letzte_Änderung], [BU_geändert_durch]) VALUES (101, 51, 7008, 4007, 1001, DATEADD(DAY, -10, CONVERT(date, GETDATE())), 290, N'Teilnehmergebühr', CONVERT(date, GETDATE()), 1, CONVERT(date, GETDATE()), 1)
IF NOT EXISTS (SELECT 1 FROM [dbo].[Buchungen] WHERE [BU_ID] = 102) INSERT [dbo].[Buchungen] ([BU_ID], [BUA_ID], [PersFZ_ID], [Pers_ID], [FZ_ID], [BU_Datum], [BU_Betrag], [BU_Text], [BU_Anlagedatum], [BU_angelegt_durch], [BU_Letzte_Änderung], [BU_geändert_durch]) VALUES (102, 51, 7009, 4008, 1001, DATEADD(DAY, -10, CONVERT(date, GETDATE())), 290, N'Teilnehmergebühr', CONVERT(date, GETDATE()), 1, CONVERT(date, GETDATE()), 1)
IF NOT EXISTS (SELECT 1 FROM [dbo].[Buchungen] WHERE [BU_ID] = 103) INSERT [dbo].[Buchungen] ([BU_ID], [BUA_ID], [PersFZ_ID], [Pers_ID], [FZ_ID], [BU_Datum], [BU_Betrag], [BU_Text], [BU_Anlagedatum], [BU_angelegt_durch], [BU_Letzte_Änderung], [BU_geändert_durch]) VALUES (103, 51, 7010, 4005, 1004, DATEADD(DAY, -10, CONVERT(date, GETDATE())), 190, N'Teilnehmergebühr', CONVERT(date, GETDATE()), 1, CONVERT(date, GETDATE()), 1)
IF NOT EXISTS (SELECT 1 FROM [dbo].[Buchungen] WHERE [BU_ID] = 104) INSERT [dbo].[Buchungen] ([BU_ID], [BUA_ID], [PersFZ_ID], [Pers_ID], [FZ_ID], [BU_Datum], [BU_Betrag], [BU_Text], [BU_Anlagedatum], [BU_angelegt_durch], [BU_Letzte_Änderung], [BU_geändert_durch]) VALUES (104, 51, 7011, 4006, 1005, DATEADD(DAY, -10, CONVERT(date, GETDATE())), 120, N'Teilnehmergebühr', CONVERT(date, GETDATE()), 1, CONVERT(date, GETDATE()), 1)
IF NOT EXISTS (SELECT 1 FROM [dbo].[Buchungen] WHERE [BU_ID] = 105) INSERT [dbo].[Buchungen] ([BU_ID], [BUA_ID], [PersFZ_ID], [Pers_ID], [FZ_ID], [BU_Datum], [BU_Betrag], [BU_Text], [BU_Anlagedatum], [BU_angelegt_durch], [BU_Letzte_Änderung], [BU_geändert_durch]) VALUES (105, 51, 7012, 4007, 1002, DATEADD(DAY, -10, CONVERT(date, GETDATE())), 15, N'Teilnehmergebühr', CONVERT(date, GETDATE()), 1, CONVERT(date, GETDATE()), 1)
IF NOT EXISTS (SELECT 1 FROM [dbo].[Buchungen] WHERE [BU_ID] = 106) INSERT [dbo].[Buchungen] ([BU_ID], [BUA_ID], [PersFZ_ID], [Pers_ID], [FZ_ID], [BU_Datum], [BU_Betrag], [BU_Text], [BU_Anlagedatum], [BU_angelegt_durch], [BU_Letzte_Änderung], [BU_geändert_durch]) VALUES (106, 51, 7013, 4008, 1006, DATEADD(DAY, -10, CONVERT(date, GETDATE())), 10, N'Teilnehmergebühr', CONVERT(date, GETDATE()), 1, CONVERT(date, GETDATE()), 1)
IF NOT EXISTS (SELECT 1 FROM [dbo].[Buchungen] WHERE [BU_ID] = 107) INSERT [dbo].[Buchungen] ([BU_ID], [BUA_ID], [PersFZ_ID], [Pers_ID], [FZ_ID], [BU_Datum], [BU_Betrag], [BU_Text], [BU_Anlagedatum], [BU_angelegt_durch], [BU_Letzte_Änderung], [BU_geändert_durch]) VALUES (107, 51, 7014, 4007, 1004, DATEADD(DAY, -10, CONVERT(date, GETDATE())), 190, N'Teilnehmergebühr', CONVERT(date, GETDATE()), 1, CONVERT(date, GETDATE()), 1)
IF NOT EXISTS (SELECT 1 FROM [dbo].[Buchungen] WHERE [BU_ID] = 108) INSERT [dbo].[Buchungen] ([BU_ID], [BUA_ID], [PersFZ_ID], [Pers_ID], [FZ_ID], [BU_Datum], [BU_Betrag], [BU_Text], [BU_Anlagedatum], [BU_angelegt_durch], [BU_Letzte_Änderung], [BU_geändert_durch]) VALUES (108, 54, 7015, 4010, 1005, DATEADD(DAY, -10, CONVERT(date, GETDATE())), 60, N'Mitarbeitergebühr', CONVERT(date, GETDATE()), 1, CONVERT(date, GETDATE()), 1)
IF NOT EXISTS (SELECT 1 FROM [dbo].[Buchungen] WHERE [BU_ID] = 109) INSERT [dbo].[Buchungen] ([BU_ID], [BUA_ID], [PersFZ_ID], [Pers_ID], [FZ_ID], [BU_Datum], [BU_Betrag], [BU_Text], [BU_Anlagedatum], [BU_angelegt_durch], [BU_Letzte_Änderung], [BU_geändert_durch]) VALUES (109, 54, 7016, 4011, 1001, DATEADD(DAY, -10, CONVERT(date, GETDATE())), 150, N'Mitarbeitergebühr', CONVERT(date, GETDATE()), 1, CONVERT(date, GETDATE()), 1)
IF NOT EXISTS (SELECT 1 FROM [dbo].[Buchungen] WHERE [BU_ID] = 110) INSERT [dbo].[Buchungen] ([BU_ID], [BUA_ID], [PersFZ_ID], [Pers_ID], [FZ_ID], [BU_Datum], [BU_Betrag], [BU_Text], [BU_Anlagedatum], [BU_angelegt_durch], [BU_Letzte_Änderung], [BU_geändert_durch]) VALUES (110, 54, 7017, 4009, 1004, DATEADD(DAY, -10, CONVERT(date, GETDATE())), 90, N'Mitarbeitergebühr', CONVERT(date, GETDATE()), 1, CONVERT(date, GETDATE()), 1)
IF NOT EXISTS (SELECT 1 FROM [dbo].[Buchungen] WHERE [BU_ID] = 111) INSERT [dbo].[Buchungen] ([BU_ID], [BUA_ID], [PersFZ_ID], [Pers_ID], [FZ_ID], [BU_Datum], [BU_Betrag], [BU_Text], [BU_Anlagedatum], [BU_angelegt_durch], [BU_Letzte_Änderung], [BU_geändert_durch]) VALUES (111, 53, 7009, 4008, 1001, DATEADD(DAY, -2, CONVERT(date, GETDATE())), 50, N'Stornogebühr', CONVERT(date, GETDATE()), 1, CONVERT(date, GETDATE()), 1)
IF NOT EXISTS (SELECT 1 FROM [dbo].[Buchungen] WHERE [BU_ID] = 112) INSERT [dbo].[Buchungen] ([BU_ID], [BUA_ID], [PersFZ_ID], [Pers_ID], [FZ_ID], [BU_Datum], [BU_Betrag], [BU_Text], [BU_Anlagedatum], [BU_angelegt_durch], [BU_Letzte_Änderung], [BU_geändert_durch]) VALUES (112, 11, 7014, 4007, 1004, DATEADD(DAY, -4, CONVERT(date, GETDATE())), 190, N'Überweisung Elternbestätigung-Testfall', CONVERT(date, GETDATE()), 1, CONVERT(date, GETDATE()), 1)
IF NOT EXISTS (SELECT 1 FROM [dbo].[Buchungen] WHERE [BU_ID] = 113) INSERT [dbo].[Buchungen] ([BU_ID], [BUA_ID], [PersFZ_ID], [Pers_ID], [FZ_ID], [BU_Datum], [BU_Betrag], [BU_Text], [BU_Anlagedatum], [BU_angelegt_durch], [BU_Letzte_Änderung], [BU_geändert_durch]) VALUES (113, 11, 7016, 4011, 1001, DATEADD(DAY, -4, CONVERT(date, GETDATE())), 150, N'Überweisung Mitarbeitergebühr', CONVERT(date, GETDATE()), 1, CONVERT(date, GETDATE()), 1)
GO
SET IDENTITY_INSERT [dbo].[Buchungen] OFF
GO

-- --- Jugendringe (2) ---
SET IDENTITY_INSERT [dbo].[Jugendringe] ON
IF NOT EXISTS (SELECT 1 FROM [dbo].[Jugendringe] WHERE [JUR_ID] = 801) INSERT [dbo].[Jugendringe] ([JUR_ID], [JUR_Art], [JUR_Ort], [JUR_Bezirk], [JUR_Homepage], [JUR_aktuell], [JUR_Anlagedatum], [JUR_angelegt_durch], [JUR_Letzte_Änderung], [JUR_geändert_durch]) VALUES (801, N'Kreisjugendring', N'Musterkreis', N'Nord', N'https://www.example.org', 1, CONVERT(date, GETDATE()), 1, CONVERT(date, GETDATE()), 1)
IF NOT EXISTS (SELECT 1 FROM [dbo].[Jugendringe] WHERE [JUR_ID] = 802) INSERT [dbo].[Jugendringe] ([JUR_ID], [JUR_Art], [JUR_Ort], [JUR_Bezirk], [JUR_Homepage], [JUR_aktuell], [JUR_Anlagedatum], [JUR_angelegt_durch], [JUR_Letzte_Änderung], [JUR_geändert_durch]) VALUES (802, N'Stadtjugendring', N'Musterstadt', N'Süd', N'https://www.example.org', 1, CONVERT(date, GETDATE()), 1, CONVERT(date, GETDATE()), 1)
GO
SET IDENTITY_INSERT [dbo].[Jugendringe] OFF
GO

-- --- Personen in Jugendringen (1) ---
SET IDENTITY_INSERT [dbo].[PersJUR] ON
IF NOT EXISTS (SELECT 1 FROM [dbo].[PersJUR] WHERE [PersJUR_ID] = 801) INSERT [dbo].[PersJUR] ([PersJUR_ID], [Pers_ID], [JUR_ID], [PersJUR_Funktion], [PersJUR_VER_Vertreter], [PersJUR_aktuell], [PersJUR_Vertreter_seit], [PersJUR_Anlagedatum], [PersJUR_angelegt_durch], [PersJUR_Letzte_Änderung], [PersJUR_geändert_durch]) VALUES (801, 4002, 801, N'Delegierter', 1, 1, CAST(N'2023-01-01T00:00:00.000' AS DateTime), CONVERT(date, GETDATE()), 1, CONVERT(date, GETDATE()), 1)
GO
SET IDENTITY_INSERT [dbo].[PersJUR] OFF
GO

-- --- Gemeinden in Jugendringen (1) ---
SET IDENTITY_INSERT [dbo].[GmdJUR] ON
IF NOT EXISTS (SELECT 1 FROM [dbo].[GmdJUR] WHERE [GmdJUR_ID] = 801) INSERT [dbo].[GmdJUR] ([GmdJUR_ID], [JUR_ID], [Gmd_ID], [GmdJUR_ist_Mitglied], [GmdJUR_ist_Mitglied_seit], [GmdJUR_Anlagedatum], [GmdJUR_angelegt_durch], [GmdJUR_Letzte_Änderung], [GmdJUR_geändert_durch]) VALUES (801, 801, 5001, 1, CAST(N'2018-01-01T00:00:00.000' AS DateTime), CONVERT(date, GETDATE()), 1, CONVERT(date, GETDATE()), 1)
GO
SET IDENTITY_INSERT [dbo].[GmdJUR] OFF
GO

-- --- Organisationen (2) ---
SET IDENTITY_INSERT [dbo].[Organisationen] ON
IF NOT EXISTS (SELECT 1 FROM [dbo].[Organisationen] WHERE [Org_ID] = 901) INSERT [dbo].[Organisationen] ([Org_ID], [Org_Name], [Org_Rechtsform], [Org_Art], [Org_Homepage], [Org_aktuell], [Org_Anlagedatum], [Org_angelegt_durch], [Org_Letzte_Änderung], [Org_geändert_durch]) VALUES (901, N'Musterstiftung', 3, 1, N'https://www.example.org', 1, CONVERT(date, GETDATE()), 1, CONVERT(date, GETDATE()), 1)
IF NOT EXISTS (SELECT 1 FROM [dbo].[Organisationen] WHERE [Org_ID] = 902) INSERT [dbo].[Organisationen] ([Org_ID], [Org_Name], [Org_Rechtsform], [Org_Art], [Org_Homepage], [Org_aktuell], [Org_Anlagedatum], [Org_angelegt_durch], [Org_Letzte_Änderung], [Org_geändert_durch]) VALUES (902, N'Beispiel-Busreisen', 1, 1, N'https://www.example.org', 1, CONVERT(date, GETDATE()), 1, CONVERT(date, GETDATE()), 1)
GO
SET IDENTITY_INSERT [dbo].[Organisationen] OFF
GO

-- --- Personen in Organisationen (1) ---
SET IDENTITY_INSERT [dbo].[OrgVerknüpfung] ON
IF NOT EXISTS (SELECT 1 FROM [dbo].[OrgVerknüpfung] WHERE [OrgVer_ID] = 901) INSERT [dbo].[OrgVerknüpfung] ([OrgVer_ID], [Org_ID], [Pers_ID], [OrgVer_Art], [OrgVer_aktuell], [OrgVer_Anlagedatum], [OrgVer_angelegt_durch], [OrgVer_Letzte_Änderung], [OrgVer_geändert_durch]) VALUES (901, 901, 4003, 3, 1, CONVERT(date, GETDATE()), 1, CONVERT(date, GETDATE()), 1)
GO
SET IDENTITY_INSERT [dbo].[OrgVerknüpfung] OFF
GO

-- --- Kalender (4) ---
SET IDENTITY_INSERT [dbo].[Kalender] ON
IF NOT EXISTS (SELECT 1 FROM [dbo].[Kalender] WHERE [Kal_ID] = 951) INSERT [dbo].[Kalender] ([Kal_ID], [Kal_UID], [Kal_Titel], [Kal_Typ], [Kal_Ort], [Kal_Beginn_Datum], [Kal_Beginn_Zeit], [Kal_Ende_Datum], [Kal_Ende_Zeit], [Kal_Ganzer_Tag], [Kal_Serie], [Kal_Serienmuster], [Kal_Serienmuster_Anzahl], [Kal_Serienmuster_Tage], [Kal_Serienende_Datum], [Kal_Beschreibung], [Kal_aktuell], [Kal_Anlagedatum], [Kal_angelegt_durch], [Kal_Letzte_Änderung], [Kal_geändert_durch]) VALUES (951, N'munus-test-951@example.org', N'Mitarbeitertreffen', 50, N'Gemeindehaus Musterstadt', DATEADD(DAY, 20, CONVERT(date, GETDATE())), CAST(N'19:00' AS time), DATEADD(DAY, 20, CONVERT(date, GETDATE())), CAST(N'21:00' AS time), DEFAULT, DEFAULT, NULL, NULL, NULL, NULL, N'Planung der Herbstfreizeit.', 1, CONVERT(date, GETDATE()), 1, CONVERT(date, GETDATE()), 1)
IF NOT EXISTS (SELECT 1 FROM [dbo].[Kalender] WHERE [Kal_ID] = 952) INSERT [dbo].[Kalender] ([Kal_ID], [Kal_UID], [Kal_Titel], [Kal_Typ], [Kal_Ort], [Kal_Beginn_Datum], [Kal_Beginn_Zeit], [Kal_Ende_Datum], [Kal_Ende_Zeit], [Kal_Ganzer_Tag], [Kal_Serie], [Kal_Serienmuster], [Kal_Serienmuster_Anzahl], [Kal_Serienmuster_Tage], [Kal_Serienende_Datum], [Kal_Beschreibung], [Kal_aktuell], [Kal_Anlagedatum], [Kal_angelegt_durch], [Kal_Letzte_Änderung], [Kal_geändert_durch]) VALUES (952, N'munus-test-952@example.org', N'Vorstandssitzung', 50, NULL, DATEADD(DAY, 35, CONVERT(date, GETDATE())), NULL, DATEADD(DAY, 35, CONVERT(date, GETDATE())), NULL, 1, DEFAULT, NULL, NULL, NULL, NULL, NULL, 1, CONVERT(date, GETDATE()), 1, CONVERT(date, GETDATE()), 1)
IF NOT EXISTS (SELECT 1 FROM [dbo].[Kalender] WHERE [Kal_ID] = 953) INSERT [dbo].[Kalender] ([Kal_ID], [Kal_UID], [Kal_Titel], [Kal_Typ], [Kal_Ort], [Kal_Beginn_Datum], [Kal_Beginn_Zeit], [Kal_Ende_Datum], [Kal_Ende_Zeit], [Kal_Ganzer_Tag], [Kal_Serie], [Kal_Serienmuster], [Kal_Serienmuster_Anzahl], [Kal_Serienmuster_Tage], [Kal_Serienende_Datum], [Kal_Beschreibung], [Kal_aktuell], [Kal_Anlagedatum], [Kal_angelegt_durch], [Kal_Letzte_Änderung], [Kal_geändert_durch]) VALUES (953, N'munus-test-953@example.org', N'Gruppenstunde', 50, N'Jugendraum', DATEADD(DAY, -14, CONVERT(date, GETDATE())), CAST(N'17:00' AS time), DATEADD(DAY, -14, CONVERT(date, GETDATE())), CAST(N'18:30' AS time), DEFAULT, 1, 20, 1, 18, DATEADD(DAY, 56, CONVERT(date, GETDATE())), NULL, 1, CONVERT(date, GETDATE()), 1, CONVERT(date, GETDATE()), 1)
IF NOT EXISTS (SELECT 1 FROM [dbo].[Kalender] WHERE [Kal_ID] = 954) INSERT [dbo].[Kalender] ([Kal_ID], [Kal_UID], [Kal_Titel], [Kal_Typ], [Kal_Ort], [Kal_Beginn_Datum], [Kal_Beginn_Zeit], [Kal_Ende_Datum], [Kal_Ende_Zeit], [Kal_Ganzer_Tag], [Kal_Serie], [Kal_Serienmuster], [Kal_Serienmuster_Anzahl], [Kal_Serienmuster_Tage], [Kal_Serienende_Datum], [Kal_Beschreibung], [Kal_aktuell], [Kal_Anlagedatum], [Kal_angelegt_durch], [Kal_Letzte_Änderung], [Kal_geändert_durch]) VALUES (954, N'munus-test-954@example.org', N'Jahresfest', 60, NULL, DATEADD(DAY, -355, CONVERT(date, GETDATE())), NULL, DATEADD(DAY, -355, CONVERT(date, GETDATE())), NULL, 1, 1, 40, 1, NULL, NULL, NULL, 1, CONVERT(date, GETDATE()), 1, CONVERT(date, GETDATE()), 1)
GO
SET IDENTITY_INSERT [dbo].[Kalender] OFF
GO

-- --- Kalender - Verknüpfungen (4) ---
SET IDENTITY_INSERT [dbo].[KalVerknüpfung] ON
IF NOT EXISTS (SELECT 1 FROM [dbo].[KalVerknüpfung] WHERE [KalPers_ID] = 951) INSERT [dbo].[KalVerknüpfung] ([KalPers_ID], [Pers_ID], [VER_ID], [Kal_ID], [KalVer_inaktuell], [KalVer_Anlagedatum], [KalVer_angelegt_durch], [KalVer_Letzte_Änderung], [KalVer_geändert_durch]) VALUES (951, NULL, 1, 951, 0, CONVERT(date, GETDATE()), 1, CONVERT(date, GETDATE()), 1)
IF NOT EXISTS (SELECT 1 FROM [dbo].[KalVerknüpfung] WHERE [KalPers_ID] = 952) INSERT [dbo].[KalVerknüpfung] ([KalPers_ID], [Pers_ID], [VER_ID], [Kal_ID], [KalVer_inaktuell], [KalVer_Anlagedatum], [KalVer_angelegt_durch], [KalVer_Letzte_Änderung], [KalVer_geändert_durch]) VALUES (952, NULL, 1, 952, 0, CONVERT(date, GETDATE()), 1, CONVERT(date, GETDATE()), 1)
IF NOT EXISTS (SELECT 1 FROM [dbo].[KalVerknüpfung] WHERE [KalPers_ID] = 953) INSERT [dbo].[KalVerknüpfung] ([KalPers_ID], [Pers_ID], [VER_ID], [Kal_ID], [KalVer_inaktuell], [KalVer_Anlagedatum], [KalVer_angelegt_durch], [KalVer_Letzte_Änderung], [KalVer_geändert_durch]) VALUES (953, 4001, NULL, 951, 0, CONVERT(date, GETDATE()), 1, CONVERT(date, GETDATE()), 1)
IF NOT EXISTS (SELECT 1 FROM [dbo].[KalVerknüpfung] WHERE [KalPers_ID] = 954) INSERT [dbo].[KalVerknüpfung] ([KalPers_ID], [Pers_ID], [VER_ID], [Kal_ID], [KalVer_inaktuell], [KalVer_Anlagedatum], [KalVer_angelegt_durch], [KalVer_Letzte_Änderung], [KalVer_geändert_durch]) VALUES (954, 4001, NULL, 953, 0, CONVERT(date, GETDATE()), 1, CONVERT(date, GETDATE()), 1)
GO
SET IDENTITY_INSERT [dbo].[KalVerknüpfung] OFF
GO

-- --- Konten (3) ---
SET IDENTITY_INSERT [dbo].[Konten] ON
IF NOT EXISTS (SELECT 1 FROM [dbo].[Konten] WHERE [Kto_ID] = 701) INSERT [dbo].[Konten] ([Kto_ID], [Kto_Nr], [Kto_IBAN], [Kto_Bank], [Kto_Bank_Ort], [Kto_BLZ], [Kto_Barkonto], [Kto_Onlinebanking], [Kto_aktuell], [Kto_Zusatz], [Kto_Anlagedatum], [Kto_angelegt_durch], [Kto_Letzte_Änderung], [Kto_geändert_durch], [Kto_Inhaber]) VALUES (701, NULL, NULL, N'Barkasse', NULL, NULL, 1, DEFAULT, 1, N'Barkasse der Geschäftsstelle', CONVERT(date, GETDATE()), 1, CONVERT(date, GETDATE()), 1, N'Musterjugendverband e.V.')
IF NOT EXISTS (SELECT 1 FROM [dbo].[Konten] WHERE [Kto_ID] = 702) INSERT [dbo].[Konten] ([Kto_ID], [Kto_Nr], [Kto_IBAN], [Kto_Bank], [Kto_Bank_Ort], [Kto_BLZ], [Kto_Barkonto], [Kto_Onlinebanking], [Kto_aktuell], [Kto_Zusatz], [Kto_Anlagedatum], [Kto_angelegt_durch], [Kto_Letzte_Änderung], [Kto_geändert_durch], [Kto_Inhaber]) VALUES (702, N'0532013000', N'DE89370400440532013000', N'Beispielbank', N'Musterstadt', N'37040044', DEFAULT, 1, 1, NULL, CONVERT(date, GETDATE()), 1, CONVERT(date, GETDATE()), 1, N'Musterjugendverband e.V.')
IF NOT EXISTS (SELECT 1 FROM [dbo].[Konten] WHERE [Kto_ID] = 703) INSERT [dbo].[Konten] ([Kto_ID], [Kto_Nr], [Kto_IBAN], [Kto_Bank], [Kto_Bank_Ort], [Kto_BLZ], [Kto_Barkonto], [Kto_Onlinebanking], [Kto_aktuell], [Kto_Zusatz], [Kto_Anlagedatum], [Kto_angelegt_durch], [Kto_Letzte_Änderung], [Kto_geändert_durch], [Kto_Inhaber]) VALUES (703, N'0000123456', N'DE64370400440000123456', N'Beispielbank', N'Musterstadt', N'37040044', DEFAULT, DEFAULT, 1, NULL, CONVERT(date, GETDATE()), 1, CONVERT(date, GETDATE()), 1, N'Max Muster')
GO
SET IDENTITY_INSERT [dbo].[Konten] OFF
GO

-- --- Konten - Verknüpfungen (4) ---
SET IDENTITY_INSERT [dbo].[PersKto] ON
IF NOT EXISTS (SELECT 1 FROM [dbo].[PersKto] WHERE [PersKto_ID] = 701) INSERT [dbo].[PersKto] ([PersKto_ID], [Pers_ID], [VER_ID], [DE_ID], [Kto_ID], [PersKto_Anlagedatum], [PersKto_angelegt_durch], [PersKto_Letzte_Änderung], [PersKto_geändert_durch]) VALUES (701, NULL, 1, NULL, 701, CONVERT(date, GETDATE()), 1, CONVERT(date, GETDATE()), 1)
IF NOT EXISTS (SELECT 1 FROM [dbo].[PersKto] WHERE [PersKto_ID] = 702) INSERT [dbo].[PersKto] ([PersKto_ID], [Pers_ID], [VER_ID], [DE_ID], [Kto_ID], [PersKto_Anlagedatum], [PersKto_angelegt_durch], [PersKto_Letzte_Änderung], [PersKto_geändert_durch]) VALUES (702, NULL, 1, NULL, 702, CONVERT(date, GETDATE()), 1, CONVERT(date, GETDATE()), 1)
IF NOT EXISTS (SELECT 1 FROM [dbo].[PersKto] WHERE [PersKto_ID] = 703) INSERT [dbo].[PersKto] ([PersKto_ID], [Pers_ID], [VER_ID], [DE_ID], [Kto_ID], [PersKto_Anlagedatum], [PersKto_angelegt_durch], [PersKto_Letzte_Änderung], [PersKto_geändert_durch]) VALUES (703, 4004, NULL, NULL, 703, CONVERT(date, GETDATE()), 1, CONVERT(date, GETDATE()), 1)
IF NOT EXISTS (SELECT 1 FROM [dbo].[PersKto] WHERE [PersKto_ID] = 704) INSERT [dbo].[PersKto] ([PersKto_ID], [Pers_ID], [VER_ID], [DE_ID], [Kto_ID], [PersKto_Anlagedatum], [PersKto_angelegt_durch], [PersKto_Letzte_Änderung], [PersKto_geändert_durch]) VALUES (704, NULL, NULL, 1, 702, CONVERT(date, GETDATE()), 1, CONVERT(date, GETDATE()), 1)
GO
SET IDENTITY_INSERT [dbo].[PersKto] OFF
GO

-- --- Umsätze (3) ---
SET IDENTITY_INSERT [dbo].[Umsätze] ON
IF NOT EXISTS (SELECT 1 FROM [dbo].[Umsätze] WHERE [Ums_ID] = 7101) INSERT [dbo].[Umsätze] ([Ums_ID], [Kto_ID], [Ums_Kontonummer], [Ums_BLZ], [Ums_Betrag], [Ums_Währung], [Ums_Buchungsdatum], [Ums_Auftraggeber], [Ums_Verwendungszweck], [Ums_letzte_Änderung], [Ums_ID_extern]) VALUES (7101, 702, N'0532013000', N'37040044', 290, N'EUR', DATEADD(DAY, -15, CONVERT(date, GETDATE())), N'Max Muster', N'Sommerfreizeit Lena Muster', CONVERT(date, GETDATE()), 7101)
IF NOT EXISTS (SELECT 1 FROM [dbo].[Umsätze] WHERE [Ums_ID] = 7102) INSERT [dbo].[Umsätze] ([Ums_ID], [Kto_ID], [Ums_Kontonummer], [Ums_BLZ], [Ums_Betrag], [Ums_Währung], [Ums_Buchungsdatum], [Ums_Auftraggeber], [Ums_Verwendungszweck], [Ums_letzte_Änderung], [Ums_ID_extern]) VALUES (7102, 702, N'0532013000', N'37040044', 50, N'EUR', DATEADD(DAY, -8, CONVERT(date, GETDATE())), N'Familie Probe', N'Anzahlung Mia Probe', CONVERT(date, GETDATE()), 7102)
IF NOT EXISTS (SELECT 1 FROM [dbo].[Umsätze] WHERE [Ums_ID] = 7103) INSERT [dbo].[Umsätze] ([Ums_ID], [Kto_ID], [Ums_Kontonummer], [Ums_BLZ], [Ums_Betrag], [Ums_Währung], [Ums_Buchungsdatum], [Ums_Auftraggeber], [Ums_Verwendungszweck], [Ums_letzte_Änderung], [Ums_ID_extern]) VALUES (7103, 702, N'0532013000', N'37040044', -2400, N'EUR', DATEADD(DAY, -40, CONVERT(date, GETDATE())), N'Zeltplatz Beispielsee', N'Miete Zeltplatz', CONVERT(date, GETDATE()), 7103)
GO
SET IDENTITY_INSERT [dbo].[Umsätze] OFF
GO

-- --- Online-Anmeldung zum Einlesen (1) ---
SET IDENTITY_INSERT [dbo].[XML] ON
IF NOT EXISTS (SELECT 1 FROM [dbo].[XML] WHERE [ID] = 901) INSERT [dbo].[XML] ([ID], [XML_ID], [XML_Freizeit], [XML_FZ_ID], [XML_Status_Person], [XML_Nachname], [XML_Vorname], [XML_Geburtstag], [XML_Geschlecht], [XML_Straße], [XML_Nr_von], [XML_PLZ], [XML_Ort], [XML_Emailadresse], [XML_Tel_Landesvorwahl], [XML_Tel_Vorwahl], [XML_Telefon], [XML_Anmeldedatum], [XML_Anmeldezeit], [XML_Konfession], [XML_Hinweis], [XML_Aufmerksam], [XML_Anlagedatum], [XML_angelegt_durch], [XML_Letzte_Änderung], [XML_geändert_durch]) VALUES (901, 901, 1001, 1001, 100, N'Neu', N'Kim', CAST(N'2012-03-04T00:00:00.000' AS DateTime), 20, N'Gartenweg', 9, N'77777', N'Musterstadt', N'kim.neu@example.org', N'0049', N'0777', N'135790', DATEADD(DAY, -1, CONVERT(date, GETDATE())), N'18:30', 1, N'Testfall für das Import Menü', 80, CONVERT(date, GETDATE()), 1, CONVERT(date, GETDATE()), 1)
GO
SET IDENTITY_INSERT [dbo].[XML] OFF
GO

-- --- Konten (Handbuch) (1) ---
SET IDENTITY_INSERT [dbo].[Konten] ON
IF NOT EXISTS (SELECT 1 FROM [dbo].[Konten] WHERE [Kto_ID] = 705) INSERT [dbo].[Konten] ([Kto_ID], [Kto_Nr], [Kto_IBAN], [Kto_Bank], [Kto_Bank_Ort], [Kto_BLZ], [Kto_aktuell], [Kto_Anlagedatum], [Kto_angelegt_durch], [Kto_Letzte_Änderung], [Kto_geändert_durch], [Kto_Inhaber]) VALUES (705, N'0000654321', N'DE11370400440000654321', N'Beispielbank', N'Musterstadt', N'37040044', 1, CONVERT(date, GETDATE()), 1, CONVERT(date, GETDATE()), 1, N'Robin Beispiel')
GO
SET IDENTITY_INSERT [dbo].[Konten] OFF
GO

-- --- Konten - Verknüpfungen (Handbuch) (1) ---
SET IDENTITY_INSERT [dbo].[PersKto] ON
IF NOT EXISTS (SELECT 1 FROM [dbo].[PersKto] WHERE [PersKto_ID] = 705) INSERT [dbo].[PersKto] ([PersKto_ID], [Pers_ID], [Kto_ID], [PersKto_Anlagedatum], [PersKto_angelegt_durch], [PersKto_Letzte_Änderung], [PersKto_geändert_durch]) VALUES (705, 4001, 705, CONVERT(date, GETDATE()), 1, CONVERT(date, GETDATE()), 1)
GO
SET IDENTITY_INSERT [dbo].[PersKto] OFF
GO

-- --- Beziehungen (Handbuch) (1) ---
SET IDENTITY_INSERT [dbo].[PersPers] ON
IF NOT EXISTS (SELECT 1 FROM [dbo].[PersPers] WHERE [PersPers_ID] = 801) INSERT [dbo].[PersPers] ([PersPers_ID], [Pers_ID], [Pers_ID_Bezugsperson], [PersPers_Beziehung], [PersPers_Hinweistext], [PersPers_Anlagedatum], [PersPers_angelegt_durch], [PersPers_Letzte_Änderung], [PersPers_geändert_durch]) VALUES (801, 4001, 4005, 203, N'Beispieldaten für das Handbuch', CONVERT(date, GETDATE()), 1, CONVERT(date, GETDATE()), 1)
GO
SET IDENTITY_INSERT [dbo].[PersPers] OFF
GO

-- --- Qualifikationen (Handbuch) (1) ---
SET IDENTITY_INSERT [dbo].[Qualifikationen] ON
IF NOT EXISTS (SELECT 1 FROM [dbo].[Qualifikationen] WHERE [QF_ID] = 801) INSERT [dbo].[Qualifikationen] ([QF_ID], [Pers_ID], [VER_ID], [QF_Status], [QF_Art], [QF_beschränkte_Gültigkeit], [QF_gültig_von], [QF_gültig_bis], [QF_Hinweistext], [QF_Anlagedatum], [QF_angelegt_durch], [QF_Letzte_Änderung], [QF_geändert_durch]) VALUES (801, 4001, 1, 1, 1100, 1, DATEADD(DAY, -200, CONVERT(date, GETDATE())), DATEADD(DAY, 900, CONVERT(date, GETDATE())), N'Beispieldaten für das Handbuch', CONVERT(date, GETDATE()), 1, CONVERT(date, GETDATE()), 1)
GO
SET IDENTITY_INSERT [dbo].[Qualifikationen] OFF
GO

-- --- Führungszeugnisse (Handbuch) (1) ---
SET IDENTITY_INSERT [dbo].[Führungszeugnisse] ON
IF NOT EXISTS (SELECT 1 FROM [dbo].[Führungszeugnisse] WHERE [FÜZ_ID] = 801) INSERT [dbo].[Führungszeugnisse] ([FÜZ_ID], [Pers_ID], [VER_ID], [FÜZ_Status], [FÜZ_Ausstellungsdatum], [FÜZ_eingesehen_am], [FÜZ_eingesehen_durch], [FÜZ_72a_Abs1_SGB_8], [FÜZ_ohne_Einträge], [FÜZ_Hinweistext], [FÜZ_Anlagedatum], [FÜZ_angelegt_durch], [FÜZ_Letzte_Änderung], [FÜZ_geändert_durch]) VALUES (801, 4001, 1, 1, DATEADD(DAY, -40, CONVERT(date, GETDATE())), DATEADD(DAY, -30, CONVERT(date, GETDATE())), N'Admin Munus', 1, 1, N'Beispieldaten für das Handbuch', CONVERT(date, GETDATE()), 1, CONVERT(date, GETDATE()), 1)
GO
SET IDENTITY_INSERT [dbo].[Führungszeugnisse] OFF
GO

-- --- Freizeitgruppen (Handbuch) (1) ---
SET IDENTITY_INSERT [dbo].[Ressourcen] ON
IF NOT EXISTS (SELECT 1 FROM [dbo].[Ressourcen] WHERE [Res_ID] = 5021) INSERT [dbo].[Ressourcen] ([Res_ID], [FZ_ID], [Res_Sortierung], [Res_Zielgruppe], [Res_Zugangscode], [Res_Geschlecht_egal], [Res_Kategorie], [Res_Titel], [Res_aktuell], [Res_Anlagedatum], [Res_angelegt_durch], [Res_Letzte_Änderung], [Res_geändert_durch]) VALUES (5021, 1001, 1, 0, N'GRUPPE1', 1, 100, N'Gruppe Adler', 1, CONVERT(date, GETDATE()), 1, CONVERT(date, GETDATE()), 1)
GO
SET IDENTITY_INSERT [dbo].[Ressourcen] OFF
GO

-- --- Jugendring - Mitarbeiter (Handbuch) (1) ---
SET IDENTITY_INSERT [dbo].[PersJUR] ON
IF NOT EXISTS (SELECT 1 FROM [dbo].[PersJUR] WHERE [PersJUR_ID] = 802) INSERT [dbo].[PersJUR] ([PersJUR_ID], [Pers_ID], [JUR_ID], [PersJUR_Hauptamtlich], [PersJUR_Funktion], [PersJUR_VER_Vertreter], [PersJUR_aktuell], [PersJUR_Zusatz], [PersJUR_Anlagedatum], [PersJUR_angelegt_durch], [PersJUR_Letzte_Änderung], [PersJUR_geändert_durch]) VALUES (802, 4003, 801, 1, N'Geschäftsführer', 0, 1, N'Beispieldaten für das Handbuch', CONVERT(date, GETDATE()), 1, CONVERT(date, GETDATE()), 1)
GO
SET IDENTITY_INSERT [dbo].[PersJUR] OFF
GO

-- --- Jugendring - Adresse (Handbuch) (1) ---
SET IDENTITY_INSERT [dbo].[Adressen] ON
IF NOT EXISTS (SELECT 1 FROM [dbo].[Adressen] WHERE [Adr_ID] = 6801) INSERT [dbo].[Adressen] ([Adr_ID], [Adr_Straße], [Adr_Nr_von], [Adr_PLZ], [Adr_Ort], [Adr_Land], [Adr_aktuell], [Adr_Bundesland_Schlüssel], [Adr_Bundesland_Klartext], [Adr_Kreis_Schlüssel], [Adr_Kreis_Klartext], [Adr_Gemeinde_Schlüssel], [Adr_Gemeinde_Klartext], [Adr_Quelle], [Adr_Anlagedatum], [Adr_angelegt_durch], [Adr_Letzte_Änderung], [Adr_geändert_durch]) VALUES (6801, N'Jugendweg', 1, N'77777', N'Musterstadt', N'Deutschland', 1, N'08', N'Baden-Württemberg', N'08999', N'Musterkreis', N'08999001', N'Musterstadt', N'Beispieldaten', CONVERT(date, GETDATE()), 1, CONVERT(date, GETDATE()), 1)
GO
SET IDENTITY_INSERT [dbo].[Adressen] OFF
GO

-- --- Jugendring - Adresse verknüpfen (Handbuch) (1) ---
SET IDENTITY_INSERT [dbo].[PersAdr] ON
IF NOT EXISTS (SELECT 1 FROM [dbo].[PersAdr] WHERE [PersAdr_ID] = 801) INSERT [dbo].[PersAdr] ([PersAdr_ID], [JUR_ID], [Adr_ID], [PersAdr_Quelle], [PersAdr_Hinweistext], [PersAdr_Anlagedatum], [PersAdr_angelegt_durch], [PersAdr_Letzte_Änderung], [PersAdr_geändert_durch]) VALUES (801, 801, 6801, N'Beispieldaten', N'Beispieldaten für das Handbuch', CONVERT(date, GETDATE()), 1, CONVERT(date, GETDATE()), 1)
GO
SET IDENTITY_INSERT [dbo].[PersAdr] OFF
GO

-- --- Jugendring - Rufnummer (Handbuch) (1) ---
SET IDENTITY_INSERT [dbo].[Rufnummern] ON
IF NOT EXISTS (SELECT 1 FROM [dbo].[Rufnummern] WHERE [Tel_ID] = 801) INSERT [dbo].[Rufnummern] ([Tel_ID], [Tel_Landesvorwahl], [Tel_Vorwahl], [Tel_Rufnummer], [Tel_Dienstlich], [Tel_Aktuell], [Tel_Anlagedatum], [Tel_angelegt_durch], [Tel_Letzte_Änderung], [Tel_geändert_durch]) VALUES (801, N'0049', N'0777', N'123450', 1, 1, CONVERT(date, GETDATE()), 1, CONVERT(date, GETDATE()), 1)
GO
SET IDENTITY_INSERT [dbo].[Rufnummern] OFF
GO

-- --- Jugendring - Rufnummer verknüpfen (Handbuch) (1) ---
SET IDENTITY_INSERT [dbo].[PersTel] ON
IF NOT EXISTS (SELECT 1 FROM [dbo].[PersTel] WHERE [PersTel_ID] = 801) INSERT [dbo].[PersTel] ([PersTel_ID], [JUR_ID], [Tel_ID], [PersTel_Quelle], [PersTel_Hinweistext], [PersTel_Anlagedatum], [PersTel_angelegt_durch], [PersTel_Letzte_Änderung], [PersTel_geändert_durch]) VALUES (801, 801, 801, N'Beispieldaten', N'Beispieldaten für das Handbuch', CONVERT(date, GETDATE()), 1, CONVERT(date, GETDATE()), 1)
GO
SET IDENTITY_INSERT [dbo].[PersTel] OFF
GO

-- --- Jugendring - E-Mail-Adresse (Handbuch) (1) ---
SET IDENTITY_INSERT [dbo].[Emailadressen] ON
IF NOT EXISTS (SELECT 1 FROM [dbo].[Emailadressen] WHERE [Email_ID] = 801) INSERT [dbo].[Emailadressen] ([Email_ID], [Email_Adresse], [Email_Dienstlich], [Email_Aktuell], [Email_Anlagedatum], [Email_angelegt_durch], [Email_Letzte_Änderung], [Email_geändert_durch]) VALUES (801, N'kreisjugendring@example.org', 1, 1, CONVERT(date, GETDATE()), 1, CONVERT(date, GETDATE()), 1)
GO
SET IDENTITY_INSERT [dbo].[Emailadressen] OFF
GO

-- --- Jugendring - E-Mail verknüpfen (Handbuch) (1) ---
SET IDENTITY_INSERT [dbo].[PersEmail] ON
IF NOT EXISTS (SELECT 1 FROM [dbo].[PersEmail] WHERE [PersEmail_ID] = 801) INSERT [dbo].[PersEmail] ([PersEmail_ID], [JUR_ID], [Email_ID], [PersEmail_Quelle], [PersEmail_Hinweistext], [PersEmail_Anlagedatum], [PersEmail_angelegt_durch], [PersEmail_Letzte_Änderung], [PersEmail_geändert_durch]) VALUES (801, 801, 801, N'Beispieldaten', N'Beispieldaten für das Handbuch', CONVERT(date, GETDATE()), 1, CONVERT(date, GETDATE()), 1)
GO
SET IDENTITY_INSERT [dbo].[PersEmail] OFF
GO

-- --- Freizeit - weitere Veranstalter (Handbuch) (1) ---
SET IDENTITY_INSERT [dbo].[FZVER] ON
IF NOT EXISTS (SELECT 1 FROM [dbo].[FZVER] WHERE [FZVER_ID] = 801) INSERT [dbo].[FZVER] ([FZVER_ID], [FZ_ID], [VER_ID], [FZVER_Anlagedatum], [FZVER_angelegt_durch]) VALUES (801, 1001, 2, CONVERT(date, GETDATE()), 1)
GO
SET IDENTITY_INSERT [dbo].[FZVER] OFF
GO

-- --- Freizeit - Konto (Handbuch) (1) ---
SET IDENTITY_INSERT [dbo].[Konten] ON
IF NOT EXISTS (SELECT 1 FROM [dbo].[Konten] WHERE [Kto_ID] = 706) INSERT [dbo].[Konten] ([Kto_ID], [Kto_Nr], [Kto_IBAN], [Kto_Bank], [Kto_Bank_Ort], [Kto_BLZ], [Kto_aktuell], [Kto_Zusatz], [Kto_Anlagedatum], [Kto_angelegt_durch], [Kto_Letzte_Änderung], [Kto_geändert_durch], [Kto_Inhaber]) VALUES (706, N'0000777001', N'DE07370400440000777001', N'Beispielbank', N'Musterstadt', N'37040044', 1, N'Beispieldaten für das Handbuch', CONVERT(date, GETDATE()), 1, CONVERT(date, GETDATE()), 1, N'Sommerfreizeit am See')
GO
SET IDENTITY_INSERT [dbo].[Konten] OFF
GO

-- --- Freizeit - Konto verknüpfen (Handbuch) (1) ---
SET IDENTITY_INSERT [dbo].[PersKto] ON
IF NOT EXISTS (SELECT 1 FROM [dbo].[PersKto] WHERE [PersKto_ID] = 706) INSERT [dbo].[PersKto] ([PersKto_ID], [FZ_ID], [Kto_ID], [PersKto_Anlagedatum], [PersKto_angelegt_durch], [PersKto_Letzte_Änderung], [PersKto_geändert_durch]) VALUES (706, 1001, 706, CONVERT(date, GETDATE()), 1, CONVERT(date, GETDATE()), 1)
GO
SET IDENTITY_INSERT [dbo].[PersKto] OFF
GO

-- --- Freizeit - Dokumente (Handbuch) (3) ---
SET IDENTITY_INSERT [dbo].[Dokumentenspeicher] ON
IF NOT EXISTS (SELECT 1 FROM [dbo].[Dokumentenspeicher] WHERE [DS_ID] = 801) INSERT [dbo].[Dokumentenspeicher] ([DS_ID], [FZ_ID], [FZ_Versand], [DS_Verwendungszweck], [DS_Dokument], [DS_Dateiname], [DS_Dateiendung], [DS_Anlagedatum], [DS_angelegt_durch], [DS_Letzte_Änderung], [DS_geändert_durch]) VALUES (801, 1001, 1, 200, 0x426569737069656C646F6B756D656E74205061636B6C6973746520536F6D6D6572667265697A656974, N'Packliste Sommerfreizeit', N'pdf', CONVERT(date, GETDATE()), 1, CONVERT(date, GETDATE()), 1)
IF NOT EXISTS (SELECT 1 FROM [dbo].[Dokumentenspeicher] WHERE [DS_ID] = 802) INSERT [dbo].[Dokumentenspeicher] ([DS_ID], [FZ_ID], [FZ_Versand], [DS_Verwendungszweck], [DS_Dokument], [DS_Dateiname], [DS_Dateiendung], [DS_Anlagedatum], [DS_angelegt_durch], [DS_Letzte_Änderung], [DS_geändert_durch]) VALUES (802, 1001, 1, 200, 0x426569737069656C646F6B756D656E74205465696C6E65686D657273636872656962656E, N'Teilnehmerschreiben', N'pdf', CONVERT(date, GETDATE()), 1, CONVERT(date, GETDATE()), 1)
IF NOT EXISTS (SELECT 1 FROM [dbo].[Dokumentenspeicher] WHERE [DS_ID] = 803) INSERT [dbo].[Dokumentenspeicher] ([DS_ID], [FZ_ID], [FZ_Versand], [DS_Verwendungszweck], [DS_Dokument], [DS_Dateiname], [DS_Dateiendung], [DS_Anlagedatum], [DS_angelegt_durch], [DS_Letzte_Änderung], [DS_geändert_durch]) VALUES (803, 1001, 0, 100, 0x426569737069656C646F6B756D656E7420546974656C62696C6420536F6D6D6572667265697A656974, N'Titelbild Sommerfreizeit', N'jpg', CONVERT(date, GETDATE()), 1, CONVERT(date, GETDATE()), 1)
GO
SET IDENTITY_INSERT [dbo].[Dokumentenspeicher] OFF
GO

-- --- Gemeinde/Organisation - Adressen (Handbuch) (2) ---
SET IDENTITY_INSERT [dbo].[Adressen] ON
IF NOT EXISTS (SELECT 1 FROM [dbo].[Adressen] WHERE [Adr_ID] = 6802) INSERT [dbo].[Adressen] ([Adr_ID], [Adr_Straße], [Adr_Nr_von], [Adr_PLZ], [Adr_Ort], [Adr_Land], [Adr_aktuell], [Adr_Bundesland_Schlüssel], [Adr_Bundesland_Klartext], [Adr_Kreis_Schlüssel], [Adr_Kreis_Klartext], [Adr_Gemeinde_Schlüssel], [Adr_Gemeinde_Klartext], [Adr_Quelle], [Adr_Anlagedatum], [Adr_angelegt_durch], [Adr_Letzte_Änderung], [Adr_geändert_durch]) VALUES (6802, N'Kirchplatz', 2, N'77777', N'Musterstadt', N'Deutschland', 1, N'08', N'Baden-Württemberg', N'08999', N'Musterkreis', N'08999001', N'Musterstadt', N'Beispieldaten', CONVERT(date, GETDATE()), 1, CONVERT(date, GETDATE()), 1)
IF NOT EXISTS (SELECT 1 FROM [dbo].[Adressen] WHERE [Adr_ID] = 6803) INSERT [dbo].[Adressen] ([Adr_ID], [Adr_Straße], [Adr_Nr_von], [Adr_PLZ], [Adr_Ort], [Adr_Land], [Adr_aktuell], [Adr_Bundesland_Schlüssel], [Adr_Bundesland_Klartext], [Adr_Kreis_Schlüssel], [Adr_Kreis_Klartext], [Adr_Gemeinde_Schlüssel], [Adr_Gemeinde_Klartext], [Adr_Quelle], [Adr_Anlagedatum], [Adr_angelegt_durch], [Adr_Letzte_Änderung], [Adr_geändert_durch]) VALUES (6803, N'Stiftungsweg', 3, N'77777', N'Musterstadt', N'Deutschland', 1, N'08', N'Baden-Württemberg', N'08999', N'Musterkreis', N'08999001', N'Musterstadt', N'Beispieldaten', CONVERT(date, GETDATE()), 1, CONVERT(date, GETDATE()), 1)
GO
SET IDENTITY_INSERT [dbo].[Adressen] OFF
GO

-- --- Gemeinde/Organisation - Adressen verknüpfen (Handbuch) (2) ---
SET IDENTITY_INSERT [dbo].[PersAdr] ON
IF NOT EXISTS (SELECT 1 FROM [dbo].[PersAdr] WHERE [PersAdr_ID] = 802) INSERT [dbo].[PersAdr] ([PersAdr_ID], [Gmd_ID], [Org_ID], [Adr_ID], [PersAdr_Quelle], [PersAdr_Hinweistext], [PersAdr_Anlagedatum], [PersAdr_angelegt_durch], [PersAdr_Letzte_Änderung], [PersAdr_geändert_durch]) VALUES (802, 5001, NULL, 6802, N'Beispieldaten', N'Beispieldaten für das Handbuch', CONVERT(date, GETDATE()), 1, CONVERT(date, GETDATE()), 1)
IF NOT EXISTS (SELECT 1 FROM [dbo].[PersAdr] WHERE [PersAdr_ID] = 803) INSERT [dbo].[PersAdr] ([PersAdr_ID], [Gmd_ID], [Org_ID], [Adr_ID], [PersAdr_Quelle], [PersAdr_Hinweistext], [PersAdr_Anlagedatum], [PersAdr_angelegt_durch], [PersAdr_Letzte_Änderung], [PersAdr_geändert_durch]) VALUES (803, NULL, 901, 6803, N'Beispieldaten', N'Beispieldaten für das Handbuch', CONVERT(date, GETDATE()), 1, CONVERT(date, GETDATE()), 1)
GO
SET IDENTITY_INSERT [dbo].[PersAdr] OFF
GO

-- --- Gemeinde/Organisation/Verband - Rufnummern (Handbuch) (3) ---
SET IDENTITY_INSERT [dbo].[Rufnummern] ON
IF NOT EXISTS (SELECT 1 FROM [dbo].[Rufnummern] WHERE [Tel_ID] = 802) INSERT [dbo].[Rufnummern] ([Tel_ID], [Tel_Landesvorwahl], [Tel_Vorwahl], [Tel_Rufnummer], [Tel_Dienstlich], [Tel_Aktuell], [Tel_Anlagedatum], [Tel_angelegt_durch], [Tel_Letzte_Änderung], [Tel_geändert_durch]) VALUES (802, N'0049', N'0777', N'234560', 1, 1, CONVERT(date, GETDATE()), 1, CONVERT(date, GETDATE()), 1)
IF NOT EXISTS (SELECT 1 FROM [dbo].[Rufnummern] WHERE [Tel_ID] = 803) INSERT [dbo].[Rufnummern] ([Tel_ID], [Tel_Landesvorwahl], [Tel_Vorwahl], [Tel_Rufnummer], [Tel_Dienstlich], [Tel_Aktuell], [Tel_Anlagedatum], [Tel_angelegt_durch], [Tel_Letzte_Änderung], [Tel_geändert_durch]) VALUES (803, N'0049', N'0777', N'345670', 1, 1, CONVERT(date, GETDATE()), 1, CONVERT(date, GETDATE()), 1)
IF NOT EXISTS (SELECT 1 FROM [dbo].[Rufnummern] WHERE [Tel_ID] = 804) INSERT [dbo].[Rufnummern] ([Tel_ID], [Tel_Landesvorwahl], [Tel_Vorwahl], [Tel_Rufnummer], [Tel_Dienstlich], [Tel_Aktuell], [Tel_Anlagedatum], [Tel_angelegt_durch], [Tel_Letzte_Änderung], [Tel_geändert_durch]) VALUES (804, N'0049', N'0777', N'456780', 1, 1, CONVERT(date, GETDATE()), 1, CONVERT(date, GETDATE()), 1)
GO
SET IDENTITY_INSERT [dbo].[Rufnummern] OFF
GO

-- --- Gemeinde/Organisation/Verband - Rufnummern verknüpfen (Handbuch) (3) ---
SET IDENTITY_INSERT [dbo].[PersTel] ON
IF NOT EXISTS (SELECT 1 FROM [dbo].[PersTel] WHERE [PersTel_ID] = 802) INSERT [dbo].[PersTel] ([PersTel_ID], [Gmd_ID], [VER_ID], [Org_ID], [Tel_ID], [PersTel_Quelle], [PersTel_Hinweistext], [PersTel_Anlagedatum], [PersTel_angelegt_durch], [PersTel_Letzte_Änderung], [PersTel_geändert_durch]) VALUES (802, 5001, NULL, NULL, 802, N'Beispieldaten', N'Beispieldaten für das Handbuch', CONVERT(date, GETDATE()), 1, CONVERT(date, GETDATE()), 1)
IF NOT EXISTS (SELECT 1 FROM [dbo].[PersTel] WHERE [PersTel_ID] = 803) INSERT [dbo].[PersTel] ([PersTel_ID], [Gmd_ID], [VER_ID], [Org_ID], [Tel_ID], [PersTel_Quelle], [PersTel_Hinweistext], [PersTel_Anlagedatum], [PersTel_angelegt_durch], [PersTel_Letzte_Änderung], [PersTel_geändert_durch]) VALUES (803, NULL, NULL, 901, 803, N'Beispieldaten', N'Beispieldaten für das Handbuch', CONVERT(date, GETDATE()), 1, CONVERT(date, GETDATE()), 1)
IF NOT EXISTS (SELECT 1 FROM [dbo].[PersTel] WHERE [PersTel_ID] = 804) INSERT [dbo].[PersTel] ([PersTel_ID], [Gmd_ID], [VER_ID], [Org_ID], [Tel_ID], [PersTel_Quelle], [PersTel_Hinweistext], [PersTel_Anlagedatum], [PersTel_angelegt_durch], [PersTel_Letzte_Änderung], [PersTel_geändert_durch]) VALUES (804, NULL, 1, NULL, 804, N'Beispieldaten', N'Beispieldaten für das Handbuch', CONVERT(date, GETDATE()), 1, CONVERT(date, GETDATE()), 1)
GO
SET IDENTITY_INSERT [dbo].[PersTel] OFF
GO

-- --- Gemeinde/Organisation/Verband - E-Mail-Adressen (Handbuch) (3) ---
SET IDENTITY_INSERT [dbo].[Emailadressen] ON
IF NOT EXISTS (SELECT 1 FROM [dbo].[Emailadressen] WHERE [Email_ID] = 802) INSERT [dbo].[Emailadressen] ([Email_ID], [Email_Adresse], [Email_Dienstlich], [Email_Aktuell], [Email_Anlagedatum], [Email_angelegt_durch], [Email_Letzte_Änderung], [Email_geändert_durch]) VALUES (802, N'gemeinde.muster@example.org', 1, 1, CONVERT(date, GETDATE()), 1, CONVERT(date, GETDATE()), 1)
IF NOT EXISTS (SELECT 1 FROM [dbo].[Emailadressen] WHERE [Email_ID] = 803) INSERT [dbo].[Emailadressen] ([Email_ID], [Email_Adresse], [Email_Dienstlich], [Email_Aktuell], [Email_Anlagedatum], [Email_angelegt_durch], [Email_Letzte_Änderung], [Email_geändert_durch]) VALUES (803, N'stiftung@example.org', 1, 1, CONVERT(date, GETDATE()), 1, CONVERT(date, GETDATE()), 1)
IF NOT EXISTS (SELECT 1 FROM [dbo].[Emailadressen] WHERE [Email_ID] = 804) INSERT [dbo].[Emailadressen] ([Email_ID], [Email_Adresse], [Email_Dienstlich], [Email_Aktuell], [Email_Anlagedatum], [Email_angelegt_durch], [Email_Letzte_Änderung], [Email_geändert_durch]) VALUES (804, N'verband@example.org', 1, 1, CONVERT(date, GETDATE()), 1, CONVERT(date, GETDATE()), 1)
GO
SET IDENTITY_INSERT [dbo].[Emailadressen] OFF
GO

-- --- Gemeinde/Organisation/Verband - E-Mail verknüpfen (Handbuch) (3) ---
SET IDENTITY_INSERT [dbo].[PersEmail] ON
IF NOT EXISTS (SELECT 1 FROM [dbo].[PersEmail] WHERE [PersEmail_ID] = 802) INSERT [dbo].[PersEmail] ([PersEmail_ID], [Gmd_ID], [VER_ID], [Org_ID], [Email_ID], [PersEmail_Quelle], [PersEmail_Hinweistext], [PersEmail_Anlagedatum], [PersEmail_angelegt_durch], [PersEmail_Letzte_Änderung], [PersEmail_geändert_durch]) VALUES (802, 5001, NULL, NULL, 802, N'Beispieldaten', N'Beispieldaten für das Handbuch', CONVERT(date, GETDATE()), 1, CONVERT(date, GETDATE()), 1)
IF NOT EXISTS (SELECT 1 FROM [dbo].[PersEmail] WHERE [PersEmail_ID] = 803) INSERT [dbo].[PersEmail] ([PersEmail_ID], [Gmd_ID], [VER_ID], [Org_ID], [Email_ID], [PersEmail_Quelle], [PersEmail_Hinweistext], [PersEmail_Anlagedatum], [PersEmail_angelegt_durch], [PersEmail_Letzte_Änderung], [PersEmail_geändert_durch]) VALUES (803, NULL, NULL, 901, 803, N'Beispieldaten', N'Beispieldaten für das Handbuch', CONVERT(date, GETDATE()), 1, CONVERT(date, GETDATE()), 1)
IF NOT EXISTS (SELECT 1 FROM [dbo].[PersEmail] WHERE [PersEmail_ID] = 804) INSERT [dbo].[PersEmail] ([PersEmail_ID], [Gmd_ID], [VER_ID], [Org_ID], [Email_ID], [PersEmail_Quelle], [PersEmail_Hinweistext], [PersEmail_Anlagedatum], [PersEmail_angelegt_durch], [PersEmail_Letzte_Änderung], [PersEmail_geändert_durch]) VALUES (804, NULL, 1, NULL, 804, N'Beispieldaten', N'Beispieldaten für das Handbuch', CONVERT(date, GETDATE()), 1, CONVERT(date, GETDATE()), 1)
GO
SET IDENTITY_INSERT [dbo].[PersEmail] OFF
GO

-- --- Gemeinde/Organisation - Konten (Handbuch) (2) ---
SET IDENTITY_INSERT [dbo].[Konten] ON
IF NOT EXISTS (SELECT 1 FROM [dbo].[Konten] WHERE [Kto_ID] = 707) INSERT [dbo].[Konten] ([Kto_ID], [Kto_Nr], [Kto_IBAN], [Kto_Bank], [Kto_Bank_Ort], [Kto_BLZ], [Kto_aktuell], [Kto_Zusatz], [Kto_Anlagedatum], [Kto_angelegt_durch], [Kto_Letzte_Änderung], [Kto_geändert_durch], [Kto_Inhaber]) VALUES (707, N'0000777002', N'DE77370400440000777002', N'Beispielbank', N'Musterstadt', N'37040044', 1, N'Beispieldaten für das Handbuch', CONVERT(date, GETDATE()), 1, CONVERT(date, GETDATE()), 1, N'Beispielgemeinde')
IF NOT EXISTS (SELECT 1 FROM [dbo].[Konten] WHERE [Kto_ID] = 708) INSERT [dbo].[Konten] ([Kto_ID], [Kto_Nr], [Kto_IBAN], [Kto_Bank], [Kto_Bank_Ort], [Kto_BLZ], [Kto_aktuell], [Kto_Zusatz], [Kto_Anlagedatum], [Kto_angelegt_durch], [Kto_Letzte_Änderung], [Kto_geändert_durch], [Kto_Inhaber]) VALUES (708, N'0000777003', N'DE50370400440000777003', N'Beispielbank', N'Musterstadt', N'37040044', 1, N'Beispieldaten für das Handbuch', CONVERT(date, GETDATE()), 1, CONVERT(date, GETDATE()), 1, N'Musterstiftung')
GO
SET IDENTITY_INSERT [dbo].[Konten] OFF
GO

-- --- Gemeinde/Organisation - Konten verknüpfen (Handbuch) (2) ---
SET IDENTITY_INSERT [dbo].[PersKto] ON
IF NOT EXISTS (SELECT 1 FROM [dbo].[PersKto] WHERE [PersKto_ID] = 707) INSERT [dbo].[PersKto] ([PersKto_ID], [Gmd_ID], [Org_ID], [Kto_ID], [PersKto_Anlagedatum], [PersKto_angelegt_durch], [PersKto_Letzte_Änderung], [PersKto_geändert_durch]) VALUES (707, 5001, NULL, 707, CONVERT(date, GETDATE()), 1, CONVERT(date, GETDATE()), 1)
IF NOT EXISTS (SELECT 1 FROM [dbo].[PersKto] WHERE [PersKto_ID] = 708) INSERT [dbo].[PersKto] ([PersKto_ID], [Gmd_ID], [Org_ID], [Kto_ID], [PersKto_Anlagedatum], [PersKto_angelegt_durch], [PersKto_Letzte_Änderung], [PersKto_geändert_durch]) VALUES (708, NULL, 901, 708, CONVERT(date, GETDATE()), 1, CONVERT(date, GETDATE()), 1)
GO
SET IDENTITY_INSERT [dbo].[PersKto] OFF
GO

-- --- Gemeinde/Organisation - Spenden (Handbuch) (2) ---
SET IDENTITY_INSERT [dbo].[Buchungen] ON
IF NOT EXISTS (SELECT 1 FROM [dbo].[Buchungen] WHERE [BU_ID] = 8002) INSERT [dbo].[Buchungen] ([BU_ID], [BUA_ID], [Gmd_ID], [Org_ID], [BU_Datum], [BU_Betrag], [BU_Text], [BU_Anlagedatum], [BU_angelegt_durch], [BU_Letzte_Änderung], [BU_geändert_durch]) VALUES (8002, 21, 5001, NULL, DATEADD(DAY, -30, CONVERT(date, GETDATE())), 200, N'Spende Beispielgemeinde', CONVERT(date, GETDATE()), 1, CONVERT(date, GETDATE()), 1)
IF NOT EXISTS (SELECT 1 FROM [dbo].[Buchungen] WHERE [BU_ID] = 8003) INSERT [dbo].[Buchungen] ([BU_ID], [BUA_ID], [Gmd_ID], [Org_ID], [BU_Datum], [BU_Betrag], [BU_Text], [BU_Anlagedatum], [BU_angelegt_durch], [BU_Letzte_Änderung], [BU_geändert_durch]) VALUES (8003, 21, NULL, 901, DATEADD(DAY, -30, CONVERT(date, GETDATE())), 300, N'Spende Musterstiftung', CONVERT(date, GETDATE()), 1, CONVERT(date, GETDATE()), 1)
GO
SET IDENTITY_INSERT [dbo].[Buchungen] OFF
GO

-- --- Person - Jugendring (Handbuch) (1) ---
SET IDENTITY_INSERT [dbo].[PersJUR] ON
IF NOT EXISTS (SELECT 1 FROM [dbo].[PersJUR] WHERE [PersJUR_ID] = 803) INSERT [dbo].[PersJUR] ([PersJUR_ID], [Pers_ID], [JUR_ID], [PersJUR_Hauptamtlich], [PersJUR_Funktion], [PersJUR_VER_Vertreter], [PersJUR_aktuell], [PersJUR_Vertreter_seit], [PersJUR_Zusatz], [PersJUR_Anlagedatum], [PersJUR_angelegt_durch], [PersJUR_Letzte_Änderung], [PersJUR_geändert_durch]) VALUES (803, 4001, 802, 0, N'Delegierter', 1, 1, DATEADD(DAY, -400, CONVERT(date, GETDATE())), N'Beispieldaten für das Handbuch', CONVERT(date, GETDATE()), 1, CONVERT(date, GETDATE()), 1)
GO
SET IDENTITY_INSERT [dbo].[PersJUR] OFF
GO

-- --- Person - Spende (Handbuch) (1) ---
SET IDENTITY_INSERT [dbo].[Buchungen] ON
IF NOT EXISTS (SELECT 1 FROM [dbo].[Buchungen] WHERE [BU_ID] = 8010) INSERT [dbo].[Buchungen] ([BU_ID], [BUA_ID], [Pers_ID], [BU_Datum], [BU_Betrag], [BU_Text], [BU_Anlagedatum], [BU_angelegt_durch], [BU_Letzte_Änderung], [BU_geändert_durch]) VALUES (8010, 21, 4001, DATEADD(DAY, -20, CONVERT(date, GETDATE())), 50, N'Spende Robin Beispiel', CONVERT(date, GETDATE()), 1, CONVERT(date, GETDATE()), 1)
GO
SET IDENTITY_INSERT [dbo].[Buchungen] OFF
GO

-- Sara Vorlage ist Freizeitleiterin der Freizeit 1004 (Mailversand der Freizeitlisten)
UPDATE [dbo].[PersFZ] SET [PersFZ_Freizeitleiter] = 1 WHERE [PersFZ_ID] = 7017 AND [PersFZ_Freizeitleiter] = 0
GO
