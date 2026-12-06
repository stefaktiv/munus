USE [Munus]
GO
/****** Objekt:  StoredProcedure [dbo].[Prod_Delete_Person_anonymisieren]    Skriptdatum: 14.11.2026 23:19:07 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO



CREATE PROCEDURE [dbo].[Prod_Delete_Person_anonymisieren] 
           
		@intPers_ID			int,
		@intVER_ID			int,
		@intBenutzer_ID		int
		

AS

DECLARE @strRückmeldung			varchar(250)
DECLARE	@strPers_Nachname		nvarchar(100)	= NULL
DECLARE	@strPers_Vorname		nvarchar(100)	= NULL
DECLARE	@strPers_Geburtsdatum	nvarchar(20)
DECLARE	@dPers_Geburtsdatum		datetime


SET @strRückmeldung = ''




--Das Geburtsdatum der Person holen und verändern
SELECT	@dPers_Geburtsdatum = DATEADD(DD,0,DATEADD(m, DATEDIFF(m,0,(SELECT Pers_Geburtsdatum FROM Personen WHERE Pers_ID = @intPers_ID)), 0))	

-- Personalien für Hashwert holen
SELECT	@strPers_Nachname		= Pers_Nachname,
		@strPers_Vorname		= Pers_Vorname,
		@strPers_Geburtsdatum	= CONVERT(NVARCHAR, Pers_Geburtsdatum)
FROM	Personen
WHERE	Pers_ID = @intPers_ID


SET NOCOUNT ON


/*********************************************
 * 1. Adressverknüpfungen der Person löschen *
 *********************************************/
BEGIN

	DECLARE @TempPersAdr AS TABLE (Adr_ID int)
	DECLARE @TempPersAdrEXCL AS TABLE (Adr_ID int)
	DECLARE @TempAdr AS TABLE (Adr_ID int)

	INSERT	INTO	@TempPersAdr 
			SELECT	Adr_ID 
			FROM	dbo.PersAdr 
			WHERE	Pers_ID = @intPers_ID
      
	INSERT	INTO		@TempPersAdrEXCL 
			SELECT		Adr_ID 
			FROM		dbo.PersAdr 
			WHERE		Adr_ID IN (SELECT Adr_ID FROM @TempPersAdr) 
					AND	(Pers_ID <> @intPers_ID OR Pers_ID IS NULL)
      
	INSERT	INTO	@TempAdr
			SELECT	Adr_ID 
			FROM	@TempPersAdr 
			WHERE	Adr_ID NOT IN (SELECT Adr_ID FROM @TempPersAdrEXCL)

	IF	(SELECT COUNT(Adr_ID) FROM @TempPersAdrEXCL) > 0 
		SET @strRückmeldung = @strRückmeldung + 'Es konnten nicht alle Adressen der Person gelöscht werden, weil diese (z.T.) noch mit weiteren Personen verknüpft sind' + CHAR(13) + CHAR(10)

	DELETE FROM dbo.PersAdr		WHERE Pers_ID = @intPers_ID
	DELETE FROM dbo.Adressen	WHERE Adr_ID IN (SELECT Adr_ID FROM @TempAdr)

	END



/*********************************************************
 * 2. Verknüpfung der Person zu einem Jugendring löschen *
 *********************************************************/
BEGIN
	DELETE FROM dbo.PersJUR WHERE Pers_ID = @intPers_ID
	END 




/*******************************************
 * 3. E-Mailverknüpfung der Person löschen *
 *******************************************/
BEGIN

	DECLARE @TempPersEmail AS TABLE (Email_ID int)
	DECLARE @TempPersEmailEXCL AS TABLE (Email_ID int)
	DECLARE @TempEmail AS TABLE (Email_ID int)

	INSERT	INTO		@TempPersEmail 
			SELECT		Email_ID 
			FROM		dbo.PersEmail 
			WHERE		Pers_ID = @intPers_ID
      
	INSERT	INTO		@TempPersEmailEXCL 
			SELECT		Email_ID 
			FROM		dbo.PersEmail 
			WHERE		Email_ID IN (SELECT Email_ID FROM @TempPersEmail) 
					AND	(Pers_ID <> @intPers_ID OR Pers_ID IS NULL)
      
	INSERT	INTO		@TempEmail
			SELECT		Email_ID 
			FROM		@TempPersEmail 
			WHERE		Email_ID NOT IN (SELECT Email_ID FROM @TempPersEmailEXCL)

	IF	(SELECT COUNT(Email_ID) FROM @TempPersEmailEXCL) > 0 
		SET @strRückmeldung = @strRückmeldung + 'Es konnten nicht alle E-Mailadressen der Person gelöscht werden, weil diese (z.T.) noch mit weiteren Personen verknüpft sind' + CHAR(13) + CHAR(10)

	DELETE FROM dbo.PersEmail		WHERE Pers_ID = @intPers_ID
	DELETE FROM dbo.EmailNL			WHERE Email_ID IN (SELECT Email_ID FROM @TempEmail)
	DELETE FROM dbo.Emailadressen	WHERE Email_ID IN (SELECT Email_ID FROM @TempEmail)

	END



/*******************************************************
 * 6. Mitarbeiterdaten in einem Verband der Person löschen *
 *******************************************************/
BEGIN
	DELETE FROM dbo.PersVER WHERE Pers_ID = @intPers_ID
	END 



/************************************************************
 * 7. Mitarbeiterdaten in einer Gemeinde der Person löschen *
 ************************************************************/
BEGIN
	DELETE FROM dbo.PersGmd WHERE Pers_ID = @intPers_ID
	END 



/******************************************************************
 * 7a. Beziehungen der Person zu anderen Personen löschen          *
 *     (beide Richtungen des Paars)                                *
 ******************************************************************/
BEGIN
	DELETE FROM dbo.PersPers WHERE Pers_ID = @intPers_ID OR Pers_ID_Bezugsperson = @intPers_ID
	END 




/******************************************
 * 8. Kontoverknüpfung der Person löschen *
 ******************************************/
BEGIN

	DECLARE @TempPersKto AS TABLE (Kto_ID int)
	DECLARE @TempPersKtoEXCL AS TABLE (Kto_ID int)
	DECLARE @TempKto AS TABLE (Kto_ID int)

	INSERT	INTO		@TempPersKto 
			SELECT		Kto_ID 
			FROM		dbo.PersKto 
			WHERE		Pers_ID = @intPers_ID
      
	INSERT	INTO		@TempPersKtoEXCL 
			SELECT		Kto_ID 
			FROM		PersKto 
			WHERE		Kto_ID IN (SELECT Kto_ID FROM @TempPersKto) 
					AND	(Pers_ID <> @intPers_ID OR Pers_ID IS NULL)
      
	INSERT	INTO		@TempKto
			SELECT		Kto_ID 
			FROM		@TempPersKto 
			WHERE		Kto_ID NOT IN (SELECT Kto_ID FROM @TempPersKtoEXCL)

	IF	(SELECT COUNT(*) FROM @TempPersKtoEXCL) > 0
		SET @strRückmeldung = @strRückmeldung + 'Es konnten nicht alle Konten der Person gelöscht werden, weil diese (z.T.) noch mit weiteren Personen verknüpft sind' + CHAR(13) + CHAR(10)

	DELETE FROM dbo.PersKto	WHERE Pers_ID = @intPers_ID
	DELETE FROM dbo.Konten	WHERE Kto_ID IN (SELECT Kto_ID FROM @TempKto)

	END



/*****************************************************
 * 9. Verknüpfungen zu Rufnummern der Person löschen *
 *****************************************************/
BEGIN

	DECLARE @TempPersTel AS TABLE (Tel_ID int)
	DECLARE @TempPersTelEXCL AS TABLE (Tel_ID int)
	DECLARE @TempTel AS TABLE (Tel_ID int)

	INSERT	INTO		@TempPersTel 
			SELECT		Tel_ID 
			FROM		dbo.PersTel 
			WHERE		Pers_ID = @intPers_ID
      
	INSERT	INTO		@TempPersTelEXCL 
			SELECT		Tel_ID 
			FROM		dbo.PersTel 
			WHERE		Tel_ID IN (SELECT Tel_ID FROM @TempPersTel) 
					AND Pers_ID <> @intPers_ID
      
	INSERT	INTO		@TempTel
			SELECT		Tel_ID 
			FROM		@TempPersTel 
			WHERE		Tel_ID NOT IN (SELECT Tel_ID FROM @TempPersTelEXCL)

	IF	(SELECT COUNT(Tel_ID) FROM @TempPersTelEXCL) > 0 
		SET @strRückmeldung = @strRückmeldung + 'Es konnten nicht alle Rufnummern der Person gelöscht werden, weil diese (z.T.) noch mit weiteren Personen verknüpft sind' + CHAR(13) + CHAR(10)

	DELETE FROM dbo.PersTel		WHERE Pers_ID = @intPers_ID
	DELETE FROM dbo.Rufnummern	WHERE Tel_ID IN (SELECT Tel_ID FROM @TempTel)

	END



/************************************************************************
 * 11. Falls die Person Gruppenleiter war - diese Informationen löschen *
 ************************************************************************/
BEGIN
	IF	(SELECT COUNT(*) FROM dbo.Ressourcen WHERE Pers_ID=@intPers_ID) > 0
		BEGIN 
			UPDATE dbo.Ressourcen SET Pers_ID = NULL WHERE Pers_ID=@intPers_ID
			SET @strRückmeldung = @strRückmeldung + 'Achtung! Die Person war Gruppenleiter einer Gruppenanmeldung. Diese Zuordnung wurde gelöscht!' + CHAR(13) + CHAR(10)
			END
		END



/************************************************************
 * 12. Verknüpfung der Person zu einer Organisation löschen *
 ************************************************************/
BEGIN
	DELETE FROM dbo.OrgVerknüpfung WHERE Pers_ID = @intPers_ID
	END 



/***********************************************************
 * 12a. Verknüpfungen der Person zu Kalendereinträgen löschen *
 ***********************************************************/
BEGIN
	DELETE FROM dbo.KalVerknüpfung WHERE Pers_ID = @intPers_ID
	END 



/************************************************************
 * 13. Logeinträge zu Führungszeugnissen der Person löschen *
 ************************************************************/
BEGIN
	DELETE FROM dbo.LogFÜZ WHERE Pers_ID = @intPers_ID
	END 


/*********************************************************
 * 14. Einträge zu Führungszeugnissen der Person löschen *
 *********************************************************/
BEGIN
	DELETE FROM dbo.Führungszeugnisse WHERE Pers_ID = @intPers_ID
	END 


/*********************************************************************************
 * 15. Einträge zu Führungszeugnissen der Person in der Zentraldatenbank löschen *
 *********************************************************************************/
BEGIN
	DELETE FROM Zentraldateien.dbo.Führungszeugnisse 
	WHERE		VER_ID = @intVER_ID
			AND	Pers_ID = @intPers_ID
	END 


/***********************************************
 * 15. Letztlich noch die Person anonymisieren *
 ***********************************************/
BEGIN
		UPDATE	dbo.Personen
		SET		Pers_Status				= 300,
				Pers_Vorname			= 'Anonymisiert',
				Pers_Nachname			= 'Anonymisiert',
				Pers_Vorname_Weitere	= NULL,
				Pers_Geburtsdatum		= @dPers_Geburtsdatum,
				Pers_Geburtsort			= NULL,
				Pers_Geburtsland		= NULL,
				Pers_Religion			= NULL,
				Pers_Nickname			= NULL,
				Pers_Zwilling			= 0,
				Pers_Geburtstag_Kalender	= 0,
				Pers_Krankheiten		= NULL,
				Pers_Hinweistext		= HASHBYTES('SHA2_256', @strPers_Nachname + '-' + @strPers_Vorname + '-' + @strPers_Geburtsdatum),
				Pers_Letzte_Änderung	= CONVERT(DATE, GETDATE()),
				Pers_geändert_durch		= @intBenutzer_ID,
				Pers_Änderungshinweis = NULL
		WHERE Pers_ID=@intPers_ID
	END


/*************************
 * 16. Hinweise ausgeben *
 *************************/
SELECT @@ROWCOUNT AS Anonymisierte_Personen, @strRückmeldung AS Rückmeldung


RETURN









GO
