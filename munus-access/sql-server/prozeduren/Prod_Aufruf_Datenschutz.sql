USE [Munus]
GO
/****** Objekt:  StoredProcedure [dbo].[Prod_Aufruf_Datenschutz]    Skriptdatum: 14.11.2026 23:19:07 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE PROCEDURE [dbo].[Prod_Aufruf_Datenschutz] 
           
@intAufrufart		int				= 1,
@dÄnderungsdatum	nvarchar(50)	= NULL
		

AS  


-- Personen mit letzten Änderungsdatum vor X Jahren
IF	@intAufrufart = 1

	BEGIN
	
	SELECT		P.Pers_ID, Pers_Vorname, Pers_Nachname, Pers_Geburtsdatum, Pers_letzte_Änderung, Pers_Anlagedatum, 
				COUNT(DISTINCT PFZ.PersFZ_ID) AS Anzahl_Freizeitanmeldungen, COUNT(DISTINCT BU_ID) AS Anzahl_Buchungen, 
				COUNT(DISTINCT QF_ID) AS Anzahl_Qualifikationen
	
	FROM		dbo.Personen P

				LEFT OUTER JOIN
				dbo.PersGmd	PG			ON	P.Pers_ID = PG.Pers_ID

				LEFT OUTER JOIN
				dbo.PersFZ PFZ			ON	P.Pers_ID = PFZ.Pers_ID

				LEFT OUTER JOIN
				dbo.Buchungen BU		ON	P.Pers_ID = BU.Pers_ID

				LEFT OUTER JOIN
				dbo.Qualifikationen QF	ON	P.Pers_ID = QF.Pers_ID

		   
	WHERE		(	Pers_letzte_Änderung < @dÄnderungsdatum OR Pers_letzte_Änderung IS NULL)
			AND	PG.PersGmd_ID IS NULL
			AND	P.Pers_ID NOT IN	(	SELECT	Pers_ID	FROM	dbo.PersVER			WHERE Pers_ID IS NOT NULL)
			AND	P.Pers_ID NOT IN	(	SELECT	Pers_ID	FROM	dbo.Buchungen		WHERE Pers_ID IS NOT NULL AND BU_Datum > @dÄnderungsdatum)
			AND	P.Pers_ID NOT IN	(	SELECT	Pers_ID	FROM	dbo.PersFZ			WHERE Pers_ID IS NOT NULL AND PersFZ_Letzte_Änderung > @dÄnderungsdatum)
			AND	P.Pers_ID NOT IN	(	SELECT	Pers_ID	FROM	dbo.Qualifikationen	WHERE Pers_ID IS NOT NULL AND QF_Letzte_Änderung > @dÄnderungsdatum)

	GROUP BY	P.Pers_ID, Pers_Vorname, Pers_Nachname, Pers_Geburtsdatum, Pers_letzte_Änderung, Pers_Anlagedatum

	RETURN

	END




-- Abgelaufene Freizeitanmeldungen mit Inhalten beim Hinweistext
IF	@intAufrufart = 2

	BEGIN
	
	SELECT		F.FZ_ID, PersFZ_ID, P.Pers_ID, FZ_Ort, FZ_Ende, Pers_Vorname, Pers_Nachname, PersFZ_Hinweistext
	
	FROM		dbo.PersFZ PFZ

				INNER JOIN
				dbo.Freizeiten F		ON PFZ.FZ_ID = F.FZ_ID

				INNER JOIN
				dbo.Personen P			ON P.Pers_ID = PFZ.Pers_ID
		   
	WHERE		PersFZ_Hinweistext IS NOT NULL
			AND	PersFZ_Hinweistext <> ''
			AND	FZ_Ende < GETDATE()

	ORDER BY	F.FZ_ID, Pers_Nachname, Pers_Vorname

	RETURN

	END





RETURN



GO
