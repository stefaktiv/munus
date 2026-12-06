USE [Munus]
GO
/****** Objekt:  StoredProcedure [dbo].[Prod_Update_Newsletter]    Skriptdatum: 14.11.2026 23:19:07 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE PROCEDURE [dbo].[Prod_Update_Newsletter]

	@intNL_ID				int				= 0,
	@intVER_ID				int				= NULL,
	@strNL_Titel			nvarchar(250)	= NULL,
	@strNL_Beschreibung		nvarchar(255)	= NULL,
	@bNL_aktuell			bit				= NULL,
	@intBenutzer_ID		int	= NULL,
	@intAufrufart			int				= 1




AS  



DECLARE	@intAnzahl		int


IF 	@intNL_ID = 0
	RETURN


-- Es sollen nur die übergebenen Werte geändert werden - Nullwerte werden ignoriert
IF	@intAufrufart = 1

	BEGIN

	UPDATE dbo.Newsletter

	SET

	VER_ID				= COALESCE(@intVER_ID, VER_ID), 
	NL_Titel			= COALESCE(@strNL_Titel, NL_Titel), 
	NL_Beschreibung		= COALESCE(@strNL_Beschreibung, NL_Beschreibung), 
	NL_aktuell			= COALESCE(@bNL_aktuell, NL_aktuell), 
	NL_Letzte_Änderung	= CONVERT(DATE, GETDATE()), 
	NL_geändert_durch		= @intBenutzer_ID 

	WHERE NL_ID= @intNL_ID

	SELECT @@ROWCOUNT AS Treffer

	RETURN

	END



-- Es sollen alle Werte geändert werden - Nullwerte werden auch geschrieben
IF	@intAufrufart = 2

	BEGIN

	UPDATE dbo.Newsletter

	SET

	VER_ID				= @intVER_ID, 
	NL_Titel			= @strNL_Titel, 
	NL_Beschreibung		= @strNL_Beschreibung,
	NL_aktuell			= @bNL_aktuell,
	NL_Letzte_Änderung	= CONVERT(DATE, GETDATE()), 
	NL_geändert_durch	= @intBenutzer_ID 

	WHERE NL_ID= @intNL_ID

	SELECT @@ROWCOUNT AS Treffer

	RETURN

	END



GO
