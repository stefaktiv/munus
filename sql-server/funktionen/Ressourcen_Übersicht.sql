USE [Munus]
GO
/****** Objekt:  UserDefinedFunction [dbo].[Ressourcen_Übersicht]    Skriptdatum: 14.11.2026 23:19:07 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO





CREATE FUNCTION [dbo].[Ressourcen_Übersicht]
	(	
	@intRes_ID						int		= NULL,
	@intFZO_ID						int		= NULL
	)

RETURNS TABLE 

WITH SCHEMABINDING

AS  
RETURN 

(

SELECT		R.Res_ID, 
			R.FZO_ID,
			R.FZ_ID,
			R.Res_Sortierung,
			R.Res_Zielgruppe,
			R.Res_max_gesamt,
			R.Res_nur_männlich, 
			R.Res_nur_weiblich,
			R.Res_Titel,
			R.Res_Onlinekomponente_sperren,
			R.Res_aktuell,
			ISNULL(Res_Anzahl_Pers, 0) AS Anzahl_Gesamt,
			ISNULL(Res_Anzahl_Pers_M, 0) AS Anzahl_Männlich, 
			ISNULL(Res_Anzahl_Pers_W, 0) AS Anzahl_Weiblich, 
			CONVERT(INT, Res_max_gesamt - ISNULL(Res_Anzahl_Pers, 0)) AS Frei_gesamt,

            (CASE WHEN Res_Geschlecht_egal = 1 THEN ISNULL(Res_max_gesamt, 0) - ISNULL(Res_Anzahl_Pers, 0) 
			ELSE ISNULL(Res_max_männlich, 0) - ISNULL(Res_Anzahl_Pers_M, 0) END) AS frei_männlich,

			(CASE WHEN Res_Geschlecht_egal = 1 THEN ISNULL(Res_max_gesamt, 0) - ISNULL(Res_Anzahl_Pers, 0) 
			ELSE ISNULL(Res_max_weiblich, 0) - ISNULL(Res_Anzahl_Pers_W, 0) END) AS frei_weiblich,

			(CASE WHEN Res_Buchung = 1 THEN Res_Buchung_Betrag ELSE 0 END) AS Kosten             
			             
FROM		dbo.Ressourcen R
	
			LEFT OUTER JOIN
			dbo.IS_Ressourcen_Anzahl_Pers RAP	WITH (NOEXPAND)	ON	R.Res_ID = RAP.Res_ID

			LEFT OUTER JOIN
			dbo.IS_Ressourcen_Anzahl_Pers_M	RAPM	WITH (NOEXPAND)	ON	R.Res_ID = RAPM.Res_ID

			LEFT OUTER JOIN
			dbo.IS_Ressourcen_Anzahl_Pers_W	RAPW	WITH (NOEXPAND)	ON	R.Res_ID = RAPW.Res_ID

WHERE		R.FZO_ID > 0
		AND	(R.Res_ID = @intRes_ID	OR @intRes_ID IS NULL)
		AND	(R.FZO_ID = @intFZO_ID	OR @intFZO_ID IS NULL)

)


GO
