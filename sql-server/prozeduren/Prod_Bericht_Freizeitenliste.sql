USE [Munus]
GO
/****** Objekt:  StoredProcedure [dbo].[Prod_Bericht_Freizeitenliste]    Skriptdatum: 14.11.2026 23:19:07 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO




CREATE PROCEDURE [dbo].[Prod_Bericht_Freizeitenliste] 


@intBericht						int,
@intFreizeit					bit				= 0,
@intEvent						bit				= 0,
@intSchulung					bit				= 0,
@dDatumVon						date			= NULL,
@dDatumBis						date			= NULL
		

AS


DECLARE	@Freizeit			int
DECLARE	@Event				int
DECLARE	@Schulung			int



IF @intBericht = 90 OR @intBericht = 91

	BEGIN

	IF	@intFreizeit = 1
		SET	@Freizeit = 1000

	IF	@intEvent = 1
		SET	@Event = 2000

	IF	@intSchulung = 1
		SET	@Schulung = 3000

	-- Aktualisiert am 07.10.2019
	SELECT 		F.FZ_ID, FZ_Titel, FZ_Titel_Geschlecht, FZ_Ort, FZ_Land, FZ_Beginn, FZ_Ende, FZ_Art, Kat2.Kat_Klartext AS FZ_Art_Klartext,
				FZ_TN_min, FZ_TN_max, FZ_TN_max_männlich, FZ_TN_max_weiblich, FZ_Alter_min, FZ_Alter_max, FZ_Preis, 
				COUNT(PFZ.PersFZ_ID) as AnzahlTNInsgesamt,
				COUNT(CASE WHEN PFZ.Pers_Geschlecht = 10 then 1 End) as AnzahlTNMänner,
				COUNT(CASE WHEN PFZ.Pers_Geschlecht = 20 then 1 End) as AnzahlTNFrauen

	FROM		dbo.Freizeiten F
				
				LEFT OUTER JOIN	
				dbo.IS_Anmeldungen_Aktuell PFZ		ON	PFZ.FZ_ID = F.FZ_ID 
												AND PersFZ_IST_Mitarbeiter = 0

				LEFT OUTER JOIN 
				Personen P		ON	PFZ.Pers_ID = P.Pers_ID
					
				LEFT OUTER JOIN
				dbo.Katalogwerte Kat2	ON	Kat_Schlüssel = 2
										AND	Kat_Wert = F.FZ_Art
										
	WHERE		(FZ_Beginn > @dDatumVon OR @dDatumVon IS NULL) 
			AND	(FZ_Beginn < @dDatumBis OR @dDatumBis IS NULL) 
			AND	(FZ_Art = @Freizeit OR FZ_Art = @Event OR FZ_Art = @Schulung)
			
	GROUP BY	F.FZ_ID, FZ_Titel, FZ_Titel_Geschlecht, FZ_Ort, FZ_Land, FZ_Beginn, FZ_Ende, FZ_Art, Kat2.Kat_Klartext, FZ_TN_min, 
				FZ_TN_max, FZ_TN_max_männlich, FZ_TN_max_weiblich, FZ_Alter_min, FZ_Alter_max, FZ_Preis

	
	RETURN
	END



IF @intBericht = 95 OR @intBericht = 96

	BEGIN

	SELECT	FZ_ID, VER_ID, FZ_Art, Kat2.Kat_Klartext AS FZ_Art_Klartext, FZ_Ort, FZ_Land, FZ_Abfahrtsort, FZ_Altersgruppe, FZ_Alter_min, FZ_Alter_max,
			FZ_Beginn, FZ_Ende, FZ_Preis, FZ_Anzahlung, FZ_Mitarbeiterpreis, FZ_Frühbucherrabatt, FZ_Frühbucherrabatt_Datum,
			FZ_Frühbucherrabatt_Preis, FZ_Gruppenrabatt, FZ_Gruppenrabatt_Preis, FZ_TN_max, FZ_TN_min, FZ_TN_Geschlecht_egal,
			FZ_TN_max_männlich, FZ_TN_max_weiblich, FZ_Titel, FZ_Titel_Geschlecht, FZ_Leitung, FZ_Beschreibung, FZ_Bestätigungsart,
			FZ_Gruppen, QF_Art, FZ_Status, FZ_Titel_Zusatz, FZ_Anreise, FZ_Leistungen, FZ_Leistungen_extern, FZ_Logo,
			FZ_Anmeldeschluss, FZ_online_URL_extern, FZ_weitere_Veranstalter, FZ_Profil, FZ_Preis_Info, FZ_separates_Konto,
			0 AS AnzahlTNInsgesamt

	FROM	dbo.Freizeiten F

			LEFT OUTER JOIN
			dbo.Katalogwerte Kat2	ON	Kat_Schlüssel = 2
									AND	Kat_Wert = F.FZ_Art

	WHERE		(FZ_Beginn > @dDatumVon OR @dDatumVon IS NULL) 
			AND	(FZ_Beginn < @dDatumBis OR @dDatumBis IS NULL)
			AND	FZ_Profil = 40

	RETURN
	END



RETURN






GO
