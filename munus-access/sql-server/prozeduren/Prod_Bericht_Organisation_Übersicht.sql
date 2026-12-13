USE [Munus]
GO
/****** Objekt:  StoredProcedure [dbo].[Prod_Bericht_Organisation_Übersicht]    Skriptdatum: 14.11.2026 23:19:07 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO


CREATE PROCEDURE [dbo].[Prod_Bericht_Organisation_Übersicht] 


@intOrg_ID						int,
@strÜberschrift					nvarchar(150)	= NULL
		

AS


SELECT		O.Org_ID, Org_Name, Org_Rechtsform, Kat16.Kat_Klartext AS Org_Rechtsform_Klartext, Org_Art, Kat15.Kat_Klartext AS Org_Art_Klartext, 
			Org_Homepage, Adr_Straße, Adr_Nr_von, Adr_Buchstabe, Adr_PLZ, Adr_Ort,
			@strÜberschrift AS Überschrift, COUNT(OV.OrgVer_ID) AS Personenzahl

FROM		dbo.Organisationen O

			LEFT OUTER JOIN
			dbo.OrgVerknüpfung OV		ON	O.Org_ID = OV.Org_ID
										AND	OV.OrgVer_aktuell = 1

			LEFT OUTER JOIN
			dbo.Akt_Katalogwerte(15) KAT15	ON	KAT15.Kat_Wert = Org_Art

			LEFT OUTER JOIN
			dbo.Akt_Katalogwerte(16) KAT16	ON	KAT16.Kat_Wert = Org_Rechtsform

			LEFT OUTER JOIN
			Akt_Adresse_Org(0, NULL) AS OA ON OA.Org_ID = O.Org_ID

WHERE		O.Org_ID = @intOrg_ID

GROUP BY	O.Org_ID, Org_Name, Org_Rechtsform, Org_Art, Org_Homepage, 
			Adr_Straße, Adr_Nr_von, Adr_Buchstabe, Adr_PLZ, Adr_Ort,
			Kat15.Kat_Klartext, Kat16.Kat_Klartext


RETURN






GO
