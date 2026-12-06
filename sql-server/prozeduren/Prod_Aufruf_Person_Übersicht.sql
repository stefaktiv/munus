USE [Munus]
GO
/****** Objekt:  StoredProcedure [dbo].[Prod_Aufruf_Person_Übersicht]    Skriptdatum: 14.11.2026 23:19:07 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE PROCEDURE [dbo].[Prod_Aufruf_Person_Übersicht] 
           
@intPers_ID		int
		

AS


SELECT	P.Pers_ID, Pers_Nachname, Pers_Geburtsname, Pers_Vorname, Pers_Geburtsdatum, Pers_Geburtsort, Pers_Geschlecht, 
		Pers_Religion, Pers_Freizeitsperre, 
		Adr_ID, Adr_Straße, Adr_Nr_von, Adr_Buchstabe, Adr_PLZ, Adr_Ort, Adr_Land, Adr_Newslettersperre, 
		Tel_ID, Tel_Vorwahl, Tel_Rufnummer, 
		Email_ID, Email_Adresse,
		Kto_ID, Kto_Bank, Kto_IBAN

FROM	Personen as P
		
		LEFT OUTER JOIN
		Akt_Adresse(0, NULL) AS PA ON PA.Pers_ID = P.Pers_ID  
		
		LEFT OUTER JOIN
		Akt_Emailadresse(0, NULL, NULL, NULL) AS PE ON PE.Pers_ID = P.Pers_ID
		
		LEFT OUTER JOIN
		Akt_Rufnummer(0, NULL, 0) AS PT ON PT.Pers_ID = P.Pers_ID 
		
		LEFT OUTER JOIN
		Akt_Konto(0) AS PK ON PK.Pers_ID = P.Pers_ID 



WHERE	P.Pers_ID = @intPers_ID  
									


		

RETURN


GO
