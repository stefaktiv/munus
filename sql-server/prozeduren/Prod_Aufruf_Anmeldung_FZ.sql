USE [Munus]
GO
/****** Objekt:  StoredProcedure [dbo].[Prod_Aufruf_Anmeldung_FZ]    Skriptdatum: 14.11.2026 23:19:07 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO



CREATE PROCEDURE [dbo].[Prod_Aufruf_Anmeldung_FZ] 
           
@intPersFZ_ID int
	


AS  




SELECT	F.FZ_ID, FZ_Art, Kat2.Kat_Klartext AS FZ_Art_Klartext, FZ_Ort, FZ_Land,  
        FZ_Alter_min, FZ_Alter_max, FZ_Beginn, FZ_Ende, FZ_Preis, FZ_Anzahlung, FZ_Mitarbeiterpreis, FZ_Frühbucherrabatt, 
        FZ_Frühbucherrabatt_Datum, FZ_Frühbucherrabatt_Preis, FZ_Gruppenrabatt, FZ_Gruppenrabatt_Preis, FZ_TN_max, 
        FZ_TN_min, FZ_TN_max_männlich, FZ_TN_max_weiblich, FZ_Titel, FZ_Titel_Geschlecht,
		FZ_Gruppen, FZ_Bestätigungsart, FZ_Führungszeugnis_erforderlich

FROM    dbo.Freizeiten F
		
		INNER JOIN 
		dbo.PersFZ PFZ ON F.FZ_ID = PFZ.FZ_ID

		LEFT OUTER JOIN
		dbo.Katalogwerte Kat2	ON	Kat_Schlüssel = 2
								AND	Kat_Wert = F.FZ_Art

		   
WHERE	PersFZ_ID = @intPersFZ_ID 



RETURN





GO
