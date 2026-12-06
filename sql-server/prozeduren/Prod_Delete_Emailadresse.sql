USE [Munus]
GO
/****** Objekt:  StoredProcedure [dbo].[Prod_Delete_Emailadresse]    Skriptdatum: 14.11.2026 23:19:07 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO


CREATE PROCEDURE [dbo].[Prod_Delete_Emailadresse] 
           
@intEmail_ID				int,
@bRückgabeID				int			= 1
		

AS

DECLARE @intGelöschte_Zeilen	int


SET NOCOUNT ON


/***********************************************
 * 1.  Verknüpfungen zur E-Mailadresse löschen *
 ***********************************************/

DELETE FROM EmailNL WHERE Email_ID = @intEmail_ID

DELETE FROM PersEmail WHERE Email_ID = @intEmail_ID

UPDATE	NLA_XML 
SET		Email_ID = NULL
WHERE	Email_ID = @intEmail_ID

UPDATE	XML 
SET		Email_ID = NULL
WHERE	Email_ID = @intEmail_ID



/************************************
 * 2.  E-Mailadresse selbst löschen *
 ************************************/

DELETE FROM Emailadressen WHERE Email_ID = @intEmail_ID

SET @intGelöschte_Zeilen = @@ROWCOUNT



IF	@bRückgabeID = 0
	BEGIN
	RETURN @intGelöschte_Zeilen
	END

	ELSE

	BEGIN
	SELECT @intGelöschte_Zeilen AS Gelöschte_Emailadressen
	RETURN
	END



RETURN @intGelöschte_Zeilen









GO
