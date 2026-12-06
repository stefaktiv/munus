USE [Munus]
GO
/****** Objekt:  StoredProcedure [dbo].[Prod_Aufruf_Freizeitoptionen]    Skriptdatum: 14.11.2026 23:19:07 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE PROCEDURE [dbo].[Prod_Aufruf_Freizeitoptionen] 
           

	@intAufrufart		int				= 1,
	@intID				int				= 0,
	@bFZO_aktuell		bit				= NULL



AS  



DECLARE	@intAnzahl	int



-- Fehler abfangen
IF	@intID = 0
	RETURN


-- Gibt die Liste der Freizeitoptionen für die betreffende Freizeit zurück
IF	@intAufrufart = 1
	
	BEGIN

	SELECT		FZO_ID, FZ_ID, FZO_Titel, FZO_Online, FZO_Anzahl_Felder_online, FZO_aktuell
	
	FROM		dbo.Freizeitoptionen

	WHERE			FZ_ID = @intID
				AND	(FZO_aktuell = @bFZO_aktuell OR @bFZO_aktuell IS NULL)
	
	ORDER BY	FZO_ID

	RETURN

	END



-- Gibt die Liste der Freizeitoptionen einer bestimmten Freizeitanmeldung zurück
IF	@intAufrufart = 2
	
	BEGIN

	SELECT	FZO.FZO_ID, PFZ.FZ_ID, FZO_Titel, FZO_Online, FZO_Anzahl_Felder_online, FZO_aktuell
	
	FROM	dbo.PersFZ PFZ

			INNER JOIN
			dbo.Freizeiten F			ON PFZ.FZ_ID = F.FZ_ID

			INNER JOIN
			dbo.Freizeitoptionen FZO	ON	FZO.FZ_ID = F.FZ_ID

	WHERE	PFZ.PersFZ_ID = @intID

	RETURN

	END



-- Gibt die Liste der aktuellen Freizeitoptionen für die betreffende Freizeit zurück, die online gestellt werden sollen
IF	@intAufrufart = 3
	
	BEGIN

	SELECT		FZO_ID, FZO_Titel, FZO_Anzahl_pro_Person, FZO_Anzahl_Felder_online, FZO_oberste_Auswahl_als_Standard
	
	FROM		dbo.Freizeitoptionen

	WHERE		FZ_ID = @intID
			AND FZO_aktuell = 1
			AND FZO_Online = 1

	RETURN

	END


-- Gibt die Liste der aktuellen Freizeitoptionen, die als Vorlage gespeichert wurden
IF	@intAufrufart = 4
	
	BEGIN

	SELECT		FZO_ID, FZO_Titel, FZO_Beschreibung, F.FZ_ID, FZ_Titel, FZ_Beginn, FZ_Ort
	
	FROM		dbo.Freizeitoptionen FZO

				INNER JOIN
				dbo.Freizeiten F	ON F.FZ_ID = FZO.FZ_ID

	WHERE		FZO_aktuell = 1
			AND FZO_Vorlage = 1
			AND F.FZ_ID <> @intID

	RETURN

	END






GO
