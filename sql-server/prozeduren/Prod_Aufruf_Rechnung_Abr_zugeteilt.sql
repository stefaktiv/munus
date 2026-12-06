USE [Munus]
GO
/****** Objekt:  StoredProcedure [dbo].[Prod_Aufruf_Rechnung_Abr_zugeteilt]    Skriptdatum: 14.11.2026 23:19:07 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO


CREATE PROCEDURE [dbo].[Prod_Aufruf_Rechnung_Abr_zugeteilt] 
           
	@intRe_ID		int,
	@intVER_ID		int
		

AS


SELECT		Abr_ID, VER_ID, Abr_Datum, Abr_Anzahl_Stunden, Abr_Anzahl_Minuten, Abr_Ehrenamtspauschale, Abr_Übungsleiterpauschale,
			((Sum(Abr_Anzahl_Stunden) * Abr_Stundensatz) + (Sum(Abr_Anzahl_Minuten) * Abr_Stundensatz) / 60) AS Gesamtbetrag
			   
FROM		[Zentraldateien].[dbo].[Abrechnungen]
		   
WHERE		VER_ID = @intVER_ID
		AND	Abr_Kostenvoranschlag = 0
		AND	Re_ID = @intRe_ID

GROUP BY	Abr_ID, VER_ID, Abr_Datum, Abr_Anzahl_Stunden, Abr_Anzahl_Minuten, Abr_Ehrenamtspauschale, Abr_Übungsleiterpauschale, Abr_Stundensatz


RETURN





GO
