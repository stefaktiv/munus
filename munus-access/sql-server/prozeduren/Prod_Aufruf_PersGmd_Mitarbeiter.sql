USE [Munus]
GO
/****** Objekt:  StoredProcedure [dbo].[Prod_Aufruf_PersGmd_Mitarbeiter]    Skriptdatum: 14.11.2026 23:19:07 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE PROCEDURE [dbo].[Prod_Aufruf_PersGmd_Mitarbeiter] 
           
	@intID						int,
	@bPGMA_inaktuell			bit		= NULL,
	@intAufrufart				int		= 1
		


AS  


-- Ruft die Funktionen auf, die ein Gemeindemitarbeiter hat
IF	@intAufrufart = 1

	BEGIN

	SELECT		PGMA_ID, PGMA_Art, K35.Kat_Klartext AS PGMA_Art_Klartext, 
				PGMA_Funktion, K36.Kat_Klartext AS PGMA_Funktion_Klartext, PGMA_inaktuell
			   
	FROM		dbo.PersGmd PG
		
				INNER JOIN 
				dbo.PersGmd_Mitarbeiter PGMA ON PG.PersGmd_ID = PGMA.PersGmd_ID

				LEFT OUTER JOIN
				dbo.Akt_Katalogwerte(35) K35	ON	K35.Kat_Wert = PGMA.PGMA_Art

				LEFT OUTER JOIN
				dbo.Akt_Katalogwerte(36) K36	ON	K36.Kat_Wert = PGMA.PGMA_Funktion

	WHERE		PG.PersGmd_ID = @intID 
				AND (PersGmd_inaktuell = @bPGMA_inaktuell OR @bPGMA_inaktuell is null)

	RETURN
	END



-- Ruft die Funktionen auf, die ein Gemeindemitarbeiter NICHT hat
IF	@intAufrufart = 2

	BEGIN

	SELECT		Kat_ID, Kat_Wert, Kat_Klartext AS PGMA_Funktion_Klartext

	FROM		dbo.Akt_Katalogwerte(36) K36

	WHERE		Kat_Wert	NOT IN	(	SELECT	PGMA_Funktion
										FROM	dbo.PersGmd_Mitarbeiter
										WHERE	PersGmd_ID = @intID 
									)

	RETURN
	END



-- Ruft alle Daten zu einer Funktion der Person als Gemeindemitarbeiter auf
IF	@intAufrufart = 3
	BEGIN
	SELECT		PGMA_ID, PersGmd_ID, PGMA_Art,  
				PGMA_Funktion, K36.Kat_Klartext AS PGMA_Funktion_Klartext, PGMA_Funktion_Freitext,
				PGMA_Beginn, PGMA_Ende, PGMA_inaktuell, PGMA_Anlagedatum, PGMA_angelegt_durch,
				PGMA_Letzte_Änderung, PGMA_geändert_durch
	
	FROM		dbo.PersGmd_Mitarbeiter PGMA

				LEFT OUTER JOIN
				dbo.Akt_Katalogwerte(35) K35	ON	K35.Kat_Wert = PGMA.PGMA_Art

				LEFT OUTER JOIN
				dbo.Akt_Katalogwerte(36) K36	ON	K36.Kat_Wert = PGMA.PGMA_Funktion

	WHERE		PGMA_ID = @intID

	RETURN
	END



-- Für die Online-Aktualisierung werden alle aktuellen Funktionen einer Gemeindemitarbeit aufgerufen
IF	@intAufrufart = 4
	BEGIN
	SELECT		PGMA_ID, PersGmd_ID, PGMA_Art, PGMA_Funktion, PGMA_Funktion_Freitext,
				PGMA_Beginn, PGMA_Ende, PGMA_inaktuell, PGMA_Anlagedatum
	
	FROM		dbo.PersGmd_Mitarbeiter PGMA

	WHERE		PersGmd_ID = @intID
			AND	PGMA_inaktuell = 0

	RETURN
	END




RETURN





GO
