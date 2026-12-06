USE [Munus]
GO
/****** Objekt:  StoredProcedure [dbo].[Prod_Bericht_Freizeit_Ressourcen]    Skriptdatum: 14.11.2026 23:19:07 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO




CREATE PROCEDURE [dbo].[Prod_Bericht_Freizeit_Ressourcen] 


@intFZ_ID						int,
@intRes_Kategorie				int		= NULL
		

AS


SELECT		R.FZ_ID, R.Res_ID, Res_Titel, Res_max_gesamt, Res_max_männlich, Res_max_weiblich,
			Res_Geschlecht_egal, Res_nur_männlich, Res_nur_weiblich,
			COUNT(P.Pers_ID) AS Anzahl_Gesamt, 
			(SELECT COUNT(P.Pers_ID) WHERE Pers_Geschlecht = 10) AS Anzahl_Männer,
			(SELECT COUNT(P.Pers_ID) WHERE Pers_Geschlecht = 20) AS Anzahl_Frauen,
			(Res_max_gesamt - COUNT(P.Pers_ID)) AS Frei_Gesamt,
			(Res_max_männlich - (SELECT COUNT(P.Pers_ID) WHERE Pers_Geschlecht = 10)) AS Frei_Männer,
			(Res_max_weiblich - (SELECT COUNT(P.Pers_ID) WHERE Pers_Geschlecht = 20)) AS Frei_Frauen


FROM		dbo.Ressourcen AS R		

			LEFT OUTER JOIN
			
			dbo.PersFZRes AS PFR	ON	R.Res_ID = PFR.Res_ID AND
										PFR.PersFZRes_inaktuell = 0

			LEFT OUTER JOIN

			dbo.PersFZ AS PF		ON	PFR.PersFZ_ID = PF.PersFZ_ID AND
										PF.PersFZ_Absage = 0 AND
										PF.PersFZ_Stornierung = 0
			LEFT OUTER JOIN

			dbo.Personen AS P		ON PF.Pers_ID = P.Pers_ID


WHERE		R.FZ_ID = @intFZ_ID AND
			Res_Kategorie = @intRes_Kategorie AND
			Res_aktuell = 1

GROUP BY	R.FZ_ID, R.Res_ID, Res_Titel, Res_max_gesamt, Res_max_männlich, Res_max_weiblich,
			Res_Geschlecht_egal, Res_nur_männlich, Res_nur_weiblich, Pers_Geschlecht



RETURN






GO
