USE [Munus]
GO
/****** Objekt:  StoredProcedure [dbo].[Prod_Aufruf_Aufträge]    Skriptdatum: 14.11.2026 23:19:07 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO


CREATE PROCEDURE [dbo].[Prod_Aufruf_Aufträge] 
           
@intVER_ID			int		= 0,
@bSchreibrecht		bit		= 0
		

AS


IF	@intVER_ID = 0
	RETURN



SELECT		Au.Auf_ID, Auf_Datum, Auf_Titel, Auf_Auftraggeber, Auf_erledigt, G.VER_ID, VER_Name, 
			(Sum(Abr_Anzahl_Stunden) + FLOOR(Sum(Abr_Anzahl_Minuten) / 60)) AS Geleistete_Stunden, 
			(Sum(Abr_Anzahl_Minuten) - (FLOOR(Sum(Abr_Anzahl_Minuten) / 60) * 60)) AS Geleistete_Minuten,
			((Sum(Abr_Anzahl_Stunden) * Abr_Stundensatz) + (Sum(Abr_Anzahl_Minuten) * Abr_Stundensatz) / 60) AS Gesamtbetrag
						
FROM		Zentraldateien.dbo.Aufträge Au
			
			LEFT OUTER JOIN
			Zentraldateien.dbo.Verbände G ON Au.VER_ID = G.VER_ID
			
			LEFT OUTER JOIN
			Zentraldateien.dbo.Abrechnungen A	ON	A.Auf_ID = Au.Auf_ID
												AND	Abr_Kostenvoranschlag = 0

GROUP BY	Au.Auf_ID, Auf_Datum, Auf_Titel, Auf_Auftraggeber, Auf_erledigt, G.VER_ID, VER_Name, Abr_Stundensatz



RETURN





GO
