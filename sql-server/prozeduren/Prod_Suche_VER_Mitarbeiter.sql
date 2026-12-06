USE [Munus]
GO
/****** Objekt:  StoredProcedure [dbo].[Prod_Suche_VER_Mitarbeiter]    Skriptdatum: 14.11.2026 23:19:07 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
-- Mitarbeiter eines Verbands mit E-Mail-Adresse, z. B. für den Mailversand aus den Reitern
-- des Verband Menüs. NULL bei einem Filter bedeutet "alle".
--   Vorstand:       @bPersVER_Vorstand = 1
--   Hauptamtliche:  @bPersVER_Hauptamtlich = 1
--   Ehrenamtliche:  @bPersVER_Vorstand = 0 und @bPersVER_Hauptamtlich = 0
CREATE PROCEDURE [dbo].[Prod_Suche_VER_Mitarbeiter] 

	@intVER_ID						int,
	@strPersVER_Arbeitsbereich		nvarchar(50) = NULL,
	@strPersVER_Funktion			nvarchar(50) = NULL,
	@bPersVER_Vorstand				bit = NULL,
	@bPersVER_Hauptamtlich			bit = NULL,
	@bPersVER_inaktuell				bit = NULL,
	@strPersVER_Funktion_gefiltert	nvarchar(50) = NULL

AS


SELECT 		P.Pers_ID, V.VER_ID, PersVER_ID, PersEmail_ID, VER_Kürzel, PersVER_Arbeitsbereich, PersVER_Funktion,
			Pers_Nachname, Pers_Vorname, Email_Adresse 

FROM		Verbände AS V

			INNER JOIN
			PersVER AS PV ON V.VER_ID = PV.VER_ID  

			INNER JOIN
			Personen AS P ON PV.Pers_ID = P.Pers_ID

			LEFT OUTER JOIN
			Akt_Emailadresse(0, NULL, NULL, NULL) AS E ON E.Pers_ID = P.Pers_ID

WHERE		V.VER_ID = @intVER_ID
		AND	(PersVER_Arbeitsbereich = @strPersVER_Arbeitsbereich OR @strPersVER_Arbeitsbereich IS NULL)
		AND	(PersVER_Funktion = @strPersVER_Funktion OR @strPersVER_Funktion IS NULL)
		AND	(PersVER_Funktion LIKE @strPersVER_Funktion_gefiltert OR @strPersVER_Funktion_gefiltert IS NULL)
		AND	(PersVER_Vorstand = @bPersVER_Vorstand OR @bPersVER_Vorstand IS NULL)
		AND	(PersVER_Hauptamtlich = @bPersVER_Hauptamtlich OR @bPersVER_Hauptamtlich IS NULL)
		AND	(PersVER_inaktuell = @bPersVER_inaktuell OR @bPersVER_inaktuell IS NULL)

ORDER BY	Pers_Nachname, Pers_Vorname


RETURN

GO
