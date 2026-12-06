USE [Munus]
GO
/****** Objekt:  StoredProcedure [dbo].[Prod_Update_Rufnummer]    Skriptdatum: 14.11.2026 23:19:07 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE PROCEDURE [dbo].[Prod_Update_Rufnummer]

		@intTel_ID					int				= 0,
		@strTel_Landesvorwahl		nvarchar(10)	= NULL,
		@strTel_Vorwahl				nvarchar(10)	= NULL,
		@strTel_Rufnummer			nvarchar(10)	= NULL,
		@strTel_Durchwahl			nvarchar(10)	= NULL,
		@bTel_Dienstlich			bit				= NULL,
		@bTel_Privat				bit				= NULL,
		@bTel_Handy					bit				= NULL,
		@bTel_Fax					bit				= NULL,
		@bTel_Aktuell				bit				= NULL,
		@strTel_Hinweistext			nvarchar(255)	= NULL,
		@intBenutzer_ID			int	= NULL,
		@intAufrufart					int				= 1



AS  



DECLARE @strPersTel_TS	datetime2(7)
DECLARE	@intAnzahl		int


IF @intTel_ID = 0
   RETURN


SET	@strPersTel_TS = sysdatetime()



-- Wenn die Adresse inaktuell ist, dann alle Verknüpfungen auch auf inaktuell schalten
IF	@bTel_Aktuell = 0
	BEGIN
	UPDATE	dbo.PersTel
	SET		PersTel_inaktuell			= -1,
			PersTel_Letzte_Änderung	= CONVERT(DATE, GETDATE()), 
			PersTel_geändert_durch	= @intBenutzer_ID,
			PersTel_Änderungshinweis	= 'Datenbanktrigger - Rufnummer inaktuell',
			PersTel_TS				= @strPersTel_TS
	WHERE	Tel_ID = @intTel_ID
	END


-- Es sollen nur die übergebenen Werte geändert werden - Nullwerte werden ignoriert
IF	@intAufrufart = 1

	BEGIN

	UPDATE	dbo.Rufnummern

	SET		Tel_Landesvorwahl		= COALESCE(@strTel_Landesvorwahl, Tel_Landesvorwahl), 
			Tel_Vorwahl				= COALESCE(@strTel_Vorwahl, Tel_Vorwahl), 
			Tel_Rufnummer			= COALESCE(@strTel_Rufnummer, Tel_Rufnummer), 
			Tel_Durchwahl			= COALESCE(@strTel_Durchwahl, Tel_Durchwahl), 
			Tel_Dienstlich			= COALESCE(@bTel_Dienstlich, Tel_Dienstlich), 
			Tel_Privat				= COALESCE(@bTel_Privat, Tel_Privat), 
			Tel_Handy				= COALESCE(@bTel_Handy, Tel_Handy), 
			Tel_Fax					= COALESCE(@bTel_Fax, Tel_Fax), 
			Tel_Aktuell				= COALESCE(@bTel_Aktuell, Tel_Aktuell), 
			Tel_Hinweistext			= COALESCE(@strTel_Hinweistext, Tel_Hinweistext), 
			Tel_Letzte_Änderung		= CONVERT(DATE, GETDATE()), 
			Tel_geändert_durch		= @intBenutzer_ID,
			Tel_Änderungshinweis = NULL 


	WHERE Tel_ID= @intTel_ID


	SELECT @@ROWCOUNT AS Geänderte_Zeilen

	RETURN

	END


-- Es sollen alle Werte geändert werden - Nullwerte werden auch geschrieben
IF	@intAufrufart = 2

	BEGIN

	UPDATE	dbo.Rufnummern

	SET		Tel_Landesvorwahl		= @strTel_Landesvorwahl,
			Tel_Vorwahl				= @strTel_Vorwahl,
			Tel_Rufnummer			= @strTel_Rufnummer,
			Tel_Durchwahl			= @strTel_Durchwahl,
			Tel_Dienstlich			= @bTel_Dienstlich,
			Tel_Privat				= @bTel_Privat,
			Tel_Handy				= @bTel_Handy,
			Tel_Fax					= @bTel_Fax,
			Tel_Aktuell				= @bTel_Aktuell,
			Tel_Hinweistext			= @strTel_Hinweistext,
			Tel_Letzte_Änderung		= CONVERT(DATE, GETDATE()), 
			Tel_geändert_durch		= @intBenutzer_ID,
			Tel_Änderungshinweis = NULL 


	WHERE Tel_ID= @intTel_ID


	SELECT @@ROWCOUNT AS Geänderte_Zeilen

	RETURN

	END






RETURN


GO
