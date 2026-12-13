USE [Munus]
GO
/****** Objekt:  StoredProcedure [dbo].[Prod_Delete_JUR]    Skriptdatum: 14.11.2026 23:19:07 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO


CREATE PROCEDURE [dbo].[Prod_Delete_JUR] 
           
		@intJUR_ID			int 
		

AS

DECLARE @strRückmeldung		varchar(250)


SET @strRückmeldung = ''


SET NOCOUNT ON


/*********************************************
 * 1. Adressverknüpfungen des Jugendrings löschen *
 *********************************************/
BEGIN

      DECLARE @TempJURAdr AS TABLE (Adr_ID int)
      DECLARE @TempJURAdrEXCL AS TABLE (Adr_ID int)
      DECLARE @TempAdr AS TABLE (Adr_ID int)

	  INSERT INTO @TempJURAdr 
	         SELECT Adr_ID 
			 FROM dbo.PersAdr 
			 WHERE JUR_ID = @intJUR_ID
      
	  INSERT INTO @TempJURAdrEXCL 
	         SELECT ADR_ID 
			 FROM PersAdr 
			 WHERE Adr_ID IN (SELECT * FROM @TempJURAdr) AND  
			       JUR_ID <> @intJUR_ID
      
	  INSERT INTO @TempAdr
	         SELECT ADR_ID 
			 FROM @TempJURAdr 
			 WHERE ADR_ID NOT IN (SELECT * FROM @TempJURAdrEXCL)

      IF (SELECT COUNT(*) FROM @TempJURAdrEXCL) > 0 
		 SET @strRückmeldung = @strRückmeldung + 'Es konnten nicht alle Adressen des Jugendrings gelöscht werden, weil diese (z.T.) noch mit weiteren Jugendring verknüpft sind' + CHAR(13) + CHAR(10)

	  DELETE FROM PersAdr WHERE JUR_ID = @intJUR_ID
	  DELETE FROM Adressen WHERE Adr_ID IN (SELECT * FROM @TempAdr)

      END



/*******************************************
 * 3. E-Mailverknüpfung des Jugendrings löschen *
 *******************************************/
BEGIN

      DECLARE @TempJUREmail AS TABLE (Email_ID int)
      DECLARE @TempJUREmailEXCL AS TABLE (Email_ID int)
      DECLARE @TempEmail AS TABLE (Email_ID int)

	  INSERT INTO	@TempJUREmail 
	         SELECT Email_ID 
			 FROM	PersEmail 
			 WHERE	JUR_ID = @intJUR_ID
      
	  INSERT INTO	@TempJUREmailEXCL 
	         SELECT Email_ID 
			 FROM	PersEmail 
			 WHERE	Email_ID IN (SELECT * FROM @TempJUREmail) AND  
					JUR_ID <> @intJUR_ID
      
	  INSERT INTO	@TempEmail
	         SELECT Email_ID 
			 FROM	@TempJUREmail 
			 WHERE	Email_ID NOT IN (SELECT * FROM @TempJUREmailEXCL)

      IF (SELECT COUNT(*) FROM @TempJUREmailEXCL) > 0 
	     SET @strRückmeldung = @strRückmeldung + 'Es konnten nicht alle E-Mailadressen des Jugendrings gelöscht werden, weil diese (z.T.) noch mit weiteren Jugendring verknüpft sind' + CHAR(13) + CHAR(10)

	  DELETE FROM PersEmail WHERE JUR_ID = @intJUR_ID
	  DELETE FROM EmailNL WHERE Email_ID IN (SELECT * FROM @TempEmail)
	  DELETE FROM Emailadressen WHERE Email_ID IN (SELECT * FROM @TempEmail)

      END



/************************************************************
 * 7. Mitarbeiterdaten in einer Jugendring des Jugendrings löschen *
 ************************************************************/
BEGIN
      DELETE FROM PersJUR WHERE JUR_ID = @intJUR_ID
      END 




/******************************************
 * 8. Kontoverknüpfung des Jugendrings löschen *
 ******************************************/
BEGIN

      DECLARE @TempJURKto AS TABLE (Kto_ID int)
      DECLARE @TempJURKtoEXCL AS TABLE (Kto_ID int)
      DECLARE @TempKto AS TABLE (Kto_ID int)

	  INSERT INTO @TempJURKto 
	         SELECT Kto_ID 
			 FROM dbo.PersKto 
			 WHERE JUR_ID = @intJUR_ID
      
	  INSERT INTO @TempJURKtoEXCL 
	         SELECT Kto_ID 
			 FROM PersKto 
			 WHERE Kto_ID IN (SELECT * FROM @TempJURKto) AND  
			       JUR_ID <> @intJUR_ID
      
	  INSERT INTO @TempKto
	         SELECT Kto_ID 
			 FROM @TempJURKto 
			 WHERE Kto_ID NOT IN (SELECT * FROM @TempJURKtoEXCL)

      IF (SELECT COUNT(*) FROM @TempJURKtoEXCL) > 0
	  	 SET @strRückmeldung = @strRückmeldung + 'Es konnten nicht alle Konten des Jugendrings gelöscht werden, weil diese (z.T.) noch mit weiteren Jugendring verknüpft sind' + CHAR(13) + CHAR(10)

	  DELETE FROM PersKto WHERE JUR_ID = @intJUR_ID
	  DELETE FROM Konten WHERE Kto_ID IN (SELECT * FROM @TempKto)

      END



/*****************************************************
 * 9. Verknüpfungen zu Rufnummern des Jugendrings löschen *
 *****************************************************/
BEGIN

      DECLARE @TempJURTel AS TABLE (Tel_ID int)
      DECLARE @TempJURTelEXCL AS TABLE (Tel_ID int)
      DECLARE @TempTel AS TABLE (Tel_ID int)

	  INSERT INTO @TempJURTel 
	         SELECT Tel_ID 
			 FROM dbo.PersTel 
			 WHERE JUR_ID = @intJUR_ID
      
	  INSERT INTO @TempJURTelEXCL 
	         SELECT Tel_ID 
			 FROM PersTel 
			 WHERE Tel_ID IN (SELECT * FROM @TempJURTel) AND  
			       JUR_ID <> @intJUR_ID
      
	  INSERT INTO @TempTel
	         SELECT Tel_ID 
			 FROM @TempJURTel 
			 WHERE Tel_ID NOT IN (SELECT * FROM @TempJURTelEXCL)

      IF (SELECT COUNT(*) FROM @TempJURTelEXCL) > 0 
	     SET @strRückmeldung = @strRückmeldung + 'Es konnten nicht alle Rufnummern des Jugendrings gelöscht werden, weil diese (z.T.) noch mit weiteren Jugendring verknüpft sind' + CHAR(13) + CHAR(10)

	  DELETE FROM PersTel WHERE JUR_ID = @intJUR_ID
	  DELETE FROM Rufnummern WHERE Tel_ID IN (SELECT * FROM @TempTel)

      END



/************************************************
 * 12. Letztlich noch die Jugendring selbst löschen *
 ************************************************/
BEGIN
      DELETE FROM Jugendringe WHERE JUR_ID=@intJUR_ID
      END



/*************************
 * 11. Hinweise ausgeben *
 *************************/
SELECT @@ROWCOUNT AS Gelöschte_Zeilen, @strRückmeldung AS Rückmeldung

RETURN








GO
