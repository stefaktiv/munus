/*****************************************************************************
 * Munus - Testdaten für die Bilder des Handbuchs nachtragen (bestehende Datenbank)
 *
 * Gleiche Daten wie am Ende von munus_testdaten.sql: Robin Beispiel (4001) mit Konto,
 * Beziehung, Qualifikation und Führungszeugnis, eine Gruppe zur Freizeit 1001
 * (dazu wird bei der Freizeit die Arbeit mit Gruppen eingeschaltet).
 * Erfundene Werte. Jede Zeile wird nur eingefügt, wenn ihre ID noch fehlt.
 * Kann mehrfach ausgeführt werden.
 *****************************************************************************/
GO

USE [Munus]
GO
SET NOCOUNT ON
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

-- Die Freizeit 1001 zeigt die Reiter Gruppen, weitere Veranstalter und Konto im Freizeit Menü
UPDATE [dbo].[Freizeiten] SET [FZ_Gruppen] = 1, [FZ_weitere_Veranstalter] = 1, [FZ_separates_Konto] = 1 WHERE [FZ_ID] = 1001
GO
