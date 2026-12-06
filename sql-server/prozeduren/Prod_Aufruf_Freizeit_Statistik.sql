USE [Munus]
GO
/****** Objekt:  StoredProcedure [dbo].[Prod_Aufruf_Freizeit_Statistik]    Skriptdatum: 14.11.2026 23:19:07 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO


CREATE PROCEDURE [dbo].[Prod_Aufruf_Freizeit_Statistik] 
           
@intFZ_ID		int
		

AS


SELECT @intFZ_ID as FZ_ID,
        
		-- 20 Wochen vor Freizeitbeginn  
		(SELECT COUNT(PersFZ_ID) 

		 FROM	dbo.PersFZ INNER JOIN
				dbo.Freizeiten ON dbo.PersFZ.FZ_ID = dbo.Freizeiten.FZ_ID

		 WHERE		dbo.PersFZ.PersFZ_Status_Person < 300
				AND dbo.PersFZ.PersFZ_Absage = 0
				AND dbo.PersFZ.PersFZ_Stornierung = 0
				AND dbo.PersFZ.PersFZ_Warteliste = 0
				AND dbo.Freizeiten.FZ_ID = @intFZ_ID
				AND (PersFZ_Anmeldedatum < FZ_Beginn - 140)

		 GROUP BY dbo.Freizeiten.FZ_ID) AS W20,

        
		-- 16 Wochen vor Freizeitbeginn                     
		(SELECT COUNT(PersFZ_ID) 

		 FROM	dbo.PersFZ INNER JOIN
				dbo.Freizeiten ON dbo.PersFZ.FZ_ID = dbo.Freizeiten.FZ_ID

		 WHERE		dbo.PersFZ.PersFZ_Status_Person < 300
				AND dbo.PersFZ.PersFZ_Absage = 0
				AND dbo.PersFZ.PersFZ_Stornierung = 0
				AND dbo.PersFZ.PersFZ_Warteliste = 0
				AND dbo.Freizeiten.FZ_ID = @intFZ_ID
				AND (PersFZ_Anmeldedatum < FZ_Beginn - 112)

		 GROUP BY dbo.Freizeiten.FZ_ID) AS W16,


		-- 12 Wochen vor Freizeitbeginn                     
		(SELECT COUNT(PersFZ_ID) 

		 FROM	dbo.PersFZ INNER JOIN
				dbo.Freizeiten ON dbo.PersFZ.FZ_ID = dbo.Freizeiten.FZ_ID

		 WHERE		dbo.PersFZ.PersFZ_Status_Person < 300
				AND dbo.PersFZ.PersFZ_Absage = 0
				AND dbo.PersFZ.PersFZ_Stornierung = 0
				AND dbo.PersFZ.PersFZ_Warteliste = 0
				AND dbo.Freizeiten.FZ_ID = @intFZ_ID
				AND (PersFZ_Anmeldedatum < FZ_Beginn - 84)

		 GROUP BY dbo.Freizeiten.FZ_ID) AS W12,


		-- 11 Wochen vor Freizeitbeginn                     
		(SELECT COUNT(PersFZ_ID) 

		 FROM	dbo.PersFZ INNER JOIN
				dbo.Freizeiten ON dbo.PersFZ.FZ_ID = dbo.Freizeiten.FZ_ID

		 WHERE		dbo.PersFZ.PersFZ_Status_Person < 300
				AND dbo.PersFZ.PersFZ_Absage = 0
				AND dbo.PersFZ.PersFZ_Stornierung = 0
				AND dbo.PersFZ.PersFZ_Warteliste = 0
				AND dbo.Freizeiten.FZ_ID = @intFZ_ID
				AND (PersFZ_Anmeldedatum < FZ_Beginn - 77)

		 GROUP BY dbo.Freizeiten.FZ_ID) AS W11,


		-- 10 Wochen vor Freizeitbeginn                     
		(SELECT COUNT(PersFZ_ID) 

		 FROM	dbo.PersFZ INNER JOIN
				dbo.Freizeiten ON dbo.PersFZ.FZ_ID = dbo.Freizeiten.FZ_ID

		 WHERE		dbo.PersFZ.PersFZ_Status_Person < 300
				AND dbo.PersFZ.PersFZ_Absage = 0
				AND dbo.PersFZ.PersFZ_Stornierung = 0
				AND dbo.PersFZ.PersFZ_Warteliste = 0
				AND dbo.Freizeiten.FZ_ID = @intFZ_ID
				AND (PersFZ_Anmeldedatum < FZ_Beginn - 70)

		 GROUP BY dbo.Freizeiten.FZ_ID) AS W10,


		-- 9 Wochen vor Freizeitbeginn                     
		(SELECT COUNT(PersFZ_ID) 

		 FROM	dbo.PersFZ INNER JOIN
				dbo.Freizeiten ON dbo.PersFZ.FZ_ID = dbo.Freizeiten.FZ_ID

		 WHERE		dbo.PersFZ.PersFZ_Status_Person < 300
				AND dbo.PersFZ.PersFZ_Absage = 0
				AND dbo.PersFZ.PersFZ_Stornierung = 0
				AND dbo.PersFZ.PersFZ_Warteliste = 0
				AND dbo.Freizeiten.FZ_ID = @intFZ_ID
				AND (PersFZ_Anmeldedatum < FZ_Beginn - 63)

		 GROUP BY dbo.Freizeiten.FZ_ID) AS W9,


		-- 8 Wochen vor Freizeitbeginn                     
		(SELECT COUNT(PersFZ_ID) 

		 FROM	dbo.PersFZ INNER JOIN
				dbo.Freizeiten ON dbo.PersFZ.FZ_ID = dbo.Freizeiten.FZ_ID

		 WHERE		dbo.PersFZ.PersFZ_Status_Person < 300
				AND dbo.PersFZ.PersFZ_Absage = 0
				AND dbo.PersFZ.PersFZ_Stornierung = 0
				AND dbo.PersFZ.PersFZ_Warteliste = 0
				AND dbo.Freizeiten.FZ_ID = @intFZ_ID
				AND (PersFZ_Anmeldedatum < FZ_Beginn - 56)

		 GROUP BY dbo.Freizeiten.FZ_ID) AS W8,


		-- 7 Wochen vor Freizeitbeginn                     
		(SELECT COUNT(PersFZ_ID) 

		 FROM	dbo.PersFZ INNER JOIN
				dbo.Freizeiten ON dbo.PersFZ.FZ_ID = dbo.Freizeiten.FZ_ID

		 WHERE		dbo.PersFZ.PersFZ_Status_Person < 300
				AND dbo.PersFZ.PersFZ_Absage = 0
				AND dbo.PersFZ.PersFZ_Stornierung = 0
				AND dbo.PersFZ.PersFZ_Warteliste = 0
				AND dbo.Freizeiten.FZ_ID = @intFZ_ID
				AND (PersFZ_Anmeldedatum < FZ_Beginn - 49)

		 GROUP BY dbo.Freizeiten.FZ_ID) AS W7,


		-- 6 Wochen vor Freizeitbeginn                     
		(SELECT COUNT(PersFZ_ID) 

		 FROM	dbo.PersFZ INNER JOIN
				dbo.Freizeiten ON dbo.PersFZ.FZ_ID = dbo.Freizeiten.FZ_ID

		 WHERE		dbo.PersFZ.PersFZ_Status_Person < 300
				AND dbo.PersFZ.PersFZ_Absage = 0
				AND dbo.PersFZ.PersFZ_Stornierung = 0
				AND dbo.PersFZ.PersFZ_Warteliste = 0
				AND dbo.Freizeiten.FZ_ID = @intFZ_ID
				AND (PersFZ_Anmeldedatum < FZ_Beginn - 42)

		 GROUP BY dbo.Freizeiten.FZ_ID) AS W6,


		-- 5 Wochen vor Freizeitbeginn                     
		(SELECT COUNT(PersFZ_ID) 

		 FROM	dbo.PersFZ INNER JOIN
				dbo.Freizeiten ON dbo.PersFZ.FZ_ID = dbo.Freizeiten.FZ_ID

		 WHERE		dbo.PersFZ.PersFZ_Status_Person < 300
				AND dbo.PersFZ.PersFZ_Absage = 0
				AND dbo.PersFZ.PersFZ_Stornierung = 0
				AND dbo.PersFZ.PersFZ_Warteliste = 0
				AND dbo.Freizeiten.FZ_ID = @intFZ_ID
				AND (PersFZ_Anmeldedatum < FZ_Beginn - 35)

		 GROUP BY dbo.Freizeiten.FZ_ID) AS W5,


		-- 4 Wochen vor Freizeitbeginn                     
		(SELECT COUNT(PersFZ_ID) 

		 FROM	dbo.PersFZ INNER JOIN
				dbo.Freizeiten ON dbo.PersFZ.FZ_ID = dbo.Freizeiten.FZ_ID

		 WHERE		dbo.PersFZ.PersFZ_Status_Person < 300
				AND dbo.PersFZ.PersFZ_Absage = 0
				AND dbo.PersFZ.PersFZ_Stornierung = 0
				AND dbo.PersFZ.PersFZ_Warteliste = 0
				AND dbo.Freizeiten.FZ_ID = @intFZ_ID
				AND (PersFZ_Anmeldedatum < FZ_Beginn - 27)

		 GROUP BY dbo.Freizeiten.FZ_ID) AS W4,


		-- 3 Wochen vor Freizeitbeginn                     
		(SELECT COUNT(PersFZ_ID) 

		 FROM	dbo.PersFZ INNER JOIN
				dbo.Freizeiten ON dbo.PersFZ.FZ_ID = dbo.Freizeiten.FZ_ID

		 WHERE		dbo.PersFZ.PersFZ_Status_Person < 300
				AND dbo.PersFZ.PersFZ_Absage = 0
				AND dbo.PersFZ.PersFZ_Stornierung = 0
				AND dbo.PersFZ.PersFZ_Warteliste = 0
				AND dbo.Freizeiten.FZ_ID = @intFZ_ID
				AND (PersFZ_Anmeldedatum < FZ_Beginn - 21)

		 GROUP BY dbo.Freizeiten.FZ_ID) AS W3,


		-- 2 Wochen vor Freizeitbeginn                     
		(SELECT COUNT(PersFZ_ID) 

		 FROM	dbo.PersFZ INNER JOIN
				dbo.Freizeiten ON dbo.PersFZ.FZ_ID = dbo.Freizeiten.FZ_ID

		 WHERE		dbo.PersFZ.PersFZ_Status_Person < 300
				AND dbo.PersFZ.PersFZ_Absage = 0
				AND dbo.PersFZ.PersFZ_Stornierung = 0
				AND dbo.PersFZ.PersFZ_Warteliste = 0
				AND dbo.Freizeiten.FZ_ID = @intFZ_ID
				AND (PersFZ_Anmeldedatum < FZ_Beginn - 14)

		 GROUP BY dbo.Freizeiten.FZ_ID) AS W2,


		-- 1 Woche vor Freizeitbeginn                     
		(SELECT COUNT(PersFZ_ID) 

		 FROM	dbo.PersFZ INNER JOIN
				dbo.Freizeiten ON dbo.PersFZ.FZ_ID = dbo.Freizeiten.FZ_ID

		 WHERE		dbo.PersFZ.PersFZ_Status_Person < 300
				AND dbo.PersFZ.PersFZ_Absage = 0
				AND dbo.PersFZ.PersFZ_Stornierung = 0
				AND dbo.PersFZ.PersFZ_Warteliste = 0
				AND dbo.Freizeiten.FZ_ID = @intFZ_ID
				AND (PersFZ_Anmeldedatum < FZ_Beginn - 7)

		 GROUP BY dbo.Freizeiten.FZ_ID) AS W1,


		-- Anmeldungen insgesamt bei Freizeitbeginn                     
		(SELECT COUNT(PersFZ_ID) 

		 FROM	dbo.PersFZ INNER JOIN
				dbo.Freizeiten ON dbo.PersFZ.FZ_ID = dbo.Freizeiten.FZ_ID

		 WHERE		dbo.PersFZ.PersFZ_Status_Person < 300
				AND dbo.PersFZ.PersFZ_Absage = 0
				AND dbo.PersFZ.PersFZ_Stornierung = 0
				AND dbo.PersFZ.PersFZ_Warteliste = 0
				AND dbo.Freizeiten.FZ_ID = @intFZ_ID

		 GROUP BY dbo.Freizeiten.FZ_ID) AS W0,


		-- Männliche Anmeldungen insgesamt bei Freizeitbeginn                     
		(SELECT COUNT(PersFZ_ID) 

		 FROM	dbo.PersFZ INNER JOIN
				dbo.Freizeiten ON dbo.PersFZ.FZ_ID = dbo.Freizeiten.FZ_ID INNER JOIN
				dbo.Personen ON dbo.PersFZ.Pers_ID = dbo.Personen.Pers_ID

		 WHERE		dbo.PersFZ.PersFZ_Status_Person < 300
				AND dbo.PersFZ.PersFZ_Absage = 0
				AND dbo.PersFZ.PersFZ_Stornierung = 0
				AND dbo.PersFZ.PersFZ_Warteliste = 0
				AND dbo.Freizeiten.FZ_ID = @intFZ_ID
				AND dbo.Personen.Pers_Geschlecht = 10

		 GROUP BY dbo.Freizeiten.FZ_ID) AS TN_Männer,


		-- Weibliche Anmeldungen insgesamt bei Freizeitbeginn                     
		(SELECT COUNT(PersFZ_ID) 

		 FROM	dbo.PersFZ INNER JOIN
				dbo.Freizeiten ON dbo.PersFZ.FZ_ID = dbo.Freizeiten.FZ_ID INNER JOIN
				dbo.Personen ON dbo.PersFZ.Pers_ID = dbo.Personen.Pers_ID

		 WHERE		dbo.PersFZ.PersFZ_Status_Person < 300
				AND dbo.PersFZ.PersFZ_Absage = 0
				AND dbo.PersFZ.PersFZ_Stornierung = 0
				AND dbo.PersFZ.PersFZ_Warteliste = 0
				AND dbo.Freizeiten.FZ_ID = @intFZ_ID
				AND dbo.Personen.Pers_Geschlecht = 20

		 GROUP BY dbo.Freizeiten.FZ_ID) AS TN_Frauen,


		-- Mitarbeiterzahl berechnen
		(SELECT COUNT(PersFZ_ID) 

		 FROM	dbo.PersFZ INNER JOIN
				dbo.Freizeiten ON dbo.PersFZ.FZ_ID = dbo.Freizeiten.FZ_ID

		 WHERE	dbo.PersFZ.PersFZ_Status_Person >= 300
				AND dbo.PersFZ.PersFZ_Absage = 0
				AND dbo.PersFZ.PersFZ_Stornierung = 0
				AND dbo.PersFZ.PersFZ_Warteliste = 0
				AND dbo.Freizeiten.FZ_ID = @intFZ_ID

		 GROUP BY dbo.Freizeiten.FZ_ID) AS Mitarbeiterzahl,


		-- Mitarbeiterzahl männlich berechnen
		(SELECT COUNT(PersFZ_ID) 

		 FROM	dbo.PersFZ INNER JOIN
				dbo.Freizeiten ON dbo.PersFZ.FZ_ID = dbo.Freizeiten.FZ_ID INNER JOIN
				dbo.Personen ON dbo.PersFZ.Pers_ID = dbo.Personen.Pers_ID

		 WHERE	dbo.PersFZ.PersFZ_Status_Person >= 300
				AND dbo.PersFZ.PersFZ_Absage = 0
				AND dbo.PersFZ.PersFZ_Stornierung = 0
				AND dbo.PersFZ.PersFZ_Warteliste = 0
				AND dbo.Freizeiten.FZ_ID = @intFZ_ID
				AND dbo.Personen.Pers_Geschlecht = 10

		 GROUP BY dbo.Freizeiten.FZ_ID) AS MA_Männer,


		-- Mitarbeiterzahl weiblich berechnen
		(SELECT COUNT(PersFZ_ID) 

		 FROM	dbo.PersFZ INNER JOIN
				dbo.Freizeiten ON dbo.PersFZ.FZ_ID = dbo.Freizeiten.FZ_ID INNER JOIN
				dbo.Personen ON dbo.PersFZ.Pers_ID = dbo.Personen.Pers_ID

		 WHERE	dbo.PersFZ.PersFZ_Status_Person >= 300
				AND dbo.PersFZ.PersFZ_Absage = 0
				AND dbo.PersFZ.PersFZ_Stornierung = 0
				AND dbo.PersFZ.PersFZ_Warteliste = 0
				AND dbo.Freizeiten.FZ_ID = @intFZ_ID
				AND dbo.Personen.Pers_Geschlecht = 20

		 GROUP BY dbo.Freizeiten.FZ_ID) AS MA_Frauen,



		-- Durchschnittliches Teilnehmeralter
		(SELECT AVG(CONVERT(numeric(10,2),Durchschnitt)) as Altersdurchschnitt
		FROM (SELECT	DATEDIFF(YY, dbo.Personen.Pers_Geburtsdatum, dbo.Freizeiten.FZ_Beginn) - CASE WHEN (MONTH(dbo.Personen.Pers_Geburtsdatum) = MONTH(dbo.Freizeiten.FZ_Beginn) AND 
						DAY(dbo.Personen.Pers_Geburtsdatum) > DAY(dbo.Freizeiten.FZ_Beginn) OR MONTH(dbo.Personen.Pers_Geburtsdatum) > MONTH(dbo.Freizeiten.FZ_Beginn)) THEN 1 ELSE 0 END AS Durchschnitt

				FROM	dbo.PersFZ INNER JOIN
				        dbo.Freizeiten ON dbo.PersFZ.FZ_ID = dbo.Freizeiten.FZ_ID INNER JOIN
				        dbo.Personen ON dbo.PersFZ.Pers_ID = dbo.Personen.Pers_ID
				
				WHERE		dbo.PersFZ.PersFZ_Status_Person < 200
						AND dbo.PersFZ.PersFZ_Absage = 0
						AND dbo.PersFZ.PersFZ_Stornierung = 0
						AND dbo.Freizeiten.FZ_ID = @intFZ_ID) AS DurchschnittZ) as Altersdurchschnitt,


		-- Eckdaten der Freizeit
		dbo.Freizeiten.FZ_Ort, dbo.Freizeiten.FZ_Beginn, dbo.Freizeiten.FZ_Ende, dbo.Freizeiten.FZ_Titel

		FROM dbo.Freizeiten
		WHERE dbo.Freizeiten.FZ_ID = @intFZ_ID





RETURN




GO
