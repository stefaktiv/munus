USE [Munus]
GO
/****** Objekt:  StoredProcedure [dbo].[Prod_Aufruf_Qualifikationen]    Skriptdatum: 14.11.2026 23:19:07 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE PROCEDURE [dbo].[Prod_Aufruf_Qualifikationen] 
           
@intID			int,
@intAufrufart	int	= 1
		


AS  




-- Ruft die aktuellen Qualifikationen aller Personen auf
IF	@intAufrufart = 1

	BEGIN
	
	SELECT		P.Pers_ID, QF_ID, 
				Pers_Vorname, Pers_Nachname, Pers_Geburtsdatum,
				QF_Art, K.Kat_Klartext AS QF_Art_Klartext, QF_beschränkte_Gültigkeit, QF_Stufe, K1.Kat_Klartext AS QF_Stufe_Klartext

	FROM		dbo.Personen P
				
				INNER JOIN
				dbo.Qualifikationen QF	ON P.Pers_ID = QF.Pers_ID

				LEFT OUTER JOIN
				dbo.Verbände G			ON		QF.VER_ID = G.VER_ID

				LEFT OUTER JOIN
				dbo.Katalogwerte K	ON		K.Kat_Schlüssel = 18
										AND	K.Kat_Wert = QF_Art

				LEFT OUTER JOIN
				dbo.Katalogwerte K1	ON		K1.Kat_Schlüssel = 19
										AND	K1.Kat_Wert = QF_Stufe

	RETURN

	END


-- Liste der offenen Sensibilisierungen / Grundlagenschulungen zum Kinderschutz
IF	@intAufrufart = 2

	BEGIN
	
	SELECT		FZ.FZ_ID, PFZ.PersFZ_ID, P.Pers_ID, 
				Pers_Nachname, Pers_Vorname, Pers_Geburtsdatum,
				FZ_Titel, FZ_Titel_Geschlecht, FZ_Beginn,
				PersFZ_Freizeitleiter, 'Grundlagenschulung Kinderschutz für FZ-Leiter fehlt' AS Ausgabetext
			   
	FROM		dbo.Freizeiten AS FZ 
			
				INNER JOIN
				dbo.PersFZ AS PFZ ON FZ.FZ_ID = PFZ.FZ_ID  
			
				INNER JOIN      
				dbo.Personen AS P ON PFZ.Pers_ID = P.Pers_ID 

	WHERE		PersFZ_Warteliste = 0
			AND	PersFZ_Absage = 0 
			AND	PersFZ_Stornierung = 0 
			AND	PersFZ_Status_Person >= 300
			AND	PersFZ_Freizeitleiter = 1
			AND	FZ_Beginn > GETDATE()
			AND	P.Pers_ID NOT IN	(	SELECT		P.Pers_ID
										FROM		dbo.Personen P
													INNER JOIN
													dbo.Qualifikationen QF	ON P.Pers_ID = QF.Pers_ID
										WHERE		QF_Art = 1001
									)
	
	UNION

	SELECT		FZ.FZ_ID, PFZ.PersFZ_ID, P.Pers_ID, 
				Pers_Nachname, Pers_Vorname, Pers_Geburtsdatum,
				FZ_Titel, FZ_Titel_Geschlecht, FZ_Beginn,
				PersFZ_Freizeitleiter, 'Sensibilisierung Kinderschutz (mind. 90 Min.) für Freizeitmitarbeiter fehlt' AS Ausgabetext
			   
	FROM		dbo.Freizeiten AS FZ 
			
				INNER JOIN
				dbo.PersFZ AS PFZ ON FZ.FZ_ID = PFZ.FZ_ID  
			
				INNER JOIN      
				dbo.Personen AS P ON PFZ.Pers_ID = P.Pers_ID 

	WHERE		PersFZ_Warteliste = 0
			AND	PersFZ_Absage = 0 
			AND	PersFZ_Stornierung = 0 
			AND	PersFZ_Status_Person >= 300
			AND	PersFZ_Freizeitleiter = 0
			AND	FZ_Beginn > GETDATE()
			AND	P.Pers_ID NOT IN	(	SELECT		P.Pers_ID
										FROM		dbo.Personen P
													INNER JOIN
													dbo.Qualifikationen QF	ON P.Pers_ID = QF.Pers_ID
										WHERE		QF_Art IN (1000, 1001)
									)

	RETURN

	END




GO
