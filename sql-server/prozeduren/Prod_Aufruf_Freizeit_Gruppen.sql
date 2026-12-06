USE [Munus]
GO
/****** Objekt:  StoredProcedure [dbo].[Prod_Aufruf_Freizeit_Gruppen]    Skriptdatum: 14.11.2026 23:19:07 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO


CREATE PROCEDURE [dbo].[Prod_Aufruf_Freizeit_Gruppen] 
           
@intFZ_ID		int
		

AS


SET NOCOUNT ON


SELECT	RS.Res_ID, RS.Pers_ID, RS.FZ_ID, RS.Res_nur_männlich, RS.Res_nur_weiblich, RS.Res_Titel, RS.Res_Onlinekomponente_sperren,
		ISNULL(COUNT(ZR.PersFZ_ID), 0) AS GM_Gesamt, ISNULL(SUM(ZR.Pers_Geschlecht_männlich), 0) AS GM_männlich, ISNULL(SUM(ZR.Pers_Geschlecht_weiblich), 0) AS GM_weiblich,
		ISNULL(SUM(ZR.PersFZ_Teilnehmer), 0) AS GM_Teilnehmer, ISNULL(SUM(ZR.PersFZ_Teilnehmer_M), 0) AS GM_Teilnehmer_männlich, 
		ISNULL(SUM(ZR.PersFZ_Teilnehmer_W), 0) AS GM_Teilnehmer_weiblich, ISNULL(SUM(ZR.PersFZ_Begleitperson_M), 0) AS GM_Begleitperson_männlich, 
		ISNULL(SUM(ZR.PersFZ_Begleitperson_W), 0) AS GM_Begleitperson_weiblich 
		
FROM	Ressourcen RS

		LEFT OUTER JOIN

	(	SELECT	PFZ.PersFZ_ID, P.Pers_Geschlecht, R.Res_ID, 
				CASE WHEN Pers_Geschlecht = 10 THEN 1 ELSE 0 END AS Pers_Geschlecht_männlich, 
				CASE WHEN Pers_Geschlecht = 20 THEN 1 ELSE 0 END AS Pers_Geschlecht_weiblich,
				CASE WHEN PersFZ_Status_Person < 200 THEN 1 ELSE 0 END AS PersFZ_Teilnehmer,
				CASE WHEN PersFZ_Status_Person < 200 AND Pers_Geschlecht = 10 THEN 1 ELSE 0 END AS PersFZ_Teilnehmer_M,
				CASE WHEN PersFZ_Status_Person < 200 AND Pers_Geschlecht = 20 THEN 1 ELSE 0 END AS PersFZ_Teilnehmer_W,
				CASE WHEN PersFZ_Status_Person BETWEEN 200 AND 299 AND Pers_Geschlecht = 10 THEN 1 ELSE 0 END AS PersFZ_Begleitperson_M,
				CASE WHEN PersFZ_Status_Person BETWEEN 200 AND 299 AND Pers_Geschlecht = 20 THEN 1 ELSE 0 END AS PersFZ_Begleitperson_W

		FROM	Personen P

				INNER JOIN
				PersFZ PFZ			ON		PFZ.Pers_ID = P.Pers_ID
									AND		PersFZ_Stornierung = 0
									AND		PersFZ_Absage = 0
									AND		PersFZ_Warteliste = 0

				INNER JOIN
				PersFZRes PFR		ON		PFZ.PersFZ_ID = PFR.PersFZ_ID 

				INNER JOIN
				Ressourcen R		ON		PFR.Res_ID = R.Res_ID
									AND		R.Res_Kategorie = 100
									AND		R.Res_aktuell = 1
 

		WHERE	PFZ.FZ_ID = @intFZ_ID) AS ZR ON RS.Res_ID = ZR.Res_ID


WHERE			RS.FZ_ID = @intFZ_ID
		AND		RS.Res_Kategorie = 100
		AND		RS.Res_aktuell = 1

GROUP BY RS.Res_ID, RS.Pers_ID, RS.FZ_ID, RS.Res_nur_männlich, RS.Res_nur_weiblich, RS.Res_Titel, RS.Res_Onlinekomponente_sperren




RETURN





GO
