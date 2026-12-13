USE [Munus]
GO
/****** Objekt:  StoredProcedure [dbo].[Prod_Aufruf_Gemeinde_Mitarbeiter]    Skriptdatum: 14.11.2026 23:19:07 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO



CREATE PROCEDURE [dbo].[Prod_Aufruf_Gemeinde_Mitarbeiter] 
           
@intGmd_ID		int,
@bVollständig	bit = 0
		

AS


SET NOCOUNT ON



SELECT			PGMA_ID, P.Pers_ID, PG.PersGmd_ID, Pers_Nachname, Pers_Vorname, 
				PGMA_Art, K35.Kat_Klartext AS PGMA_Art_Klartext,
				PGMA_Funktion, K36.Kat_Klartext AS PGMA_Funktion_Klartext, 
				PGMA_Funktion_Freitext, PersGmd_inaktuell, 
				PGMA_Beginn, PGMA_Ende,
				(CASE WHEN PersGmd_inaktuell<>0 OR PGMA_inaktuell<>0 THEN 1 ELSE 0 END) AS Mitarbeit_inaktuell,
				COUNT(DISTINCT P.Pers_ID) AS Anzahl_Mitarbeiter,
				(CASE WHEN PVER.Pers_ID IS NULL THEN 0 ELSE 1 END) AS Scout
			   
FROM			Personen AS P

				INNER JOIN
				dbo.PersGmd PG					ON PG.Pers_ID = P.Pers_ID

				INNER JOIN
				PersGmd_Mitarbeiter PGMA	ON	PG.PersGmd_ID = PGMA.PersGmd_ID

				LEFT OUTER JOIN
				dbo.Akt_Katalogwerte(23) K23	ON	K23.Kat_Wert = P.Pers_Geschlecht

				LEFT OUTER JOIN
				dbo.Akt_Katalogwerte(35) K35	ON	K35.Kat_Wert = PGMA.PGMA_Art

				LEFT OUTER JOIN
				dbo.Akt_Katalogwerte(36) K36	ON	K36.Kat_Wert = PGMA.PGMA_Funktion

				LEFT OUTER JOIN
				PersVER PVER						ON	P.Pers_ID = PVER.Pers_ID
												AND	PersVER_aktuell = 1
												AND	PersVER_Funktion LIKE '%Scout%'			

	WHERE		PG.Gmd_ID = @intGmd_ID

	GROUP BY	PGMA_ID, P.Pers_ID, PG.PersGmd_ID, Pers_Nachname, Pers_Vorname, 
				PGMA_Art, K35.Kat_Klartext, PGMA_Funktion, K36.Kat_Klartext, 
				PGMA_Funktion_Freitext, PersGmd_inaktuell, PGMA_Beginn, PGMA_Ende,
				PersGmd_inaktuell, PGMA_inaktuell, PVER.Pers_ID
				
			



RETURN





GO
