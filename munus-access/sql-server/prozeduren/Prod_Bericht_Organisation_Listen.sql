USE [Munus]
GO
/****** Objekt:  StoredProcedure [dbo].[Prod_Bericht_Organisation_Listen]    Skriptdatum: 14.11.2026 23:19:07 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO



CREATE PROCEDURE [dbo].[Prod_Bericht_Organisation_Listen] 
           
@intVER_ID						int	= 0,
@intBenutzer_ID					int	= 0,
@intID							int,	
@intBericht						int
		

AS





-- Fehler abfangen
IF 	@intVER_ID = 0
	RETURN

IF	@intBenutzer_ID = 0
	RETURN



-- Adressliste der zur Organisation eingetragenen Personen
IF @intBericht = 180

   BEGIN

   SELECT		O.Org_ID, OrgVer_ID, P.Pers_ID, PA.PersAdr_ID, PT.PersTel_ID, 
				Pers_Nachname, Pers_Vorname, Pers_Geburtsdatum, Pers_Geschlecht, 
				K23.Kat_Klartext AS Pers_Geschlecht_Klartext, 
				OrgVer_Art, K17.Kat_Klartext AS OrgVer_Art_Klartext,
				Adr_Straße, Adr_Nr_von, Adr_Buchstabe, Adr_PLZ, Adr_Ort, Email_Adresse,
				Tel_Vorwahl, Tel_Rufnummer
			   
   FROM			Organisationen AS O
			
				INNER JOIN
				OrgVerknüpfung AS OV ON O.Org_ID = OV.Org_ID
			
				INNER JOIN      
				Personen AS P ON OV.Pers_ID = P.Pers_ID 
			
				LEFT OUTER JOIN
				Akt_Adresse(0, NULL) AS PA ON PA.Pers_ID = P.Pers_ID
			
				LEFT OUTER JOIN
				Akt_Rufnummer(0, NULL, 0) AS PT ON PT.Pers_ID = P.Pers_ID

				LEFT OUTER JOIN
				Akt_Emailadresse(0, NULL, NULL, NULL) AS PE ON PE.Pers_ID = P.Pers_ID 

				LEFT OUTER JOIN
				dbo.Akt_Katalogwerte(23) K23	ON	K23.Kat_Wert = P.Pers_Geschlecht

				LEFT OUTER JOIN
				dbo.Akt_Katalogwerte(17) K17	ON	K17.Kat_Wert = OV.OrgVer_Art

   WHERE		O.Org_ID = @intID
			AND	OV.OrgVer_aktuell = 1
   
   RETURN

   END



		

RETURN











GO
