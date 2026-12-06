USE [Munus]
GO
/****** Objekt:  StoredProcedure [dbo].[Prod_Insert_PersFZ]    Skriptdatum: 14.11.2026 23:19:07 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

CREATE PROCEDURE [dbo].[Prod_Insert_PersFZ]

	@intPers_ID											int				= NULL,
	@intFZ_ID											int				= NULL,
	@strPersFZ_Status_Person							nvarchar(50)	= NULL,
	@bPersFZ_Freizeitleiter								bit				= NULL,
	@bPersFZ_Kassierer									bit				= NULL,
	@bPersFZ_Materialwart								bit				= NULL,
	@bPersFZ_Küche										bit				= NULL,
	@bPersFZ_Teilnahmebestätigung						bit				= NULL,
	@dPersFZ_Teilnahmebestätigung_Datum					datetime		= NULL,
	@bPersFZ_Teilnahmebestätigung_per_Post				bit				= NULL,
	@bPersFZ_Teilnahmebestätigung_Emailrückmeldung		bit				= NULL,
	@strPersFZ_Link_ZC									nvarchar(50)	= NULL,
	@dPersFZ_Link_bestätigt_am							datetime		= NULL,
	@strPersFZ_Link_bestätigt_IP						nvarchar(20)	= NULL,
	@bPersFZ_Freizeitbrief_verschickt					bit				= NULL,
	@dPersFZ_Freizeitbrief_verschickt_am				datetime		= NULL,
	@bPersFZ_Warteliste									bit				= NULL,
	@bPersFZ_Elternbestätigung							bit				= NULL,
	@dPersFZ_Elternbestätigung_angefordert_am			datetime		= NULL,
	@dPersFZ_Anmeldedatum								datetime		= NULL,
	@strPersFZ_Anmeldezeit								time			= NULL,
	@strPersFZ_Anmelde_IP								nvarchar(15)	= NULL,
	@dPersFZ_spätere_Anreise							datetime		= NULL,
	@dPersFZ_frühere_Abreise							datetime		= NULL,
	@bPersFZ_Zahlung_angemahnt							bit				= NULL,
	@dPersFZ_Datum_Mahnung								datetime		= NULL,
	@bPersFZ_Absage										bit				= NULL,
	@dPersFZ_Absage_Datum								datetime		= NULL,
	@strPersFZ_Absage_Grund								nvarchar(255)	= NULL,
	@bPersFZ_Stornierung								bit				= NULL,
	@dPersFZ_Stornierung_am								datetime		= NULL,
	@dPersFZ_Stornierung_bestätigt_am					datetime		= NULL,
	@strPersFZ_Quelle									nvarchar(255)	= NULL,
	@bPersFZ_Gruppenanmeldung							bit				= NULL,
	@strPersFZ_Gruppenanmeldung_durch					nvarchar(255)	= NULL,
	@strPersFZ_Hinweistext								nvarchar(255)	= NULL,
	@strPersFZ_Optionsfeld_1_Titel						nvarchar(100)	= NULL,
	@strPersFZ_Optionsfeld_1_Inhalt						nvarchar(255)	= NULL,
	@strPersFZ_Optionsfeld_2_Titel						nvarchar(100)	= NULL,
	@strPersFZ_Optionsfeld_2_Inhalt						nvarchar(255)	= NULL,
	@strPersFZ_Optionsfeld_3_Titel						nvarchar(100)	= NULL,
	@strPersFZ_Optionsfeld_3_Inhalt						nvarchar(255)	= NULL,
	@intPersFZ_Aufmerksam								int				= NULL,	-- Katalog 44 "Aufmerksam geworden durch"
	@bPersFZ_TN_anwesend								bit				= NULL,
	@intBenutzer_ID										int				= 0,
	@intLogEintrag										int				= 0


AS

SET NOCOUNT ON

DECLARE @intPersFZ_ID			int
DECLARE @intFZ_Preis			money
DECLARE @dDatum					datetime
DECLARE	@intLogPersFZ_ID		int	
DECLARE @strLogPersFZ_Hinweis	nvarchar(255)





INSERT INTO PersFZ		( 	Pers_ID, 
							FZ_ID, 
							PersFZ_Status_Person, 
							PersFZ_Freizeitleiter, 
							PersFZ_Kassierer, 
							PersFZ_Materialwart, 
							PersFZ_Küche, 
							PersFZ_Teilnahmebestätigung, 
							PersFZ_Teilnahmebestätigung_Datum, 
							PersFZ_Teilnahmebestätigung_per_Post, 
							PersFZ_Teilnahmebestätigung_Emailrückmeldung, 
							PersFZ_Link_ZC, 
							PersFZ_Link_bestätigt_am, 
							PersFZ_Link_bestätigt_IP, 
							PersFZ_Freizeitbrief_verschickt, 
							PersFZ_Freizeitbrief_verschickt_am, 
							PersFZ_Warteliste, 
							PersFZ_Elternbestätigung, 
							PersFZ_Elternbestätigung_angefordert_am, 
							PersFZ_Anmeldedatum, 
							PersFZ_Anmeldezeit, 
							PersFZ_Anmelde_IP, 
							PersFZ_spätere_Anreise, 
							PersFZ_frühere_Abreise, 
							PersFZ_Zahlung_angemahnt, 
							PersFZ_Datum_Mahnung, 
							PersFZ_Absage, 
							PersFZ_Absage_Datum, 
							PersFZ_Absage_Grund, 
							PersFZ_Stornierung, 
							PersFZ_Stornierung_am, 
							PersFZ_Stornierung_bestätigt_am, 
							PersFZ_Quelle, 
							PersFZ_Gruppenanmeldung, 
							PersFZ_Gruppenanmeldung_durch, 
							PersFZ_Hinweistext, 
							PersFZ_Optionsfeld_1_Titel,
							PersFZ_Optionsfeld_1_Inhalt,
							PersFZ_Optionsfeld_2_Titel,
							PersFZ_Optionsfeld_2_Inhalt,
							PersFZ_Optionsfeld_3_Titel,
							PersFZ_Optionsfeld_3_Inhalt,
							PersFZ_Aufmerksam, 
							PersFZ_TN_anwesend, 
							PersFZ_Anlagedatum, 
							PersFZ_angelegt_durch, 
							PersFZ_Letzte_Änderung, 
							PersFZ_geändert_durch, PersFZ_Änderungshinweis) 

 VALUES 

 						(	@intPers_ID, 
							@intFZ_ID, 
							@strPersFZ_Status_Person, 
							@bPersFZ_Freizeitleiter, 
							@bPersFZ_Kassierer, 
							@bPersFZ_Materialwart, 
							@bPersFZ_Küche,  
							@bPersFZ_Teilnahmebestätigung, 
							@dPersFZ_Teilnahmebestätigung_Datum, 
							@bPersFZ_Teilnahmebestätigung_per_Post, 
							@bPersFZ_Teilnahmebestätigung_Emailrückmeldung, 
							@strPersFZ_Link_ZC, 
							@dPersFZ_Link_bestätigt_am, 
							@strPersFZ_Link_bestätigt_IP, 
							@bPersFZ_Freizeitbrief_verschickt, 
							@dPersFZ_Freizeitbrief_verschickt_am, 
							@bPersFZ_Warteliste, 
							@bPersFZ_Elternbestätigung, 
							@dPersFZ_Elternbestätigung_angefordert_am, 
							@dPersFZ_Anmeldedatum, 
							@strPersFZ_Anmeldezeit, 
							@strPersFZ_Anmelde_IP, 
							@dPersFZ_spätere_Anreise, 
							@dPersFZ_frühere_Abreise, 
							@bPersFZ_Zahlung_angemahnt, 
							@dPersFZ_Datum_Mahnung, 
							@bPersFZ_Absage, 
							@dPersFZ_Absage_Datum, 
							@strPersFZ_Absage_Grund, 
							@bPersFZ_Stornierung, 
							@dPersFZ_Stornierung_am, 
							@dPersFZ_Stornierung_bestätigt_am, 
							@strPersFZ_Quelle, 
							@bPersFZ_Gruppenanmeldung, 
							@strPersFZ_Gruppenanmeldung_durch, 
							@strPersFZ_Hinweistext,
							@strPersFZ_Optionsfeld_1_Titel,
							@strPersFZ_Optionsfeld_1_Inhalt,
							@strPersFZ_Optionsfeld_2_Titel,
							@strPersFZ_Optionsfeld_2_Inhalt,
							@strPersFZ_Optionsfeld_3_Titel,
							@strPersFZ_Optionsfeld_3_Inhalt, 
							@intPersFZ_Aufmerksam, 
							@bPersFZ_TN_anwesend, 
							CONVERT(DATE, GETDATE()), 
							@intBenutzer_ID, 
							CONVERT(DATE, GETDATE()), 
							@intBenutzer_ID, NULL)

SET @intPersFZ_ID = SCOPE_IDENTITY()

-- Fehler abfangen
IF	@intPersFZ_ID = 0
	BEGIN
	SELECT 0 PersFZ_ID
	RETURN
	END


-- Ggf. Logeintrag erzeugen
IF	@intLogEintrag = 1
	BEGIN
	EXEC @intLogPersFZ_ID = Prod_Insert_LogPersFZ @intPersFZ_ID, 'Manuell erstellte Freizeitanmeldung für Teilnehmer', 1, 'Kein Datenimport', @intBenutzer_ID, 0
	END

IF	@intLogEintrag = 2
	BEGIN
	EXEC @intLogPersFZ_ID = Prod_Insert_LogPersFZ @intPersFZ_ID, 'Manuell erstellte Freizeitanmeldung für Mitarbeiter', 2, 'Kein Datenimport', @intBenutzer_ID, 0
	END

IF	@intLogEintrag = 3
	BEGIN
	SET @strLogPersFZ_Hinweis = 'Tatsächliches Anmeldedatum: ' + CONVERT(nvarchar, @dPersFZ_Anmeldedatum, 104) + ' // Anmeldezeit: ' + CONVERT(CHAR(5), @strPersFZ_Anmeldezeit, 8 )
	EXEC @intLogPersFZ_ID = Prod_Insert_LogPersFZ @intPersFZ_ID, 'Freizeitanmeldung mit Datenimport automatisch erzeugt', 3, @strLogPersFZ_Hinweis , @intBenutzer_ID, 0
	SET @strLogPersFZ_Hinweis = ''
	END

IF	@intLogEintrag = 4
	BEGIN
	EXEC @intLogPersFZ_ID = Prod_Insert_LogPersFZ @intPersFZ_ID, @strPersFZ_Quelle, 1, 'Datenübernahme Teilnehmer', @intBenutzer_ID, 0
	END

IF	@intLogEintrag = 5
	BEGIN
	EXEC @intLogPersFZ_ID = Prod_Insert_LogPersFZ @intPersFZ_ID, @strPersFZ_Quelle , 2, 'Datenübernahme Mitarbeiter', @intBenutzer_ID, 0
	END




-- Tagesdatum holen
SET	@dDatum = CONVERT(DATE, GETDATE())


-- Jetzt Buchung zur Freizeitanmeldung erstellen
IF	@strPersFZ_Status_Person < 300
	BEGIN
	
	SET @intFZ_Preis = (	SELECT	FZ_Preis FROM	Freizeiten WHERE	FZ_ID = @intFZ_ID)
	
	IF	@intFZ_Preis > 0
		BEGIN
		
		-- Automatisch Buchung erzeugen -- Zuletzt geändert am: 24.01.2020
		EXEC Prod_Insert_Buchung NULL, @intFZ_ID, @intPersFZ_ID, @intPers_ID, NULL, NULL, NULL, NULL, NULL, 51, NULL, @dDatum, @intFZ_Preis, 'Teilnehmergebühren', NULL, NULL, @intBenutzer_ID, 0
		                        
		-- Zusätzlich noch Logeintrag für die Freizeitanmeldung generieren
		SET @strLogPersFZ_Hinweis = 'Teilnehmergebühren in Höhe von ' + CONVERT(nvarchar, @intFZ_Preis) + ' Euro.'
		EXEC @intLogPersFZ_ID = Prod_Insert_LogPersFZ @intPersFZ_ID, 'Teilnehmergebühren automatisch eingetragen', 51, @strLogPersFZ_Hinweis, @intBenutzer_ID, 0
		END
	END


IF	@strPersFZ_Status_Person >= 300
	BEGIN
	
	SET @intFZ_Preis = (	SELECT	FZ_Mitarbeiterpreis FROM	Freizeiten WHERE	FZ_ID = @intFZ_ID)

	IF	@intFZ_Preis > 0
		BEGIN
		
		-- Automatisch Buchung erzeugen -- Zuletzt geändert am: 24.01.2020
		EXEC Prod_Insert_Buchung NULL, @intFZ_ID, @intPersFZ_ID, @intPers_ID, NULL, NULL, NULL, NULL, NULL, 54, NULL, @dDatum, @intFZ_Preis, 'Mitarbeitergebühren', NULL, NULL, @intBenutzer_ID, 0
		
		-- Zusätzlich noch Logeintrag für die Freizeitanmeldung generieren
		SET @strLogPersFZ_Hinweis = 'Mitarbeitergebühren in Höhe von ' + CONVERT(nvarchar, @intFZ_Preis) + ' Euro.'
		EXEC @intLogPersFZ_ID = Prod_Insert_LogPersFZ @intPersFZ_ID, 'Mitarbeitergebühren automatisch eingetragen', 54, @strLogPersFZ_Hinweis, @intBenutzer_ID, 0
		END

	END


-- TODO: 28.05. Testlauf zum Schreiben der berechneten Eckdaten
-- Jetzt noch die Tabelle mit den Eckdaten auf den aktuellen Stand bringen
SELECT	@intPersFZ_ID AS PersFZ_ID
INTO	##Freizeiten_Eckdaten



SELECT @intPersFZ_ID AS PersFZ_ID

RETURN

GO
