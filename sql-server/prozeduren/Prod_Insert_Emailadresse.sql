USE [Munus]
GO
/****** Objekt:  StoredProcedure [dbo].[Prod_Insert_Emailadresse]    Skriptdatum: 14.11.2026 23:19:07 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO




CREATE PROCEDURE [dbo].[Prod_Insert_Emailadresse] 
           
		@strEmail_Adresse							nvarchar(250)		= NULL,
		@bEmail_Dienstlich							bit					= 0,
		@bEmail_Privat								bit					= 1,
		@bEmail_VER									bit					= 0,
		@bEmail_aktuell								bit					= 1,
		@bEmail_Newslettersperre					bit					= 0,
		@bEmail_Sperre_Mitarbeiteraktualisierung	bit					= 0,
		@bEmail_Sperre_Geburtstagsmails				bit					= 0,
		@strEmail_Hinweistext						nvarchar(500)		= NULL,
		@intBenutzer_ID							int		= NULL,
		@bRückgabeID								bit					= 1,
	@strÄnderungshinweis	nvarchar(200)	= NULL	-- Hinweis zur Änderung, z. B. automatischer Vorgang

		

AS


SET NOCOUNT ON


DECLARE	@intEmail_ID	int



-- Die Option "privat" auswählen, falls dienstlich nicht gesetzt wurde
If @bEmail_Dienstlich = 0 AND @bEmail_Privat = 0
   SET @bEmail_Privat = 1



INSERT INTO Emailadressen (	Email_Adresse, 
							Email_Dienstlich, 
							Email_Privat, 
							Email_VER, 
							Email_Aktuell, 
							Email_Newslettersperre, 
							Email_Sperre_Mitarbeiteraktualisierung,
							Email_Sperre_Geburtstagsmails, 
							Email_Hinweistext, 
							Email_Anlagedatum, 
							Email_angelegt_durch, 
							Email_Letzte_Änderung, 
							Email_geändert_durch, Email_Änderungshinweis)
						                          
VALUES (					[dbo].[ohne_Sternchen](@strEmail_Adresse), 
							@bEmail_Dienstlich, 
							@bEmail_Privat, 
							@bEmail_VER, 
							@bEmail_aktuell, 
							@bEmail_Newslettersperre, 
							@bEmail_Sperre_Mitarbeiteraktualisierung,
							@bEmail_Sperre_Geburtstagsmails, 
							@strEmail_Hinweistext, 
							CONVERT(DATE, GETDATE()), 
							@intBenutzer_ID, 
							CONVERT(DATE, GETDATE()), 
							@intBenutzer_ID, @strÄnderungshinweis)


SET  @intEmail_ID = SCOPE_IDENTITY();        

IF	@bRückgabeID = 0
	BEGIN
	RETURN @intEmail_ID
	END

	ELSE

	BEGIN
	SELECT @intEmail_ID AS Email_ID
	RETURN
	END



RETURN @intEmail_ID






GO
