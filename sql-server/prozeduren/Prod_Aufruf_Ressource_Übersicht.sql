USE [Munus]
GO
/****** Objekt:  StoredProcedure [dbo].[Prod_Aufruf_Ressource_Übersicht]    Skriptdatum: 14.11.2026 23:19:07 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO


CREATE PROCEDURE [dbo].[Prod_Aufruf_Ressource_Übersicht] 
           
	@intRes_ID		int		= 0,
	@intPersFZ_ID	int		= 0


AS


DECLARE	@intFZO_ID		int	= 0
DECLARE	@intGebuchte	int	= 0
DECLARE	@intPers_ID		int = 0


-- Zuerst anhand der Res_ID die FZO_ID feststellen
SET	@intFZO_ID =	(	SELECT	FZO_ID
						FROM	Ressourcen
						WHERE	Res_ID = @intRes_ID)


-- Die Pers_ID zur Anmeldung heraussuchen
SET	@intPers_ID =	(	SELECT	Pers_ID
						FROM	PersFZ
						WHERE	PersFZ_ID = @intPersFZ_ID
					)


-- Jetzt die Anzahl der gebuchten Auswahlmöglichkeiten bestimmen
SET	@intGebuchte =	(	SELECT		Count(PersFZRes_ID)
						FROM		PersFZRes PFR
									INNER JOIN 
									Ressourcen R				ON	PFR.Res_ID = R.Res_ID
																AND	Res_aktuell = 1
						WHERE		PersFZ_ID = @intPersFZ_ID
								AND	FZO_ID = @intFZO_ID
								AND	PersFZRes_inaktuell = 0
					)



-- Jetzt die Übersicht für die Ressource laden
SELECT			R.Res_ID, Res_max_gesamt, Res_nur_männlich, Res_max_männlich, Res_Geschlecht_egal,
				Res_nur_weiblich, Res_max_weiblich, Res_Kategorie, Res_Titel, 
				ISNULL(Anzahl_männlich, 0) AS belegt_männlich, ISNULL(Anzahl_weiblich, 0) AS belegt_weiblich, 
				(ISNULL(Anzahl_männlich, 0) + ISNULL(Anzahl_weiblich, 0)) AS belegt_gesamt, 
				(ISNULL(Res_max_gesamt, 0) - (ISNULL(Anzahl_männlich, 0) + ISNULL(Anzahl_weiblich, 0))) AS frei_gesamt, 
				(ISNULL(Res_max_männlich, 0) - ISNULL(Anzahl_männlich, 0)) AS frei_männlich, 
				(ISNULL(Res_max_weiblich, 0) - ISNULL(Anzahl_weiblich, 0)) AS frei_weiblich,
				FZO.FZO_ID, FZO_Titel, FZO_Anzahl_pro_Person, @intPersFZ_ID AS PersFZ_ID, @intGebuchte AS Anzahl_gebuchte,
				@intPers_ID AS Pers_ID

FROM			Ressourcen R 

				LEFT OUTER JOIN
				(	SELECT		R.Res_ID, COUNT(PersFZRes_ID) AS Anzahl_männlich
					FROM		Ressourcen R 
					
								INNER JOIN
								PersFZRes PFR	ON R.Res_ID = PFR.Res_ID
												AND	PersFZRes_inaktuell = 0
							
								INNER JOIN
								PersFZ PFZ	ON PFR.PersFZ_ID = PFZ.PersFZ_ID 
											AND	PersFZ_Absage = 0
											AND	PersFZ_Stornierung = 0
											AND	PersFZ_Warteliste = 0
							
								INNER JOIN
								Personen P ON PFZ.Pers_ID = P.Pers_ID
					
					WHERE		R.Res_ID = @intRes_ID
					GROUP BY	R.Res_ID, Pers_Geschlecht
					HAVING		Pers_Geschlecht = 10) AS ZRM ON R.Res_ID = ZRM.Res_ID 
				

				LEFT OUTER JOIN
				(	SELECT		R.Res_ID, COUNT(PersFZRes_ID) AS Anzahl_weiblich
					FROM		Ressourcen R 
					
								INNER JOIN
								PersFZRes PFR	ON R.Res_ID = PFR.Res_ID
												AND	PersFZRes_inaktuell = 0
							
								INNER JOIN
								PersFZ PFZ	ON PFR.PersFZ_ID = PFZ.PersFZ_ID 
											AND	PersFZ_Absage = 0
											AND	PersFZ_Stornierung = 0
											AND	PersFZ_Warteliste = 0
							
								INNER JOIN
								Personen P ON PFZ.Pers_ID = P.Pers_ID
					
					WHERE		R.Res_ID = @intRes_ID
					GROUP BY	R.Res_ID, Pers_Geschlecht
					HAVING		Pers_Geschlecht = 20) AS ZRW ON R.Res_ID = ZRW.Res_ID

				LEFT OUTER JOIN
				Freizeitoptionen FZO	ON R.FZO_ID = FZO.FZO_ID
	
WHERE			R.Res_ID = @intRes_ID




RETURN





GO
