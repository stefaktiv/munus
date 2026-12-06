USE [Munus]
GO
/****** Objekt:  StoredProcedure [dbo].[Prod_Update_Organisation]    Skriptdatum: 14.11.2026 23:19:07 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE PROCEDURE [dbo].[Prod_Update_Organisation]

    @intOrg_ID						int				= 0,
	@strOrg_Name					nvarchar(100)	= NULL,
	@intOrg_Art						int				= NULL,
	@intOrg_Rechtsform				int				= NULL,
	@strOrg_Homepage				nvarchar(255)	= NULL,
	@strOrg_Zusatz					nvarchar(255)	= NULL,
	@bOrg_aktuell					bit				= 1,
    @intBenutzer_ID				int	= NULL,
	@intAufrufart					int				= 1




AS  



IF  @intOrg_ID = 0
    RETURN



-- Es sollen nur die übergebenen Werte geändert werden - Nullwerte werden ignoriert
IF	@intAufrufart = 1

	BEGIN

	UPDATE dbo.Organisationen

	SET		Org_Name					= COALESCE(@strOrg_Name, Org_Name), 
			Org_Art						= COALESCE(@intOrg_Art, Org_Art), 
			Org_Rechtsform				= COALESCE(@intOrg_Rechtsform, Org_Rechtsform), 
			Org_Homepage				= COALESCE(@strOrg_Homepage, Org_Homepage), 
			Org_Zusatz					= COALESCE(@strOrg_Zusatz, Org_Zusatz), 
			Org_aktuell					= COALESCE(@bOrg_aktuell, Org_aktuell), 
			Org_Letzte_Änderung			= CONVERT(DATE, GETDATE()), 
			Org_geändert_durch			= @intBenutzer_ID 

	WHERE	Org_ID= @intOrg_ID

	SELECT @@ROWCOUNT AS Treffer

	RETURN

	END



-- Es sollen alle Werte geändert werden - Nullwerte werden auch geschrieben
IF	@intAufrufart = 2

	BEGIN

	UPDATE dbo.Organisationen

	SET		Org_Name					= @strOrg_Name, 
			Org_Art						= @intOrg_Art, 
			Org_Rechtsform				= @intOrg_Rechtsform,  
			Org_Homepage				= @strOrg_Homepage,  
			Org_Zusatz					= @strOrg_Zusatz,  
			Org_aktuell					= @bOrg_aktuell,  
			Org_Letzte_Änderung			= CONVERT(DATE, GETDATE()), 
			Org_geändert_durch			= @intBenutzer_ID 

	WHERE	Org_ID= @intOrg_ID

	SELECT @@ROWCOUNT AS Treffer

	RETURN

	END



RETURN



GO
