USE [Munus]
GO
/****** Objekt:  StoredProcedure [dbo].[Prod_Aufruf_Abrechnungsübersicht]    Skriptdatum: 14.11.2026 23:19:07 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO


CREATE PROCEDURE [dbo].[Prod_Aufruf_Abrechnungsübersicht] 
           
	@intVER_ID		int

		

AS


SELECT		VER.VER_ID, VER.VER_Name, NA_Gesamtstunden, NA_Gesamtminuten, NA_Gesamtbetrag,
			EAP_Stunden, EAP_Minuten, EAP_Betrag, ÜLP_Stunden, ÜLP_Minuten, ÜLP_Betrag, 
			Gesamtstunden, Gesamtminuten, Gesamtbetrag

FROM		[Zentraldateien].[dbo].[Verbände] VER
			

			INNER JOIN
			
			(	SELECT		G.VER_ID, 
							(Sum(A.Abr_Anzahl_Stunden) + FLOOR(Sum(A.Abr_Anzahl_Minuten) / 60)) AS Gesamtstunden, 
							(Sum(A.Abr_Anzahl_Minuten) - (FLOOR(Sum(A.Abr_Anzahl_Minuten) / 60) * 60)) AS Gesamtminuten,
							((Sum(A.Abr_Anzahl_Stunden) * A.Abr_Stundensatz) + (Sum(A.Abr_Anzahl_Minuten) * A.Abr_Stundensatz) / 60) AS Gesamtbetrag
			
				FROM		[Zentraldateien].[dbo].[Verbände] G 
			
							INNER JOIN
							[Zentraldateien].[dbo].[Abrechnungen] A ON	A.VER_ID = G.VER_ID
													
				WHERE		A.Abr_Kostenvoranschlag = 0
			
				GROUP BY	G.VER_ID, G.VER_Name, A.Abr_Stundensatz) AS GA ON GA.VER_ID = VER.VER_ID


			LEFT OUTER JOIN
			
			(	SELECT		G.VER_ID, 
							(Sum(A.Abr_Anzahl_Stunden) + FLOOR(Sum(A.Abr_Anzahl_Minuten) / 60)) AS NA_Gesamtstunden, 
							(Sum(A.Abr_Anzahl_Minuten) - (FLOOR(Sum(A.Abr_Anzahl_Minuten) / 60) * 60)) AS NA_Gesamtminuten,
							((Sum(A.Abr_Anzahl_Stunden) * A.Abr_Stundensatz) + (Sum(A.Abr_Anzahl_Minuten) * A.Abr_Stundensatz) / 60) AS NA_Gesamtbetrag
			
				FROM		[Zentraldateien].[dbo].[Verbände] G 
			
							INNER JOIN
							[Zentraldateien].[dbo].[Abrechnungen] A ON	A.VER_ID = G.VER_ID
													
				WHERE		A.Re_ID=0
						AND	A.Abr_Kostenvoranschlag = 0
			
				GROUP BY	G.VER_ID, G.VER_Name, A.Abr_Stundensatz) AS NA ON NA.VER_ID = VER.VER_ID


			LEFT OUTER JOIN

			(	SELECT		G.VER_ID, 
							(Sum(A.Abr_Anzahl_Stunden) + FLOOR(Sum(A.Abr_Anzahl_Minuten) / 60)) AS EAP_Stunden, 
							(Sum(A.Abr_Anzahl_Minuten) - (FLOOR(Sum(A.Abr_Anzahl_Minuten) / 60) * 60)) AS EAP_Minuten,
							((Sum(A.Abr_Anzahl_Stunden) * A.Abr_Stundensatz) + (Sum(A.Abr_Anzahl_Minuten) * A.Abr_Stundensatz) / 60) AS EAP_Betrag
			
				FROM		[Zentraldateien].[dbo].[Verbände] G 
			
							INNER JOIN
							[Zentraldateien].[dbo].[Abrechnungen] A ON	A.VER_ID = G.VER_ID
													
				WHERE		A.Abr_Kostenvoranschlag = 0
						AND	A.Abr_Ehrenamtspauschale = 1
			
				GROUP BY	G.VER_ID, G.VER_Name, A.Abr_Stundensatz) AS GEAP ON GEAP.VER_ID = VER.VER_ID



			LEFT OUTER JOIN

			(	SELECT		G.VER_ID, 
							(Sum(A.Abr_Anzahl_Stunden) + FLOOR(Sum(A.Abr_Anzahl_Minuten) / 60)) AS ÜLP_Stunden, 
							(Sum(A.Abr_Anzahl_Minuten) - (FLOOR(Sum(A.Abr_Anzahl_Minuten) / 60) * 60)) AS ÜLP_Minuten,
							((Sum(A.Abr_Anzahl_Stunden) * A.Abr_Stundensatz) + (Sum(A.Abr_Anzahl_Minuten) * A.Abr_Stundensatz) / 60) AS ÜLP_Betrag
			
				FROM		[Zentraldateien].[dbo].[Verbände] G 
			
							INNER JOIN
							[Zentraldateien].[dbo].[Abrechnungen] A ON	A.VER_ID = G.VER_ID
													
				WHERE		A.Abr_Kostenvoranschlag = 0
						AND	A.Abr_Übungsleiterpauschale = 1
			
				GROUP BY	G.VER_ID, G.VER_Name, A.Abr_Stundensatz) AS GÜLP ON GÜLP.VER_ID = VER.VER_ID




RETURN






GO
