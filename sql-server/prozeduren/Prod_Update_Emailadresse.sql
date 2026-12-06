USE [Munus]
GO
/****** Objekt:  StoredProcedure [dbo].[Prod_Update_Emailadresse]    Skriptdatum: 14.11.2026 23:19:07 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO


CREATE PROCEDURE [dbo].[Prod_Update_Emailadresse]

    @intEmail_ID								int				= 0,
    @strEmail_Adresse							nvarchar(255)	= NULL,
    @bEmail_Dienstlich							bit				= NULL,
    @bEmail_Privat								bit				= NULL,
    @bEmail_VER									bit				= NULL,
    @bEmail_Aktuell								bit				= NULL,
    @bEmail_Newslettersperre					bit				= NULL,
    @bEmail_Sperre_Mitarbeiteraktualisierung	bit				= NULL,
    @bEmail_Sperre_Geburtstagsmails				bit				= NULL,
    @strEmail_Hinweistext						nvarchar(255)	= NULL,
    @intBenutzer_ID							int	= NULL,
	@intAufrufart								int				= 1,
	@strÄnderungshinweis	nvarchar(200)	= NULL	-- Hinweis zur Änderung, z. B. automatischer Vorgang




AS  




DECLARE @strPersEmail_TS	datetime2(7)


IF @intEmail_ID = 0
   RETURN


SET	@strPersEmail_TS = sysdatetime()



-- Wenn die E-Mailadresse inaktuell ist, dann alle Verknüpfungen auch auf inaktuell schalten
IF	@bEmail_Aktuell = 0
	BEGIN
	UPDATE	dbo.PersEmail
	SET		PersEmail_inaktuell			= -1,
			PersEmail_Letzte_Änderung	= CONVERT(DATE, GETDATE()), 
			PersEmail_geändert_durch	= @intBenutzer_ID,
			PersEmail_Änderungshinweis	= 'Datenbanktrigger - Emailadresse inaktuell',
			PersEmail_TS				= @strPersEmail_TS
	WHERE	Email_ID = @intEmail_ID
	END



-- Es sollen nur die übergebenen Werte geändert werden - Nullwerte werden ignoriert
IF	@intAufrufart = 1

	BEGIN

	UPDATE	dbo.Emailadressen

	SET		Email_Adresse							= COALESCE(@strEmail_Adresse, Email_Adresse), 
			Email_Dienstlich						= COALESCE(@bEmail_Dienstlich, Email_Dienstlich), 
			Email_Privat							= COALESCE(@bEmail_Privat, Email_Privat), 
			Email_VER								= COALESCE(@bEmail_VER, Email_VER), 
			Email_Aktuell							= COALESCE(@bEmail_Aktuell, Email_Aktuell), 
			Email_Newslettersperre					= COALESCE(@bEmail_Newslettersperre, Email_Newslettersperre), 
			Email_Sperre_Mitarbeiteraktualisierung	= COALESCE(@bEmail_Sperre_Mitarbeiteraktualisierung, Email_Sperre_Mitarbeiteraktualisierung), 
			Email_Sperre_Geburtstagsmails			= COALESCE(@bEmail_Sperre_Geburtstagsmails, Email_Sperre_Geburtstagsmails), 
			Email_Hinweistext						= COALESCE(@strEmail_Hinweistext, Email_Hinweistext), 
			Email_Letzte_Änderung					= CONVERT(DATE, GETDATE()), 
			Email_geändert_durch					= @intBenutzer_ID,
			Email_Änderungshinweis = @strÄnderungshinweis

	WHERE	Email_ID= @intEmail_ID

	SELECT @@ROWCOUNT AS Treffer

	RETURN

	END




-- Es sollen alle Werte geändert werden - Nullwerte werden auch geschrieben
IF	@intAufrufart = 2

	BEGIN

	UPDATE	dbo.Emailadressen

	SET		Email_Adresse							= @strEmail_Adresse,
			Email_Dienstlich						= @bEmail_Dienstlich,
			Email_Privat							= @bEmail_Privat,
			Email_Aktuell							= @bEmail_Aktuell,
			Email_Newslettersperre					= @bEmail_Newslettersperre,
			Email_Sperre_Mitarbeiteraktualisierung	= @bEmail_Sperre_Mitarbeiteraktualisierung,
			Email_Sperre_Geburtstagsmails			= @bEmail_Sperre_Geburtstagsmails,
			Email_Hinweistext						= @strEmail_Hinweistext,
			Email_Letzte_Änderung					= CONVERT(DATE, GETDATE()), 
			Email_geändert_durch					= @intBenutzer_ID,
			Email_Änderungshinweis = @strÄnderungshinweis

	WHERE	Email_ID= @intEmail_ID

	SELECT @@ROWCOUNT AS Treffer

	RETURN

	END



GO
