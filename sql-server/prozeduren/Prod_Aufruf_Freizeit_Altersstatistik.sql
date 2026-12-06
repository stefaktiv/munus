USE [Munus]
GO
/****** Objekt:  StoredProcedure [dbo].[Prod_Aufruf_Freizeit_Altersstatistik]    Skriptdatum: 14.11.2026 23:19:07 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO




CREATE PROCEDURE [dbo].[Prod_Aufruf_Freizeit_Altersstatistik] 
           
@intFZ_ID		int
		

AS

SELECT FZ_ID, Alter_TN, (SELECT COUNT(Alter_TN)) as Anzahl_TN

FROM
		
		(SELECT dbo.Freizeiten.FZ_ID, (SELECT DATEDIFF(YY, dbo.Personen.Pers_Geburtsdatum, dbo.Freizeiten.FZ_Beginn) - CASE WHEN (MONTH(dbo.Personen.Pers_Geburtsdatum) = MONTH(dbo.Freizeiten.FZ_Beginn) AND 
				DAY(dbo.Personen.Pers_Geburtsdatum) > DAY(dbo.Freizeiten.FZ_Beginn) OR MONTH(dbo.Personen.Pers_Geburtsdatum) > MONTH(dbo.Freizeiten.FZ_Beginn)) THEN 1 ELSE 0 END) AS Alter_TN

		FROM	dbo.PersFZ INNER JOIN
				dbo.Freizeiten ON dbo.PersFZ.FZ_ID = dbo.Freizeiten.FZ_ID INNER JOIN
				dbo.Personen ON dbo.PersFZ.Pers_ID = dbo.Personen.Pers_ID

		WHERE		dbo.PersFZ.PersFZ_Status_Person < 200
				AND dbo.PersFZ.PersFZ_Absage = 0
				AND dbo.PersFZ.PersFZ_Stornierung = 0
				AND dbo.PersFZ.PersFZ_Warteliste = 0
				AND dbo.Freizeiten.FZ_ID = @intFZ_ID) as abc


GROUP BY FZ_ID, Alter_TN



RETURN





GO
