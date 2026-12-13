USE [Munus]
GO
/****** Objekt:  StoredProcedure [dbo].[Prod_Aufruf_VER]    Skriptdatum: 14.11.2026 23:19:07 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE PROCEDURE [dbo].[Prod_Aufruf_VER] 

@intVER_ID			int,
@intAufrufart		int = 1		

AS


-- Ein einzelner Verband (Verband Menü)
IF	@intAufrufart = 1

	BEGIN

	SELECT	V.*, K.Kat_Klartext AS VER_Art_Klartext
	FROM	dbo.Verbände V
			LEFT OUTER JOIN
			dbo.Katalogwerte K	ON	K.Kat_Schlüssel = 42
								AND	K.Kat_Wert = V.VER_Art
	WHERE	V.VER_ID = @intVER_ID

	END


-- Liste aller Verbände, sortiert nach Verbandsart und Bezeichnung
IF	@intAufrufart = 2

	BEGIN

	SELECT		V.VER_ID, V.VER_Name, V.VER_Art, K.Kat_Klartext AS VER_Art_Klartext
	FROM		dbo.Verbände V
				LEFT OUTER JOIN
				dbo.Katalogwerte K	ON	K.Kat_Schlüssel = 42
									AND	K.Kat_Wert = V.VER_Art
	ORDER BY	V.VER_Art, V.VER_Name
		  
	END



RETURN

GO
