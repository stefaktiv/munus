USE [Munus]
GO
/****** Objekt:  StoredProcedure [dbo].[Prod_Aufruf_Geburtstagsliste]    Skriptdatum: 14.11.2026 23:19:07 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

CREATE PROCEDURE [dbo].[Prod_Aufruf_Geburtstagsliste] 
           

AS


SELECT	P.Pers_ID, Pers_Nachname, Pers_Vorname, Pers_Geburtsdatum, Pers_Geschlecht, 
		DATEDIFF(YY, Pers_Geburtsdatum, GETDATE()) - CASE WHEN (MONTH(Pers_Geburtsdatum) = MONTH(GETDATE()) AND DAY(Pers_Geburtsdatum) > DAY(GETDATE()) OR MONTH(Pers_Geburtsdatum) > MONTH(GETDATE())) THEN 1 ELSE 0 END AS [Alter in Jahren], 
		Email_ID, Email_Adresse

FROM	Personen P
		
		INNER JOIN
		Akt_Emailadresse(0, NULL, 0, NULL) AS PE	ON		PE.Pers_ID = P.Pers_ID

WHERE	Format(Pers_Geburtsdatum,'dd/MM') = Format(Getdate(),'dd/MM') 
	

		

RETURN


GO
