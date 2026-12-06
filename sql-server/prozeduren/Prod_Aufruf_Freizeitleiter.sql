USE [Munus]
GO
/****** Objekt:  StoredProcedure [dbo].[Prod_Aufruf_Freizeitleiter]    Skriptdatum: 14.11.2026 23:19:07 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO


CREATE PROCEDURE [dbo].[Prod_Aufruf_Freizeitleiter] 
           

@intFZ_ID		int,
@intAufrufart	int
		

AS

DECLARE	@intAnzahl_Freizeitleiter	int
DECLARE	@intAnzahl_Emailadressen	int



-- Die aktuellen Freizeitleiter sollen mit E-Mailadressen zurückgegeben werden
IF	@intAufrufart = 1
	
	BEGIN

	SELECT		PersFZ_ID, FZ_ID, P.Pers_ID, Pers_Nachname, Pers_Vorname, Email_ID, Email_Adresse

	FROM		PersFZ PFZ
			
				INNER JOIN
				Personen P ON PFZ.Pers_ID = P.Pers_ID 
			
				LEFT OUTER JOIN
				Akt_Emailadresse(0, NULL, NULL, NULL) AS PE ON PE.Pers_ID = P.Pers_ID 

	WHERE		FZ_ID = @intFZ_ID 
			AND	PersFZ_Freizeitleiter = 1 
			AND	PersFZ_Absage = 0
			AND PersFZ_Stornierung = 0
			AND PersFZ_Warteliste = 0
			AND	PersFZ_Status_Person >= 300 
			AND Pers_Status <> 300

	END


-- Die Anzahl der Freizeitleiter soll zurückgegeben werden
IF	@intAufrufart = 2
	
	BEGIN

	SELECT		@intAnzahl_Freizeitleiter	= COUNT(P.Pers_ID),
				@intAnzahl_Emailadressen	= COUNT(Email_ID)

	FROM		PersFZ PFZ
			
				INNER JOIN
				Personen P ON PFZ.Pers_ID = P.Pers_ID 
			
				LEFT OUTER JOIN
				Akt_Emailadresse(0, NULL, NULL, NULL) AS PE ON PE.Pers_ID = P.Pers_ID 

	WHERE		FZ_ID = @intFZ_ID 
			AND	PersFZ_Freizeitleiter = 1 
			AND	PersFZ_Absage = 0
			AND PersFZ_Stornierung = 0
			AND PersFZ_Warteliste = 0
			AND	PersFZ_Status_Person >= 300 
			AND Pers_Status <> 300
	

	-- Das Ergebnis auswerten
	IF	@intAnzahl_Freizeitleiter = 0	AND		@intAnzahl_Emailadressen	= 0
		BEGIN
		SELECT	1 AS Rückgabewert, 0 AS Freizeitleiter, 0 AS Emailadressen
		RETURN
		END

	IF	@intAnzahl_Freizeitleiter > 0	AND		@intAnzahl_Emailadressen	= 0
		BEGIN
		SELECT	2 AS Rückgabewert, @intAnzahl_Freizeitleiter AS Freizeitleiter, 0 AS Emailadressen
		RETURN
		END

	IF	@intAnzahl_Freizeitleiter > 0	AND		@intAnzahl_Emailadressen	> 0
		BEGIN
		SELECT	3 AS Rückgabewert, @intAnzahl_Freizeitleiter AS Freizeitleiter, @intAnzahl_Emailadressen AS Emailadressen
		RETURN
		END


	END




RETURN





GO
