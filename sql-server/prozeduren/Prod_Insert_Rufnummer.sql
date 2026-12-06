USE [Munus]
GO
/****** Objekt:  StoredProcedure [dbo].[Prod_Insert_Rufnummer]    Skriptdatum: 14.11.2026 23:19:07 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO


CREATE PROCEDURE [dbo].[Prod_Insert_Rufnummer] 
           

		@strTel_Landesvorwahl				nvarchar(10)	= NULL, 
		@strTel_Vorwahl						nvarchar(10)	= NULL, 
		@strTel_Rufnummer					nvarchar(10)	= NULL, 
		@strTel_Durchwahl					nvarchar(10)	= NULL, 
		@bTel_Dienstlich					bit				= 0, 
		@bTel_Privat						bit				= -1, 
        @bTel_Handy							bit				= 0,
		@bTel_Fax							bit				= 0,
		@bTel_Aktuell						bit				= -1,
		@strTel_Hinweistext					nvarchar(255)	= NULL,
		@intBenutzer_ID					int	= NULL,
		@bRückgabeID						bit				= 0,
	@strÄnderungshinweis	nvarchar(200)	= NULL	-- Hinweis zur Änderung, z. B. automatischer Vorgang



AS


DECLARE @intTel_ID	int


SET NOCOUNT ON



INSERT INTO Rufnummern (	Tel_Landesvorwahl, 
							Tel_Vorwahl, 
							Tel_Rufnummer, 
							Tel_Durchwahl, 
							Tel_Dienstlich, 
							Tel_Privat, 
							Tel_Handy, 
							Tel_Fax, 
							Tel_Aktuell, 
							Tel_Hinweistext, 
							Tel_Anlagedatum, 
							Tel_angelegt_durch, 
							Tel_Letzte_Änderung, 
							Tel_geändert_durch, Tel_Änderungshinweis	)

VALUES (					COALESCE([dbo].[ohne_Sternchen](@strTel_Landesvorwahl), '0049'), 
							[dbo].[ohne_Sternchen](@strTel_Vorwahl), 
							[dbo].[ohne_Sternchen](@strTel_Rufnummer), 
							[dbo].[ohne_Sternchen](@strTel_Durchwahl), 
							COALESCE(@bTel_Dienstlich, 0), 
							COALESCE(@bTel_Privat, -1),
							COALESCE(@bTel_Handy, 0),
							COALESCE(@bTel_Fax, 0),
							COALESCE(@bTel_Aktuell, -1),
							@strTel_Hinweistext, 
							CONVERT(DATE, GETDATE()), 
							@intBenutzer_ID, 
							CONVERT(DATE, GETDATE()), 
							@intBenutzer_ID, @strÄnderungshinweis)


SET  @intTel_ID = SCOPE_IDENTITY();        


IF	@bRückgabeID = 0
	BEGIN
	RETURN @intTel_ID
	END

	ELSE

	BEGIN
	SELECT @intTel_ID as Tel_ID
	END



RETURN @intTel_ID





GO
