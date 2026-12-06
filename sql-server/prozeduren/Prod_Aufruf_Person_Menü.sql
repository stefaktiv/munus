USE [Munus]
GO
/****** Objekt:  StoredProcedure [dbo].[Prod_Aufruf_Person_Menü]    Skriptdatum: 14.11.2026 23:19:07 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO









CREATE PROCEDURE [dbo].[Prod_Aufruf_Person_Menü] 
           
	@intPers_ID			int,
	@intBenutzer_ID		int	= 0,
	@intAufrufart		int	= 1
		


AS  


	
	-- 1. Benutzerberechtigungen
	DECLARE	@intBenutzer_VER_ID								int
	DECLARE	@bBenutzer_Datenänderung						bit
	DECLARE	@bBenutzer_Datenlöschung						bit
	DECLARE	@bBenutzer_Buchhaltungsdaten_sehen				bit
	DECLARE @bBenutzer_Buchhaltungsdaten_schreiben			bit
	DECLARE @bBenutzer_Log_anzeigen							bit
	DECLARE	@bBenutzer_Datenschutz							bit
	DECLARE @bBenutzer_Führungszeugnis_sehen				bit
	DECLARE @bBenutzer_Führungszeugnis_schreiben			bit
	DECLARE @bBenutzer_Führungszeugnis_email				bit


	-- 2. Datenbankeinstellungen
	DECLARE	@intDE_ID										int
	DECLARE	@bDE_JUR_anzeigen								bit
	DECLARE	@bDE_Pers_Religion_Anzeige						bit
	DECLARE	@bDE_Pers_Krankheiten_Anzeige					bit


	-- 3. Angaben zur Person
	DECLARE	@intPers_Profil									int
	DECLARE	@strPers_Profil									nvarchar(6)
	DECLARE	@bPers_Freizeitsperre							bit


	-- 4. Menü-Reiter
	DECLARE @bReiter_JUR									bit
	--DECLARE @bReiter_PersPers								bit
	DECLARE	@bReiter_Buchhaltung							bit
	DECLARE @bReiter_Freizeiten								bit
	DECLARE	@bReiter_Führungszeugnis						bit
	DECLARE	@bReiter_Gemeinde								bit
	DECLARE	@bReiter_VER									bit
	DECLARE @bReiter_Qualifikationen						bit


	-- 5. Menübuttons
	DECLARE	@bButton_Übernehmen								bit
	DECLARE	@strButton_Übernehmen							NVARCHAR(20)
	DECLARE	@bButton_Löschen								bit
	DECLARE	@bButton_Neu									bit
	DECLARE	@bButton_Abbrechen								bit
	DECLARE	@bButton_Anonymisieren							bit
	DECLARE	@bButton_Buchhaltung_Datenänderung				bit



-- 1. Erst einmal die Benutzerberechtigungen holen
SELECT	@intBenutzer_VER_ID						=	VER_ID,
		@bBenutzer_Datenänderung				=	Benutzer_Datenänderung,
		@bBenutzer_Datenlöschung				=	Benutzer_Datenlöschung,
		@bBenutzer_Buchhaltungsdaten_sehen		=	Benutzer_Buchhaltungsdaten_sehen,
		@bBenutzer_Buchhaltungsdaten_schreiben	=	Benutzer_Buchhaltungsdaten_schreiben,
		@bBenutzer_Log_anzeigen					=	Benutzer_Log_anzeigen,
		@bBenutzer_Datenschutz					=	Benutzer_Datenschutz,
		@bBenutzer_Führungszeugnis_sehen		=	Benutzer_Führungszeugnis_sehen,
		@bBenutzer_Führungszeugnis_schreiben	=	Benutzer_Führungszeugnis_schreiben,
		@bBenutzer_Führungszeugnis_email		=	Benutzer_Führungszeugnis_email
FROM	dbo.Benutzer
WHERE	Benutzer_ID = @intBenutzer_ID


-- 2. Die relevanten Datenbankeinstellungen holen 
SELECT	@intDE_ID						=	DE_ID,
		@bDE_JUR_anzeigen				=	DE_JUR_anzeigen,
		@bDE_Pers_Religion_Anzeige		=	DE_Pers_Religion_Anzeige,
		@bDE_Pers_Krankheiten_Anzeige	=	DE_Pers_Krankheiten_Anzeige
FROM	dbo.Datenbankeinstellungen
WHERE	DE_VER_ID = @intBenutzer_VER_ID


-- 3. Die Eckdaten zur Person holen
SELECT	@intPers_Profil			= Pers_Profil,
		@strPers_Profil			= CONVERT(NVARCHAR, Pers_Profil),
		@bPers_Freizeitsperre	= Pers_Freizeitsperre		
FROM	dbo.Personen
WHERE	Pers_ID		= @intPers_ID



-- **************************** --
-- Jetzt die Ausgabewerte generieren


-- Benutzer hat keine Bearbeitungsrechte, kommt aber mit der Aufrufart Änderung
IF	@bBenutzer_Datenänderung = 0 AND @intAufrufart > 0
	SET	@intAufrufart = 0



SELECT	@bReiter_Buchhaltung	=	CASE	WHEN	@bBenutzer_Buchhaltungsdaten_sehen = 0
											THEN	0
											ELSE	1
											END


SELECT	@bReiter_JUR	=	CASE	WHEN		@bDE_JUR_anzeigen = 1
											AND	SUBSTRING(@strPers_Profil, 2, 1) = '1'
									THEN		1
									ELSE		0
									END


SELECT	@bReiter_Freizeiten	=	CASE	WHEN	@bPers_Freizeitsperre = 0
											AND	SUBSTRING(@strPers_Profil, 3, 1) = '1'
										THEN	1
										ELSE	0
										END

SELECT	@bReiter_Führungszeugnis	=	CASE	WHEN	@bBenutzer_Führungszeugnis_sehen = 0
												THEN	0
												ELSE	1
												END


SELECT	@bReiter_Gemeinde	=	CASE	WHEN	SUBSTRING(@strPers_Profil, 4, 1) = '1'
										THEN	1
										ELSE	0
										END


-- Reiter Verbände: Stelle 5 (früher Jugendverbände) oder 6 (früher Erwachsenenverbände) des Profils
SELECT	@bReiter_VER	=		CASE	WHEN	SUBSTRING(@strPers_Profil, 5, 1) = '1'
											OR	SUBSTRING(@strPers_Profil, 6, 1) = '1'
										THEN	1
										ELSE	0
										END


SELECT	@bReiter_Qualifikationen	= 1


SELECT	@bButton_Buchhaltung_Datenänderung	=	CASE	WHEN		@bBenutzer_Buchhaltungsdaten_schreiben = 1
																AND	@bBenutzer_Datenänderung = 1
																AND	@intAufrufart <> 0
												THEN	1
												ELSE	0
												END


SELECT	@strButton_Übernehmen	=	CASE	WHEN	@intAufrufart = 0
											THEN	'schließen'
											ELSE	'übernehmen'
											END


SELECT	@bButton_Neu	=	CASE	WHEN		@bBenutzer_Datenänderung = 1
											AND	@intAufrufart = 2
									THEN	1
									ELSE	0
									END


SELECT	@bButton_Abbrechen	=	CASE	WHEN	@intAufrufart = 1
										THEN	1
										ELSE	0
										END


SELECT	@bButton_Löschen	=	CASE	WHEN		@bBenutzer_Datenänderung = 1
												AND	@intAufrufart <> 0
										THEN	1
										ELSE	0
										END


SELECT	@bButton_Anonymisieren	=	CASE	WHEN		@bBenutzer_Datenänderung = 0
													OR	@bBenutzer_Datenschutz = 0
													OR	@intAufrufart = 0
											THEN	0
											ELSE	1
											END



-- *** Jetzt die Ausgabe selbst starten ***										
SELECT	@intAufrufart						AS	Aufrufart,
		@bReiter_JUR						AS	Reiter_JUR#visible,
		@bReiter_Buchhaltung				AS	Reiter_Buchhaltung#visible,
		@bReiter_Freizeiten					AS	Reiter_Freizeiten#visible,
		@bReiter_Führungszeugnis			AS	Reiter_Führungszeugnis#visible,
		@bReiter_Gemeinde					AS	Reiter_Gemeinden#visible,
		@bReiter_VER						AS	Reiter_VER#visible,
		@bReiter_Qualifikationen			AS	Reiter_Qualifikationen#visible,
		@bButton_Buchhaltung_Datenänderung	AS	Button_Buchhaltung_Datenänderung,
		@bButton_Neu						AS	Button_Neu#visible,
		@bButton_Abbrechen					AS	Button_Abbrechen#Visible,
		@bButton_Löschen					AS	Button_Löschen#visible,
		@bButton_Anonymisieren				AS	Button_anonymisieren#visible,
		@strButton_Übernehmen				AS	Button_übernehmen#caption,
		@bBenutzer_Datenschutz				AS	Benutzer_Datenschutz,
		@bBenutzer_Führungszeugnis_sehen	AS	Benutzer_Führungszeugnis_sehen,
		@bBenutzer_Führungszeugnis_email	AS	Benutzer_Führungszeugnis_email,
		@bBenutzer_Buchhaltungsdaten_sehen	AS	Benutzer_Buchhaltungsdaten_sehen,
		@bDE_Pers_Religion_Anzeige			AS	Pers_Religion_Klartext#visible,
		@bDE_Pers_Religion_Anzeige			AS	Pers_Religion_Bez#visible,
		@bDE_Pers_Krankheiten_Anzeige		AS	Pers_Krankheiten#visible,
		@bDE_Pers_Krankheiten_Anzeige		AS	Pers_Krankheiten_Bez#visible






GO
