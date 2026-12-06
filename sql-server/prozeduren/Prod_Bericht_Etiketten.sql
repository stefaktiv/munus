USE [Munus]
GO
/****** Objekt:  StoredProcedure [dbo].[Prod_Bericht_Etiketten]    Skriptdatum: 14.11.2026 23:19:07 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO




CREATE PROCEDURE [dbo].[Prod_Bericht_Etiketten] 
           
	@intBericht			int,
	@intID				int

		

AS




-- Datengrundlage für die Namensschilder
IF @intBericht = 78

	BEGIN
    
	SELECT		Pers_ID, Pers_Nachname, Pers_Vorname, Pers_Geschlecht

	FROM		dbo.Freizeiten F

				INNER JOIN
				dbo.IS_Anmeldungen_Aktuell PFZ		ON F.FZ_ID = PFZ.FZ_ID

	WHERE		F.FZ_ID = @intID
			AND	Pers_Status = 1

	RETURN

	END


-- Datengrundlage für die Namensschild einer einzelnen Person
IF @intBericht = 309

	BEGIN

	SELECT		Pers_ID, Pers_Nachname, Pers_Vorname, Pers_Geschlecht

	FROM		dbo.Personen P
	
	WHERE		Pers_ID = @intID

	RETURN

	END

		

RETURN









GO
