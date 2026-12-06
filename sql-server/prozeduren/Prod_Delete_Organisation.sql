USE [Munus]
GO
/****** Objekt:  StoredProcedure [dbo].[Prod_Delete_Organisation]    Skriptdatum: 14.11.2026 23:19:07 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO



CREATE PROCEDURE [dbo].[Prod_Delete_Organisation] 
           
		@intOrg_ID			int 
		

AS

DECLARE @strRückmeldung		varchar(250)


SET @strRückmeldung = ''


SET NOCOUNT ON


/***************************************************
 * 1. Adressverknüpfungen der Organisation löschen *
 ***************************************************/
BEGIN

	DECLARE @TempPersAdr AS TABLE (Adr_ID int)
	DECLARE @TempPersAdrEXCL AS TABLE (Adr_ID int)
	DECLARE @TempAdr AS TABLE (Adr_ID int)

	INSERT	INTO	@TempPersAdr 
			SELECT	Adr_ID 
			FROM	dbo.PersAdr 
			WHERE	Org_ID = @intOrg_ID
      
	INSERT	INTO	@TempPersAdrEXCL 
			SELECT	Adr_ID 
			FROM	dbo.PersAdr 
			WHERE		Adr_ID IN (SELECT Adr_ID FROM @TempPersAdr) 
					AND	(Org_ID <> @intOrg_ID OR Org_ID IS NULL)
      
	INSERT	INTO	@TempAdr
			SELECT	Adr_ID 
			FROM	@TempPersAdr 
			WHERE	Adr_ID NOT IN (SELECT Adr_ID FROM @TempPersAdrEXCL)

	IF	(SELECT COUNT(Adr_ID) FROM @TempPersAdrEXCL) > 0 
		SET @strRückmeldung = @strRückmeldung + 'Es konnten nicht alle Adressen der Organisation gelöscht werden, weil diese (z.T.) noch mit weiteren Organisationen verknüpft sind' + CHAR(13) + CHAR(10)

	DELETE FROM dbo.PersAdr		WHERE Org_ID = @intOrg_ID
	DELETE FROM dbo.Adressen	WHERE Adr_ID IN (SELECT Adr_ID FROM @TempAdr)

	END



/*************************************************
 * 2. E-Mailverknüpfung der Organisation löschen *
 *************************************************/
BEGIN

	DECLARE @TempPersEmail AS TABLE (Email_ID int)
	DECLARE @TempPersEmailEXCL AS TABLE (Email_ID int)
	DECLARE @TempEmail AS TABLE (Email_ID int)

	INSERT	INTO		@TempPersEmail 
			SELECT		Email_ID 
			FROM		dbo.PersEmail 
			WHERE		Org_ID = @intOrg_ID
      
	INSERT	INTO		@TempPersEmailEXCL 
			SELECT		Email_ID 
			FROM		dbo.PersEmail 
			WHERE		Email_ID IN (SELECT Email_ID FROM @TempPersEmail) 
					AND	(Org_ID <> @intOrg_ID OR Org_ID IS NULL)
      
	INSERT	INTO		@TempEmail
			SELECT		Email_ID 
			FROM		@TempPersEmail 
			WHERE		Email_ID NOT IN (SELECT Email_ID FROM @TempPersEmailEXCL)

	IF	(SELECT COUNT(Email_ID) FROM @TempPersEmailEXCL) > 0 
		SET @strRückmeldung = @strRückmeldung + 'Es konnten nicht alle E-Mailadressen der Organisation gelöscht werden, weil diese (z.T.) noch mit weiteren Organisationen verknüpft sind' + CHAR(13) + CHAR(10)

	DELETE FROM dbo.PersEmail		WHERE Org_ID = @intOrg_ID
	DELETE FROM dbo.EmailNL			WHERE Email_ID IN (SELECT Email_ID FROM @TempEmail)
	DELETE FROM dbo.Emailadressen	WHERE Email_ID IN (SELECT Email_ID FROM @TempEmail)

	END



/******************************************
 * 3. Kontoverknüpfung der Organisation löschen *
 ******************************************/
BEGIN

	DECLARE @TempPersKto AS TABLE (Kto_ID int)
	DECLARE @TempPersKtoEXCL AS TABLE (Kto_ID int)
	DECLARE @TempKto AS TABLE (Kto_ID int)

	INSERT	INTO		@TempPersKto 
			SELECT		Kto_ID 
			FROM		dbo.PersKto 
			WHERE		Org_ID = @intOrg_ID
      
	INSERT	INTO		@TempPersKtoEXCL 
			SELECT		Kto_ID 
			FROM		dbo.PersKto 
			WHERE		Kto_ID IN (SELECT Kto_ID FROM @TempPersKto) 
					AND	(Org_ID <> @intOrg_ID OR Org_ID IS NULL)
      
	INSERT	INTO		@TempKto
			SELECT		Kto_ID 
			FROM		@TempPersKto 
			WHERE		Kto_ID NOT IN (SELECT Kto_ID FROM @TempPersKtoEXCL)

	IF	(SELECT COUNT(*) FROM @TempPersKtoEXCL) > 0
		SET @strRückmeldung = @strRückmeldung + 'Es konnten nicht alle Konten der Organisation gelöscht werden, weil diese (z.T.) noch mit weiteren Organisationen verknüpft sind' + CHAR(13) + CHAR(10)

	DELETE FROM dbo.PersKto	WHERE Org_ID = @intOrg_ID
	DELETE FROM dbo.Konten	WHERE Kto_ID IN (SELECT Kto_ID FROM @TempKto)

	END



/***********************************************************
 * 4. Verknüpfungen zu Rufnummern der Organisation löschen *
 ***********************************************************/
BEGIN

	DECLARE @TempPersTel AS TABLE (Tel_ID int)
	DECLARE @TempPersTelEXCL AS TABLE (Tel_ID int)
	DECLARE @TempTel AS TABLE (Tel_ID int)

	INSERT	INTO		@TempPersTel 
			SELECT		Tel_ID 
			FROM		dbo.PersTel 
			WHERE		Org_ID = @intOrg_ID
      
	INSERT	INTO		@TempPersTelEXCL 
			SELECT		Tel_ID 
			FROM		dbo.PersTel 
			WHERE		Tel_ID IN (SELECT Tel_ID FROM @TempPersTel) 
					AND Org_ID <> @intOrg_ID
      
	INSERT	INTO		@TempTel
			SELECT		Tel_ID 
			FROM		@TempPersTel 
			WHERE		Tel_ID NOT IN (SELECT Tel_ID FROM @TempPersTelEXCL)

	IF	(SELECT COUNT(Tel_ID) FROM @TempPersTelEXCL) > 0 
		SET @strRückmeldung = @strRückmeldung + 'Es konnten nicht alle Rufnummern der Organisation gelöscht werden, weil diese (z.T.) noch mit weiteren Organisationen verknüpft sind' + CHAR(13) + CHAR(10)

	DELETE FROM dbo.PersTel		WHERE Org_ID = @intOrg_ID
	DELETE FROM dbo.Rufnummern	WHERE Tel_ID IN (SELECT Tel_ID FROM @TempTel)

	END




/***********************************************************
 * 5. Verknüpfung der Organisation zu einer Person löschen *
 ***********************************************************/
BEGIN
	DELETE FROM dbo.OrgVerknüpfung WHERE Org_ID = @intOrg_ID
	END 



/*****************************************************
 * 6. Letztlich noch die Organisation selbst löschen *
 *****************************************************/
BEGIN
      DELETE FROM dbo.Organisationen WHERE Org_ID = @intOrg_ID
      END



/************************
 * 7. Hinweise ausgeben *
 ************************/
SELECT @@ROWCOUNT AS Gelöschte_Zeilen, @strRückmeldung AS Rückmeldung


RETURN









GO
