USE [Munus]
GO
/****** Objekt:  StoredProcedure [dbo].[Prod_Delete_Person]    Skriptdatum: 14.11.2026 23:19:07 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO



CREATE PROCEDURE [dbo].[Prod_Delete_Person] 
           
		@intPers_ID			int,
		@intVER_ID			int,
		@intAufrufart		int = 0
		

AS

DECLARE @strRückmeldung			nvarchar(250)
DECLARE	@intAnzahl_EÜR_PFZ		int
DECLARE	@intAnzahl_EÜR_Pers		int


SET @strRückmeldung = ''


SET NOCOUNT ON


-- Sofortausstieg, falls keine Aufrufart übergeben wurde
IF	@intAufrufart = 0
	RETURN


-- Es handelt sich um die Vorprüfung zur eigentlichen Löschung
IF	@intAufrufart = 1
	BEGIN
	
	-- Anzahl der echten Zahlvorgänge im Zusammenhang mit Freizeitanmeldungen
	SELECT	@intAnzahl_EÜR_PFZ =	(	SELECT		COUNT(BU.BU_ID)
	
										FROM		dbo.Personen P

													INNER JOIN
													dbo.PersFZ PFZ		ON	P.Pers_ID = PFZ.Pers_ID

													INNER JOIN
													dbo.Buchungen BU	ON	BU.PersFZ_ID = PFZ.PersFZ_ID

													INNER JOIN
													dbo.Buchungsart BUA	ON	BU.BUA_ID = BUA.BUA_ID

										WHERE		P.Pers_ID = @intPers_ID
												AND	BUA.BUA_EÜR = 1
									)


	SELECT	@intAnzahl_EÜR_Pers	=	(	SELECT		COUNT(BU.BU_ID)

										FROM		dbo.Personen P

													INNER JOIN
													dbo.Buchungen BU	ON P.Pers_ID = BU.Pers_ID	

													INNER JOIN
													dbo.Buchungsart BUA	ON	BU.BUA_ID = BUA.BUA_ID

										WHERE		P.Pers_ID = @intPers_ID
												AND	BU.PersFZ_ID IS NULL
												AND	BUA.BUA_EÜR = 1
									)

	IF	@intAnzahl_EÜR_PFZ + @intAnzahl_EÜR_Pers = 0
		BEGIN
		SELECT	1 AS Ergebnis, 'Es gibt keine Buchungen, welche die Löschung der Person verhindern' AS Rückmeldung
		RETURN
		END

	IF	@intAnzahl_EÜR_PFZ + @intAnzahl_EÜR_Pers > 0
		BEGIN
		SELECT	-1 AS Ergebnis, 'Es gibt Buchungen, welche die Löschung der Person verhindern (' + 
				CONVERT(NVARCHAR, @intAnzahl_EÜR_PFZ) + 'x mit Bezug zu einer Anmeldung, ' + 
				CONVERT(NVARCHAR, @intAnzahl_EÜR_Pers) + 'x mit einer anderen Verknüpfung zur Person)' AS Rückmeldung
		RETURN
		END
	
	-- Fehlermeldung 
	SELECT	0 AS Ergebnis, 'Fehler - der Code sollte nicht bis hierher kommen!' AS Rückmeldung
	RETURN

	END





/*******************************************************************************
 * Löschen in einer Transaktion: bei einem Fehler wird alles zurückgenommen,     *
 * statt die Person nur teilweise zu löschen                                    *
 *******************************************************************************/
SET XACT_ABORT ON
BEGIN TRANSACTION

DECLARE @intGelöscht int

/*******************************************************************************
 * 0. Online-Anmeldungen (XML) der Person: übernommene löschen, bei den übrigen *
 *    den Verweis auf die Person und ihre Anmeldungen leeren (die Verweise auf  *
 *    Anschrift, E-Mail und Rufnummern folgen bei den jeweiligen Schritten)     *
 *******************************************************************************/
BEGIN
	DELETE FROM dbo.[XML]	WHERE Pers_ID = @intPers_ID AND XML_Importiert = 1
	UPDATE dbo.[XML]		SET PersFZ_ID = NULL	WHERE PersFZ_ID IN (SELECT PersFZ_ID FROM dbo.PersFZ WHERE Pers_ID = @intPers_ID)
	UPDATE dbo.[XML]		SET Pers_ID = NULL		WHERE Pers_ID = @intPers_ID
	END


/*********************************************
 * 1. Adressverknüpfungen der Person löschen *
 *********************************************/
BEGIN

	DECLARE @TempPersAdr AS TABLE (Adr_ID int)
	DECLARE @TempPersAdrEXCL AS TABLE (Adr_ID int)
	DECLARE @TempAdr AS TABLE (Adr_ID int)

	INSERT	INTO @TempPersAdr 
			SELECT Adr_ID 
			FROM dbo.PersAdr 
			WHERE Pers_ID = @intPers_ID
      
	INSERT	INTO @TempPersAdrEXCL 
			SELECT Adr_ID 
			FROM dbo.PersAdr 
			WHERE		Adr_ID IN (SELECT Adr_ID FROM @TempPersAdr) 
					AND	(Pers_ID <> @intPers_ID OR Pers_ID IS NULL)
      
	INSERT	INTO	@TempAdr
			SELECT	Adr_ID 
			FROM	@TempPersAdr 
			WHERE	Adr_ID NOT IN (SELECT Adr_ID FROM @TempPersAdrEXCL)

	IF	(SELECT COUNT(Adr_ID) FROM @TempPersAdrEXCL) > 0 
		SET @strRückmeldung = @strRückmeldung + 'Es konnten nicht alle Adressen der Person gelöscht werden, weil diese (z.T.) noch mit weiteren Personen verknüpft sind' + CHAR(13) + CHAR(10)

	DELETE FROM dbo.PersAdr		WHERE Pers_ID = @intPers_ID
	UPDATE dbo.[XML]			SET Adr_ID = NULL WHERE Adr_ID IN (SELECT Adr_ID FROM @TempAdr)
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
	UPDATE dbo.[XML]				SET Email_ID = NULL WHERE Email_ID IN (SELECT Email_ID FROM @TempEmail)
	DELETE FROM dbo.Emailadressen	WHERE Email_ID IN (SELECT Email_ID FROM @TempEmail)

	END




/***********************************************
 * 4. Buchhaltungsdaten der Person umschreiben / löschen *
 ***********************************************/
BEGIN
	DELETE FROM dbo.Buchungen	WHERE PersFZ_ID IN (SELECT PersFZ_ID FROM PersFZ WHERE Pers_ID = @intPers_ID)
	END

BEGIN
	UPDATE	dbo.Buchungen
	SET		Pers_ID = NULL
	WHERE	Pers_ID = @intPers_ID
	END 




/*********************************************
 * 5. Freizeitanmeldungen der Person löschen *
 *********************************************/
BEGIN
	DELETE FROM dbo.PersFZRES	WHERE PersFZ_ID IN (SELECT PersFZ_ID FROM PersFZ WHERE Pers_ID = @intPers_ID)
	DELETE FROM dbo.LogPersFZ	WHERE PersFZ_ID IN (SELECT PersFZ_ID FROM PersFZ WHERE Pers_ID = @intPers_ID)
	DELETE FROM dbo.PersFZ		WHERE Pers_ID = @intPers_ID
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
	UPDATE dbo.[XML]			SET Tel_ID = NULL	WHERE Tel_ID IN (SELECT Tel_ID FROM @TempTel)
	UPDATE dbo.[XML]			SET Handy_ID = NULL	WHERE Handy_ID IN (SELECT Tel_ID FROM @TempTel)
	UPDATE dbo.[XML]			SET Fax_ID = NULL	WHERE Fax_ID IN (SELECT Tel_ID FROM @TempTel)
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


/************************************************
 * 15. Letztlich noch die Person selbst löschen *
 ************************************************/
BEGIN
      DELETE FROM dbo.Personen WHERE Pers_ID=@intPers_ID
      END

SET @intGelöscht = @@ROWCOUNT

COMMIT TRANSACTION


/*************************
 * 16. Hinweise ausgeben *
 *************************/
SELECT @intGelöscht AS Gelöschte_Zeilen, @strRückmeldung AS Rückmeldung


RETURN









GO
