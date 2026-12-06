USE [Munus]
GO
/****** Objekt:  StoredProcedure [dbo].[Prod_Aufruf_Anmeldung_Gruppen]    Skriptdatum: 14.11.2026 23:19:07 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO



CREATE PROCEDURE [dbo].[Prod_Aufruf_Anmeldung_Gruppen] 
           
@intPersFZ_ID int
	


AS  





DECLARE @intFZ_ID int


-- Erst die Freizeit-ID herausfinden
SET @intFZ_ID = (SELECT FZ_ID FROM dbo.PersFZ WHERE PersFZ_ID = @intPersFZ_ID)



SELECT	RS.Res_ID, RS.Pers_ID, RS.FZ_ID, RS.Res_nur_männlich, RS.Res_nur_weiblich, RS.Res_Titel, RS.Res_Onlinekomponente_sperren,
		COUNT(ZR.PersFZ_ID) AS GM_Gesamt, SUM(ZR.Pers_Geschlecht_männlich) AS GM_männlich, SUM(ZR.Pers_Geschlecht_weiblich) AS GM_weiblich

FROM	dbo.Ressourcen RS

		LEFT OUTER JOIN

	(	SELECT	PFZ.PersFZ_ID, P.Pers_Geschlecht, R.Res_ID, 
				CASE WHEN Pers_Geschlecht = 10 THEN 1 ELSE 0 END AS Pers_Geschlecht_männlich, 
				CASE WHEN Pers_Geschlecht = 20 THEN 1 ELSE 0 END AS Pers_Geschlecht_weiblich

		FROM	dbo.Personen P

				INNER JOIN
				dbo.PersFZ PFZ		ON		PFZ.Pers_ID = P.Pers_ID
									AND		PersFZ_Stornierung = 0
									AND		PersFZ_Absage = 0
									AND		PersFZ_Warteliste = 0

				INNER JOIN
				dbo.PersFZRes PFR	ON		PFZ.PersFZ_ID = PFR.PersFZ_ID 

				INNER JOIN
				dbo.Ressourcen R	ON		PFR.Res_ID = R.Res_ID
									AND		R.Res_Kategorie = 100
									AND		R.Res_aktuell = 1
 

		WHERE	PFZ.FZ_ID = @intFZ_ID) AS ZR ON RS.Res_ID = ZR.Res_ID


WHERE			RS.FZ_ID = @intFZ_ID

		AND		RS.Res_Kategorie = 100

		AND		RS.Res_aktuell = 1

		AND		RS.Res_ID NOT IN (	SELECT	Res_ID 
									FROM	dbo.PersFZRes
									WHERE	PersFZ_ID = @intPersFZ_ID)


GROUP BY RS.Res_ID, RS.Pers_ID, RS.FZ_ID, RS.Res_nur_männlich, RS.Res_nur_weiblich, RS.Res_Titel, RS.Res_Onlinekomponente_sperren





RETURN





GO
