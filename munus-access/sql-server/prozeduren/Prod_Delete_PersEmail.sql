USE [Munus]
GO
/****** Objekt:  StoredProcedure [dbo].[Prod_Delete_PersEmail]    Skriptdatum: 14.11.2026 23:19:07 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO


CREATE PROCEDURE [dbo].[Prod_Delete_PersEmail] 
           
@intPersEmail_ID			int 


		

AS


DECLARE @intTempEmail		int
DECLARE @strRückmeldung		varchar(250)


SET NOCOUNT ON


/************************************************************
 *  Verknüpfung zu einer E-Mailadresse der Person löschen   *
 ************************************************************/
SET @intTempEmail = (SELECT Email_ID FROM PersEmail WHERE PersEmail_ID = @intPersEmail_ID)

-- Es sind weitere Personen mit der E-Mailadresse verknüpft
IF	(SELECT COUNT(*) FROM PersEmail WHERE Email_ID=@intTempEmail) > 1 
	BEGIN
	DELETE FROM PersEmail WHERE PersEmail_ID = @intPersEmail_ID
	SET @strRückmeldung = 'Die E-Mailadresse wurde nicht gelöscht, weil sie noch mit weiteren Personen verbunden ist.'
	SELECT @@ROWCOUNT AS Gelöschte_Zeilen, @strRückmeldung AS Rückmeldung
	END
		 
	-- Nur die aktuelle Person war mit der E-Mailadresse verknüpft
	ELSE
	BEGIN
	UPDATE NLA_XML SET Email_ID = NULL WHERE Email_ID = @intTempEmail
	UPDATE XML SET Email_ID = NULL WHERE Email_ID = @intTempEmail
	DELETE FROM EmailNL WHERE Email_ID = @intTempEmail
	DELETE FROM PersEmail WHERE PersEmail_ID = @intPersEmail_ID
	DELETE FROM Emailadressen WHERE Email_ID = @intTempEmail
	SELECT @@ROWCOUNT AS Gelöschte_Zeilen
	END
	  


RETURN 








GO
