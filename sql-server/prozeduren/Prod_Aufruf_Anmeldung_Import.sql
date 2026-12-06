USE [Munus]
GO
/****** Objekt:  StoredProcedure [dbo].[Prod_Aufruf_Anmeldung_Import]    Skriptdatum: 14.11.2026 23:19:07 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO



CREATE PROCEDURE [dbo].[Prod_Aufruf_Anmeldung_Import] 
           


AS  


SELECT		ID, XML_ID, FZ_ID, FZ_Ort, FZ_Titel, XML_Nachname, XML_Vorname, XML_Importiert, XML_Gruppenleiter, 
			CASE WHEN XML_Status_Person >= 300 THEN 1 ELSE 0 END AS Ist_Mitarbeiter

FROM		dbo.[XML] X

			LEFT OUTER JOIN
			dbo.Freizeiten F ON F.FZ_ID = X.XML_FZ_ID

WHERE		XML_Importiert = 0 
		OR	XML_Anlagedatum > Getdate() - 60


RETURN




GO
