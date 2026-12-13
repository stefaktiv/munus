USE [Munus]
GO
/****** Objekt:  StoredProcedure [dbo].[Prod_Update_Gemeinde]    Skriptdatum: 14.11.2026 23:19:07 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE PROCEDURE [dbo].[Prod_Update_Gemeinde]

    @intGmd_ID						int				= 0,
    @strGmd_Name					nvarchar(50)	= NULL,
    @strGmd_Ort						nvarchar(50)	= NULL,
    @strGmd_Konfession				nvarchar(50)	= NULL,
    @strGmd_Erwachsenenverband			nvarchar(50)	= NULL,
    @strGmd_Bezirk					nvarchar(50)	= NULL,
    @bGmd_Brüdergemeinde			bit				= NULL,
	@bGmd_internationale_Gemeinde	bit				= NULL,
    @strGmd_Homepage				nvarchar(255)	= NULL,
    @strGmd_Zusatz					nvarchar(255)	= NULL,
    @bGmd_aktuell					bit				= NULL,
    @intBenutzer_ID				int	= NULL,
	@intAufrufart					int				= 1




AS  




IF  @intGmd_ID = 0
    RETURN



-- Es sollen nur die übergebenen Werte geändert werden - Nullwerte werden ignoriert
IF	@intAufrufart = 1

	BEGIN

	UPDATE dbo.Gemeinden

	SET		Gmd_Name					= COALESCE(@strGmd_Name, Gmd_Name), 
			Gmd_Ort						= COALESCE(@strGmd_Ort, Gmd_Ort), 
			Gmd_Konfession				= COALESCE(@strGmd_Konfession, Gmd_Konfession), 
			Gmd_Erwachsenenverband			= COALESCE(@strGmd_Erwachsenenverband, Gmd_Erwachsenenverband), 
			Gmd_Bezirk					= COALESCE(@strGmd_Bezirk, Gmd_Bezirk), 
			Gmd_Brüdergemeinde			= COALESCE(@bGmd_Brüdergemeinde, Gmd_Brüdergemeinde), 
			Gmd_internationale_Gemeinde	= COALESCE(@bGmd_internationale_Gemeinde, Gmd_internationale_Gemeinde), 
			Gmd_Homepage				= COALESCE(@strGmd_Homepage, Gmd_Homepage), 
			Gmd_Zusatz					= COALESCE(@strGmd_Zusatz, Gmd_Zusatz), 
			Gmd_aktuell					= COALESCE(@bGmd_aktuell, Gmd_aktuell), 
			Gmd_Letzte_Änderung			= CONVERT(DATE, GETDATE()), 
			Gmd_geändert_durch			= @intBenutzer_ID 

	WHERE	Gmd_ID= @intGmd_ID

	SELECT @@ROWCOUNT AS Treffer

	RETURN

	END



-- Es sollen alle Werte geändert werden - Nullwerte werden auch geschrieben
IF	@intAufrufart = 2

	BEGIN

	UPDATE dbo.Gemeinden

	SET		Gmd_Name					= @strGmd_Name,
			Gmd_Ort						= @strGmd_Ort,
			Gmd_Konfession				= @strGmd_Konfession,
			Gmd_Erwachsenenverband			= @strGmd_Erwachsenenverband,
			Gmd_Bezirk					= @strGmd_Bezirk,
			Gmd_Brüdergemeinde			= @bGmd_Brüdergemeinde,
			Gmd_internationale_Gemeinde	= @bGmd_internationale_Gemeinde,
			Gmd_Homepage				= @strGmd_Homepage,
			Gmd_Zusatz					= @strGmd_Zusatz,
			Gmd_aktuell					= @bGmd_aktuell,
			Gmd_Letzte_Änderung			= CONVERT(DATE, GETDATE()), 
			Gmd_geändert_durch			= @intBenutzer_ID 

	WHERE	Gmd_ID= @intGmd_ID

	SELECT @@ROWCOUNT AS Treffer

	RETURN

	END



RETURN



GO
