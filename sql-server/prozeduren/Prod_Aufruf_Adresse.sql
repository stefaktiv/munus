USE [Munus]
GO
/****** Objekt:  StoredProcedure [dbo].[Prod_Aufruf_Adresse]    Skriptdatum: 14.11.2026 23:19:07 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE PROCEDURE [dbo].[Prod_Aufruf_Adresse] 
           
@intAdr_ID		int
		

AS  


SELECT	Adr_ID, Adr_Straße, Adr_Nr_von, Adr_Nr_bis, Adr_Buchstabe, Adr_PLZ, Adr_Ort, Adr_Land, Adr_Zusatz, 
		Adr_aktuell, Adr_Newslettersperre, Adr_Bundesland_Schlüssel, Adr_Bundesland_Klartext, 
		Adr_Bezirk_Schlüssel, Adr_Bezirk_Klartext, Adr_Kreis_Schlüssel, Adr_Kreis_Klartext, 
		Adr_Gemeinde_Schlüssel, Adr_Gemeinde_Klartext, Adr_Quelle, Adr_Anlagedatum, Adr_angelegt_durch, 
		Adr_Letzte_Änderung, Adr_geändert_durch, Adr_Änderungshinweis
			   
FROM	dbo.Adressen
		   
WHERE	Adr_ID = @intAdr_ID



RETURN



GO
