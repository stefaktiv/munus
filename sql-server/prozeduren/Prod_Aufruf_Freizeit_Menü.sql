USE [Munus]
GO
/****** Objekt:  StoredProcedure [dbo].[Prod_Aufruf_Freizeit_Menü]    Skriptdatum: 14.11.2026 23:19:07 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO









CREATE PROCEDURE [dbo].[Prod_Aufruf_Freizeit_Menü] 
           
	@intFZ_ID			int,
	@intBenutzer_ID		int	= 0,
	@intAufrufart		int	= 1,
	@intRückgabewert	int	= 1
		


AS  




	
	-- 1. Benutzerberechtigungen
	DECLARE	@intBenutzer_VER_ID								int
	DECLARE	@bBenutzer_Datenänderung						bit
	DECLARE	@bBenutzer_Datenlöschung						bit
	DECLARE	@bBenutzer_Buchhaltungsdaten_sehen				bit
	DECLARE @bBenutzer_Buchhaltungsdaten_schreiben			bit
	DECLARE @bBenutzer_Onlinerecht							bit
	DECLARE @bBenutzer_Freizeitfinanzen						bit
	DECLARE @bBenutzer_Freizeitdokumente					bit
	DECLARE @bBenutzer_Log_anzeigen							bit
	DECLARE	@bBenutzer_Datenschutz							bit
	DECLARE @bBenutzer_Führungszeugnis_sehen				bit
	DECLARE @bBenutzer_Führungszeugnis_schreiben			bit
	DECLARE @bBenutzer_Führungszeugnis_email				bit
	DECLARE	@bBenutzer_Datenübernahme_Anmeldungen			bit


	-- 2. Datenbankeinstellungen
	DECLARE	@intDE_ID										int


	-- 3. Angaben zur Freizeit
	DECLARE	@intFZ_Profil									int
	DECLARE	@intFZ_Art										int
	DECLARE	@intFZ_Status									int
	DECLARE	@bFZ_Gruppen									bit
	DECLARE @bFZ_weitere_Veranstalter						bit
	DECLARE	@bFZ_TN_Geschlecht_egal							bit
	DECLARE	@bFZ_online_Pflichtfeldreduzierung				bit
	DECLARE	@bFZ_online_Gruppenanmeldung					bit
	DECLARE	@bFZ_separates_Konto							bit


	-- 4. Menü-Reiter
	DECLARE @bReiter_FZ_1									bit
	DECLARE	@bReiter_FZ_2									bit
	DECLARE @bReiter_Veranstalter							bit
	DECLARE	@bReiter_Optionen								bit
	DECLARE	@bReiter_Online									bit
	DECLARE	@bReiter_Buchhaltung							bit
	DECLARE	@bReiter_Dokumente								bit
	DECLARE @bReiter_Gruppen								bit
	DECLARE @bReiter_Konto									bit
	DECLARE @bReiter_Mitarbeiter							bit
	DECLARE @bReiter_Qualifikationen						bit
	DECLARE @bReiter_Teilnehmer								bit
	DECLARE @bReiter_MA_Listen								bit
	DECLARE @bReiter_TN_Listen								bit
	DECLARE @bReiter_Sonderlisten							bit


	-- 5. Menübuttons
	DECLARE	@bButton_Übernehmen								bit
	DECLARE	@strButton_Übernehmen							NVARCHAR(20)
	DECLARE	@bButton_Abbrechen								bit
	DECLARE	@bButton_Löschen								bit
	DECLARE	@bButton_Neu_Untermenüs							bit
	DECLARE	@strButton_ändern_Untermenüs					NVARCHAR(20)
	DECLARE	@bEingabefelder_Untermenüs_enabled				bit
	DECLARE	@bEingabefelder_Untermenüs_locked				bit
	DECLARE	@bButton_Führungszeugnisfunktionen				bit
	DECLARE	@bButton_Führungszeugnispflicht_festlegen		bit
	DECLARE	@bButton_Führungszeugnis_Emailversand			bit
	DECLARE	@bButton_Datenübernahmen						bit
	DECLARE	@bButton_online_stellen							bit
	DECLARE	@bButton_FZ_Brief								bit
	DECLARE @bButton_TN_neu									bit	


	-- 6. Menüfelder
	DECLARE	@bKK_FZ_online_Gruppe							bit
	DECLARE	@bKK_FZ_online_Pflichtfeldreduzierung			bit
	DECLARE	@bFZ_Teilnehmerzahl_nach_Geschlecht				bit


	-- 7. Ausgabelisten
	DECLARE	@bFinanzübersicht								bit
	DECLARE @bBuchungslisten								bit
	DECLARE @bGruppenlisten									bit





-- 1. Erst einmal die Benutzerberechtigungen holen
SELECT	@intBenutzer_VER_ID						=	VER_ID,
		@bBenutzer_Datenänderung				=	Benutzer_Datenänderung,
		@bBenutzer_Datenlöschung				=	Benutzer_Datenlöschung,
		@bBenutzer_Buchhaltungsdaten_sehen		=	Benutzer_Buchhaltungsdaten_sehen,
		@bBenutzer_Buchhaltungsdaten_schreiben	=	Benutzer_Buchhaltungsdaten_schreiben,
		@bBenutzer_Onlinerecht					=	Benutzer_Onlinerecht,
		@bBenutzer_Freizeitfinanzen				=	Benutzer_Freizeitfinanzen,
		@bBenutzer_Freizeitdokumente			=	Benutzer_Freizeitdokumente,
		@bBenutzer_Log_anzeigen					=	Benutzer_Log_anzeigen,
		@bBenutzer_Datenschutz					=	Benutzer_Datenschutz,
		@bBenutzer_Führungszeugnis_sehen		=	Benutzer_Führungszeugnis_sehen,
		@bBenutzer_Führungszeugnis_schreiben	=	Benutzer_Führungszeugnis_schreiben,
		@bBenutzer_Führungszeugnis_email		=	Benutzer_Führungszeugnis_email,
		@bBenutzer_Datenübernahme_Anmeldungen	=	Benutzer_Datenübernahme_Anmeldungen
FROM	dbo.Benutzer
WHERE	Benutzer_ID = @intBenutzer_ID


-- 2. Die relevanten Datenbankeinstellungen holen 
SELECT	@intDE_ID						=	DE_ID
FROM	dbo.Datenbankeinstellungen
WHERE	DE_VER_ID = @intBenutzer_VER_ID


-- 3. Die Eckdaten zur Freizeit holen
SELECT	@intFZ_Profil						=	FZ_Profil,
		@bFZ_Gruppen						=	FZ_Gruppen,
		@bFZ_weitere_Veranstalter			=	FZ_weitere_Veranstalter,
		@bFZ_TN_Geschlecht_egal				=	FZ_TN_Geschlecht_egal,
		@intFZ_Art							=	FZ_Art,
		@intFZ_Status						=	FZ_Status,
		@bFZ_online_Gruppenanmeldung		=	FZ_online_Gruppenanmeldung,
		@bFZ_online_Pflichtfeldreduzierung	=	FZ_online_Pflichtfeldreduzierung,
		@bFZ_separates_Konto				=	FZ_separates_Konto

FROM	dbo.Freizeiten
WHERE	FZ_ID		= @intFZ_ID



-- **************************** --
-- Jetzt die Ausgabewerte generieren


-- Benutzer hat keine Bearbeitungsrechte, kommt aber mit der Aufrufart Änderung
IF	@bBenutzer_Datenänderung = 0 AND @intAufrufart > 0
	SET	@intAufrufart = 0



-- Die Werte für die Reiter des Menüs festlegen
SET	@bReiter_FZ_1 = 1
SET @bReiter_FZ_2 = 1


SELECT	@bReiter_Veranstalter			=	CASE	WHEN	@bFZ_weitere_Veranstalter = 0
											THEN	0
											ELSE	1
											END	

SET @bReiter_Optionen = 1


SELECT	@bReiter_Online			=	CASE	WHEN		@bBenutzer_Onlinerecht = 1
													AND	@intFZ_Profil >= 20
											THEN	1
											ELSE	0
											END	


SELECT	@bReiter_Buchhaltung	=	CASE	WHEN	@bBenutzer_Freizeitfinanzen = 0
											THEN	0
											ELSE	1
											END


SELECT	@bReiter_Dokumente		=	CASE	WHEN	@bBenutzer_Freizeitdokumente = 0
											THEN	0
											ELSE	1
											END

	
SELECT	@bReiter_Gruppen		=	CASE	WHEN	@bFZ_Gruppen = 0
											THEN	0
											ELSE	1
											END	


SELECT	@bReiter_Konto			=	CASE	WHEN	@bFZ_separates_Konto = 0
											THEN	0
											ELSE	1
											END	


SET	@bReiter_Mitarbeiter	= 1


SELECT	@bReiter_Qualifikationen		=	CASE	WHEN		@intFZ_Art >= 3000
															AND	@intFZ_Art < 4000
											THEN	1
											ELSE	0
											END	

SET	@bReiter_Teilnehmer	= 1
SET @bReiter_MA_Listen	= 1
SET	@bReiter_TN_Listen	= 1
SET @bReiter_Sonderlisten = 1


-- Die Menübuttons ein- oder ausblenden und benennen
SELECT	@strButton_Übernehmen	=	CASE	WHEN	@intAufrufart = 0
											THEN	'schließen'
											ELSE	'übernehmen'
											END


SELECT	@strButton_ändern_Untermenüs	=	CASE	WHEN	@intAufrufart = 0
													THEN	'ansehen'
													ELSE	'ändern'
													END


SELECT	@bButton_Abbrechen	=	CASE	WHEN	@intAufrufart = 1
										THEN	1
										ELSE	0
										END


SELECT	@bButton_Löschen	=	CASE	WHEN		@intAufrufart = 1
												AND	@bBenutzer_Datenlöschung = 1
										THEN	1
										ELSE	0
										END


SELECT	@bButton_Neu_Untermenüs	=	CASE	WHEN		@intAufrufart = 1
													AND	@bBenutzer_Datenänderung = 1
										THEN	1
										ELSE	0
										END


SELECT	@bEingabefelder_Untermenüs_enabled	=	CASE	WHEN		@intAufrufart = 1
																AND	@bBenutzer_Datenänderung = 1
														THEN	1
														ELSE	0
														END

SELECT	@bEingabefelder_Untermenüs_locked	=	CASE	WHEN		@intAufrufart = 1
																AND	@bBenutzer_Datenänderung = 1
														THEN	0
														ELSE	1
														END


SELECT	@bButton_Führungszeugnisfunktionen	=	CASE	WHEN	@bBenutzer_Führungszeugnis_sehen = 1
												THEN	1
												ELSE	0
												END

SELECT	@bButton_Führungszeugnispflicht_festlegen	=	CASE	WHEN	@bBenutzer_Führungszeugnis_schreiben = 1
																THEN	1
																ELSE	0
																END

SELECT	@bButton_Führungszeugnis_Emailversand		=	CASE	WHEN	@bBenutzer_Führungszeugnis_email = 1
																THEN	1
																ELSE	0
																END
																
SELECT	@bButton_Datenübernahmen					=	CASE	WHEN		@bBenutzer_Datenübernahme_Anmeldungen = 1
																		AND	@intAufrufart > 0
																THEN	1
																ELSE	0
																END


SELECT	@bButton_online_stellen						=	CASE	WHEN	@bBenutzer_Onlinerecht = 1
																THEN	1
																ELSE	0
																END


SELECT	@bButton_FZ_Brief							=	CASE	WHEN	@intAufrufart > 0
																THEN	1
																ELSE	0
																END

SELECT	@bButton_TN_neu								=	CASE	WHEN	@intAufrufart > 0
																THEN	1
																ELSE	0
																END

																
SELECT	@bKK_FZ_online_Gruppe					=	CASE	WHEN	@bBenutzer_Datenübernahme_Anmeldungen = 1
																THEN	1
																ELSE	0
																END


SELECT	@bKK_FZ_online_Pflichtfeldreduzierung					=	CASE	WHEN	@bBenutzer_Datenübernahme_Anmeldungen = 1
																THEN	1
																ELSE	0
																END



-- Menüfelder ein- oder ausblenden
SELECT	@bFZ_Teilnehmerzahl_nach_Geschlecht			=	CASE	WHEN	@bFZ_TN_Geschlecht_egal = 1
																THEN	0
																ELSE	1
																END




-- Die Ausgabelisten festlegen
SELECT	@bFinanzübersicht		=	CASE	WHEN	@bBenutzer_Freizeitfinanzen = 0
											THEN	0
											ELSE	1
											END

SELECT	@bBuchungslisten		=	CASE	WHEN		@bBenutzer_Freizeitfinanzen = -1
													AND	@bBenutzer_Buchhaltungsdaten_sehen = -1
											THEN	0
											ELSE	1
											END

SELECT	@bGruppenlisten			=	CASE	WHEN	@bFZ_Gruppen = 0
											THEN	0
											ELSE	1
											END	





IF	@intRückgabewert = 1

	BEGIN

	-- *** Jetzt die Ausgabe selbst starten ***										
	SELECT	@intAufrufart							AS	Aufrufart,
			@bReiter_Veranstalter					AS	Reiter_weitere_Veranstalter	,
			@bReiter_Buchhaltung					AS	Reiter_Buchhaltung	,
			@bReiter_Gruppen						AS	Reiter_Gruppen	,
			@bReiter_Konto							AS	Reiter_Konto	,
			@bReiter_Qualifikationen				AS	Reiter_Qualifikationen

	RETURN
	END



IF	@intRückgabewert = 2

	BEGIN

	-- *** Jetzt die Ausgabe selbst starten ***										
	SELECT	@intAufrufart							AS	Aufrufart,
			@bReiter_FZ_1							AS	Reiter_FZ_1#visible	,
			@bReiter_FZ_2							AS	Reiter_FZ_2#visible	,
			@bReiter_Veranstalter					AS	Reiter_weitere_Veranstalter#visible	,
			@bReiter_Optionen						AS	Reiter_Optionen#visible	,
			@bReiter_Online							AS	Reiter_Online#visible	,
			@bReiter_Buchhaltung					AS	Reiter_Buchhaltung#visible	,
			@bReiter_Dokumente						AS	Reiter_Dokumente#visible	,
			@bReiter_Gruppen						AS	Reiter_Gruppen#visible	,
			@bReiter_Konto							AS	Reiter_Konto#visible	,
			@bReiter_Mitarbeiter					AS	Reiter_Mitarbeiter#visible	,
			@bReiter_Qualifikationen				AS	Reiter_Qualifikationen#visible	,
			@bReiter_Teilnehmer						AS	Reiter_Teilnehmer#visible	,
			@bReiter_MA_Listen						AS	Reiter_MA_Listen#visible	,
			@bReiter_TN_Listen						AS	Reiter_TN_Listen#visible	,
			@bReiter_Sonderlisten					AS	Reiter_Sonderlisten#visible	,
			@bButton_Abbrechen						AS	Button_Abbrechen#Visible,
			@strButton_Übernehmen					AS	Button_übernehmen#caption,
			@bButton_Löschen						AS	Button_Löschen#visible,	
			@bButton_online_stellen					AS	Button_online_stellen#visible,
			@bButton_online_stellen					AS	Button_online_entfernen#visible,
			@bButton_FZ_Brief						AS	Button_FZ_Brief#visible,
			@bButton_TN_neu							AS	Button_TN_neu#visible,
			@bButton_TN_neu							AS	Button_MA_neu#visible,	
			@bFZ_online_Gruppenanmeldung			AS	FZ_online_URL_GA#visible,
			@bFZ_online_Gruppenanmeldung			AS	FZ_online_URL_GA_Bez#visible,
			@bFZ_online_Gruppenanmeldung			AS	Button_Link_mit_Quellinfo_GA#visible,
			@bFZ_online_Gruppenanmeldung			AS	Button_Linkaufruf2#visible,
			@bFZ_online_Gruppenanmeldung			AS	Link_GA_QR#visible,
			@bBenutzer_Führungszeugnis_sehen		AS	FÜZ_Bez#visible,
			@bBenutzer_Führungszeugnis_sehen		AS	FÜZ_Vorschau#visible,
			@bBenutzer_Führungszeugnis_sehen		AS	FÜZ_Drucken#visible,
			@bBenutzer_Führungszeugnis_sehen		AS	FÜZ_PDF#visible,
			@bBenutzer_Führungszeugnis_sehen		AS	FÜZ_Mail_PDF#visible,
			@bBenutzer_Führungszeugnis_schreiben	AS	FZ_Führungszeugnis_erforderlich#visible,
			@bBenutzer_Führungszeugnis_sehen		AS	FZ_Führungszeugnis_erforderlich_Bez#visible,
			@bFZ_Teilnehmerzahl_nach_Geschlecht		AS	FZ_TN_max_weiblich_Bez#visible,
			@bFZ_Teilnehmerzahl_nach_Geschlecht		AS	FZ_TN_max_weiblich#visible,
			@bFZ_Teilnehmerzahl_nach_Geschlecht		AS	FZ_TN_max_männlich_Bez#visible,
			@bFZ_Teilnehmerzahl_nach_Geschlecht		AS	FZ_TN_max_männlich#visible,
			@bButton_Datenübernahmen				AS	Button_Datenübernahme_MA#visible,
			@bButton_Datenübernahmen				AS	Button_Datenübernahme_TN#visible,
			@bGruppenlisten							AS	FZ_Gruppenrabatt#visible,
			@bGruppenlisten							AS	FZ_Gruppenrabatt_Bez#visible,
			@bGruppenlisten							AS	FZ_Gruppenrabatt_Preis#visible,
			@bGruppenlisten							AS	FZ_Gruppenrabatt_Preis_Bez#visible,
			1										AS	FZ_Titel_Zusatz#visible,
			1										AS	FZ_Titel_Zusatz_Bez#visible,
			1										AS	FZ_Status_Klartext#visible,
			1										AS	FZ_Status_Klartext_Bez#visible,
			1										AS	FZ_Logo_Klartext#visible,
			1										AS	FZ_Logo_Klartext_Bez#visible,
			1										AS	FZ_Anmeldeschluss#visible,
			1										AS	FZ_Anmeldeschluss_Bez#visible,
			1										AS	FZ_Preis_Info#visible,
			1										AS	FZ_Preis_Info_Bez#visible,
			1										AS	FZ_Leistungen#visible,
			1										AS	FZ_Leistungen_Bez#visible,
			1										AS	FZ_Leistungen_extern#visible,
			1										AS	FZ_Leistungen_extern_Bez#visible,
			1										AS	FZ_Leitung#visible,
			1										AS	FZ_Leitung_Bez#visible,
			@bButton_Neu_Untermenüs					AS	Button_Neu_Untermenüs,
			@bButton_Löschen						AS	Button_Löschen_Untermenüs,
			@strButton_ändern_Untermenüs			AS	Button_übernehmen_Untermenüs,
			@bEingabefelder_Untermenüs_enabled		AS	Eingabefelder_Untermenüs_enabled,
			@bEingabefelder_Untermenüs_locked		AS	Eingabefelder_Untermenüs_locked,
			@bFinanzübersicht						AS	Finanzübersicht,
			@bBuchungslisten						AS	Buchungslisten,
			@bGruppenlisten							AS	Gruppenlisten
		


	RETURN
	END




	



GO
