USE [Munus]
GO
/****** Objekt:  StoredProcedure [dbo].[Prod_Aufruf_Katalogwerte]    Skriptdatum: 14.11.2026 23:19:07 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO


CREATE PROCEDURE [dbo].[Prod_Aufruf_Katalogwerte] 
           
	@intAufrufart			int				= 1,
	@intKat_Schlüssel		int				= 0,
	@strZusatzwert			nvarchar(50)	= NULL
		

AS


-- Aufruf der Katalogwerte und des Katalogklartextes anhand eines Katalogschlüssels
IF	@intAufrufart = 1
	
	BEGIN

	SELECT		Kat_Wert, Kat_Klartext

	FROM		Katalogwerte

	WHERE		Kat_Schlüssel = @intKat_Schlüssel

			AND	Kat_inaktuell = 0

	END


-- Aufruf des Katalogschlüssels, der Katalogwerte und des Katalogklartextes
IF	@intAufrufart = 2
	
	BEGIN

	SELECT	Kat_ID, Kat_Schlüssel, Kat_Wert, Kat_Klartext, Kat_nicht_löschbar, Kat_inaktuell

	FROM	Katalogwerte

	WHERE	Kat_Schlüssel = @intKat_Schlüssel

	END


-- Aufruf aller Katalogschlüssels
IF	@intAufrufart = 3
	
	BEGIN

	SELECT		Kat_ID, Kat_Schlüssel, Kat_Wert, Kat_Kürzel, Kat_Klartext, Kat_Beschreibung, Kat_nicht_löschbar, Kat_inaktuell

	FROM		Katalogwerte

	ORDER BY	Kat_Schlüssel, Kat_Wert

	END



-- Aufruf der Katalogwerte und des Katalogklartextes anhand eines Katalogschlüssels - zusätzlicher Leerwert
IF	@intAufrufart = 4
	
	BEGIN

	SELECT		Kat_Wert, Kat_Klartext

	FROM		Katalogwerte

	WHERE		Kat_Schlüssel = @intKat_Schlüssel

			AND	Kat_inaktuell = 0


	UNION

	SELECT		0 AS Kat_Wert, @strZusatzwert AS Kat_Klartext

	END





-- Wie Aufrufart 1, zusätzlich mit Kürzel (z. B. Voreinstellungen anhand der Funktion eines Verbandsmitarbeiters)
IF	@intAufrufart = 5

	BEGIN

	SELECT		Kat_Wert, Kat_Klartext, Kat_Kürzel
	FROM		Katalogwerte
	WHERE		Kat_Schlüssel = @intKat_Schlüssel
			AND	Kat_inaktuell = 0

	END


RETURN





GO
