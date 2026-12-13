USE [Munus]
GO
/****** Objekt:  StoredProcedure [dbo].[Prod_Aufruf_Person_Eckdaten]    Skriptdatum: 14.11.2026 23:19:07 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO


CREATE PROCEDURE [dbo].[Prod_Aufruf_Person_Eckdaten] 
           
	@intID				int,
	@intAufrufart		int	= 1
		

AS



-- Zum Aufruf wurde die Person-ID übergeben
IF	@intAufrufart = 1
	
	BEGIN
	SELECT	Pers_ID, Pers_Nachname, Pers_Vorname, Pers_Geburtsdatum, Pers_Geschlecht
	FROM	Personen 
	WHERE	Pers_ID = @intID
	RETURN
	END


-- Zum Aufruf wurde die ID einer Gemeindemitarbeit übergeben
IF	@intAufrufart = 2
	
	BEGIN
	SELECT	P.Pers_ID, Pers_Nachname, Pers_Vorname, Pers_Geburtsdatum, Pers_Geschlecht
	FROM	Personen P
			INNER JOIN
			PersGmd PG ON P.Pers_ID = PG.Pers_ID
	WHERE	PersGmd_ID = @intID
	RETURN
	END


-- Zum Aufruf wurde die ID einer Freizeitanmeldung übergeben
IF	@intAufrufart = 3
	
	BEGIN
	SELECT	P.Pers_ID, Pers_Nachname, Pers_Vorname, Pers_Geburtsdatum, Pers_Geschlecht
	FROM	Personen P
			INNER JOIN
			PersFZ PFZ ON P.Pers_ID = PFZ.Pers_ID
	WHERE	PersFZ_ID = @intID
	RETURN
	END

-- Zum Aufruf wurde die Person-ID übergeben und es wird nur der vollständige Name benötigt
IF	@intAufrufart = 4
	
	BEGIN
	SELECT	Pers_Vorname + ' ' + Pers_Nachname AS Name
	FROM	Personen 
	WHERE	Pers_ID = @intID
	RETURN
	END


-- Zum Aufruf wurde die Anmelde-ID übergeben und es wird nur der vollständige Name benötigt
IF	@intAufrufart = 5
	
	BEGIN
	SELECT	Pers_Vorname + ' ' + Pers_Nachname AS Name
	FROM	Personen P
			INNER JOIN
			PersFZ PFZ ON P.Pers_ID = PFZ.Pers_ID
	WHERE	PersFZ_ID = @intID
	RETURN
	END


		

RETURN


GO
