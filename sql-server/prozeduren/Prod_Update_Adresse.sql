USE [Munus]
GO
/****** Objekt:  StoredProcedure [dbo].[Prod_Update_Adresse]    Skriptdatum: 14.11.2026 23:19:07 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE PROCEDURE [dbo].[Prod_Update_Adresse]

    @intAdr_ID						int				= NULL,
    @strAdr_Straße					nvarchar(255)	= NULL,
    @intAdr_Nr_von					int				= NULL,
    @intAdr_Nr_bis					int				= NULL,
    @strAdr_Buchstabe				nvarchar(10)	= NULL,
    @strAdr_PLZ						nvarchar(12)	= NULL,
    @strAdr_Ort						nvarchar(150)	= NULL,
    @strAdr_Land					nvarchar(100)	= NULL,
    @strAdr_Zusatz					nvarchar(255)	= NULL,
    @bAdr_aktuell					bit				= NULL,
    @bAdr_Newslettersperre          bit				= NULL,
    @strAdr_Bundesland_Schlüssel	nvarchar(2)		= NULL,
    @strAdr_Bundesland_Klartext		nvarchar(50)	= NULL,
    @strAdr_Bezirk_Schlüssel		nvarchar(3)		= NULL,
    @strAdr_Bezirk_Klartext			nvarchar(100)	= NULL,
    @strAdr_Kreis_Schlüssel			nvarchar(5)		= NULL,
    @strAdr_Kreis_Klartext			nvarchar(100)	= NULL,
    @strAdr_Gemeinde_Schlüssel		nvarchar(15)	= NULL,
    @strAdr_Gemeinde_Klartext		nvarchar(100)	= NULL,
    @strAdr_Quelle					nvarchar(100)	= NULL,
    @intBenutzer_ID				int	= NULL,
	@intAufrufart					int				= 1



AS  



DECLARE @strPersAdr_TS	datetime2(7)
DECLARE	@intAnzahl		int


IF @intAdr_ID = 0
   RETURN


SET	@strPersAdr_TS = sysdatetime()



-- Wenn die Adresse inaktuell ist, dann alle Verknüpfungen auch auf inaktuell schalten
IF	@bAdr_Aktuell = 0
	BEGIN
	UPDATE	dbo.PersAdr
	SET		PersAdr_inaktuell			= -1,
			PersAdr_Letzte_Änderung	= CONVERT(DATE, GETDATE()), 
			PersAdr_geändert_durch	= @intBenutzer_ID,
			PersAdr_Änderungshinweis	= 'Datenbanktrigger - Adresse inaktuell',
			PersAdr_TS				= @strPersAdr_TS
	WHERE	Adr_ID = @intAdr_ID
	END


-- Wenn eine PLZ übergeben wurde, dann die zugehörigen Katalogwerte berechnen
IF	@strAdr_PLZ IS NOT NULL AND @strAdr_PLZ <> ''
	BEGIN

    IF	(	SELECT  COUNT(*)
			FROM    [Zentraldateien].[dbo].[PLZVorwahl]
			WHERE   PLZ_PLZ = @strAdr_PLZ
		) > 0

		BEGIN	
		SELECT	TOP(1)	@strAdr_Bundesland_Schlüssel	=	plzvw.PLZ_Bundesland_Schlüssel,
						@strAdr_Bundesland_Klartext		=	plzvw.PLZ_Bundesland_Klartext,
						@strAdr_Bezirk_Schlüssel		=	plzvw.PLZ_Bezirk_Schlüssel,
						@strAdr_Bezirk_Klartext			=	plzvw.PLZ_Bezirk_Klartext,
						@strAdr_Kreis_Schlüssel			=	plzvw.PLZ_Kreis_Schlüssel,
						@strAdr_Kreis_Klartext			=	plzvw.PLZ_Kreis_Klartext,
						@strAdr_Gemeinde_Schlüssel		=	plzvw.PLZ_Gemeinde_Schlüssel,
						@strAdr_Gemeinde_Klartext		=	plzvw.PLZ_Gemeinde_Klartext
		
		FROM	[Zentraldateien].[dbo].[PLZVorwahl]	AS plzvw

		WHERE			PLZ_PLZ = @strAdr_PLZ
			
		END
	END



-- Es sollen nur die übergebenen Werte geändert werden - Nullwerte werden ignoriert
IF	@intAufrufart = 1

	BEGIN

	UPDATE dbo.Adressen
	
	SET

		Adr_Straße					= COALESCE(@strAdr_Straße, Adr_Straße), 
		Adr_Nr_von					= COALESCE(@intAdr_Nr_von, Adr_Nr_von), 
		Adr_Nr_bis					= COALESCE(@intAdr_Nr_bis, Adr_Nr_bis), 
		Adr_Buchstabe				= COALESCE(@strAdr_Buchstabe, Adr_Buchstabe), 
		Adr_PLZ						= COALESCE(@strAdr_PLZ, Adr_PLZ), 
		Adr_Ort						= COALESCE(@strAdr_Ort, Adr_Ort), 
		Adr_Land					= COALESCE(@strAdr_Land, Adr_Land), 
		Adr_Zusatz					= COALESCE(@strAdr_Zusatz, Adr_Zusatz), 
		Adr_aktuell					= COALESCE(@bAdr_aktuell, Adr_aktuell), 
		Adr_Newslettersperre		= COALESCE(@bAdr_Newslettersperre, Adr_Newslettersperre), 
		Adr_Bundesland_Schlüssel	= COALESCE(@strAdr_Bundesland_Schlüssel, Adr_Bundesland_Schlüssel), 
		Adr_Bundesland_Klartext		= COALESCE(@strAdr_Bundesland_Klartext, Adr_Bundesland_Klartext), 
		Adr_Bezirk_Schlüssel		= COALESCE(@strAdr_Bezirk_Schlüssel, Adr_Bezirk_Schlüssel), 
		Adr_Bezirk_Klartext			= COALESCE(@strAdr_Bezirk_Klartext, Adr_Bezirk_Klartext), 
		Adr_Kreis_Schlüssel			= COALESCE(@strAdr_Kreis_Schlüssel, Adr_Kreis_Schlüssel), 
		Adr_Kreis_Klartext			= COALESCE(@strAdr_Kreis_Klartext, Adr_Kreis_Klartext), 
		Adr_Gemeinde_Schlüssel		= COALESCE(@strAdr_Gemeinde_Schlüssel, Adr_Gemeinde_Schlüssel), 
		Adr_Gemeinde_Klartext		= COALESCE(@strAdr_Gemeinde_Klartext, Adr_Gemeinde_Klartext), 
		Adr_Quelle					= COALESCE(@strAdr_Quelle, Adr_Quelle), 
		Adr_Letzte_Änderung			= CONVERT(DATE, GETDATE()), 
		Adr_geändert_durch			= @intBenutzer_ID,
		Adr_Änderungshinweis = NULL 

	WHERE Adr_ID= @intAdr_ID

	SELECT @@ROWCOUNT AS Treffer

	RETURN

	END


-- Es sollen alle Werte geändert werden - Nullwerte werden auch geschrieben
IF	@intAufrufart = 2

	BEGIN

	UPDATE dbo.Adressen
	
	SET

		Adr_Straße					= @strAdr_Straße,
		Adr_Nr_von					= @intAdr_Nr_von,
		Adr_Nr_bis					= @intAdr_Nr_bis,
		Adr_Buchstabe				= @strAdr_Buchstabe,
		Adr_PLZ						= @strAdr_PLZ,
		Adr_Ort						= @strAdr_Ort,
		Adr_Land					= @strAdr_Land,
		Adr_Zusatz					= @strAdr_Zusatz,
		Adr_aktuell					= @bAdr_aktuell,
		Adr_Newslettersperre		= @bAdr_Newslettersperre,
		Adr_Bundesland_Schlüssel	= @strAdr_Bundesland_Schlüssel,
		Adr_Bundesland_Klartext		= @strAdr_Bundesland_Klartext,
		Adr_Bezirk_Schlüssel		= @strAdr_Bezirk_Schlüssel, 
		Adr_Bezirk_Klartext			= @strAdr_Bezirk_Klartext,
		Adr_Kreis_Schlüssel			= @strAdr_Kreis_Schlüssel,
		Adr_Kreis_Klartext			= @strAdr_Kreis_Klartext,
		Adr_Gemeinde_Schlüssel		= @strAdr_Gemeinde_Schlüssel, 
		Adr_Gemeinde_Klartext		= @strAdr_Gemeinde_Klartext,
--		Adr_Quelle					= @strAdr_Quelle, 
		Adr_Letzte_Änderung			= CONVERT(DATE, GETDATE()), 
		Adr_geändert_durch			= @intBenutzer_ID,
		Adr_Änderungshinweis = NULL 

	WHERE Adr_ID= @intAdr_ID

	SELECT @@ROWCOUNT AS Treffer

	RETURN

	END



RETURN


GO
