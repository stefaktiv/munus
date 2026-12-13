USE [Munus]
GO
/****** Objekt:  StoredProcedure [dbo].[Prod_Aufruf_OrgPers]    Skriptdatum: 14.11.2026 23:19:07 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO



CREATE PROCEDURE [dbo].[Prod_Aufruf_OrgPers] 
           
@intOrg_ID		int
		


AS  



SELECT		OrgVer_ID, OrgVer_Art, Kat_Klartext, OrgVer_aktuell,
			P.Pers_ID, Pers_Nachname, Pers_Vorname, Pers_Geburtsdatum, Pers_Geschlecht,
			Email_Adresse

FROM		dbo.Personen P 
			
			INNER JOIN
			dbo.OrgVerknüpfung	OV	ON	P.Pers_ID = OV.Pers_ID

			LEFT OUTER JOIN
			dbo.Katalogwerte	K	ON		Kat_Schlüssel = 17
										AND	Kat_Wert = OrgVer_Art

			LEFT OUTER JOIN
			dbo.Akt_Emailadresse(0, NULL, NULL, NULL) AS PE ON PE.Pers_ID = P.Pers_ID 

WHERE		Org_ID = @intOrg_ID

RETURN


GO
