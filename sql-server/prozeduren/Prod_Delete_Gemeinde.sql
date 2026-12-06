USE [Munus]
GO
/****** Objekt:  StoredProcedure [dbo].[Prod_Delete_Gemeinde]    Skriptdatum: 14.11.2026 23:19:07 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE PROCEDURE [dbo].[Prod_Delete_Gemeinde] 
           
		@intGmd_ID			int 
		

AS  


DECLARE @strRückmeldung		varchar(250)


SET @strRückmeldung = ''


SET NOCOUNT ON


/***********************************************
 * 1. Adressverknüpfungen der Gemeinde löschen *
 ***********************************************/
BEGIN

	DECLARE @TempGmdAdr AS TABLE (Adr_ID int)
	DECLARE @TempGmdAdrEXCL AS TABLE (Adr_ID int)
	DECLARE @TempAdr AS TABLE (Adr_ID int)

	INSERT	INTO		@TempGmdAdr 
			SELECT		Adr_ID 
			FROM		dbo.PersAdr 
			WHERE		Gmd_ID = @intGmd_ID
      
	INSERT	INTO		@TempGmdAdrEXCL 
			SELECT		ADR_ID
			FROM		dbo.PersAdr 
			WHERE		Adr_ID IN (SELECT Adr_ID FROM @TempGmdAdr) 
					AND	(Gmd_ID <> @intGmd_ID OR Gmd_ID IS NULL)
      
	INSERT	INTO		@TempAdr
			SELECT		ADR_ID 
			FROM		@TempGmdAdr 
			WHERE		ADR_ID NOT IN (SELECT Adr_ID FROM @TempGmdAdrEXCL)

	IF	(SELECT COUNT(Adr_ID) FROM @TempGmdAdrEXCL) > 0 
		SET @strRückmeldung = @strRückmeldung + 'Es konnten nicht alle Adressen der Gemeinde gelöscht werden, weil diese (z.T.) noch mit weiteren Gemeinden verknüpft sind' + CHAR(13) + CHAR(10)

	DELETE FROM dbo.PersAdr WHERE Gmd_ID = @intGmd_ID
	DELETE FROM dbo.Adressen WHERE Adr_ID IN (SELECT Adr_ID FROM @TempAdr)

	END



/*********************************************
 * 3. E-Mailverknüpfung der Gemeinde löschen *
 *********************************************/
BEGIN

	DECLARE @TempGmdEmail AS TABLE (Email_ID int)
	DECLARE @TempGmdEmailEXCL AS TABLE (Email_ID int)
	DECLARE @TempEmail AS TABLE (Email_ID int)

	INSERT	INTO		@TempGmdEmail 
			SELECT		Email_ID 
			FROM		dbo.PersEmail 
			WHERE		Gmd_ID = @intGmd_ID
      
	INSERT	INTO		@TempGmdEmailEXCL 
			SELECT		Email_ID 
			FROM		dbo.PersEmail 
			WHERE		Email_ID IN (SELECT Email_ID FROM @TempGmdEmail) 
					AND (Gmd_ID <> @intGmd_ID OR Gmd_ID IS NULL)
      
	INSERT	INTO		@TempEmail
			SELECT		Email_ID 
			FROM		@TempGmdEmail 
			WHERE		Email_ID NOT IN (SELECT Email_ID FROM @TempGmdEmailEXCL)

	IF	(SELECT COUNT(Email_ID) FROM @TempGmdEmailEXCL) > 0 
		SET @strRückmeldung = @strRückmeldung + 'Es konnten nicht alle E-Mailadressen der Gemeinde gelöscht werden, weil diese (z.T.) noch mit weiteren Gemeinden verknüpft sind' + CHAR(13) + CHAR(10)

	DELETE FROM dbo.PersEmail		WHERE Gmd_ID = @intGmd_ID
	DELETE FROM dbo.EmailNL			WHERE Email_ID IN (SELECT Email_ID FROM @TempEmail)
	DELETE FROM dbo.Emailadressen	WHERE Email_ID IN (SELECT Email_ID FROM @TempEmail)

	END



/***********************************************************************
 * 7a. Mitarbeiterdaten in einer Gmd der Gemeinde löschen - Funktionen *
 ***********************************************************************/
BEGIN
	DELETE FROM dbo.PersGmd_Mitarbeiter
	WHERE PersGmd_ID IN		(	SELECT	PersGmd_ID
								FROM	dbo.PersGmd
								WHERE	Gmd_ID = @intGmd_ID
							)
	END

/********************************************************************************
 * 7b. Mitarbeiterdaten in einer Gmd der Gemeinde löschen - Gemeindeverknüpfung *
 ********************************************************************************/
BEGIN
	DELETE FROM dbo.PersGmd 
	WHERE Gmd_ID = @intGmd_ID
	END 



/*************************************************
 * 8. Jugendring-Zugehörigkeiten einer Gemeinde löschen *
 *************************************************/
BEGIN
	DELETE FROM dbo.GmdJUR 
	WHERE Gmd_ID = @intGmd_ID
	END 


/******************************************
 * 9. Kontoverknüpfung der Gemeinde löschen *
 ******************************************/
BEGIN
	DECLARE @TempGmdKto AS TABLE (Kto_ID int)
	DECLARE @TempGmdKtoEXCL AS TABLE (Kto_ID int)
	DECLARE @TempKto AS TABLE (Kto_ID int)

	INSERT	INTO		@TempGmdKto 
			SELECT		Kto_ID 
			FROM		dbo.PersKto 
			WHERE		Gmd_ID = @intGmd_ID
      
	INSERT	INTO		@TempGmdKtoEXCL 
			SELECT		Kto_ID 
			FROM		dbo.PersKto 
			WHERE		Kto_ID IN (SELECT Kto_ID FROM @TempGmdKto) 
					AND (Gmd_ID <> @intGmd_ID OR Gmd_ID IS NULL)
      
	INSERT	INTO		@TempKto
			SELECT		Kto_ID 
			FROM		@TempGmdKto 
			WHERE		Kto_ID NOT IN (SELECT Kto_ID FROM @TempGmdKtoEXCL)

	IF	(SELECT COUNT(*) FROM @TempGmdKtoEXCL) > 0
		SET @strRückmeldung = @strRückmeldung + 'Es konnten nicht alle Konten der Gemeinde gelöscht werden, weil diese (z.T.) noch mit weiteren Gemeinden verknüpft sind' + CHAR(13) + CHAR(10)

	DELETE FROM dbo.PersKto		WHERE Gmd_ID = @intGmd_ID
	DELETE FROM dbo.Konten		WHERE Kto_ID IN (SELECT Kto_ID FROM @TempKto)

	END



/*****************************************************
 * 10. Verknüpfungen zu Rufnummern der Gemeinde löschen *
 *****************************************************/
BEGIN

	DECLARE @TempGmdTel AS TABLE (Tel_ID int)
	DECLARE @TempGmdTelEXCL AS TABLE (Tel_ID int)
	DECLARE @TempTel AS TABLE (Tel_ID int)

	INSERT	INTO		@TempGmdTel 
			SELECT		Tel_ID 
			FROM		dbo.PersTel 
			WHERE		Gmd_ID = @intGmd_ID
      
	INSERT	INTO		@TempGmdTelEXCL 
			SELECT		Tel_ID 
			FROM		dbo.PersTel 
			WHERE		Tel_ID IN (SELECT Tel_ID FROM @TempGmdTel) 
					AND (Gmd_ID <> @intGmd_ID OR Gmd_ID IS NULL)
      
	INSERT	INTO		@TempTel
			SELECT		Tel_ID 
			FROM		@TempGmdTel 
			WHERE		Tel_ID NOT IN (SELECT Tel_ID FROM @TempGmdTelEXCL)

	IF	(SELECT COUNT(Tel_ID) FROM @TempGmdTelEXCL) > 0 
		SET @strRückmeldung = @strRückmeldung + 'Es konnten nicht alle Rufnummern der Gemeinde gelöscht werden, weil diese (z.T.) noch mit weiteren Gemeinden verknüpft sind' + CHAR(13) + CHAR(10)

	DELETE FROM dbo.PersTel		WHERE Gmd_ID = @intGmd_ID
	DELETE FROM dbo.Rufnummern	WHERE Tel_ID IN (SELECT Tel_ID FROM @TempTel)

      END



/************************************************
 * 11. Letztlich noch die Gmd selbst löschen *
 ************************************************/
BEGIN
	DELETE FROM dbo.Gemeinden WHERE Gmd_ID=@intGmd_ID
	END



/*************************
 * 12. Hinweise ausgeben *
 *************************/
SELECT @@ROWCOUNT AS Gelöschte_Zeilen, @strRückmeldung AS Rückmeldung


RETURN






GO
