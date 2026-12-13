USE [Munus]
GO
/****** Objekt:  StoredProcedure [dbo].[Prod_Suche_offene_Zahlung]    Skriptdatum: 14.11.2026 23:19:07 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO


CREATE PROCEDURE [dbo].[Prod_Suche_offene_Zahlung] 
           
		@büberfällige_Anzahlungen			bit				= NULL,
		@büberfällige_Restzahlungen			bit				= NULL,
		@bNur_Freizeiten					bit				= NULL,
		@bzukünftige_Freizeiten				bit				= NULL,
		@bTage_seit_Bestätigung				bit				= NULL,
		@intTage_seit_Bestätigung			int				= 0,
		@bTage_bis_FZ_Beginn				bit				= NULL,
		@intTage_bis_FZ_Beginn				int				= 0,
		@intFZ_ID							int				= NULL



AS

SET NOCOUNT ON


DECLARE @büberfällige_Zahlungen		bit	= NULL



IF	@büberfällige_Anzahlungen	= 1 AND @büberfällige_Restzahlungen = 1
	BEGIN
	SET @büberfällige_Zahlungen = 1
	SET	@büberfällige_Anzahlungen = NULL
	SET @büberfällige_Restzahlungen = NULL
	END




SELECT	FZ_ID, FZ_Art, FZ_Ort, FZ_Beginn, FZ_Titel, PersFZ_ID, PersFZ_Status_Person,
		PersFZ_Zahlung_angemahnt, PersFZ_Datum_Mahnung, Pers_ID, Pers_Nachname, Pers_Vorname, 
		Offene_Restzahlung, Offene_Anzahlungen, Offene_Restzahlungen, Tage_bis_Freizeitbeginn,
		Tage_seit_Anmeldung, Tage_seit_Bestätigung, Freizeitbeginn_in_Vergangenheit,
		büberfällige_Zahlungen, büberfällige_Anzahlungen, büberfällige_Restzahlungen

FROM	(	SELECT	F.FZ_ID, FZ_Art, FZ_Ort, FZ_Beginn, FZ_Titel, PFZ.PersFZ_ID, PersFZ_Status_Person, 
					PersFZ_Zahlung_angemahnt, PersFZ_Datum_Mahnung, P.Pers_ID, Pers_Nachname, Pers_Vorname, 

					(ISNULL(TN_Gebühren, 0) + ISNULL(TN_Gebühren_Extra, 0) + ISNULL(Rabatt, 0) - ISNULL(Bezahlter_Betrag, 0)) AS Offene_Restzahlung,

					CASE	WHEN (	((DATEDIFF(dd, PersFZ_Anmeldedatum, { fn NOW() }) > 30) 
								OR	(DATEDIFF(dd, PersFZ_Anmeldedatum, FZ_Beginn) < 30))
								AND PersFZ_Status_Person < 300
								AND	(CASE	WHEN ((FZ_Preis - Rabatt) < FZ_Anzahlung)
											THEN ISNULL(FZ_Preis, 0) - ISNULL(Rabatt, 0) - ISNULL(Bezahlter_Betrag, 0)
											ELSE ISNULL(FZ_Anzahlung, 0) - ISNULL(Bezahlter_Betrag, 0) END) > 0)
							THEN - 1 
							ELSE 0 
							END AS Offene_Anzahlungen, 

	  				CASE	WHEN (DATEDIFF(dd, { fn NOW() }, FZ_Beginn) < 14) AND ((ISNULL(TN_Gebühren, 0) + ISNULL(TN_Gebühren_Extra, 0) + ISNULL(Rabatt, 0) - ISNULL(Bezahlter_Betrag, 0)) > 0) 
							THEN - 1 
							ELSE 0 
							END AS Offene_Restzahlungen,

				DATEDIFF(dd, { fn NOW() }, FZ_Beginn) AS Tage_bis_Freizeitbeginn,
				DATEDIFF(dd, PersFZ_Anmeldedatum, { fn NOW() }) AS Tage_seit_Anmeldung, 
				DATEDIFF(dd, PersFZ_Teilnahmebestätigung_Datum, { fn NOW() }) AS Tage_seit_Bestätigung,
				CASE WHEN (DATEDIFF(dd, FZ_Beginn, { fn NOW() })) > 1 THEN - 1 ELSE 0 END AS Freizeitbeginn_in_Vergangenheit,
				@büberfällige_Zahlungen AS büberfällige_Zahlungen, @büberfällige_Anzahlungen AS büberfällige_Anzahlungen, @büberfällige_Restzahlungen as büberfällige_Restzahlungen


		FROM		dbo.PersFZ PFZ

					INNER JOIN 
					dbo.Personen P ON P.Pers_ID = PFZ.Pers_ID 
			
					INNER JOIN
					dbo.Freizeiten F ON F.FZ_ID = PFZ.FZ_ID
	
					LEFT OUTER JOIN
					(	SELECT		PersFZ_ID, SUM(BU_Betrag) AS Bezahlter_Betrag
						FROM		Buchungen
						WHERE		BUA_ID IN (11, 111)
						GROUP BY	PersFZ_ID) AS BB ON BB.PersFZ_ID = PFZ.PersFZ_ID

					LEFT OUTER JOIN
					(	SELECT		PersFZ_ID, SUM(BU_Betrag) AS TN_Gebühren
						FROM		Buchungen
						WHERE		BUA_ID IN (51, 54)
						GROUP BY	PersFZ_ID) AS TNG ON TNG.PersFZ_ID = PFZ.PersFZ_ID

					LEFT OUTER JOIN
					(	SELECT		PersFZ_ID, SUM(BU_Betrag) AS TN_Gebühren_Extra
						FROM		Buchungen
						WHERE		BUA_ID IN (52, 55)
						GROUP BY	PersFZ_ID) AS TNGE ON TNGE.PersFZ_ID = PFZ.PersFZ_ID

					LEFT OUTER JOIN
					(	SELECT		PersFZ_ID, SUM(BU_Betrag) AS Rabatt
						FROM		Buchungen
						WHERE		BUA_ID > 150
						GROUP BY	PersFZ_ID) AS RA ON RA.PersFZ_ID = PFZ.PersFZ_ID

		WHERE		(	F.FZ_ID = @intFZ_ID OR @intFZ_ID IS NULL)
				AND	PersFZ_Stornierung = 0
				AND	PersFZ_Absage = 0
				AND	PersFZ_Warteliste = 0

			) AS Unterabfrage


WHERE	Offene_Restzahlung > 0

		AND	(Tage_bis_Freizeitbeginn > 0 OR @bzukünftige_Freizeiten IS NULL)

		AND	(Offene_Anzahlungen = -1 OR @büberfällige_Anzahlungen IS NULL)

		AND (Offene_Restzahlungen = -1 OR @büberfällige_Restzahlungen IS NULL)

		AND (Offene_Anzahlungen = -1 OR Offene_Restzahlungen = -1 OR @büberfällige_Zahlungen IS NULL)

		AND (FZ_Art = 1000 OR @bNur_Freizeiten IS NULL)

		AND	(Tage_seit_Bestätigung >= @intTage_seit_Bestätigung OR @bTage_seit_Bestätigung IS NULL)

		AND	(Tage_bis_Freizeitbeginn <= @intTage_bis_FZ_Beginn OR @bTage_bis_FZ_Beginn IS NULL)



RETURN
GO
