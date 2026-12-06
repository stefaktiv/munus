USE [Munus]
GO
/****** Objekt:  StoredProcedure [dbo].[Prod_Aufruf_Ressourcen_Eckdaten]    Skriptdatum: 14.11.2026 23:19:07 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO


CREATE PROCEDURE [dbo].[Prod_Aufruf_Ressourcen_Eckdaten] 
           

@intRes_ID		int = 0,
@bGruppe		bit = 0,
@bWorkshop		bit = 0,
@bRaum			bit = 0
		

AS

SET NOCOUNT ON

DECLARE @intRes_Kategorie int = NULL



IF @bGruppe = 1		SET @intRes_Kategorie = 100



SELECT			R.Res_ID, Res_max_gesamt, Res_nur_männlich, Res_max_männlich, Res_Geschlecht_egal,
				Res_nur_weiblich, Res_max_weiblich, Res_Kategorie, Res_Titel, 
				(CASE WHEN Anzahl_männlich IS NULL THEN 0 ELSE Anzahl_männlich END) AS belegt_männlich, 
				(CASE WHEN Anzahl_weiblich IS NULL THEN 0 ELSE Anzahl_weiblich END) AS belegt_weiblich, 
				(CASE WHEN Anzahl_männlich IS NULL THEN 0 ELSE Anzahl_männlich END) + (CASE WHEN Anzahl_weiblich IS NULL THEN 0 ELSE Anzahl_weiblich END) AS belegt_gesamt, 
				(CASE WHEN Res_max_gesamt IS NULL THEN 0 ELSE Res_max_gesamt END) - ((CASE WHEN Anzahl_männlich IS NULL THEN 0 ELSE Anzahl_männlich END) + (CASE WHEN Anzahl_weiblich IS NULL THEN 0 ELSE Anzahl_weiblich END)) AS frei_gesamt, 
				(CASE WHEN Res_max_männlich IS NULL THEN 0 ELSE Res_max_männlich END) - (CASE WHEN Anzahl_männlich IS NULL THEN 0 ELSE Anzahl_männlich END) AS frei_männlich, 
				(CASE WHEN Res_max_weiblich IS NULL THEN 0 ELSE Res_max_weiblich END) - (CASE WHEN Anzahl_weiblich IS NULL THEN 0 ELSE Anzahl_weiblich END) AS frei_weiblich

FROM			Ressourcen R 

				LEFT OUTER JOIN
				(	SELECT		R.Res_ID, COUNT(PersFZRes_ID) AS Anzahl_männlich
					FROM		Ressourcen R 
					
								INNER JOIN
								PersFZRes PFR ON R.Res_ID = PFR.Res_ID 
							
								INNER JOIN
								PersFZ PFZ ON PFR.PersFZ_ID = PFZ.PersFZ_ID 
							
								INNER JOIN
								Personen P ON PFZ.Pers_ID = P.Pers_ID
					
					WHERE		Res_Kategorie = @intRes_Kategorie
							AND Res_aktuell <> 0
					GROUP BY	R.Res_ID, Pers_Geschlecht
					HAVING		Pers_Geschlecht = 10) AS ZRM ON R.Res_ID = ZRM.Res_ID 
				

				LEFT OUTER JOIN
				(	SELECT		R.Res_ID, COUNT(PersFZRes_ID) AS Anzahl_weiblich
					FROM		Ressourcen R 
					
								INNER JOIN
								PersFZRes PFR ON R.Res_ID = PFR.Res_ID 
							
								INNER JOIN
								PersFZ PFZ ON PFR.PersFZ_ID = PFZ.PersFZ_ID 
							
								INNER JOIN
								Personen P ON PFZ.Pers_ID = P.Pers_ID
					
					WHERE		Res_Kategorie = @intRes_Kategorie
							AND Res_aktuell <> 0
					GROUP BY	R.Res_ID, Pers_Geschlecht
					HAVING		Pers_Geschlecht = 20) AS ZRW ON R.Res_ID = ZRW.Res_ID


WHERE			Res_Kategorie = @intRes_Kategorie
		AND		Res_aktuell <> 0
        AND		R.Res_ID = @intRes_ID


RETURN



GO
