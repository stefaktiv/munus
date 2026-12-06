USE [Munus]
GO
/****** Objekt:  StoredProcedure [dbo].[Prod_Aufruf_Anmeldung_Gruppe]    Skriptdatum: 14.11.2026 23:19:07 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO



CREATE PROCEDURE [dbo].[Prod_Aufruf_Anmeldung_Gruppe] 
           
@intPersFZ_ID int
	


AS  





SELECT		PersFZRes_ID, PersFZ_ID, PFR.Res_ID, FZ_ID, Pers_ID, XML_ID, Res_Kategorie, Res_Titel, Pers_Nachname, 
			Pers_Vorname, Pers_Geburtsdatum, Email_Adresse

FROM		dbo.PersFZRes PFR 

			INNER JOIN
			(	SELECT		Res_ID, FZ_ID, P.Pers_ID, XML_ID, Res_Kategorie, 
							Res_Titel, Pers_Nachname, Pers_Vorname, Pers_Geburtsdatum, Email_Adresse
				
				FROM		dbo.Ressourcen R
							
							LEFT OUTER JOIN
							dbo.Personen P ON R.Pers_ID = P.Pers_ID 

							LEFT OUTER JOIN
							dbo.Akt_Emailadresse(0, NULL, NULL, NULL) AS PE ON PE.Pers_ID = P.Pers_ID 
				
				WHERE		Res_aktuell <> 0
						AND Res_Kategorie = 100

			) AS ZR

			
			 ON PFR.Res_ID = ZR.Res_ID

WHERE		PersFZ_ID = @intPersFZ_ID



RETURN




GO
