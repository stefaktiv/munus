USE [Munus]
GO
/****** Objekt:  StoredProcedure [dbo].[Prod_Update_Katalogwert]    Skriptdatum: 14.11.2026 23:19:07 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE PROCEDURE [dbo].[Prod_Update_Katalogwert]

	@intKat_ID				int				= 0,
	@intKat_Schlüssel		int				= NULL,
	@intKat_Wert			int				= NULL,
	@strKat_Kürzel			nvarchar(20)	= NULL,
	@strKat_Klartext		nvarchar(255)	= NULL,
	@strKat_Beschreibung	nvarchar(255)	= NULL,
	@bKat_nicht_löschbar	bit				= NULL,
	@bKat_inaktuell			bit				= NULL,
	@intBenutzer_ID			int				= 0,
	@intAufrufart			int				= 1




AS  






--Fehler abfangen
IF 	@intKat_ID = 0 OR @intBenutzer_ID=0
	RETURN





-- Es sollen nur die übergebenen Werte geändert werden - Nullwerte werden ignoriert
IF	@intAufrufart = 1

	BEGIN

	UPDATE dbo.Katalogwerte

	SET	Kat_Schlüssel		= COALESCE(@intKat_Schlüssel, Kat_Schlüssel), 
		Kat_Wert			= COALESCE(@intKat_Wert, Kat_Wert), 
		Kat_Kürzel			= COALESCE(@strKat_Kürzel, Kat_Kürzel), 
		Kat_Klartext		= COALESCE(@strKat_Klartext, Kat_Klartext), 
		Kat_Beschreibung	= COALESCE(@strKat_Beschreibung, Kat_Beschreibung), 
		Kat_nicht_löschbar	= COALESCE(@bKat_nicht_löschbar, Kat_nicht_löschbar), 
		Kat_inaktuell		= COALESCE(@bKat_inaktuell, Kat_inaktuell), 
		Kat_Letzte_Änderung	= CONVERT(DATE, GETDATE()), 
		Kat_geändert_durch	= @intBenutzer_ID 

	WHERE Kat_ID= @intKat_ID
	
	SELECT @@ROWCOUNT AS Treffer
	
	RETURN

	END


-- Es sollen alle Werte geändert werden - Nullwerte werden auch geschrieben
IF	@intAufrufart = 2

	BEGIN

	UPDATE dbo.Katalogwerte

	SET	Kat_Schlüssel		= @intKat_Schlüssel,
		Kat_Wert			= @intKat_Wert, 
		Kat_Kürzel			= @strKat_Kürzel,
		Kat_Klartext		= @strKat_Klartext,
		Kat_Beschreibung	= @strKat_Beschreibung,
		Kat_nicht_löschbar	= @bKat_nicht_löschbar,
		Kat_inaktuell		= @bKat_inaktuell,
		Kat_Letzte_Änderung	= CONVERT(DATE, GETDATE()), 
		Kat_geändert_durch	= @intBenutzer_ID 

	WHERE Kat_ID= @intKat_ID
	
	SELECT @@ROWCOUNT AS Treffer
	
	RETURN

	END



GO
