USE [Munus]
GO
/****** Objekt:  StoredProcedure [dbo].[Prod_Insert_Emailversand]    Skriptdatum: 14.11.2026 23:19:07 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE PROCEDURE [dbo].[Prod_Insert_Emailversand] 
           
	@intEmail_ID						int				= 0,
	@strVersand_Betreff					nvarchar(250)	= NULL,
	@intVersand_Newsletterart			int				= 0,
	@intBenutzer_ID					int	= NULL		


AS


SET NOCOUNT ON


DECLARE @intVersand_ID int



INSERT INTO Emailversand (	Email_ID, Versand_Datum, Versand_Uhrzeit, Versand_Betreff, Versand_Newsletterart, Versand_durch)
						                          
VALUES (@intEmail_ID, CONVERT(DATE, GETDATE()), CONVERT(time, GETDATE()), @strVersand_Betreff, 
        @intVersand_Newsletterart, @intBenutzer_ID)


SET @intVersand_ID = SCOPE_IDENTITY();

SELECT @intVersand_ID AS Versand_ID


RETURN 


GO
