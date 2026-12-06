USE [Munus]
GO
/****** Objekt:  StoredProcedure [dbo].[Prod_Bericht_Rechnung_Übersicht]    Skriptdatum: 14.11.2026 23:19:07 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO



CREATE PROCEDURE [dbo].[Prod_Bericht_Rechnung_Übersicht] 
           
	@intRe_ID			int,
	@strBetreff			nvarchar(Max) = NULL
		

AS



SELECT		R.Re_ID, Re_Datum, Re_Nummer, Re_abgeschickt, Re_bezahlt, G.VER_ID, VER_Name, @strBetreff AS Betreff, Gesamtbetrag, 
			Geleistete_Stunden, Geleistete_Minuten, Gesamtbetrag_oA, Geleistete_Stunden_oA, Geleistete_Minuten_oA,
			EAP, Geleistete_Stunden_EAP, Geleistete_Minuten_EAP, ÜLP, Geleistete_Stunden_ÜLP, Geleistete_Minuten_ÜLP 

FROM		Zentraldateien.dbo.Rechnungen R
			
			LEFT OUTER JOIN
			Zentraldateien.dbo.Verbände G ON R.VER_ID = G.VER_ID
			
			LEFT OUTER JOIN
		(	SELECT		Re_ID, ((Sum(A.Abr_Anzahl_Stunden) * A.Abr_Stundensatz) + (Sum(A.Abr_Anzahl_Minuten) * A.Abr_Stundensatz) / 60) AS Gesamtbetrag,
						(Sum(Abr_Anzahl_Stunden) + FLOOR(Sum(Abr_Anzahl_Minuten) / 60)) AS Geleistete_Stunden, 
						(Sum(Abr_Anzahl_Minuten) - (FLOOR(Sum(Abr_Anzahl_Minuten) / 60) * 60)) AS Geleistete_Minuten
			FROM		Zentraldateien.dbo.Abrechnungen A
			WHERE		Re_ID = @intRe_ID
			GROUP BY	Re_ID, Abr_Stundensatz	) Ges	ON Ges.Re_ID = R.Re_ID

			LEFT OUTER JOIN
		(	SELECT		Re_ID, ((Sum(A.Abr_Anzahl_Stunden) * A.Abr_Stundensatz) + (Sum(A.Abr_Anzahl_Minuten) * A.Abr_Stundensatz) / 60) AS Gesamtbetrag_oA,
						(Sum(Abr_Anzahl_Stunden) + FLOOR(Sum(Abr_Anzahl_Minuten) / 60)) AS Geleistete_Stunden_oA, 
						(Sum(Abr_Anzahl_Minuten) - (FLOOR(Sum(Abr_Anzahl_Minuten) / 60) * 60)) AS Geleistete_Minuten_oA
			FROM		Zentraldateien.dbo.Abrechnungen A
			WHERE		Re_ID = @intRe_ID
						AND Abr_Ehrenamtspauschale = 0
						AND Abr_Übungsleiterpauschale = 0
			GROUP BY	Re_ID, Abr_Stundensatz	) Ges_oA	ON Ges_oA.Re_ID = R.Re_ID

			LEFT OUTER JOIN
		(	SELECT		Re_ID, ((Sum(A.Abr_Anzahl_Stunden) * A.Abr_Stundensatz) + (Sum(A.Abr_Anzahl_Minuten) * A.Abr_Stundensatz) / 60) AS EAP,
						(Sum(Abr_Anzahl_Stunden) + FLOOR(Sum(Abr_Anzahl_Minuten) / 60)) AS Geleistete_Stunden_EAP, 
						(Sum(Abr_Anzahl_Minuten) - (FLOOR(Sum(Abr_Anzahl_Minuten) / 60) * 60)) AS Geleistete_Minuten_EAP
			FROM		Zentraldateien.dbo.Abrechnungen A
			WHERE		Abr_Ehrenamtspauschale = 1 AND Re_ID = @intRe_ID
			GROUP BY	Re_ID, Abr_Stundensatz	) EA	ON Ges.Re_ID = R.Re_ID

			LEFT OUTER JOIN
		(	SELECT		Re_ID, ((Sum(A.Abr_Anzahl_Stunden) * A.Abr_Stundensatz) + (Sum(A.Abr_Anzahl_Minuten) * A.Abr_Stundensatz) / 60) AS ÜLP,
						(Sum(Abr_Anzahl_Stunden) + FLOOR(Sum(Abr_Anzahl_Minuten) / 60)) AS Geleistete_Stunden_ÜLP, 
						(Sum(Abr_Anzahl_Minuten) - (FLOOR(Sum(Abr_Anzahl_Minuten) / 60) * 60)) AS Geleistete_Minuten_ÜLP
			FROM		Zentraldateien.dbo.Abrechnungen A
			WHERE		Abr_Übungsleiterpauschale = 1 AND Re_ID = @intRe_ID
			GROUP BY	Re_ID, Abr_Stundensatz	) ÜL	ON Ges.Re_ID = R.Re_ID


WHERE		R.Re_ID = @intRe_ID

GROUP BY	R.Re_ID, Re_Datum, Re_Nummer, Re_abgeschickt, Re_bezahlt, G.VER_ID, VER_Name, Gesamtbetrag, 
			Geleistete_Stunden, Geleistete_Minuten, Gesamtbetrag_oA, Geleistete_Stunden_oA, Geleistete_Minuten_oA,
			Geleistete_Stunden_EAP, EAP, Geleistete_Minuten_EAP, ÜLP, Geleistete_Stunden_ÜLP, Geleistete_Minuten_ÜLP 


		

RETURN











GO
