USE [Munus]
GO
/****** Objekt:  StoredProcedure [dbo].[Prod_Bericht_Freizeitoptionen]    Skriptdatum: 14.11.2026 23:19:07 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO




CREATE PROCEDURE [dbo].[Prod_Bericht_Freizeitoptionen] 
           
	@intFZO_ID			int,
	@intBericht			int


AS


DECLARE	@intFZ_ID		int


SET @intFZ_ID	=	(	SELECT FZ_ID FROM Freizeitoptionen WHERE FZO_ID = @intFZO_ID	)



-- Statistik zu den Auswahlmöglichkeiten einer Freizeitoption
IF	@intBericht = 79

	BEGIN

	SELECT		@intFZO_ID AS FZO_ID, R.Res_ID, R.FZ_ID, Res_Sortierung, Res_Titel,
				Res_max_gesamt, Res_max_männlich, Res_max_weiblich, Res_Geschlecht_egal, Res_nur_männlich, Res_nur_weiblich,
				COUNT(PFZ.PersFZ_ID) AS Res_belegt_gesamt, COUNT(PM.Pers_ID) AS Res_belegt_männlich, COUNT(PW.Pers_ID) AS Res_belegt_weiblich,
				(Res_max_gesamt - COUNT(PFZ.PersFZ_ID)) AS Frei_Gesamt, (CASE WHEN Res_Geschlecht_egal = 0 THEN Res_max_männlich - COUNT(PM.Pers_ID) ELSE NULL END) AS Frei_männlich, 
				(CASE WHEN Res_Geschlecht_egal = 0 THEN Res_max_weiblich - COUNT(PW.Pers_ID) ELSE NULL END) AS Frei_weiblich,
				COUNT(PFZTN.PersFZ_ID) AS TN_belegt_gesamt, COUNT(PFZBP.PersFZ_ID) AS BP_belegt_gesamt, COUNT(PFZMA.PersFZ_ID) AS MA_belegt_gesamt,
				Res_Buchung, Res_Buchung_Betrag
			   
	FROM		dbo.Ressourcen R

				LEFT OUTER JOIN
				dbo.PersFZRes PFR						ON	R.Res_ID = PFR.Res_ID
														AND	PFR.PersFZRes_inaktuell = 0

				LEFT OUTER JOIN
				dbo.IS_Anmeldungen_Aktuell PFZ			ON	PFZ.PersFZ_ID = PFR.PersFZ_ID

				LEFT OUTER JOIN
				dbo.IS_Anmeldungen_Aktuell PFZTN		ON	PFZTN.PersFZ_ID = PFR.PersFZ_ID
															AND PFZTN.PersFZ_IST_Teilnehmer = 1

				LEFT OUTER JOIN
				dbo.IS_Anmeldungen_Aktuell PFZBP		ON		PFZBP.PersFZ_ID = PFR.PersFZ_ID
															AND PFZBP.PersFZ_IST_BP = 1

				LEFT OUTER JOIN
				dbo.IS_Anmeldungen_Aktuell PFZMA		ON		PFZMA.PersFZ_ID = PFR.PersFZ_ID
															AND PFZMA.PersFZ_IST_Mitarbeiter = 1

				LEFT OUTER JOIN
				Personen PM								ON		PFZ.Pers_ID = PM.Pers_ID
															AND	PM.Pers_Geschlecht = 10

				LEFT OUTER JOIN
				Personen PW								ON	PFZ.Pers_ID = PW.Pers_ID
														AND	PW.Pers_Geschlecht = 20
		   
	WHERE			FZO_ID = @intFZO_ID
				AND	Res_aktuell = 1

	GROUP BY	R.Res_ID, R.FZ_ID, Res_Sortierung, Res_max_gesamt, Res_max_männlich, Res_max_weiblich,
				Res_nur_männlich, Res_nur_weiblich, Res_Titel, Res_max_männlich, Res_max_weiblich, Res_Geschlecht_egal, Res_nur_männlich, Res_nur_weiblich,
				Res_Buchung, Res_Buchung_Betrag

	RETURN
   
	END


		

RETURN









GO
