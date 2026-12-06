USE [Munus]
GO
/****** Objekt:  StoredProcedure [dbo].[Prod_Update_Buchungsschlagwort]    Skriptdatum: 14.11.2026 23:19:07 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

CREATE PROCEDURE [dbo].[Prod_Update_Buchungsschlagwort]

	@intBUS_ID				int				= 0,
	@strBUS_Titel			nvarchar(250)	= NULL,
	@strBUS_Beschreibung	nvarchar(255)	= NULL,
	@bBUS_inaktuell			bit				= NULL,
	@intBenutzer_ID			int				= 0,
	@intAufrufart			int				= 1




AS  





--Fehler abfangen
IF 	@intBUS_ID = 0 OR @intBenutzer_ID=0
	RETURN





-- Es sollen nur die übergebenen Werte geändert werden - Nullwerte werden ignoriert
IF	@intAufrufart = 1

	BEGIN

	UPDATE dbo.Buchungsschlagworte

	SET		BUS_Titel				= COALESCE(@strBUS_Titel, BUS_Titel), 
			BUS_Beschreibung		= COALESCE(@strBUS_Beschreibung, BUS_Beschreibung), 
			BUS_inaktuell			= COALESCE(@bBUS_inaktuell, BUS_inaktuell), 
			BUS_Letzte_Änderung		= CONVERT(DATE, GETDATE()), 
			BUS_geändert_durch		= @intBenutzer_ID 

	WHERE BUS_ID= @intBUS_ID

	SELECT @@ROWCOUNT AS Treffer

	RETURN

	END


-- Es sollen alle Werte geändert werden - Nullwerte werden auch geschrieben
IF	@intAufrufart = 2

	BEGIN

	UPDATE dbo.Buchungsschlagworte

	SET		BUS_Titel				= @strBUS_Titel,
			BUS_Beschreibung		= @strBUS_Beschreibung,
			BUS_inaktuell			= @bBUS_inaktuell,
			BUS_Letzte_Änderung		= CONVERT(DATE, GETDATE()), 
			BUS_geändert_durch		= @intBenutzer_ID 

	WHERE BUS_ID= @intBUS_ID

	SELECT @@ROWCOUNT AS Treffer

	RETURN

	END




GO
