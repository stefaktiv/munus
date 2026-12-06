USE [Munus]
GO
/****** Objekt:  StoredProcedure [dbo].[Prod_Suche_Newsletter_VER_MA]    Skriptdatum: 14.11.2026 23:19:07 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO




CREATE PROCEDURE [dbo].[Prod_Suche_Newsletter_VER_MA] 
           
	@intVER_ID				int,
	@strPersVER_Arbeitsbereich	nvarchar(50) = NULL,
	@strPersVER_Funktion	nvarchar(50) = NULL,
	@bPersVER_Vorstand		bit = NULL,
	@bPersVER_Hauptamtlich	bit = NULL,
	@bPersVER_inaktuell		bit = NULL
		

AS



SELECT		P.Pers_ID, Pers_Nachname, Pers_Vorname, Pers_Geschlecht, Email_Adresse, G.VER_ID, VER_Name

FROM		Verbände G
	
			INNER JOIN
			PersVER AS PG ON G.VER_ID = PG.VER_ID  
		
			INNER JOIN
			Personen AS P ON PG.Pers_ID = P.Pers_ID

			INNER JOIN
			Akt_Emailadresse(0, NULL, NULL, NULL) AS PE ON PE.Pers_ID = P.Pers_ID
	
WHERE		(G.VER_ID = @intVER_ID OR @intVER_ID IS NULL)
		AND (PersVER_Arbeitsbereich = @strPersVER_Arbeitsbereich OR @strPersVER_Arbeitsbereich IS NULL)
		AND	(PersVER_Funktion = @strPersVER_Funktion OR @strPersVER_Funktion IS NULL)
		AND	(PersVER_Vorstand = @bPersVER_Vorstand OR @bPersVER_Vorstand IS NULL)
		AND	(PersVER_Hauptamtlich = @bPersVER_Hauptamtlich OR @bPersVER_Hauptamtlich IS NULL)
		AND	(PersVER_inaktuell = @bPersVER_inaktuell OR @bPersVER_inaktuell IS NULL)

GROUP BY	P.Pers_ID, Pers_Nachname, Pers_Vorname, Pers_Geschlecht, Email_Adresse, G.VER_ID, VER_Name




RETURN






GO
