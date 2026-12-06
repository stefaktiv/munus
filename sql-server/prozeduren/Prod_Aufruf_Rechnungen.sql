USE [Munus]
GO
/****** Objekt:  StoredProcedure [dbo].[Prod_Aufruf_Rechnungen]    Skriptdatum: 14.11.2026 23:19:07 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO


CREATE PROCEDURE [dbo].[Prod_Aufruf_Rechnungen] 
           
@intVER_ID			int		= 0,
@bSchreibrecht		bit		= 0
		

AS


IF	@intVER_ID = 0
	RETURN



IF	@bSchreibrecht = 0
	
	BEGIN
	
	SELECT		R.Re_ID, Re_Datum, Re_Nummer, Re_abgeschickt, Re_bezahlt, G.VER_ID, VER_Name,
				((Sum(A.Abr_Anzahl_Stunden) * A.Abr_Stundensatz) + (Sum(A.Abr_Anzahl_Minuten) * A.Abr_Stundensatz) / 60) AS Gesamtbetrag
	
	FROM		Zentraldateien.dbo.Rechnungen R
				
				LEFT OUTER JOIN
				Zentraldateien.dbo.Verbände G ON R.VER_ID = G.VER_ID
				
				LEFT OUTER JOIN
				Zentraldateien.dbo.Abrechnungen A ON A.Re_ID = R.Re_ID
	
	WHERE		R.VER_ID = @intVER_ID
	
	GROUP BY	R.Re_ID, Re_Datum, Re_Nummer, Re_abgeschickt, Re_bezahlt, G.VER_ID, VER_Name, Abr_Stundensatz
	
	RETURN
	END
	
	ELSE

	BEGIN
	
	SELECT		R.Re_ID, Re_Datum, Re_Nummer, Re_abgeschickt, Re_bezahlt, G.VER_ID, VER_Name,
				((Sum(A.Abr_Anzahl_Stunden) * A.Abr_Stundensatz) + (Sum(A.Abr_Anzahl_Minuten) * A.Abr_Stundensatz) / 60) AS Gesamtbetrag
	
	FROM		Zentraldateien.dbo.Rechnungen R
				
				LEFT OUTER JOIN
				Zentraldateien.dbo.Verbände G ON R.VER_ID = G.VER_ID
				
				LEFT OUTER JOIN
				Zentraldateien.dbo.Abrechnungen A ON A.Re_ID = R.Re_ID
	
	GROUP BY	R.Re_ID, Re_Datum, Re_Nummer, Re_abgeschickt, Re_bezahlt, G.VER_ID, VER_Name, Abr_Stundensatz
	RETURN
	END



RETURN





GO
