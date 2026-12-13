USE [Munus]
GO
/****** Objekt:  StoredProcedure [dbo].[Prod_Update_Freizeit]    Skriptdatum: 14.11.2026 23:19:07 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

CREATE PROCEDURE [dbo].[Prod_Update_Freizeit]

	@intFZ_ID							int					= 0,	-- 1
	@intVER_ID							int					= NULL, -- 2
	@intBUK_ID_Einnahmen				int					= NULL, -- 3
	@intBUK_ID_Ausgaben					int					= NULL,	-- 4
	@intFZ_Profil						int					= NULL,	-- 5
	@intFZ_Art							nvarchar(255)		= NULL,	-- 6
	@intQF_Art							int					= NULL,	-- 7
	@intFZ_Status						int					= NULL, -- 8
	@intFZ_Logo							int					= NULL, -- 9
	@strFZ_Ort							nvarchar(50)		= NULL,	-- 10
	@strFZ_Land							nvarchar(50)		= NULL,	-- 11
	@strFZ_Abfahrtsort					nvarchar(100)		= NULL,	-- 12
	@strFZ_Anreise						nvarchar(100)		= NULL,	-- 13
	@intFZ_Alter_min					int					= NULL,	-- 14
	@intFZ_Alter_max					int					= NULL,	-- 15
	@dFZ_Beginn							datetime			= NULL,	-- 16
	@dFZ_Ende							datetime			= NULL,	-- 17
	@dFZ_Anmeldeschluss					datetime			= NULL,	-- 18
	@intFZ_Preis						money				= NULL,
	@intFZ_Anzahlung					money				= NULL,
	@intFZ_Mitarbeiterpreis				money				= NULL,
	@strFZ_Preis_Info					nvarchar(255)		= NULL,	-- NEU 2
	@bFZ_Frühbucherrabatt				bit					= NULL,
	@dFZ_Frühbucherrabatt_Datum			datetime			= NULL,
	@intFZ_Frühbucherrabatt_Preis		money				= NULL,
	@bFZ_Gruppenrabatt					bit					= NULL,
	@intFZ_Gruppenrabatt_Preis			money				= NULL,
	@intFZ_TN_max						int					= NULL,
	@intFZ_TN_min						int					= NULL,
	@bFZ_TN_Geschlecht_egal				bit					= NULL,
	@intFZ_TN_max_männlich				int					= NULL,
	@intFZ_TN_max_weiblich				int					= NULL,
	@strFZ_Titel						nvarchar(255)		= NULL,
	@strFZ_Titel_Geschlecht				nvarchar(50)		= NULL,
	@strFZ_Titel_Zusatz					nvarchar(255)		= NULL,		-- NEU
	@strFZ_Leitung						nvarchar(100)		= NULL,		-- NEU
	@strFZ_Beschreibung					nvarchar(MAX)		= NULL,
	@strFZ_Leistungen					nvarchar(255)		= NULL,		-- NEU
	@strFZ_Leistungen_extern			nvarchar(255)		= NULL,		-- NEU
	@intFZ_Bestätigungsart				int					= NULL,
	@bFZ_Gruppen						bit					= NULL,
	@bFZ_Schwimmbadbesuch				bit					= NULL,
	@bFZ_Führungszeugnis_erforderlich	bit					= NULL,
	@bFZ_weitere_Veranstalter			bit					= NULL,
	@bFZ_separates_Konto				bit					= NULL,
	@bFZ_online							bit					= NULL,
	@dFZ_online_am						datetime			= NULL,
	@intFZ_online_durch					int		= NULL,
	@strFZ_online_URL					nvarchar(255)		= NULL,
	@bFZ_online_Mail_VER				bit					= NULL,
	@bFZ_online_Mail_TN					bit					= NULL,
	@bFZ_online_Status_Person			bit					= NULL,
	@bFZ_online_Gruppe					bit					= NULL,
	@bFZ_online_Pflichtfeldreduzierung	bit					= NULL,
	@bFZ_online_Geschwisterrabatt		bit					= NULL,
	@bFZ_online_Optionsfeld_1           bit					= NULL,
	@strFZ_online_Optionsfeld_1_Beschr	nvarchar(100)		= NULL,
	@bFZ_online_Optionsfeld_2			bit					= NULL,
	@strFZ_online_Optionsfeld_2_Beschr	nvarchar(100)		= NULL,
	@bFZ_online_Optionsfeld_3			bit					= NULL,
	@strFZ_online_Optionsfeld_3_Beschr	nvarchar(100)		= NULL,
	@bFZ_online_Einzelanmeldung			bit					= NULL,
	@bFZ_online_Gruppenanmeldung		bit					= NULL,
	@bFZ_online_Fahrgemeinschaften		bit					= NULL,
	@strFZ_online_MA_ZC					nvarchar(20)		= NULL,
	@strFZ_online_Zusatztext_1			nvarchar(255)		= NULL,
	@strFZ_online_Zusatztext_2			nvarchar(255)		= NULL,
	@strFZ_online_Zusatztext_3			nvarchar(255)		= NULL,
	@strFZ_online_Zusatztext_4			nvarchar(255)		= NULL,
	@strFZ_online_Zusatztext_5			nvarchar(255)		= NULL,
	@strFZ_online_Zusatztext_6			nvarchar(255)		= NULL,
	@intBenutzer_ID						int					= NULL,
	@intAufrufart						int					= 1,
	@strFZ_online_MA_Code				nvarchar(16)		= NULL		-- Mitarbeitercode für die Anmeldung (App); am Ende, damit Aufrufe mit Positionsparametern gültig bleiben




AS  





IF  @intFZ_ID = 0
    RETURN

IF	@intBenutzer_ID = 0
	RETURN




-- Es sollen nur die übergebenen Werte zurückgegeben werden
IF	@intAufrufart = -1

	BEGIN
	SELECT	@intFZ_ID AS FZ_ID, @intVER_ID AS VER_ID, @intBUK_ID_Einnahmen AS BUK_ID_Einnahmen, 
			@intBUK_ID_Ausgaben AS BUK_ID_Ausgaben, @intFZ_Profil AS FZ_Profil, 
			@intFZ_Art AS FZ_Art, @intQF_Art AS QF_Art, @intFZ_Status AS FZ_Status, 
			@intFZ_Logo AS FZ_Logo, @strFZ_Ort AS FZ_Ort, @strFZ_Land AS FZ_Land, 
			@strFZ_Abfahrtsort AS FZ_Abfahrtsort, @strFZ_Anreise AS FZ_Anreise, 
			@intFZ_Alter_min AS FZ_Alter_min, @intFZ_Alter_max AS FZ_Alter_max, 
			@dFZ_Beginn AS FZ_Beginn, @dFZ_Ende AS FZ_Ende, @dFZ_Anmeldeschluss AS FZ_Anmeldeschluss, 
			@intFZ_Preis AS FZ_Preis, @intFZ_Anzahlung AS FZ_Anzahlung, 
			@intFZ_Mitarbeiterpreis AS FZ_Mitarbeiterpreis, @strFZ_Preis_Info AS FZ_Preis_Info, 
			@bFZ_Frühbucherrabatt AS FZ_Frühbucherrabatt, @dFZ_Frühbucherrabatt_Datum AS FZ_Frühbucherrabatt_Datum, 
			@intFZ_Frühbucherrabatt_Preis AS FZ_Frühbucherrabatt_Preis, 
			@bFZ_Gruppenrabatt AS FZ_Gruppenrabatt, @intFZ_Gruppenrabatt_Preis AS FZ_Gruppenrabatt_Preis, 
			@intFZ_TN_max AS FZ_TN_max, @intFZ_TN_min AS FZ_TN_min, @bFZ_TN_Geschlecht_egal AS FZ_TN_Geschlecht_egal, 
			@intFZ_TN_max_männlich AS FZ_TN_max_männlich, @intFZ_TN_max_weiblich AS FZ_TN_max_weiblich, 
			@strFZ_Titel AS FZ_Titel, @strFZ_Titel_Geschlecht AS FZ_Titel_Geschlecht, 
			@strFZ_Titel_Zusatz AS FZ_Titel_Zusatz, @strFZ_Leitung AS FZ_Leitung,
			@strFZ_Beschreibung AS FZ_Beschreibung, 
			@strFZ_Leistungen AS FZ_Leistungen, @strFZ_Leistungen_extern AS FZ_Leistungen_extern, 
			@intFZ_Bestätigungsart AS FZ_Bestätigungsart, @bFZ_Gruppen AS FZ_Gruppen, 
			@bFZ_Schwimmbadbesuch AS FZ_Schwimmbadbesuch, @bFZ_Führungszeugnis_erforderlich AS FZ_Führungszeugnis_erforderlich, 
			@bFZ_weitere_Veranstalter AS FZ_weitere_Veranstalter, @bFZ_separates_Konto AS FZ_separates_Konto, 
			@bFZ_online AS FZ_online, @dFZ_online_am AS FZ_online_am, @intFZ_online_durch AS FZ_online_durch, 
			@strFZ_online_URL AS FZ_online_URL, @bFZ_online_Mail_VER AS FZ_online_Mail_VER, 
			@bFZ_online_Mail_TN AS FZ_online_Mail_TN, @bFZ_online_Status_Person AS FZ_online_Status_Person, 
			@bFZ_online_Gruppe AS FZ_online_Gruppe, @bFZ_online_Pflichtfeldreduzierung AS FZ_online_Pflichtfeldreduzierung, 
			@bFZ_online_Geschwisterrabatt AS FZ_online_Geschwisterrabatt, @bFZ_online_Optionsfeld_1 AS FZ_online_Optionsfeld_1, 
			@strFZ_online_Optionsfeld_1_Beschr AS FZ_online_Optionsfeld_1_Beschr, 
			@bFZ_online_Optionsfeld_2 AS FZ_online_Optionsfeld_2, 
			@strFZ_online_Optionsfeld_2_Beschr AS FZ_online_Optionsfeld_2_Beschr, 
			@bFZ_online_Optionsfeld_3 AS FZ_online_Optionsfeld_3, @strFZ_online_Optionsfeld_3_Beschr AS FZ_online_Optionsfeld_3_Beschr, 
			@bFZ_online_Einzelanmeldung AS FZ_online_Einzelanmeldung, @bFZ_online_Gruppenanmeldung AS FZ_online_Gruppenanmeldung, 
			@bFZ_online_Fahrgemeinschaften AS FZ_online_Fahrgemeinschaften, @strFZ_online_MA_ZC AS FZ_online_MA_ZC, @strFZ_online_MA_Code AS FZ_online_MA_Code, 
			@strFZ_online_Zusatztext_1 AS FZ_online_Zusatztext_1, @strFZ_online_Zusatztext_2 AS FZ_online_Zusatztext_2, 
			@strFZ_online_Zusatztext_3 AS FZ_online_Zusatztext_3, @strFZ_online_Zusatztext_4 AS FZ_online_Zusatztext_4, 
			@strFZ_online_Zusatztext_5 AS FZ_online_Zusatztext_5, @strFZ_online_Zusatztext_6 AS FZ_online_Zusatztext_6, 
			@intBenutzer_ID AS Benutzer_ID, @intAufrufart AS Aufrufart

	RETURN
	END




-- Es sollen nur die übergebenen Werte geändert werden - Nullwerte werden ignoriert
IF	@intAufrufart = 1

	BEGIN

	UPDATE dbo.Freizeiten
                                      
	SET	VER_ID								= COALESCE(@intVER_ID, VER_ID), 
		BUK_ID_Einnahmen					= COALESCE(@intBUK_ID_Einnahmen, BUK_ID_Einnahmen), 
		BUK_ID_Ausgaben						= COALESCE(@intBUK_ID_Ausgaben, BUK_ID_Ausgaben), 
		FZ_Profil							= COALESCE(@intFZ_Profil, FZ_Profil),
		FZ_Art								= COALESCE(@intFZ_Art, FZ_Art), 
		QF_Art								= COALESCE(@intQF_Art, QF_Art), 
		FZ_Status							= COALESCE(@intFZ_Status, FZ_Status), 
		FZ_Logo								= COALESCE(@intFZ_Logo, FZ_Logo), 
		FZ_Ort								= COALESCE(@strFZ_Ort, FZ_Ort), 
		FZ_Land								= COALESCE(@strFZ_Land, FZ_Land), 
		FZ_Abfahrtsort						= COALESCE(@strFZ_Abfahrtsort, FZ_Abfahrtsort), 
		FZ_Anreise							= COALESCE(@strFZ_Anreise, FZ_Anreise),
		FZ_Alter_min						= COALESCE(@intFZ_Alter_min, FZ_Alter_min), 
		FZ_Alter_max						= COALESCE(@intFZ_Alter_max, FZ_Alter_max), 
		FZ_Beginn							= COALESCE(@dFZ_Beginn, FZ_Beginn), 
		FZ_Ende								= COALESCE(@dFZ_Ende, FZ_Ende), 
		FZ_Anmeldeschluss					= COALESCE(@dFZ_Anmeldeschluss, FZ_Anmeldeschluss),
		FZ_Preis							= COALESCE(@intFZ_Preis, FZ_Preis), 
		FZ_Anzahlung						= COALESCE(@intFZ_Anzahlung, FZ_Anzahlung), 
		FZ_Mitarbeiterpreis					= COALESCE(@intFZ_Mitarbeiterpreis, FZ_Mitarbeiterpreis), 
		FZ_Preis_Info						= COALESCE(@strFZ_Preis_Info, FZ_Preis_Info),
		FZ_Frühbucherrabatt					= COALESCE(@bFZ_Frühbucherrabatt, FZ_Frühbucherrabatt), 
		FZ_Frühbucherrabatt_Datum			= COALESCE(@dFZ_Frühbucherrabatt_Datum, FZ_Frühbucherrabatt_Datum), 
		FZ_Frühbucherrabatt_Preis			= COALESCE(@intFZ_Frühbucherrabatt_Preis, FZ_Frühbucherrabatt_Preis), 
		FZ_Gruppenrabatt					= COALESCE(@bFZ_Gruppenrabatt, FZ_Gruppenrabatt), 
		FZ_Gruppenrabatt_Preis				= COALESCE(@intFZ_Gruppenrabatt_Preis, FZ_Gruppenrabatt_Preis), 
		FZ_TN_max							= COALESCE(@intFZ_TN_max, FZ_TN_max), 
		FZ_TN_min							= COALESCE(@intFZ_TN_min, FZ_TN_min), 
		FZ_TN_Geschlecht_egal				= COALESCE(@bFZ_TN_Geschlecht_egal, FZ_TN_Geschlecht_egal), 
		FZ_TN_max_männlich					= COALESCE(@intFZ_TN_max_männlich, FZ_TN_max_männlich), 
		FZ_TN_max_weiblich					= COALESCE(@intFZ_TN_max_weiblich, FZ_TN_max_weiblich), 
		FZ_Titel							= COALESCE(@strFZ_Titel, FZ_Titel), 
		FZ_Titel_Geschlecht					= COALESCE(@strFZ_Titel_Geschlecht, FZ_Titel_Geschlecht), 
		FZ_Titel_Zusatz						= COALESCE(@strFZ_Titel_Zusatz, FZ_Titel_Zusatz),
		FZ_Leitung							= COALESCE(@strFZ_Leitung, FZ_Leitung),
		FZ_Beschreibung						= COALESCE(@strFZ_Beschreibung, FZ_Beschreibung), 
		FZ_Leistungen						= COALESCE(@strFZ_Leistungen, FZ_Leistungen), 
		FZ_Leistungen_extern				= COALESCE(@strFZ_Leistungen_extern, FZ_Leistungen_extern), 
		FZ_Bestätigungsart					= COALESCE(@intFZ_Bestätigungsart, FZ_Bestätigungsart), 
		FZ_Gruppen							= COALESCE(@bFZ_Gruppen, FZ_Gruppen), 
		FZ_Schwimmbadbesuch					= COALESCE(@bFZ_Schwimmbadbesuch, FZ_Schwimmbadbesuch),
		FZ_Führungszeugnis_erforderlich		= COALESCE(@bFZ_Führungszeugnis_erforderlich, FZ_Führungszeugnis_erforderlich), 
		FZ_weitere_Veranstalter				= COALESCE(@bFZ_weitere_Veranstalter, FZ_weitere_Veranstalter), 		
		FZ_separates_Konto					= COALESCE(@bFZ_separates_Konto, FZ_separates_Konto),
		FZ_online							= COALESCE(@bFZ_online, FZ_online), 
		FZ_online_am						= COALESCE(@dFZ_online_am, FZ_online_am), 
		FZ_online_durch						= COALESCE(@intFZ_online_durch, FZ_online_durch), 
		FZ_online_URL						= COALESCE(@strFZ_online_URL, FZ_online_URL), 
		FZ_online_Mail_VER					= COALESCE(@bFZ_online_Mail_VER, FZ_online_Mail_VER), 
		FZ_online_Mail_TN					= COALESCE(@bFZ_online_Mail_TN, FZ_online_Mail_TN), 
		FZ_online_Status_Person				= COALESCE(@bFZ_online_Status_Person, FZ_online_Status_Person), 
		FZ_online_Gruppe					= COALESCE(@bFZ_online_Gruppe, FZ_online_Gruppe), 
		FZ_online_Pflichtfeldreduzierung	= COALESCE(@bFZ_online_Pflichtfeldreduzierung, FZ_online_Pflichtfeldreduzierung),
		FZ_online_Geschwisterrabatt			= COALESCE(@bFZ_online_Geschwisterrabatt, FZ_online_Geschwisterrabatt), 
		FZ_online_Optionsfeld_1				= COALESCE(@bFZ_online_Optionsfeld_1, FZ_online_Optionsfeld_1), 
		FZ_online_Optionsfeld_1_Beschr		= COALESCE(@strFZ_online_Optionsfeld_1_Beschr, FZ_online_Optionsfeld_1_Beschr), 
		FZ_online_Optionsfeld_2				= COALESCE(@bFZ_online_Optionsfeld_2, FZ_online_Optionsfeld_2), 
		FZ_online_Optionsfeld_2_Beschr		= COALESCE(@strFZ_online_Optionsfeld_2_Beschr, FZ_online_Optionsfeld_2_Beschr), 
		FZ_online_Optionsfeld_3				= COALESCE(@bFZ_online_Optionsfeld_3, FZ_online_Optionsfeld_3), 
		FZ_online_Optionsfeld_3_Beschr		= COALESCE(@strFZ_online_Optionsfeld_3_Beschr, FZ_online_Optionsfeld_3_Beschr), 
		FZ_online_Einzelanmeldung			= COALESCE(@bFZ_online_Einzelanmeldung, FZ_online_Einzelanmeldung), 
		FZ_online_Gruppenanmeldung			= COALESCE(@bFZ_online_Gruppenanmeldung, FZ_online_Gruppenanmeldung), 
		FZ_online_Fahrgemeinschaften		= COALESCE(@bFZ_online_Fahrgemeinschaften, FZ_online_Fahrgemeinschaften), 
		FZ_online_MA_ZC						= COALESCE(@strFZ_online_MA_ZC, FZ_online_MA_ZC), 
		FZ_online_MA_Code					= COALESCE(@strFZ_online_MA_Code, FZ_online_MA_Code), 
		FZ_online_Zusatztext_1				= COALESCE(@strFZ_online_Zusatztext_1, FZ_online_Zusatztext_1), 
		FZ_online_Zusatztext_2				= COALESCE(@strFZ_online_Zusatztext_2, FZ_online_Zusatztext_2), 
		FZ_online_Zusatztext_3				= COALESCE(@strFZ_online_Zusatztext_3, FZ_online_Zusatztext_3), 
		FZ_online_Zusatztext_4				= COALESCE(@strFZ_online_Zusatztext_4, FZ_online_Zusatztext_4), 
		FZ_online_Zusatztext_5				= COALESCE(@strFZ_online_Zusatztext_5, FZ_online_Zusatztext_5), 
		FZ_online_Zusatztext_6				= COALESCE(@strFZ_online_Zusatztext_6, FZ_online_Zusatztext_6), 
		FZ_Letzte_Änderung					= CONVERT(DATE, GETDATE()), 
		FZ_geändert_durch					= @intBenutzer_ID 

	WHERE FZ_ID= @intFZ_ID

	SELECT @@ROWCOUNT AS Treffer

	RETURN
	
	END



-- Es sollen alle Werte geändert werden - Nullwerte werden auch geschrieben
IF	@intAufrufart = 2

	BEGIN

	UPDATE dbo.Freizeiten
                                      
	SET	VER_ID								= @intVER_ID,  
		BUK_ID_Einnahmen					= @intBUK_ID_Einnahmen,  
		BUK_ID_Ausgaben						= @intBUK_ID_Ausgaben,  
		FZ_Profil							= @intFZ_Profil,
		FZ_Art								= @intFZ_Art,  
		QF_Art								= @intQF_Art,  
		FZ_Status							= @intFZ_Status, 
		FZ_Logo								= @intFZ_Logo, 
		FZ_Ort								= @strFZ_Ort,  
		FZ_Land								= @strFZ_Land,  
		FZ_Abfahrtsort						= @strFZ_Abfahrtsort,  
		FZ_Anreise							= @strFZ_Anreise, 
		FZ_Alter_min						= @intFZ_Alter_min,  
		FZ_Alter_max						= @intFZ_Alter_max,  
		FZ_Beginn							= @dFZ_Beginn,  
		FZ_Ende								= @dFZ_Ende,  
		FZ_Anmeldeschluss					= @dFZ_Anmeldeschluss,
		FZ_Preis							= @intFZ_Preis,  
		FZ_Anzahlung						= @intFZ_Anzahlung,  
		FZ_Mitarbeiterpreis					= @intFZ_Mitarbeiterpreis, 
		FZ_Preis_Info						= @strFZ_Preis_Info, 
		FZ_Frühbucherrabatt					= @bFZ_Frühbucherrabatt,  
		FZ_Frühbucherrabatt_Datum			= @dFZ_Frühbucherrabatt_Datum,  
		FZ_Frühbucherrabatt_Preis			= @intFZ_Frühbucherrabatt_Preis,  
		FZ_Gruppenrabatt					= @bFZ_Gruppenrabatt,  
		FZ_Gruppenrabatt_Preis				= @intFZ_Gruppenrabatt_Preis,  
		FZ_TN_max							= @intFZ_TN_max,  
		FZ_TN_min							= @intFZ_TN_min,  
		FZ_TN_Geschlecht_egal				= @bFZ_TN_Geschlecht_egal,  
		FZ_TN_max_männlich					= @intFZ_TN_max_männlich,  
		FZ_TN_max_weiblich					= @intFZ_TN_max_weiblich,  
		FZ_Titel							= @strFZ_Titel,  
		FZ_Titel_Geschlecht					= @strFZ_Titel_Geschlecht,  
		FZ_Titel_Zusatz						= @strFZ_Titel_Zusatz, 
		FZ_Leitung							= @strFZ_Leitung,
		FZ_Beschreibung						= @strFZ_Beschreibung,  
		FZ_Leistungen						= @strFZ_Leistungen, 
		FZ_Leistungen_extern				= @strFZ_Leistungen_extern, 
		FZ_Bestätigungsart					= @intFZ_Bestätigungsart,  
		FZ_Gruppen							= @bFZ_Gruppen,  
		FZ_Schwimmbadbesuch					= @bFZ_Schwimmbadbesuch, 
		FZ_Führungszeugnis_erforderlich		= @bFZ_Führungszeugnis_erforderlich,  
		FZ_weitere_Veranstalter				= @bFZ_weitere_Veranstalter, 
		FZ_separates_Konto					= @bFZ_separates_Konto,
		FZ_online							= @bFZ_online,  
		FZ_online_am						= @dFZ_online_am,  
		FZ_online_durch						= COALESCE(@intFZ_online_durch, FZ_online_durch),	-- Benutzer-ID; Access übergibt sie nur beim Online-Stellen (0 = offline)
		FZ_online_URL						= @strFZ_online_URL,  
		FZ_online_Mail_VER					= @bFZ_online_Mail_VER,  
		FZ_online_Mail_TN					= @bFZ_online_Mail_TN,  
		FZ_online_Status_Person				= @bFZ_online_Status_Person,  
		FZ_online_Gruppe					= @bFZ_online_Gruppe,  
		FZ_online_Pflichtfeldreduzierung	= @bFZ_online_Pflichtfeldreduzierung,
		FZ_online_Geschwisterrabatt			= @bFZ_online_Geschwisterrabatt,  
		FZ_online_Optionsfeld_1				= @bFZ_online_Optionsfeld_1,  
		FZ_online_Optionsfeld_1_Beschr		= @strFZ_online_Optionsfeld_1_Beschr,  
		FZ_online_Optionsfeld_2				= @bFZ_online_Optionsfeld_2,  
		FZ_online_Optionsfeld_2_Beschr		= @strFZ_online_Optionsfeld_2_Beschr,  
		FZ_online_Optionsfeld_3				= @bFZ_online_Optionsfeld_3,  
		FZ_online_Optionsfeld_3_Beschr		= @strFZ_online_Optionsfeld_3_Beschr,  
		FZ_online_Einzelanmeldung			= @bFZ_online_Einzelanmeldung,  
		FZ_online_Gruppenanmeldung			= @bFZ_online_Gruppenanmeldung,  
		FZ_online_Fahrgemeinschaften		= @bFZ_online_Fahrgemeinschaften,  
		FZ_online_MA_ZC						= @strFZ_online_MA_ZC,  
		FZ_online_MA_Code					= @strFZ_online_MA_Code,  
		FZ_online_Zusatztext_1				= @strFZ_online_Zusatztext_1,  
		FZ_online_Zusatztext_2				= @strFZ_online_Zusatztext_2,  
		FZ_online_Zusatztext_3				= @strFZ_online_Zusatztext_3,  
		FZ_online_Zusatztext_4				= @strFZ_online_Zusatztext_4,  
		FZ_online_Zusatztext_5				= @strFZ_online_Zusatztext_5,  
		FZ_online_Zusatztext_6				= @strFZ_online_Zusatztext_6,  
		FZ_Letzte_Änderung					= CONVERT(DATE, GETDATE()), 
		FZ_geändert_durch					= @intBenutzer_ID 

	WHERE FZ_ID= @intFZ_ID

	SELECT @@ROWCOUNT AS Treffer

	RETURN
	
	END



RETURN




GO
