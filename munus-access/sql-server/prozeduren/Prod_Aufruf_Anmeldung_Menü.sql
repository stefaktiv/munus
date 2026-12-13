USE [Munus]
GO
/****** Objekt:  StoredProcedure [dbo].[Prod_Aufruf_Anmeldung_Menü]    Skriptdatum: 14.11.2026 23:19:07 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO









CREATE PROCEDURE [dbo].[Prod_Aufruf_Anmeldung_Menü] 
           
	@intPersFZ_ID		int,
	@intBenutzer_ID		int	= 0,
	@intAufrufart		int	= 1
		


AS  



	
	-- 1. Benutzerberechtigungen
	DECLARE	@bBenutzer_Datenänderung						bit
	DECLARE	@bBenutzer_Datenlöschung						bit
	DECLARE	@bBenutzer_Buchhaltungsdaten_sehen				bit
	DECLARE @bBenutzer_Buchhaltungsdaten_schreiben			bit
	DECLARE @bBenutzer_Log_anzeigen							bit
	DECLARE @bBenutzer_Führungszeugnis_sehen				bit
	DECLARE @bBenutzer_Führungszeugnis_schreiben			bit
	DECLARE @bBenutzer_Führungszeugnis_email				bit
	
	-- 2. Eckdaten zur Freizeit
	DECLARE	@intFZ_ID										int
	DECLARE	@intFZ_Art										int
	DECLARE	@dFZ_Beginn										date
	DECLARE	@bFZ_Gruppen									int
	DECLARE	@intFZ_Bestätigungsart							int
	DECLARE	@bFZ_Führungszeugnis_erforderlich				bit
	DECLARE	@intTage_bis_FZ_Beginn							int
	DECLARE	@intAnzahl_FZO_der_FZ							int
	DECLARE	@intFZ_Mitarbeiterpreis							int

	-- 3. Eckdaten zur Person
	DECLARE @intPers_ID										int
	DECLARE	@intAlter_bei_Freizeitbeginn					int
	DECLARE	@bPerson_hat_aktuelles_FÜZ						bit
	
	-- 4. Die Eckdaten zur Anmeldung
	DECLARE	@intPersFZ_Status_Person						int
	DECLARE	@bPersFZ_Absage									bit
	DECLARE	@bPersFZ_Stornierung							bit
	DECLARE	@bPersFZ_Warteliste								bit
	DECLARE	@bPersFZ_Storno_Absage_WL						bit
	DECLARE	@bPersFZ_Elternbestätigung						bit
	DECLARE	@dPersFZ_Elternbestätigung_angefordert_am		date
	DECLARE	@dPersFZ_Teilnahmebestätigung_Datum				date
	DECLARE	@dPersFZ_Tage_seit_Teilnahmebestätigung			int
	DECLARE	@bPersFZ_Teilnahmebestätigung_Emailrückmeldung	bit

	-- 5. Die Buchhaltungsdaten
	DECLARE	@intOffene_Restzahlung							int
	DECLARE	@intOffene_Anzahlung							int
	DECLARE	@intOffene_Stornozahlung						int

	-- 6. Minimale ID der FZO der Anmeldung
	DECLARE	@intFZO_ID_Min									int

	-- 7. ID des Gruppenleiters
	DECLARE	@intPers_ID_GL									int

	-- 8. FÜZ-Daten
	DECLARE	@intFÜZ_manuell_ausgeloggt						int
	DECLARE	@intTage_seit_letzter_FÜZ_Anforderung			int

	-- *** Jetzt kommen die Ausgabeparameter ***
	DECLARE	@intReiter_Buchhaltung							int
	DECLARE	@intReiter_Gruppe								int
	DECLARE	@intReiter_Optionen								int
	DECLARE	@intReiter_Person								int
	DECLARE	@intReiter_Freizeit								int
	DECLARE	@intReiter_Finanzbestätigungen					int
	DECLARE	@intReiter_Bestätigungen						int
	DECLARE	@intReiter_MA_Bestätigungen						int
	DECLARE	@intButton_löschen								int
	DECLARE	@intButton_Übernehmen							int
	DECLARE	@intButton_Log_Anzeigen							int
	DECLARE	@intButton_Log_Eintragen						int
	DECLARE	@intPersFZ_Freizeitleiter						int
	DECLARE	@intPersFZ_Kassierer							int
	DECLARE	@intPersFZ_Materialwart							int
	DECLARE	@intPersFZ_Küche								int
	DECLARE	@intPersFZ_Elternbestätigung_angefordert_am		int
	DECLARE	@intPersFZ_Elternbestätigung					int
	DECLARE	@intPersFZ_Freizeitbrief_verschickt_Anz			int
	DECLARE	@intPersFZ_Freizeitbrief_verschickt_am_Anz		int
	DECLARE	@intAnmeldebestätigung_S_Mail_PDF_WH			int
	DECLARE	@intButton_Email_bestätigt						int
	
	DECLARE	@intPersFZ_Stornierung_am						int
	DECLARE	@intPersFZ_Stornierung_bestätigt_am				int
	DECLARE	@intButton_Stornoinformationen					int

	DECLARE	@intPersFZ_Absage								int
	DECLARE	@intPersFZ_Absage_Datum							int
	DECLARE	@intPersFZ_Absage_Grund							int

	DECLARE	@intPersFZ_Warteliste							int
	DECLARE	@intPersFZ_Anmeldezeit							int

	DECLARE	@intPersFZ_Optionsfeld_1_Titel					int
	DECLARE	@intPersFZ_Optionsfeld_2_Titel					int
	DECLARE	@intPersFZ_Optionsfeld_3_Titel					int
	DECLARE	@intUnterformular_ausgewählte_Gruppe			int
	DECLARE	@intButton_zum_GL_machen						int
	DECLARE	@intButton_Vorschau								int
	DECLARE	@intButton_Mail_an_GL							int
	DECLARE	@intUnterformular_verfügbare_Gruppen			int
	DECLARE	@intUnterformular_Optionen						int
	DECLARE	@intFZO_aktiv									int
	DECLARE	@intUnterformular_Optionen_Auflistung			int
	DECLARE	@intStornierung_OK								int
	DECLARE	@intStornierung_MK								int
	DECLARE	@intAnzahlung									int
	DECLARE	@intZahlungserinnerung							int
	DECLARE	@intZahlungsaufforderung						int
	DECLARE	@intZahlungseingang								int
	DECLARE	@intStornierung_N								int
	DECLARE	@intElternbestätigung_A							int
	DECLARE	@intElternbestätigung_A_Mail_GL_PDF				int
	DECLARE	@intElternbestätigung_M							int
	DECLARE	@intAnmeldebestätigung_S						int
	DECLARE	@intAnmeldebestätigung_S_Mail_GL_PDF			int
	DECLARE	@intAnmeldebestätigung_S_Mail_BM_PDF			int
	DECLARE	@intAnmeldebestätigung_W						int
	DECLARE	@intAnmeldebestätigung_EE						int
	DECLARE	@intAnmeldebestätigung_EE_Mail_GL_PDF			int
	DECLARE	@intAnmeldebestätigung_EB						int
	DECLARE	@intAnmeldebestätigung_EÜ						int
	DECLARE	@intAnmeldebestätigung_EEÜ						int	
	DECLARE	@intAnmeldebestätigung_EEÜGL					int
	DECLARE	@intSchulungszertifikat							int
	DECLARE	@intFreizeitticket								int
	DECLARE	@intAnmeldung									int
	DECLARE	@intÜbersichtsblatt								int
	DECLARE	@intMA_Elternbestätigung_A						int
	DECLARE	@intMA_Elternbestätigung_M						int
	DECLARE	@intMA_Anmeldebestätigung_S						int
	DECLARE	@intMA_Anmeldebestätigung_S_Mail_BM_PDF			int
	DECLARE	@intMA_Anmeldung								int
	DECLARE	@intMA_Übersichtsblatt							int
	DECLARE	@intMA_Zahlungserinnerung						int
	DECLARE	@intMA_Zahlungsaufforderung						int
	DECLARE	@intMA_Zahlungseingang							int
	DECLARE	@intFreizeitticket_MA							int
	DECLARE	@intPerson_Führungszeugnis						int
	DECLARE	@intPerson_Führungszeugnis_Mail_PDF				int
	DECLARE	@intPerson_Führungszeugnis_manuell_ausloggen	int
	DECLARE	@intFührungszeugnis_Popup						int





-- 1. Erst einmal die Benutzerberechtigungen holen
SELECT	@bBenutzer_Datenänderung				=	Benutzer_Datenänderung,
		@bBenutzer_Datenlöschung				=	Benutzer_Datenlöschung,
		@bBenutzer_Buchhaltungsdaten_sehen		=	Benutzer_Buchhaltungsdaten_sehen,
		@bBenutzer_Buchhaltungsdaten_schreiben	=	Benutzer_Buchhaltungsdaten_schreiben,
		@bBenutzer_Log_anzeigen					=	Benutzer_Log_anzeigen,
		@bBenutzer_Führungszeugnis_sehen		=	Benutzer_Führungszeugnis_sehen,
		@bBenutzer_Führungszeugnis_schreiben	=	Benutzer_Führungszeugnis_schreiben,
		@bBenutzer_Führungszeugnis_email		=	Benutzer_Führungszeugnis_email
FROM	dbo.Benutzer
WHERE	Benutzer_ID = @intBenutzer_ID



-- 2. Die Eckdaten zur Freizeit holen
SELECT  @intFZ_ID							= F.FZ_ID, 
		@intFZ_Art							= FZ_Art,
		@dFZ_Beginn							= FZ_Beginn,
		@bFZ_Gruppen						= FZ_Gruppen,
		@intFZ_Bestätigungsart				= FZ_Bestätigungsart,
		@bFZ_Führungszeugnis_erforderlich	= FZ_Führungszeugnis_erforderlich,
		@intTage_bis_FZ_Beginn				= CASE WHEN (DATEDIFF(dd , { fn NOW() } , FZ_Beginn)) > 0 THEN DATEDIFF(dd , { fn NOW() } , FZ_Beginn) ELSE 0 END,
		@intAnzahl_FZO_der_FZ				= COUNT(FZO_ID),
		@intFZ_Mitarbeiterpreis				= FZ_Mitarbeiterpreis

FROM	dbo.PersFZ PFZ
		
		INNER JOIN
		dbo.Personen P ON P.Pers_ID = PFZ.Pers_ID

		INNER JOIN
		dbo.Freizeiten F ON F.FZ_ID = PFZ.FZ_ID

		LEFT OUTER JOIN
		dbo.Freizeitoptionen FZO	ON FZO.FZ_ID = F.FZ_ID

WHERE	PFZ.PersFZ_ID = @intPersFZ_ID

GROUP BY	PersFZ_ID, F.FZ_ID, FZ_Art, FZ_Beginn, FZ_Gruppen, FZ_Bestätigungsart, FZ_Führungszeugnis_erforderlich, FZ_Mitarbeiterpreis



-- 3. Die Eckdaten zur Person holen
SELECT  @intPers_ID = P.Pers_ID, 
		@intAlter_bei_Freizeitbeginn =	DATEDIFF(YY, Pers_Geburtsdatum, FZ_Beginn) - 
												 CASE WHEN (MONTH(Pers_Geburtsdatum) = MONTH(FZ_Beginn) AND DAY(Pers_Geburtsdatum) > DAY(FZ_Beginn) OR
												 MONTH(Pers_Geburtsdatum) > MONTH(FZ_Beginn)) THEN 1 ELSE 0 END

FROM	dbo.PersFZ PFZ
		
		INNER JOIN
		dbo.Personen P ON P.Pers_ID = PFZ.Pers_ID

		INNER JOIN
		dbo.Freizeiten F ON F.FZ_ID = PFZ.FZ_ID

WHERE	PFZ.PersFZ_ID = @intPersFZ_ID



-- 4. Die Eckdaten zur Anmeldung holen
SELECT  @intPersFZ_Status_Person						=	CASE WHEN PersFZ_Status_Person < 200 THEN 100 ELSE CASE WHEN PersFZ_Status_Person >= 300 THEN 300 ELSE 200 END END,
		@bPersFZ_Absage									=	PersFZ_Absage,
		@bPersFZ_Stornierung							=	PersFZ_Stornierung,
		@bPersFZ_Warteliste								=	PersFZ_Warteliste,
		@bPersFZ_Storno_Absage_WL						=	CASE WHEN PersFZ_Absage = 0 AND PersFZ_Stornierung = 0 AND PersFZ_Warteliste = 0 THEN 0 ELSE 1 END,
		@bPersFZ_Elternbestätigung						=	PersFZ_Elternbestätigung,
		@dPersFZ_Elternbestätigung_angefordert_am		=	PersFZ_Elternbestätigung_angefordert_am,
		@dPersFZ_Teilnahmebestätigung_Datum				=	PersFZ_Teilnahmebestätigung_Datum,
		@dPersFZ_Tage_seit_Teilnahmebestätigung			=	CASE WHEN PersFZ_Teilnahmebestätigung_Datum IS NOT NULL THEN DATEDIFF(dd , PersFZ_Teilnahmebestätigung_Datum, { fn NOW() }) ELSE -1 END,
		@bPersFZ_Teilnahmebestätigung_Emailrückmeldung	=	PersFZ_Teilnahmebestätigung_Emailrückmeldung

FROM	dbo.PersFZ PFZ
		
		INNER JOIN
		dbo.Personen P ON P.Pers_ID = PFZ.Pers_ID

		INNER JOIN
		dbo.Freizeiten F ON F.FZ_ID = PFZ.FZ_ID

WHERE	PFZ.PersFZ_ID = @intPersFZ_ID



-- 5. Die Buchhaltungsdaten holen
SELECT  @intOffene_Restzahlung		= (ISNULL(TN_Gebühren, 0) + ISNULL(TN_Gebühren_Extra, 0) + ISNULL(Rabatt, 0) - ISNULL(Bezahlter_Betrag, 0)), 
		@intOffene_Stornozahlung	= CASE WHEN PersFZ_Stornierung = 1 THEN (ISNULL(Stornogebühren, 0) - ISNULL(Bezahlter_Storno, 0)) ELSE 0 END,
		@intOffene_Anzahlung		= CASE	WHEN ((FZ_Preis - Rabatt) < FZ_Anzahlung)
											THEN ISNULL(FZ_Preis, 0) - ISNULL(Rabatt, 0) - ISNULL(Bezahlter_Betrag, 0)
											ELSE ISNULL(FZ_Anzahlung, 0) - ISNULL(Bezahlter_Betrag, 0) END

FROM	dbo.PersFZ PFZ

		INNER JOIN
		dbo.Freizeiten F ON F.FZ_ID = PFZ.FZ_ID
		
		LEFT OUTER JOIN
		(	SELECT		PersFZ_ID, SUM(BU_Betrag) AS Bezahlter_Betrag
			FROM		dbo.Buchungen
			WHERE		BUA_ID IN (11, 111)
			GROUP BY	PersFZ_ID) AS BB ON BB.PersFZ_ID = PFZ.PersFZ_ID

		LEFT OUTER JOIN
		(	SELECT		PersFZ_ID, SUM(BU_Betrag) AS TN_Gebühren
			FROM		dbo.Buchungen
			WHERE		BUA_ID IN (51, 54)
			GROUP BY	PersFZ_ID) AS TNG ON TNG.PersFZ_ID = PFZ.PersFZ_ID

		LEFT OUTER JOIN
		(	SELECT		PersFZ_ID, SUM(BU_Betrag) AS TN_Gebühren_Extra
			FROM		dbo.Buchungen
			WHERE		BUA_ID IN (52, 55)
			GROUP BY	PersFZ_ID) AS TNGE ON TNGE.PersFZ_ID = PFZ.PersFZ_ID

		LEFT OUTER JOIN
		(	SELECT		PersFZ_ID, SUM(BU_Betrag) AS Rabatt
			FROM		dbo.Buchungen
			WHERE		BUA_ID > 150
			GROUP BY	PersFZ_ID) AS RA ON RA.PersFZ_ID = PFZ.PersFZ_ID

		LEFT OUTER JOIN
		(	SELECT		PersFZ_ID, SUM(BU_Betrag) AS Bezahlter_Storno
			FROM		dbo.Buchungen
			WHERE		BUA_ID IN (13, 113)
			GROUP BY	PersFZ_ID) AS BS ON BS.PersFZ_ID = PFZ.PersFZ_ID

		LEFT OUTER JOIN
		(	SELECT		PersFZ_ID, SUM(BU_Betrag) AS Stornogebühren
			FROM		dbo.Buchungen
			WHERE		BUA_ID = 53
			GROUP BY	PersFZ_ID) AS SG ON SG.PersFZ_ID = PFZ.PersFZ_ID

WHERE	PFZ.PersFZ_ID = @intPersFZ_ID



-- 6. Falls FZO vorhanden sind, minimale ID holen
IF	@intAnzahl_FZO_der_FZ	> 0
	BEGIN

	SELECT	@intFZO_ID_Min	=	ISNULL(MIN(FZO_ID), 0)
	
	FROM	dbo.PersFZ PFZ

			LEFT OUTER JOIN
			dbo.Freizeitoptionen FZO	ON	FZO.FZ_ID = PFZ.FZ_ID

	WHERE	PFZ.PersFZ_ID = @intPersFZ_ID

	END


-- 7. Falls eine Gruppe vorhanden ist, ID des Gruppenleiters holen
IF	@bFZ_Gruppen	= 1
	BEGIN

	SELECT	@intPers_ID_GL	=	ISNULL(MIN(R.Pers_ID), 0)
	
	FROM	dbo.PersFZ PFZ

			LEFT OUTER JOIN
			dbo.PersFZRes PFR	ON	PFR.PersFZ_ID = PFZ.PersFZ_ID

			LEFT OUTER JOIN
			dbo.Ressourcen R	ON	PFR.Res_ID = R.Res_ID

	WHERE	PFZ.PersFZ_ID = @intPersFZ_ID

	END



-- 8. Die FÜZ-Daten holen, wenn erforderlich
IF	@bFZ_Führungszeugnis_erforderlich = 1 AND @intPersFZ_Status_Person >= 300
	
	BEGIN

	SELECT		@bPerson_hat_aktuelles_FÜZ =	CASE WHEN	(	SELECT		COUNT(FÜZ_ID)
																FROM		dbo.Personen P 
																			INNER JOIN 
																			dbo.Führungszeugnisse FÜZ	ON P.Pers_ID = FÜZ.Pers_ID
																WHERE		P.Pers_ID = @intPers_ID
																		AND	DATEDIFF(dd, FÜZ_Ausstellungsdatum, GETDATE()) < 1825 
																		AND	FÜZ_72a_Abs1_SGB_8 = 0
															) > 0 THEN 1 ELSE 0 END

		
	SELECT		@intTage_seit_letzter_FÜZ_Anforderung = DATEDIFF(dd , LogFÜZ_Datum, { fn NOW() })
	FROM		dbo.LogFÜZ
	WHERE		LogFÜZ_ID =	(	SELECT		Max(LogFÜZ_ID)
								FROM		dbo.LogFüz
								WHERE		Pers_ID = @intPers_ID
										AND LogFüz_Art = 5
							)

			
	SELECT		@intFÜZ_manuell_ausgeloggt = COUNT(LogFÜZ_ID)
	FROM		dbo.LogFÜZ
	WHERE		Pers_ID = @intPers_ID
			AND	FZ_ID = @intFZ_ID
			AND LogFüz_Art = 7
	
	END




-- *** Die Bereitstellung der Variablen ist abgeschlossen - jetzt werden die Ausgabewerte bestimmt ***

SELECT	@intAufrufart	=			CASE	WHEN		@intAufrufart > 0 
													AND @bBenutzer_Datenänderung = 0
											THEN	0
											ELSE	@intAufrufart
											END


SELECT	@intReiter_Buchhaltung =	CASE	WHEN	@bBenutzer_Buchhaltungsdaten_sehen = 0 
											THEN 0 
											ELSE	CASE	WHEN @intPersFZ_Status_Person < 300 
											
															THEN	CASE	WHEN	@bPersFZ_Warteliste = 0 
																			THEN 1
																			ELSE	CASE	WHEN @intOffene_Restzahlung <> 0 
																							THEN 1 
																							ELSE 0 
																							END
																			END

															ELSE	CASE	WHEN	@intFZ_Mitarbeiterpreis > 0 
																			THEN 1
																			ELSE	CASE	WHEN @intOffene_Restzahlung <> 0 
																							THEN 1 
																							ELSE 0 
																							END
																			END
															END
											END


SELECT	@intReiter_Gruppe =	CASE	WHEN		@bFZ_Gruppen = 1 
											AND @bPersFZ_Storno_Absage_WL = 0
									THEN 1 ELSE 0 END


SELECT	@intReiter_Optionen =	CASE	WHEN		@intAnzahl_FZO_der_FZ > 0 
												AND @bPersFZ_Storno_Absage_WL = 0
										THEN 1 ELSE 0 END


SELECT	@intReiter_Finanzbestätigungen	=	CASE	WHEN		@bBenutzer_Buchhaltungsdaten_schreiben = 1 
															AND @intPersFZ_Status_Person <> 300 
															AND	@intReiter_Buchhaltung <> 0
													THEN 1 ELSE 0 END


SELECT	@intReiter_Bestätigungen		=	CASE	WHEN		@intPersFZ_Status_Person <> 300 
															AND	@bPersFZ_Stornierung = 0
													THEN 1 ELSE 0 END


SELECT	@intReiter_MA_Bestätigungen	=  CASE	WHEN	@intPersFZ_Status_Person >= 300 THEN 1 ELSE 0 END


SELECT	@intButton_löschen	= CASE	WHEN		@intAufrufart = 1 
											AND	@bBenutzer_Datenlöschung = -1	
									THEN 1 
									ELSE 0 
									END


SELECT	@intButton_Übernehmen	= CASE	WHEN	@intAufrufart = 1 
										THEN	1 
										ELSE	0 
										END


SELECT	@intButton_Log_Anzeigen	= CASE	WHEN	@bBenutzer_Log_anzeigen = 1 THEN 1 ELSE 0 END


SELECT	@intButton_Log_Eintragen	= CASE	WHEN	@bBenutzer_Log_anzeigen = 1 THEN 1 ELSE 0 END


SELECT	@intPersFZ_Freizeitleiter	=  CASE	WHEN	@intPersFZ_Status_Person >= 300 THEN 1 ELSE 0 END


SELECT	@intPersFZ_Kassierer	=  CASE	WHEN	@intPersFZ_Status_Person >= 300 THEN 1 ELSE 0 END


SELECT	@intPersFZ_Materialwart	=  CASE	WHEN	@intPersFZ_Status_Person >= 300 THEN 1 ELSE 0 END


SELECT	@intPersFZ_Küche	=  CASE	WHEN	@intPersFZ_Status_Person >= 300 THEN 1 ELSE 0 END


SELECT	@intPersFZ_Elternbestätigung_angefordert_am	=  CASE	WHEN	@intAlter_bei_Freizeitbeginn < 18 THEN 1 ELSE 0 END


SELECT	@intPersFZ_Elternbestätigung	=  CASE	WHEN	@intAlter_bei_Freizeitbeginn < 18 THEN 1 ELSE 0 END


SELECT	@intPersFZ_Absage	=  CASE	WHEN	@intPersFZ_Status_Person <> 300 THEN 1 ELSE 0 END


SELECT	@intPersFZ_Absage_Datum	=  CASE	WHEN	@intPersFZ_Status_Person <> 300 AND @bPersFZ_Absage = 1 THEN 1 ELSE 0 END


SELECT	@intPersFZ_Warteliste	=  CASE	WHEN	@intPersFZ_Status_Person <> 300 THEN 1 ELSE 0 END


SELECT	@intPersFZ_Freizeitbrief_verschickt_Anz	=  CASE	WHEN	@intPersFZ_Status_Person <> 300 THEN 1 ELSE 0 END


SELECT	@intPersFZ_Freizeitbrief_verschickt_am_Anz	=  CASE	WHEN	@intPersFZ_Status_Person <> 300 THEN 1 ELSE 0 END


SELECT	@intAnmeldebestätigung_S_Mail_PDF_WH	=  CASE	WHEN	@intPersFZ_Status_Person <> 300 THEN 1 ELSE 0 END


SELECT	@intButton_Email_bestätigt	=  CASE	WHEN	@intPersFZ_Status_Person <> 300 AND @bPersFZ_Teilnahmebestätigung_Emailrückmeldung = 1 THEN 1 ELSE 0 END


SELECT	@intPersFZ_Absage_Grund	=  CASE	WHEN	@bPersFZ_Absage = 1 OR @bPersFZ_Stornierung = 1 THEN 1 ELSE 0 END


SELECT	@intPersFZ_Stornierung_am	=  CASE	WHEN	@bPersFZ_Stornierung = 1 THEN 1 ELSE 0 END


SELECT	@intPersFZ_Stornierung_bestätigt_am	=  CASE	WHEN	@bPersFZ_Stornierung = 1 THEN 1 ELSE 0 END


SELECT	@intButton_Stornoinformationen	=  CASE	WHEN	@bPersFZ_Stornierung = 1 THEN 1 ELSE 0 END


SELECT	@intPersFZ_Anmeldezeit	=  CASE	WHEN	@bPersFZ_Warteliste = 1 THEN 1 ELSE 0 END


SELECT  @intPersFZ_Optionsfeld_1_Titel		=	CASE	WHEN	PersFZ_Optionsfeld_1_Titel IS NOT NULL OR PersFZ_Optionsfeld_1_Inhalt IS NOT NULL THEN 1 ELSE 0 END,
		@intPersFZ_Optionsfeld_2_Titel		=	CASE	WHEN	PersFZ_Optionsfeld_2_Titel IS NOT NULL OR PersFZ_Optionsfeld_2_Inhalt IS NOT NULL THEN 1 ELSE 0 END,
		@intPersFZ_Optionsfeld_3_Titel		=	CASE	WHEN	PersFZ_Optionsfeld_3_Titel IS NOT NULL OR PersFZ_Optionsfeld_3_Inhalt IS NOT NULL THEN 1 ELSE 0 END
FROM	dbo.PersFZ PFZ
WHERE	PFZ.PersFZ_ID = @intPersFZ_ID


SELECT	@intButton_zum_GL_machen	=  CASE	WHEN	@bFZ_Gruppen = 1 AND (@intPers_ID <> @intPers_ID_GL) THEN 1 ELSE 0 END


SELECT	@intButton_Mail_an_GL	=  CASE	WHEN	@bFZ_Gruppen = 1 AND @intPers_ID_GL > 0 THEN 1 ELSE 0 END


SELECT	@intFZO_aktiv	=  CASE	WHEN	@intAnzahl_FZO_der_FZ > 0 AND @intFZO_ID_Min > 0 THEN @intFZO_ID_Min ELSE 0 END


SELECT	@intStornierung_OK	=  CASE	WHEN	@intPersFZ_Status_Person <> 300 AND @bBenutzer_Buchhaltungsdaten_schreiben = 1 AND @bPersFZ_Stornierung = 1 THEN 1 ELSE 0 END


SELECT	@intStornierung_MK	=  CASE	WHEN	@intPersFZ_Status_Person <> 300 AND @bBenutzer_Buchhaltungsdaten_schreiben = 1 AND @bPersFZ_Stornierung = 1 AND @intOffene_Stornozahlung <> 0 THEN 1 ELSE 0 END


SELECT	@intAnzahlung	=  CASE	WHEN		@intPersFZ_Status_Person <> 300 
										AND @bBenutzer_Buchhaltungsdaten_schreiben = 1 
										AND @intOffene_Anzahlung > 0
										AND	@intTage_bis_FZ_Beginn > 14
										AND	(@dPersFZ_Tage_seit_Teilnahmebestätigung > 10 OR @dPersFZ_Tage_seit_Teilnahmebestätigung = -1)
								THEN 1 ELSE 0 END


SELECT	@intZahlungserinnerung	=  CASE	WHEN		@intPersFZ_Status_Person <> 300 
												AND @bBenutzer_Buchhaltungsdaten_schreiben = 1 
												AND @intOffene_Restzahlung > 0
												AND	@intTage_bis_FZ_Beginn > 14
												AND	@intTage_bis_FZ_Beginn < 60
										THEN 1 ELSE 0 END


SELECT	@intZahlungsaufforderung	=  CASE	WHEN		@intPersFZ_Status_Person <> 300 
												AND @bBenutzer_Buchhaltungsdaten_schreiben = 1 
												AND @intOffene_Restzahlung > 0
												AND	@intTage_bis_FZ_Beginn < 22
										THEN 1 ELSE 0 END


SELECT	@intZahlungseingang	=  CASE	WHEN		@intPersFZ_Status_Person <> 300 
												AND @bBenutzer_Buchhaltungsdaten_schreiben = 1 
										THEN 1 ELSE 0 END


SELECT	@intStornierung_N	=  CASE	WHEN		@intPersFZ_Status_Person <> 300 
											AND @bBenutzer_Buchhaltungsdaten_schreiben = 1 
											AND @intOffene_Stornozahlung > 0
											AND	@bPersFZ_Stornierung = 1
										THEN 1 ELSE 0 END


SELECT	@intElternbestätigung_A	=  CASE	WHEN		@intPersFZ_Status_Person <> 300 
												AND @bPersFZ_Storno_Absage_WL = 0
												AND @intFZ_Art >= 1000
												AND @intFZ_Art < 2000
												AND @intAlter_bei_Freizeitbeginn < 18
												AND	@bPersFZ_Elternbestätigung = 0 
										THEN 1 ELSE 0 END


SELECT	@intElternbestätigung_A_Mail_GL_PDF	=  CASE	WHEN		@intPersFZ_Status_Person <> 300 
															AND @bPersFZ_Storno_Absage_WL = 0
															AND @intFZ_Art >= 1000
															AND @intFZ_Art < 2000
															AND @intAlter_bei_Freizeitbeginn < 18
															AND	@bPersFZ_Elternbestätigung = 0
															AND @bFZ_Gruppen = 1
															AND	@intPers_ID_GL > 0
													THEN 1 ELSE 0 END


SELECT	@intElternbestätigung_M	=  CASE	WHEN		@intPersFZ_Status_Person <> 300 
												AND @intFZ_Art >= 1000
												AND @intFZ_Art < 2000
												AND @intAlter_bei_Freizeitbeginn < 18
												AND	@bPersFZ_Elternbestätigung = 0 
												AND @dPersFZ_Elternbestätigung_angefordert_am IS NOT NULL
										THEN 1 ELSE 0 END


SELECT	@intAnmeldebestätigung_S	=  CASE	WHEN		@intPersFZ_Status_Person <> 300 
													AND @bPersFZ_Storno_Absage_WL = 0
													AND @intFZ_Art >= 1000												
													AND @intFZ_Art < 2000
										THEN 1 ELSE 0 END


SELECT	@intAnmeldebestätigung_S_Mail_GL_PDF	=  CASE	WHEN		@intPersFZ_Status_Person < 300 
																AND @bPersFZ_Storno_Absage_WL = 0
																AND @intFZ_Art >= 1000
																AND @intFZ_Art < 2000
																AND @bFZ_Gruppen = 1
																AND	@intPers_ID_GL > 0
														THEN 1 ELSE 0 END


SELECT	@intAnmeldebestätigung_S_Mail_BM_PDF	=  CASE	WHEN		@intPersFZ_Status_Person <> 300 
																AND @bPersFZ_Storno_Absage_WL = 0
																AND @intFZ_Art >= 1000
																AND @intFZ_Art < 2000
													THEN 1 ELSE 0 END


SELECT	@intAnmeldebestätigung_W	=  CASE	WHEN		@intPersFZ_Status_Person <> 300 
													AND @bPersFZ_Warteliste = 1
											THEN 1 ELSE 0 END


SELECT	@intAnmeldebestätigung_EE	=  CASE	WHEN		@intPersFZ_Status_Person < 300 
													AND @bPersFZ_Storno_Absage_WL = 0
													AND @intAlter_bei_Freizeitbeginn < 18
													AND	@bPersFZ_Elternbestätigung = 0
													AND @intFZ_Art >= 2000
											THEN 1 ELSE 0 END


SELECT	@intAnmeldebestätigung_EE_Mail_GL_PDF	=  CASE	WHEN		@intPersFZ_Status_Person < 300 
																AND @bPersFZ_Storno_Absage_WL = 0
																AND @intAlter_bei_Freizeitbeginn < 18
																AND	@bPersFZ_Elternbestätigung = 0 
																AND @intFZ_Art >= 2000
																AND @bFZ_Gruppen = 1
																AND	@intPers_ID_GL > 0
														THEN 1 ELSE 0 END


SELECT	@intAnmeldebestätigung_EB	=  CASE	WHEN		@intPersFZ_Status_Person < 300 
													AND @bPersFZ_Storno_Absage_WL = 0
													AND @intFZ_Art >= 2000
													AND @intFZ_Bestätigungsart = 209
											THEN 1 ELSE 0 END


SELECT	@intAnmeldebestätigung_EEÜ	=  CASE	WHEN		@intPersFZ_Status_Person < 300 
													AND @bPersFZ_Storno_Absage_WL = 0
													AND @intAlter_bei_Freizeitbeginn < 18
													AND	@bPersFZ_Elternbestätigung = 0 
													AND @intFZ_Art >= 2000
													AND @intFZ_Bestätigungsart = 203
											THEN 1 ELSE 0 END

SELECT	@intAnmeldebestätigung_EEÜGL	=  CASE	WHEN		@intPersFZ_Status_Person < 300 
														AND @bPersFZ_Storno_Absage_WL = 0
														AND @intAlter_bei_Freizeitbeginn < 18
														AND @bFZ_Gruppen = 1
														AND	@bPersFZ_Elternbestätigung = 0 
														AND @intFZ_Art >= 2000
														AND @intFZ_Bestätigungsart = 203
												THEN 1 ELSE 0 END


SELECT	@intAnmeldebestätigung_EÜ	=  CASE	WHEN		@intPersFZ_Status_Person <> 300 
													AND @bPersFZ_Storno_Absage_WL = 0
													AND @intFZ_Art >= 2000
													AND @intFZ_Bestätigungsart = 203
											THEN 1 ELSE 0 END


SELECT	@intFreizeitticket	=  CASE	WHEN		@intPersFZ_Status_Person < 300 
											AND @bPersFZ_Storno_Absage_WL = 0
									THEN 1 ELSE 0 END


SELECT	@intSchulungszertifikat =	CASE	WHEN		@intPersFZ_Status_Person < 300 
													AND @bPersFZ_Storno_Absage_WL = 0
													AND	@intFZ_Art >= 3000
													AND	@intFZ_Art < 4000
									THEN 1 ELSE 0 END

SELECT	@intAnmeldung	=  CASE	WHEN		@intPersFZ_Status_Person <> 300 
										AND @bPersFZ_Storno_Absage_WL = 0
								THEN 1 ELSE 0 END

SELECT	@intÜbersichtsblatt	=  CASE	WHEN		@intPersFZ_Status_Person <> 300 
											AND @bPersFZ_Storno_Absage_WL = 0
									THEN 1 ELSE 0 END


SELECT	@intMA_Elternbestätigung_A	=  CASE	WHEN		@intPersFZ_Status_Person >= 300 
													AND @bPersFZ_Storno_Absage_WL = 0
													AND @intAlter_bei_Freizeitbeginn < 18
													AND	@bPersFZ_Elternbestätigung = 0 
											THEN 1 ELSE 0 END
		

SELECT	@intMA_Elternbestätigung_M	=  CASE	WHEN		@intPersFZ_Status_Person >= 300 
													AND @bPersFZ_Storno_Absage_WL = 0
													AND @intAlter_bei_Freizeitbeginn < 18
													AND	@bPersFZ_Elternbestätigung = 0
													AND @dPersFZ_Elternbestätigung_angefordert_am IS NOT NULL
											THEN 1 ELSE 0 END
	

SELECT	@intMA_Anmeldebestätigung_S	=  CASE	WHEN		@intPersFZ_Status_Person >= 300 
													AND @bPersFZ_Storno_Absage_WL = 0
											THEN 1 ELSE 0 END		
		

SELECT	@intMA_Anmeldebestätigung_S_Mail_BM_PDF	=  CASE	WHEN		@intPersFZ_Status_Person >= 300 
																AND @bPersFZ_Storno_Absage_WL = 0
														THEN 1 ELSE 0 END	


SELECT	@intMA_Anmeldung	=  CASE	WHEN		@intPersFZ_Status_Person >= 300 
											AND @bPersFZ_Storno_Absage_WL = 0
									THEN 1 ELSE 0 END	
		

SELECT	@intMA_Übersichtsblatt	=  CASE	WHEN		@intPersFZ_Status_Person >= 300 
												AND @bPersFZ_Storno_Absage_WL = 0
										THEN 1 ELSE 0 END		


SELECT	@intMA_Zahlungserinnerung	=  CASE	WHEN		@intPersFZ_Status_Person >= 300 
												AND @bBenutzer_Buchhaltungsdaten_schreiben = 1 
												AND @intOffene_Restzahlung > 0
												AND	@intTage_bis_FZ_Beginn > 14
												AND	@intTage_bis_FZ_Beginn < 60
										THEN 1 ELSE 0 END


SELECT	@intMA_Zahlungsaufforderung	=  CASE	WHEN		@intPersFZ_Status_Person >= 300 
												AND @bBenutzer_Buchhaltungsdaten_schreiben = 1 
												AND @intOffene_Restzahlung > 0
												AND	@intTage_bis_FZ_Beginn < 22
										THEN 1 ELSE 0 END						


SELECT	@intMA_Zahlungseingang	=  CASE	WHEN	(		@intPersFZ_Status_Person >= 300 
													AND @bBenutzer_Buchhaltungsdaten_schreiben = 1 
													AND @intFZ_Mitarbeiterpreis > 0
												)
												OR
												@intOffene_Restzahlung <> 0
												
										THEN 1 ELSE 0 END							
				

SELECT	@intFreizeitticket_MA	=  CASE	WHEN		@intPersFZ_Status_Person >= 300 
												AND @bPersFZ_Storno_Absage_WL = 0
										THEN 1 ELSE 0 END		
				

SELECT	@intPerson_Führungszeugnis	=  CASE	WHEN		@intPersFZ_Status_Person >= 300 
													AND @bPersFZ_Storno_Absage_WL = 0
													AND	@bBenutzer_Führungszeugnis_sehen = 1
													AND @bFZ_Führungszeugnis_erforderlich = 1 
													AND	@intTage_bis_FZ_Beginn > 0
													AND @bPerson_hat_aktuelles_FÜZ = 0
													AND	@intFÜZ_manuell_ausgeloggt = 0
										THEN 1 ELSE 0 END				

			
SELECT	@intPerson_Führungszeugnis_Mail_PDF	=  CASE	WHEN		@intPersFZ_Status_Person >= 300 
															AND @bPersFZ_Storno_Absage_WL = 0
															AND	@bBenutzer_Führungszeugnis_sehen = 1
															AND	@bBenutzer_Führungszeugnis_email = 1
															AND @bFZ_Führungszeugnis_erforderlich = 1 
															AND	@intTage_bis_FZ_Beginn > 0
															AND @bPerson_hat_aktuelles_FÜZ = 0
															AND	@intFÜZ_manuell_ausgeloggt = 0
										THEN 1 ELSE 0 END			


SELECT	@intPerson_Führungszeugnis_manuell_ausloggen	=  CASE	WHEN		@intPersFZ_Status_Person >= 300 
																		AND @bPersFZ_Storno_Absage_WL = 0
																		AND	@bBenutzer_Führungszeugnis_sehen = 1
																		AND	@bBenutzer_Führungszeugnis_schreiben = 1
																		AND @bFZ_Führungszeugnis_erforderlich = 1 
																		AND	@intTage_bis_FZ_Beginn > 0
																		AND @bPerson_hat_aktuelles_FÜZ = 0
																		AND	@intFÜZ_manuell_ausgeloggt = 0
																THEN 1 ELSE 0 END	


SELECT	@intFührungszeugnis_Popup	=  CASE	WHEN		@intPersFZ_Status_Person >= 300 
													AND @bPersFZ_Storno_Absage_WL = 0
													AND	@bBenutzer_Führungszeugnis_sehen = 1
													AND @bFZ_Führungszeugnis_erforderlich = 1 
													AND	@intTage_bis_FZ_Beginn > 0
													AND	@intFÜZ_manuell_ausgeloggt = 0
													AND @bPerson_hat_aktuelles_FÜZ = 0
													AND	(@intTage_seit_letzter_FÜZ_Anforderung > 20 OR @intTage_seit_letzter_FÜZ_Anforderung IS NULL)
											THEN 1 ELSE 0 END	
	



-- *** Jetzt die Ausgabe selbst starten ***										
SELECT	@intAufrufart									AS	Aufrufart,
		@intReiter_Buchhaltung							AS	Reiter_Buchhaltung,
		@intReiter_Gruppe								AS	Reiter_Gruppe,
		@intReiter_Optionen								AS	Reiter_Optionen,
		@intReiter_Finanzbestätigungen					AS	Reiter_Finanzbestätigungen,
		@intReiter_Bestätigungen						AS	Reiter_Bestätigungen,
		@intReiter_MA_Bestätigungen						AS	Reiter_MA_Bestätigungen,
		@intButton_löschen								AS	Button_löschen,
		@intButton_Übernehmen							AS	Button_Übernehmen,
		@intButton_Log_Anzeigen							AS	Button_Log_Anzeigen,
		@intButton_Log_Eintragen						AS	Button_Log_Eintragen,
		@intPersFZ_Freizeitleiter						AS	PersFZ_Freizeitleiter,
		@intPersFZ_Kassierer							AS	PersFZ_Kassierer,
		@intPersFZ_Materialwart							AS	PersFZ_Materialwart,
		@intPersFZ_Küche								AS	PersFZ_Küche,
		@intPersFZ_Elternbestätigung_angefordert_am		AS	PersFZ_Elternbestätigung_angefordert_am,
		@intPersFZ_Elternbestätigung					AS	PersFZ_Elternbestätigung,
		@intPersFZ_Freizeitbrief_verschickt_Anz			AS	PersFZ_Freizeitbrief_verschickt,
		@intPersFZ_Freizeitbrief_verschickt_am_Anz		AS	PersFZ_Freizeitbrief_verschickt_am,
		@intAnmeldebestätigung_S_Mail_PDF_WH			AS	Anmeldebestätigung_S_Mail_PDF_WH,
		@intButton_Email_bestätigt						AS	Button_Email_bestätigt,
		@bPersFZ_Stornierung							AS	PersFZ_Stornierung,
		@intPersFZ_Stornierung_am						AS	PersFZ_Stornierung_am,
		@intPersFZ_Stornierung_bestätigt_am				AS	PersFZ_Stornierung_bestätigt_am,
		@intButton_Stornoinformationen					AS	Button_Stornoinformationen,
		@intPersFZ_Absage								AS	PersFZ_Absage,
		@intPersFZ_Absage_Datum							AS	PersFZ_Absage_Datum,
		@intPersFZ_Absage_Grund							AS	PersFZ_Absage_Grund,
		@intPersFZ_Warteliste							AS	PersFZ_Warteliste,
		@intPersFZ_Anmeldezeit							AS	PersFZ_Anmeldezeit,
		@intPersFZ_Optionsfeld_1_Titel					AS	PersFZ_Optionsfeld_1_Titel,
		@intPersFZ_Optionsfeld_2_Titel					AS	PersFZ_Optionsfeld_2_Titel,
		@intPersFZ_Optionsfeld_3_Titel					AS	PersFZ_Optionsfeld_3_Titel,
		@intButton_zum_GL_machen						AS	Button_zum_GL_machen,
		@intButton_Mail_an_GL							AS	Button_Mail_an_GL,
		@intFZO_aktiv									AS	FZO_aktiv,
		@intStornierung_OK								AS	Stornierung_OK,
		@intStornierung_MK								AS	Stornierung_MK,
		@intAnzahlung									AS	Anzahlung,
		@intZahlungserinnerung							AS	Zahlungserinnerung,
		@intZahlungsaufforderung						AS	Zahlungsaufforderung,
		@intZahlungseingang								AS	Zahlungseingang,
		@intStornierung_N								AS	Stornierung_N,
		@intElternbestätigung_A							AS	Elternbestätigung_A,
		@intElternbestätigung_A_Mail_GL_PDF				AS	Elternbestätigung_A_Mail_GL_PDF,
		@intElternbestätigung_M							AS	Elternbestätigung_M,
		@intAnmeldebestätigung_S						AS	Anmeldebestätigung_S,
		@intAnmeldebestätigung_S_Mail_GL_PDF			AS	Anmeldebestätigung_S_Mail_GL_PDF,
		@intAnmeldebestätigung_S_Mail_BM_PDF			AS	Anmeldebestätigung_S_Mail_BM_PDF,
		@intAnmeldebestätigung_W						AS	Anmeldebestätigung_W,
		@intAnmeldebestätigung_EE						AS	Anmeldebestätigung_EE,
		@intAnmeldebestätigung_EE_Mail_GL_PDF			AS	Anmeldebestätigung_EE_Mail_GL_PDF,
		@intAnmeldebestätigung_EB						AS	Anmeldebestätigung_EB,
		@intAnmeldebestätigung_EÜ						AS	Anmeldebestätigung_EÜ,
		@intAnmeldebestätigung_EEÜ						AS	Anmeldebestätigung_EEÜ,
		@intAnmeldebestätigung_EEÜGL					AS	Anmeldebestätigung_EEÜGL,
		@intSchulungszertifikat							AS	Schulungszertifikat,
		@intFreizeitticket								AS	Freizeitticket,
		@intAnmeldung									AS	Anmeldung,
		@intÜbersichtsblatt								AS	Übersichtsblatt,
		@intMA_Elternbestätigung_A						AS	MA_Elternbestätigung_A,
		@intMA_Elternbestätigung_M						AS	MA_Elternbestätigung_M,
		@intMA_Anmeldebestätigung_S						AS	MA_Anmeldebestätigung_S,
		@intMA_Anmeldebestätigung_S_Mail_BM_PDF			AS	MA_Anmeldebestätigung_S_Mail_BM_PDF,
		@intMA_Anmeldung								AS	MA_Anmeldung,
		@intMA_Übersichtsblatt							AS	MA_Übersichtsblatt,
		@intMA_Zahlungserinnerung						AS	MA_Zahlungserinnerung,
		@intMA_Zahlungsaufforderung						AS	MA_Zahlungsaufforderung,
		@intMA_Zahlungseingang							AS	MA_Zahlungseingang,
		@intFreizeitticket_MA							AS	Freizeitticket_MA,
		@intPerson_Führungszeugnis						AS	Person_Führungszeugnis,
		@intPerson_Führungszeugnis_Mail_PDF				AS	Person_Führungszeugnis_Mail_PDF,
		@intPerson_Führungszeugnis_manuell_ausloggen	AS	Person_Führungszeugnis_manuell_ausloggen,
		@intFührungszeugnis_Popup						AS	Führungszeugnis_Popup








GO
