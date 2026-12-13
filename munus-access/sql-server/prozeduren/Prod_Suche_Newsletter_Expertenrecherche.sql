USE [Munus]
GO
/****** Objekt:  StoredProcedure [dbo].[Prod_Suche_Newsletter_Expertenrecherche]    Skriptdatum: 14.11.2026 23:19:07 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO






CREATE PROCEDURE [dbo].[Prod_Suche_Newsletter_Expertenrecherche] 

           
	@strFilter			nvarchar(Max)	= NULL
		

AS


DECLARE @SQL nvarchar(Max),
		@debug bit = 0



SELECT @SQL = '


SELECT	pers.Pers_ID, PE.PersEmail_ID, G.Gmd_ID,
		Pers_Nachname, Pers_Vorname, Pers_Geburtsdatum, Pers_Geschlecht, Email_Adresse, 
		Gmd_Name, Gmd_Ort

FROM	Personen as pers

		INNER JOIN
		Akt_Emailadresse(0, 0, NULL, 0) AS PE ON PE.Pers_ID = pers.Pers_ID 
			 
		INNER JOIN 
		PersGmd PG ON pers.Pers_ID = PG.Pers_ID 

		INNER JOIN 
		Gemeinden G ON PG.Gmd_ID = G.Gmd_ID
		   
WHERE	PG.PersGmd_inaktuell = 0  

        AND     (' + @strFilter + ')

GROUP BY	pers.Pers_ID, PE.PersEmail_ID, G.Gmd_ID, 
			Pers_Nachname, Pers_Vorname, Pers_Geburtsdatum, Pers_Geschlecht, 
			Email_Adresse, Gmd_Name, Gmd_Ort'



If @debug = 1
   Print @SQL


EXEC sp_executesql @SQL



RETURN








GO
