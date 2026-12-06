USE [Munus]
GO
/****** Objekt:  StoredProcedure [dbo].[Prod_Insert_Katalogwerte_Zentraldatei]    Skriptdatum: 14.11.2026 23:19:07 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO


CREATE PROCEDURE [dbo].[Prod_Insert_Katalogwerte_Zentraldatei] 

	@intKat_Schlüssel	int	= 0,
	@bWerteLöschen		int	= 0



AS


SET NOCOUNT ON

IF	@intKat_Schlüssel = 0
	RETURN


DECLARE @Kat_QF_Art	dbo.Type_Katalogwerte


-- Ggf. schon bestehende Werte löschen
IF	@bWerteLöschen = 1
	BEGIN
	DELETE	FROM Katalogwerte
	WHERE	Kat_Schlüssel = @intKat_Schlüssel
	END


-- Die Werte aus der Zentraldatei in eine temporäre Variable kopieren
INSERT @Kat_QF_Art SELECT * FROM [Zentraldateien].[dbo].[Katalogwerte] WHERE Kat_Schlüssel = @intKat_Schlüssel


INSERT INTO	Katalogwerte (	Kat_Schlüssel, 
							Kat_Wert, 
							Kat_Kürzel, 
							Kat_Klartext, 
							Kat_Beschreibung, 
							Kat_nicht_löschbar, 
							Kat_inaktuell,
							Kat_Anlagedatum, 
							Kat_angelegt_durch, 
							Kat_Letzte_Änderung, 
							Kat_geändert_durch
						)


SELECT						Kat_Schlüssel, 
							Kat_Wert, 
							Kat_Kürzel, 
							Kat_Klartext, 
							Kat_Beschreibung, 
							Kat_nicht_löschbar,
							Kat_inaktuell, 
							Kat_Anlagedatum, 
							NULL,	-- Bearbeiter der Zentraldatei: dort Text, hier Benutzer-ID
							Kat_Letzte_Änderung, 
							NULL
	
FROM	@Kat_QF_Art


SELECT	@@ROWCOUNT	AS Anzahl_Eingefügte

SELECT		*	
FROM		Katalogwerte 
WHERE		Kat_Schlüssel = @intKat_Schlüssel
ORDER BY	Kat_Wert


RETURN
GO
