USE [Munus]
GO
/****** Objekt:  StoredProcedure [dbo].[Prod_Bericht_Anmeldung_Listen]    Skriptdatum: 14.11.2026 23:19:07 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO




CREATE PROCEDURE [dbo].[Prod_Bericht_Anmeldung_Listen] 
           
@intID					int,
@intBericht				int,
@strBetreff				nvarchar(Max) = NULL,
@strAusgabetext			nvarchar(Max) = NULL,
@intBenutzer_ID			int				= 0
		

AS  



DECLARE	@strBenutzer				nvarchar(250)
DECLARE @strAnrede					nvarchar(50)
DECLARE @strZahlungstext			nvarchar(MAX)
DECLARE @strText1					nvarchar(MAX)
DECLARE @strText2					nvarchar(MAX)
DECLARE @strText3					nvarchar(MAX)
DECLARE @strAlsMitarbeiter			nvarchar(50)
DECLARE @intAnzahl					int
DECLARE @intBetrag					money
DECLARE @intGesamtbetrag			money
DECLARE @intDE_ID					int
DECLARE @intVER_ID					int
DECLARE	@intFZ_ID					int
DECLARE	@strVER_Bezeichnung_mittel	nvarchar(100)
DECLARE	@intAltersberechnung		int
DECLARE	@strKto_IBAN				nvarchar(50)
DECLARE	@strKto_Bank				nvarchar(100)
DECLARE	@strKto_Inhaber				nvarchar(100)



-- Zuerst einmal den Benutzer und seine Funktion bestimmen
SELECT		@strBenutzer =		CHAR(13) + CHAR(10) + CHAR(13) + CHAR(10) + 
								(SELECT Benutzer_Vorname + ' ' + Benutzer_Nachname + CHAR(13) + CHAR(10) + Benutzer_Funktion FROM dbo.Benutzer WHERE Benutzer_ID = @intBenutzer_ID)

-- Dann den Verband zum Benutzer bestimmen
SELECT		@intVER_ID =		(SELECT VER_ID FROM dbo.Benutzer WHERE Benutzer_ID = @intBenutzer_ID)

-- Dann das die Datenbankeinstellungen zum Verband bestimmen
SELECT		@intDE_ID =		(SELECT DE_ID FROM dbo.Datenbankeinstellungen WHERE DE_VER_ID = @intVER_ID)

-- Dann die Bezeichnung des Verbands bestimmen
SELECT		@strVER_Bezeichnung_mittel =	(SELECT DE_VER_Bezeichnung_mittel FROM dbo.Datenbankeinstellungen WHERE DE_VER_ID = @intVER_ID)

-- Die Freizeit-ID anhand der Anmelde-ID bestimmen
SELECT		@intFZ_ID	= (	SELECT FZ_ID FROM dbo.PersFZ WHERE PersFZ_ID = @intID)




-- Logfile der Anmeldung
IF @intBericht = 200

   BEGIN

   SELECT		LogPersFZ_ID, PersFZ_ID, LogPersFZ_Aktion, LogPersFZ_Art, LogPersFZ_Hinweis, LogPersFZ_Datum, LogPersFZ_Zeit, dbo.Benutzer_Name(LogPersFZ_Benutzer) AS LogPersFZ_Benutzer
			   
   FROM			dbo.LogPersFZ

   WHERE		PersFZ_ID = @intID

   ORDER BY		LogPersFZ_ID
   
   RETURN

   END



-- Übersicht der Freizeitanmeldung
IF	@intBericht = 201

	BEGIN

	SELECT		FZ.FZ_ID, PFZ.PersFZ_ID, P.Pers_ID, PA.PersAdr_ID, PG.PersGmd_ID, PT.PersTel_ID, PTH.PersTel_ID AS Handy_ID, PE.PersEmail_ID, Gruppe.Res_ID AS Gruppe_ID, 
				Pers_Nachname, Pers_Vorname, Pers_Geburtsdatum, Pers_Geschlecht,
				(DATEDIFF(YY,  Pers_Geburtsdatum, FZ_Beginn) - CASE WHEN (MONTH(Pers_Geburtsdatum) = MONTH(FZ_Beginn) AND DAY(Pers_Geburtsdatum) > DAY(FZ_Beginn) OR MONTH(Pers_Geburtsdatum) > MONTH(FZ_Beginn)) THEN 1 ELSE 0 END) AS Alter_bei_Freizeitbeginn,
				Adr_Straße, Adr_Nr_von, Adr_Buchstabe, Adr_PLZ, Adr_Ort,
				PT.Tel_Vorwahl, PT.Tel_Rufnummer, PTH.Tel_Vorwahl AS Handy_Vorwahl, PTH.Tel_Rufnummer AS Handy_Rufnummer, Email_Adresse,
				FZ_Ort, FZ_Titel, FZ_Art, FZ_Beginn, FZ_Ende, FZ_Preis, Präposition,
				(CASE WHEN FZ_Führungszeugnis_erforderlich = 0 THEN 1 ELSE (CASE WHEN FÜZ_ID IS NOT NULL THEN 2 ELSE 3 END) END) AS FÜZ_fehlt,
				K3.Kat_Klartext AS PersFZ_Status_Person, PersFZ_Warteliste, PersFZ_Elternbestätigung, PersFZ_Anmeldedatum, 
				TN_Gebühren, TN_Gebühren_Extra, COALESCE(Bezahlter_Betrag, 0) AS Bezahlter_Betrag, (CASE WHEN Rabatt <> 0 then 1 ELSE 0 END) AS PersFZ_Rabattberechtigt, COALESCE(Rabatt, 0) AS Rabatt,
				(COALESCE(TN_Gebühren,0) + COALESCE(TN_Gebühren_Extra, 0) + COALESCE(Rabatt, 0) - COALESCE(Bezahlter_Betrag, 0)) AS Offener_Betrag,
				Gruppe.Res_Titel AS Gruppe_Titel, Gmd_Name, Gmd_Ort, @strBetreff AS Betreff,
				Kto_IBAN, Kto_Bank, Kto_Inhaber
			   
	FROM		dbo.Freizeiten AS FZ
	
				LEFT OUTER JOIN
				dbo.FZ_Präp(@intID) AS FP	ON FZ.FZ_ID = FP.FZ_ID  
			
				INNER JOIN
				dbo.PersFZ AS PFZ ON FZ.FZ_ID = PFZ.FZ_ID  
			
				INNER JOIN      
				dbo.Personen AS P ON PFZ.Pers_ID = P.Pers_ID 
			
				LEFT OUTER JOIN
				dbo.Akt_Adresse(0, NULL) AS PA ON PA.Pers_ID = P.Pers_ID  

				LEFT OUTER JOIN
				dbo.Akt_Emailadresse(0, NULL, NULL, NULL) AS PE ON PE.Pers_ID = P.Pers_ID 

				LEFT OUTER JOIN
				dbo.Akt_Gemeinde(0) AS PG ON PG.Pers_ID = P.Pers_ID  

				LEFT OUTER JOIN
				dbo.Akt_Konto_Anmeldung(@intDE_ID, @intFZ_ID, @intID) AS PK ON PK.PersFZ_ID = PFZ.PersFZ_ID

				LEFT OUTER JOIN
				dbo.Akt_Rufnummer(0, NULL, 0) AS PT ON PT.Pers_ID = P.Pers_ID 

				LEFT OUTER JOIN
				dbo.Akt_Rufnummer(0, -1, 0) AS PTH ON PTH.Pers_ID = P.Pers_ID 
		
				LEFT OUTER JOIN
				(	SELECT	PersFZ_ID, RS1.Res_ID, Res_Titel
					FROM	dbo.PersFZRes PFR1
							INNER JOIN
							dbo.Ressourcen RS1 ON PFR1.Res_ID = RS1.Res_ID AND RS1.Res_Kategorie = 100
					WHERE	PersFZRes_inaktuell = 0) AS Gruppe ON Gruppe.PersFZ_ID = PFZ.PersFZ_ID

				LEFT OUTER JOIN
				(	SELECT		PersFZ_ID, SUM(BU_Betrag) AS Bezahlter_Betrag
					FROM		dbo.Buchungen
					WHERE		BUA_ID IN (11, 13, 111, 113)
					GROUP BY	PersFZ_ID) AS BB ON BB.PersFZ_ID = PFZ.PersFZ_ID

				LEFT OUTER JOIN
				(	SELECT		PersFZ_ID, SUM(BU_Betrag) AS TN_Gebühren
					FROM		dbo.Buchungen
					WHERE		BUA_ID IN (51, 53, 54)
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
				(SELECT FÜZ_ID, Pers_ID FROM dbo.Führungszeugnisse WHERE		FÜZ_72a_Abs1_SGB_8 = 0
														AND DATEDIFF(dd, FÜZ_Ausstellungsdatum, GETDATE()) < 1825) AS FÜZ ON P.Pers_ID = FÜZ.Pers_ID

				LEFT OUTER JOIN
				dbo.Katalogwerte K3	ON	K3.Kat_Schlüssel = 3
										AND	K3.Kat_Wert = PFZ.PersFZ_Status_Person


	WHERE		PFZ.PersFZ_ID = @intID
	
	RETURN

	END



-- Formbrief - Standard
IF	@intBericht = 202

	BEGIN

	SELECT		@strAnrede = [dbo].[Anrede](@intID, 1)

	SELECT		@intID AS PersFZ_ID, P.Pers_ID, Pers_Vorname, Pers_Nachname,
				PA.Adr_ID, Adr_Straße, Adr_Nr_von, Adr_Buchstabe, Adr_Zusatz, Adr_PLZ, Adr_Ort, Adr_Land,
				@strAnrede AS Anrede, @strBetreff AS Betreff, @strAusgabetext + @strBenutzer AS Ausgabetext,
				NULL AS Kto_IBAN, NULL AS Kto_Bank, NULL AS Kto_Inhaber

	FROM		dbo.Personen P

				LEFT OUTER JOIN
				dbo.Akt_Adresse(0, NULL) AS PA ON PA.Pers_ID = P.Pers_ID

	WHERE		P.Pers_ID = @intID

	RETURN

	END



-- Formbrief - Freizeitanmeldung
IF	@intBericht = 203

	BEGIN

	-- Text zusammenstellen
	SELECT		@strAnrede = [dbo].[Anrede](@intID, 2)
	
	SELECT		@strZahlungstext = 	[dbo].[Zahlungstext](@intID)
	
	SELECT		@strBetreff =		(	SELECT	'Anmeldebestätigung ' + dbo.Präp_Freizeit(F.FZ_ID) + ' ' + F.FZ_Titel +  ' in ' + FZ_Ort + ' (Nr. ' + CONVERT(nvarchar, @intID) + ')'
										FROM	dbo.Freizeiten F INNER JOIN dbo.PersFZ PFZ ON F.FZ_ID = PFZ.FZ_ID WHERE PersFZ_ID = @intID)
	

	SELECT		@strAusgabetext =	(	SELECT	'wir haben ' + (CASE WHEN ISDATE(PersFZ_Anmeldedatum) = 1 THEN 'am ' + CONVERT(nvarchar, PersFZ_Anmeldedatum, 104) ELSE '' END) +
												' Deine Anmeldung ' + dbo.Präp_Freizeit(F.FZ_ID) + ' ' + F.FZ_Titel + ' (Freizeit Nr. ' + CONVERT(nvarchar, F.FZ_ID) + 
												') vom ' + CONVERT(nvarchar, FZ_Beginn, 104) + ' bis ' + CONVERT(nvarchar, FZ_Ende, 104) + ' in ' + FZ_Ort + ' erhalten. ' +
												'Schön, dass Du mit dabei bist! Die Anmeldung ist mit dieser Bestätigung gültig. '
										FROM	dbo.Freizeiten F
												INNER JOIN 
												dbo.PersFZ PFZ ON F.FZ_ID = PFZ.FZ_ID
										WHERE	PersFZ_ID = @intID) + @strZahlungstext +  CHAR(13) + CHAR(10) + CHAR(13) + CHAR(10) + 'Liebe Grüße' + @strBenutzer

	
	-- Ausgabe der zusammengestellten Werte
	SELECT		PFZ.PersFZ_ID, P.Pers_ID, Pers_Vorname, Pers_Nachname,
				PA.Adr_ID, Adr_Straße, Adr_Nr_von, Adr_Buchstabe, Adr_Zusatz, Adr_PLZ, Adr_Ort, Adr_Land,
				@strAnrede AS Anrede, @strBetreff AS Betreff, @strAusgabetext AS Ausgabetext,
				Kto_IBAN, Kto_Bank, Kto_Inhaber

	FROM		dbo.PersFZ PFZ

				INNER JOIN
				dbo.Personen P ON P.Pers_ID = PFZ.Pers_ID

				INNER JOIN
				dbo.Freizeiten F ON F.FZ_ID = PFZ.FZ_ID				
	
				LEFT OUTER JOIN
				dbo.Akt_Adresse(0, NULL) AS PA ON PA.Pers_ID = P.Pers_ID  

				LEFT OUTER JOIN
				dbo.Akt_Konto_Anmeldung(@intDE_ID, @intFZ_ID, @intID) AS PK ON PK.PersFZ_ID = PFZ.PersFZ_ID

	WHERE		PFZ.PersFZ_ID = @intID

	RETURN

	END



-- Schriftliche Anmeldung zu einem Event
IF	@intBericht = 204

	BEGIN

	-- Mitarbeiteranmeldungen
	SELECT		@strAlsMitarbeiter =	(SELECT CASE WHEN PersFZ_Status_Person >= 300 THEN 'als Mitarbeiter ' ELSE '' END FROM dbo.PersFZ WHERE PersFZ_ID=@intID)

	-- Überschrift der verbindlichen Freizeitanmeldung je nach Art der Maßnahme bestimmen
	SELECT		@strBetreff	=	(	SELECT CASE (SELECT FZ_Art FROM dbo.Freizeiten F INNER JOIN dbo.PersFZ PF ON F.FZ_ID = PF.FZ_ID WHERE PersFZ_ID=@intID)
									WHEN 1000	THEN 'Verbindliche Anmeldung (Nr. ' + CONVERT(nvarchar, @intID) + ')'
									WHEN 2000	THEN 'Elternerklärung (Nr. ' + CONVERT(nvarchar, @intID) + ')'
									WHEN 3000	THEN 'Elternerklärung (Nr. ' + CONVERT(nvarchar, @intID) + ')'
									ELSE 'Verbindliche Anmeldung (Nr. ' + CONVERT(nvarchar, @intID) + ')' END)

	-- Zusatztext für ergänzenden Text zur Überschrift
	SELECT		@strText3	=	(	SELECT CASE (SELECT FZ_Art FROM dbo.Freizeiten F INNER JOIN dbo.PersFZ PF ON F.FZ_ID = PF.FZ_ID WHERE PersFZ_ID=@intID)
									WHEN 1000	THEN 'Bitte innerhalb von 7 Tagen an den ' + @strVER_Bezeichnung_mittel + ' zurücksenden'
									WHEN 2000	THEN 'Bitte zur Maßnahme mitbringen, braucht nicht vorher eingeschickt werden.'
									WHEN 3000	THEN 'Bitte zur Maßnahme mitbringen, braucht nicht vorher eingeschickt werden.'
									ELSE 'Bitte mitbringen' END)
    

	-- Je nach Alter des Teilnehmers und dessen Geschlecht den ersten Satz wählen
	SELECT	@intAltersberechnung	=	(	
											SELECT (DATEDIFF(YY,  Pers_Geburtsdatum, FZ_Beginn) - CASE WHEN (MONTH(Pers_Geburtsdatum) = MONTH(FZ_Beginn) AND DAY(Pers_Geburtsdatum) > DAY(FZ_Beginn) OR MONTH(Pers_Geburtsdatum) > MONTH(FZ_Beginn)) THEN 1 ELSE 0 END) AS Alter_bei_Freizeitbeginn
											FROM dbo.Personen P INNER JOIN dbo.PersFZ PF ON P.Pers_ID = PF.Pers_ID INNER JOIN dbo.Freizeiten F ON F.FZ_ID = PF.FZ_ID WHERE PersFZ_ID=@intID
										)

	IF	@intAltersberechnung < 18
		
		BEGIN
		SELECT		@strText1	=	(	SELECT CASE (SELECT Pers_Geschlecht FROM dbo.Personen P INNER JOIN dbo.PersFZ PF ON P.Pers_ID = PF.Pers_ID WHERE PersFZ_ID=@intID)
										WHEN 10	THEN 'Hiermit melde ich meinen Sohn'
										WHEN 20	THEN 'Hiermit melde ich meine Tochter'
										ELSE 'Hiermit melde ich meinen Sohn / meine Tochter' END)
		END
		ELSE
		BEGIN
		SELECT		@strText1	=	'Hiermit melde ich mich'
		END

	
	-- Jetzt noch den Text mit den Angaben zur Maßnahme zusammenstellen
	SELECT			@strText2	=	 @strAlsMitarbeiter + (	SELECT	(dbo.Präp_Freizeit(F.FZ_ID)) + ' ' + FZ_Titel + ' (Freizeit Nr. ' + CONVERT(nvarchar, F.FZ_ID) + ') vom '
																	+ CONVERT(nvarchar, FZ_Beginn, 104) + ' bis ' + CONVERT(nvarchar, FZ_Ende, 104) + ' in ' + FZ_Ort + ' an.'
															FROM	dbo.Freizeiten F INNER JOIN dbo.PersFZ PF ON F.FZ_ID = PF.FZ_ID WHERE PersFZ_ID=@intID)

	
	-- Jetzt den Recordset selbst laden
	SELECT		PFZ.PersFZ_ID, P.Pers_ID, PA.PersAdr_ID, PT.PersTel_ID, PTH.PersTel_ID AS Handy_ID, PE.PersEmail_ID, 
				Pers_Nachname, Pers_Vorname, Pers_Geburtsdatum, Pers_Geschlecht, FZ_Schwimmbadbesuch,
				Adr_Straße, Adr_Nr_von, Adr_Buchstabe, Adr_PLZ, Adr_Ort, 
				PT.Tel_Vorwahl, PT.Tel_Rufnummer, PTH.Tel_Vorwahl AS Handy_Vorwahl, PTH.Tel_Rufnummer AS Handy_Rufnummer, Email_Adresse,
				@strBetreff AS Betreff, @strText1 AS Text1, @strText2 AS Text2, @strText3 AS Text3,
				Kto_IBAN, Kto_Bank, Kto_Inhaber
			   
	FROM		dbo.PersFZ PFZ
				
				INNER JOIN
				dbo.Freizeiten F	ON PFZ.FZ_ID = F.FZ_ID

				INNER JOIN
				dbo.Personen P	ON PFZ.Pers_ID = P.Pers_ID
			
				LEFT OUTER JOIN
				dbo.Akt_Adresse(0, NULL) AS PA ON PA.Pers_ID = P.Pers_ID  

				LEFT OUTER JOIN
				dbo.Akt_Emailadresse(0, NULL, NULL, NULL) AS PE ON PE.Pers_ID = P.Pers_ID 

				LEFT OUTER JOIN
				dbo.Akt_Konto_Anmeldung(@intDE_ID, @intFZ_ID, @intID) AS PK ON PK.PersFZ_ID = PFZ.PersFZ_ID

				LEFT OUTER JOIN
				dbo.Akt_Rufnummer(0, NULL, 0) AS PT ON PT.Pers_ID = P.Pers_ID

				LEFT OUTER JOIN
				dbo.Akt_Rufnummer(0, -1, 0) AS PTH ON PTH.Pers_ID = P.Pers_ID

	WHERE		PFZ.PersFZ_ID = @intID 
	
	RETURN

	END




-- Elternbestätigung anfordern
IF	@intBericht = 205

	BEGIN

	-- Mitarbeiteranmeldungen
	SELECT		@strAlsMitarbeiter =	(SELECT CASE WHEN PersFZ_Status_Person >= 300 THEN 'als Mitarbeiter ' ELSE '' END FROM dbo.PersFZ WHERE PersFZ_ID=@intID)

	-- Text zusammenstellen
	SELECT		@strAnrede = [dbo].[Anrede](@intID, 2)
	
	SELECT		@strBetreff =		(	SELECT	'Freizeitanmeldung Nr. ' + CONVERT(nvarchar, PersFZ_ID) + ' ' + @strAlsMitarbeiter + '- fehlende Elternbestätigung'
										FROM	dbo.Freizeiten F INNER JOIN dbo.PersFZ PFZ ON F.FZ_ID = PFZ.FZ_ID INNER JOIN dbo.Personen P ON P.Pers_ID = PFZ.Pers_ID WHERE PersFZ_ID = @intID)	

	SELECT		@strAusgabetext =	(	SELECT	'wir haben ' + (CASE WHEN ISDATE(PersFZ_Anmeldedatum) = 1 THEN 'am ' + CONVERT(nvarchar, PersFZ_Anmeldedatum, 104) + ' ' ELSE '' END) +
												'Deine Anmeldung ' + @strAlsMitarbeiter + dbo.Präp_Freizeit(F.FZ_ID) + ' ' + F.FZ_Titel + ' (Freizeit Nr. ' + CONVERT(nvarchar, F.FZ_ID) +  ') vom ' + CONVERT(nvarchar, FZ_Beginn, 104) + 
												' bis ' + CONVERT(nvarchar, FZ_Ende, 104) + ' in ' + FZ_Ort + ' erhalten.' + 
												' Schön, dass Du mit dabei bist!' + CHAR(13) + CHAR(10) + CHAR(13) + CHAR(10) + 'Da Du bis zum Beginn der Freizeit noch minderjährig bist, brauchen wir dringend ' + 
												'eine Bestätigung Deiner Eltern oder Erziehungsberechtigten, dass Du ' + @strAlsMitarbeiter + 'mit auf die Freizeit fahren darfst. ' +
												'Ohne diese Bestätigung ist Deine Anmeldung noch nicht abgeschlossen.' + CHAR(13) + CHAR(10) + CHAR(13) + CHAR(10) +
												'Bitte lass Deine Eltern oder Erziehungsberechtigten die beigefügte Bestätigung unterschreiben und schicke sie dann so schnell wie möglich an uns zurück. ' + 
												'Es reicht natürlich auch, wenn Ihr die unterschriebene Bestätigung einfach an unser Büro faxt oder eingescannt per E-Mail schickt.' + 
												CHAR(13) + CHAR(10) + CHAR(13) + CHAR(10) + 'Liebe Grüße' +  @strBenutzer
	
										FROM	dbo.PersFZ PFZ
												INNER JOIN 
												dbo.Freizeiten F ON F.FZ_ID = PFZ.FZ_ID
												INNER JOIN
												dbo.Personen P ON P.Pers_ID = PFZ.Pers_ID

										WHERE	PersFZ_ID = @intID) 
												


	-- Ausgabe der zusammengestellten Werte
	SELECT		PFZ.PersFZ_ID, P.Pers_ID, Pers_Vorname, Pers_Nachname,
				PA.Adr_ID, Adr_Straße, Adr_Nr_von, Adr_Buchstabe, Adr_Zusatz, Adr_PLZ, Adr_Ort, Adr_Land,
				@strAnrede AS Anrede, @strBetreff AS Betreff, @strAusgabetext AS Ausgabetext,
				Kto_IBAN, Kto_Bank, Kto_Inhaber

	FROM		dbo.PersFZ PFZ

				INNER JOIN
				dbo.Personen P ON P.Pers_ID = PFZ.Pers_ID

				INNER JOIN
				dbo.Freizeiten F ON F.FZ_ID = PFZ.FZ_ID				
	
				LEFT OUTER JOIN
				dbo.Akt_Adresse(0, NULL) AS PA ON PA.Pers_ID = P.Pers_ID  

				LEFT OUTER JOIN
				dbo.Akt_Konto_Anmeldung(@intDE_ID, @intFZ_ID, @intID) AS PK ON PK.PersFZ_ID = PFZ.PersFZ_ID

	WHERE		PFZ.PersFZ_ID = @intID

	RETURN

	END


-- Elternbestätigung anmahnen
IF	@intBericht = 206

	BEGIN

	-- Mitarbeiteranmeldungen
	SELECT		@strAlsMitarbeiter =	(SELECT CASE WHEN PersFZ_Status_Person >= 300 THEN 'als Mitarbeiter ' ELSE '' END FROM dbo.PersFZ WHERE PersFZ_ID=@intID)

	-- Text zusammenstellen
	SELECT		@strAnrede = [dbo].[Anrede](@intID, 2)
	
	SELECT		@strBetreff =		(	SELECT	'Freizeitanmeldung Nr. ' + CONVERT(nvarchar, PersFZ_ID) + ' ' + @strAlsMitarbeiter + '- fehlende Elternbestätigung'
										FROM	dbo.Freizeiten F INNER JOIN dbo.PersFZ PFZ ON F.FZ_ID = PFZ.FZ_ID INNER JOIN dbo.Personen P ON P.Pers_ID = PFZ.Pers_ID WHERE PersFZ_ID = @intID)	

	SELECT		@strAusgabetext =	(	SELECT	'Deine Anmeldung ' + @strAlsMitarbeiter + 'zur Freizeit Nr. ' + CONVERT(nvarchar, F.FZ_ID) + ' vom ' + CONVERT(nvarchar, FZ_Beginn, 104) + 
												' bis ' + CONVERT(nvarchar, FZ_Ende, 104) + ' in ' + FZ_Ort + ' liegt nun schon einige Zeit zurück.' + 
												CHAR(13) + CHAR(10) + CHAR(13) + CHAR(10) + 'Da Du bis zum Beginn der Freizeit noch minderjährig bist, brauchen wir dringend ' + 
												'eine Bestätigung Deiner Eltern oder Erziehungsberechtigten, dass Du ' + @strAlsMitarbeiter + 'mit auf die Freizeit fahren darfst. ' +
												CHAR(13) + CHAR(10) + CHAR(13) + CHAR(10) + (CASE WHEN PersFZ_Elternbestätigung_angefordert_am IS NULL THEN '' ELSE 'Das Anmeldeformular haben wir Dir schon einmal am ' +
												CONVERT(nvarchar, PersFZ_Elternbestätigung_angefordert_am, 104) + ' zugeschickt. Zur Sicherheit fügen wir es Dir noch einmal als Anlage dieses Schreibens zu. ' END) +
												(SELECT CASE WHEN PersFZ_Status_Person >= 300 THEN 'Ohne die unterschriebene Bestätigung kannst Du leider nicht als Mitarbeiter mit zur Freizeit kommen! '
												ELSE 'Ohne die unterschriebene Bestätigung ist Deine Anmeldung leider noch nicht abgeschlossen und wir behalten uns vor, den ' +
												'Platz auf der Freizeit anderweitig zu vergeben.' END) + CHAR(13) + CHAR(10) + CHAR(13) + CHAR(10) + 
												'Darum ist es ganz wichtig, dass Deine Eltern oder Erziehungsberechtigten die beigefügte Bestätigung unterschreiben und sie dann so schnell wie ' +
												'möglich an uns zurückschicken. Es reicht natürlich auch, wenn Ihr die unterschriebene Bestätigung einfach an unser Büro faxt oder eingescannt per E-Mail schickt.' + 
												CHAR(13) + CHAR(10) + CHAR(13) + CHAR(10) + 'Liebe Grüße' +  @strBenutzer
	
										FROM	dbo.PersFZ PFZ
												INNER JOIN 
												dbo.Freizeiten F ON F.FZ_ID = PFZ.FZ_ID
												INNER JOIN
												dbo.Personen P ON P.Pers_ID = PFZ.Pers_ID

										WHERE	PersFZ_ID = @intID) 
												


	-- Ausgabe der zusammengestellten Werte
	SELECT		PFZ.PersFZ_ID, P.Pers_ID, Pers_Vorname, Pers_Nachname,
				PA.Adr_ID, Adr_Straße, Adr_Nr_von, Adr_Buchstabe, Adr_Zusatz, Adr_PLZ, Adr_Ort, Adr_Land,
				@strAnrede AS Anrede, @strBetreff AS Betreff, @strAusgabetext AS Ausgabetext,
				Kto_IBAN, Kto_Bank, Kto_Inhaber

	FROM		dbo.PersFZ PFZ

				INNER JOIN
				dbo.Personen P ON P.Pers_ID = PFZ.Pers_ID

				INNER JOIN
				dbo.Freizeiten F ON F.FZ_ID = PFZ.FZ_ID				
	
				LEFT OUTER JOIN
				dbo.Akt_Adresse(0, NULL) AS PA ON PA.Pers_ID = P.Pers_ID  

				LEFT OUTER JOIN
				dbo.Akt_Konto_Anmeldung(@intDE_ID, @intFZ_ID, @intID) AS PK ON PK.PersFZ_ID = PFZ.PersFZ_ID

	WHERE		PFZ.PersFZ_ID = @intID

	RETURN

	END




-- Warteliste - Bestätigung für Teilnehmer
IF	@intBericht = 207

	BEGIN


	-- Text zusammenstellen
	SELECT		@strAnrede = [dbo].[Anrede](@intID, 2)
	
	SELECT		@strBetreff =		(	SELECT	'Warteliste der Freizeit Nr.  ' + CONVERT(nvarchar, F.FZ_ID) + ' in ' + FZ_Ort + ' - Anmeldung von: ' + Pers_Vorname + ' ' + Pers_Nachname
										FROM	dbo.Freizeiten F INNER JOIN dbo.PersFZ PFZ ON F.FZ_ID = PFZ.FZ_ID INNER JOIN dbo.Personen P ON P.Pers_ID = PFZ.Pers_ID WHERE PersFZ_ID = @intID)

	-- Anzahl der Personen auf der WL ohne den TN selbst bestimmen
	SELECT		@intAnzahl =		(	SELECT	COUNT(PF.PersFZ_ID)
										FROM	dbo.PersFZ PFZ
												INNER JOIN
												dbo.PersFZ PF ON PFZ.FZ_ID = PF.FZ_ID
										WHERE	PFZ.PersFZ_ID = @intID
												AND PF.PersFZ_ID <> @intID
												AND PF.PersFZ_Warteliste=1 
												AND PF.PersFZ_Absage=0 
												AND PF.PersFZ_Stornierung=0 
												AND PF.PersFZ_Status_Person < 300
												AND 
													(
														(	
														PF.PersFZ_Anmeldedatum<PFZ.PersFZ_Anmeldedatum
														)
													OR
														(
														PF.PersFZ_Anmeldedatum=PFZ.PersFZ_Anmeldedatum
														AND
														PF.PersFZ_Anmeldezeit<PFZ.PersFZ_Anmeldezeit
														)
													)
									)

	
	SELECT		@strText1 =			(	SELECT CASE @intAnzahl 
										WHEN 0 THEN ' Du bist der erste Teilnehmer auf der Warteliste. Falls sich ein anderer Teilnehmer abmeldet, ' +
                                                    'bekommst du von uns automatisch die Mitteilung, dass Du doch noch mitfahren kannst.' +  CHAR(13) + CHAR(10) + CHAR(13) + CHAR(10)
										WHEN 1 THEN ' Vor Dir steht noch eine Person auf der Warteliste. Falls sich zwei andere Teilnehmer abmelden, ' +
                                                    'bekommst Du von uns automatisch die Mitteilung, dass Du doch noch mitfahren kannst.' +  CHAR(13) + CHAR(10) + CHAR(13) + CHAR(10)
										ELSE		' Vor Dir stehen noch ' + CONVERT(nvarchar, @intAnzahl) + ' Personen auf der Warteliste. Falls sich noch mehrere Teilnehmer abmelden, ' +
                                                    'bekommst Du von uns automatisch die Mitteilung, dass Du doch noch mitfahren kannst.' +  CHAR(13) + CHAR(10) + CHAR(13) + CHAR(10) END)	

	SELECT		@strAusgabetext =	(	SELECT	'wir haben ' + (CASE WHEN ISDATE(PersFZ_Anmeldedatum) = 1 THEN 'am ' + CONVERT(nvarchar, PersFZ_Anmeldedatum, 104) + ' ' ELSE '' END) +
												'Deine Anmeldung zur Freizeit Nr. ' + CONVERT(nvarchar, F.FZ_ID) + ' vom ' + CONVERT(nvarchar, FZ_Beginn, 104) + 
												' bis ' + CONVERT(nvarchar, FZ_Ende, 104) + ' in ' + FZ_Ort + ' erhalten.' + CHAR(13) + CHAR(10) + CHAR(13) + CHAR(10) +
												'Leider ist die Freizeit schon komplett voll. Wir haben Dich deshalb auf die Warteliste gesetzt.' + @strText1 + 
												'Neben der vollen Freizeit haben wir aber möglicherweise noch andere Angebote für Deine Altersgruppe - wenn Du Interesse ' +
												'daran hast, dann schick uns einfach ein kurzes Email - wir schreiben Dir dann, wo noch ein Platz ' +
												'frei ist!' +  CHAR(13) + CHAR(10) + CHAR(13) + CHAR(10) + 'Es tut mir leid, dass wir Dir keine bessere Nachricht zuschicken können.' + 
												 CHAR(13) + CHAR(10) + CHAR(13) + CHAR(10) + 'Liebe Grüße' +  @strBenutzer
	
										FROM	dbo.PersFZ PFZ
												INNER JOIN 
												dbo.Freizeiten F ON F.FZ_ID = PFZ.FZ_ID
												INNER JOIN
												dbo.Personen P ON P.Pers_ID = PFZ.Pers_ID

										WHERE	PersFZ_ID = @intID) 
												


	-- Ausgabe der zusammengestellten Werte
	SELECT		PFZ.PersFZ_ID, P.Pers_ID, Pers_Vorname, Pers_Nachname,
				PA.Adr_ID, Adr_Straße, Adr_Nr_von, Adr_Buchstabe, Adr_Zusatz, Adr_PLZ, Adr_Ort, Adr_Land,
				@strAnrede AS Anrede, @strBetreff AS Betreff, @strAusgabetext AS Ausgabetext,
				Kto_IBAN, Kto_Bank, Kto_Inhaber

	FROM		dbo.PersFZ PFZ

				INNER JOIN
				dbo.Personen P ON P.Pers_ID = PFZ.Pers_ID

				INNER JOIN
				dbo.Freizeiten F ON F.FZ_ID = PFZ.FZ_ID				
	
				LEFT OUTER JOIN
				dbo.Akt_Adresse(0, NULL) AS PA ON PA.Pers_ID = P.Pers_ID  

				LEFT OUTER JOIN
				dbo.Akt_Konto_Anmeldung(@intDE_ID, @intFZ_ID, @intID) AS PK ON PK.PersFZ_ID = PFZ.PersFZ_ID

	WHERE		PFZ.PersFZ_ID = @intID

	RETURN

	END



-- Anmeldebestätigung Event + Elternbestätigung
IF	@intBericht = 208

	BEGIN

	-- Text zusammenstellen
	SELECT		@strAnrede = [dbo].[Anrede](@intID, 2)
	
	SELECT		@intBetrag = [dbo].[Offene_Restzahlung](@intID)

	SELECT		@strZahlungstext = 	dbo.Geldbetrag(@intBetrag)

	SELECT		@strBetreff =		(	SELECT	'Anmeldebestätigung ' + dbo.Präp_Freizeit(F.FZ_ID) + ' ' + F.FZ_Titel + ' in ' + FZ_Ort + ' (Nr. ' + CONVERT(nvarchar, @intID) + ')'
										FROM	dbo.Freizeiten F INNER JOIN dbo.PersFZ PFZ ON F.FZ_ID = PFZ.FZ_ID WHERE PersFZ_ID = @intID)
	

	SELECT		@strAusgabetext =	(	SELECT	'wir haben ' + (CASE WHEN ISDATE(PersFZ_Anmeldedatum) = 1 THEN 'am ' + CONVERT(nvarchar, PersFZ_Anmeldedatum, 104) ELSE '' END) +
												' Deine Anmeldung ' + dbo.Präp_Freizeit(F.FZ_ID) + ' ' + F.FZ_Titel + ' vom ' + CONVERT(nvarchar, FZ_Beginn, 104) + ' bis ' + 
												CONVERT(nvarchar, FZ_Ende, 104) + ' in ' + FZ_Ort +  ' erhalten. Schön, dass Du mit dabei bist! ' + 
												'Die Anmeldung ist mit dieser Bestätigung gültig. ' +  CHAR(13) + CHAR(10) + CHAR(13) + CHAR(10) +
												'Bitte bring die Teilnahmekosten in Höhe von ' + @strZahlungstext + ' € einfach mit ' + dbo.Präp_Freizeit(F.FZ_ID) + ' ' + F.FZ_Titel + '.' +
												CHAR(13) + CHAR(10) + CHAR(13) + CHAR(10) + 'Da Du am ' + CONVERT(nvarchar, FZ_Beginn, 104) + 
												' noch nicht volljährig bist, brauchen wir außerdem die Bestätigung Deiner Eltern oder Erziehungsberechtigen, dass du nach ' +
												FZ_Ort + ' fahren darfst. Bitte bring daher die beigefügte Elternbestätigung unterschrieben mit ' + dbo.Präp_Freizeit(F.FZ_ID) + ' ' + 
												F.FZ_Titel + '.' + CHAR(13) + CHAR(10) + CHAR(13) + CHAR(10) + 'Liebe Grüße' +  @strBenutzer

										FROM	dbo.Freizeiten F
												INNER JOIN 
												dbo.PersFZ PFZ ON F.FZ_ID = PFZ.FZ_ID
										
										WHERE	PersFZ_ID = @intID) 


	-- Ausgabe der zusammengestellten Werte
	SELECT		PFZ.PersFZ_ID, P.Pers_ID, Pers_Vorname, Pers_Nachname,
				PA.Adr_ID, Adr_Straße, Adr_Nr_von, Adr_Buchstabe, Adr_Zusatz, Adr_PLZ, Adr_Ort, Adr_Land,
				@strAnrede AS Anrede, @strBetreff AS Betreff, @strAusgabetext AS Ausgabetext,
				Kto_IBAN, Kto_Bank, Kto_Inhaber

	FROM		dbo.PersFZ PFZ

				INNER JOIN
				dbo.Personen P ON P.Pers_ID = PFZ.Pers_ID

				INNER JOIN
				dbo.Freizeiten F ON F.FZ_ID = PFZ.FZ_ID				
	
				LEFT OUTER JOIN
				dbo.Akt_Adresse(0, NULL) AS PA ON PA.Pers_ID = P.Pers_ID  

				LEFT OUTER JOIN
				dbo.Akt_Konto_Anmeldung(@intDE_ID, @intFZ_ID, @intID) AS PK ON PK.PersFZ_ID = PFZ.PersFZ_ID

	WHERE		PFZ.PersFZ_ID = @intID

	RETURN

	END



-- Anmeldebestätigung Event + Barzahlung
IF	@intBericht = 209

	BEGIN

	-- Text zusammenstellen
	SELECT		@strAnrede = [dbo].[Anrede](@intID, 2)
	
	SELECT		@intBetrag = [dbo].[Offene_Restzahlung](@intID)

	SELECT		@strZahlungstext = 	dbo.Geldbetrag(@intBetrag)
	
	SELECT		@strBetreff =		(	SELECT	'Anmeldebestätigung ' + dbo.Präp_Freizeit(F.FZ_ID) + ' ' + F.FZ_Titel + ' in ' + FZ_Ort + ' (Nr. ' + CONVERT(nvarchar, @intID) + ')'
										FROM	dbo.Freizeiten F INNER JOIN dbo.PersFZ PFZ ON F.FZ_ID = PFZ.FZ_ID WHERE PersFZ_ID = @intID)
	

	SELECT		@strAusgabetext =	(	SELECT	'wir haben ' + (CASE WHEN ISDATE(PersFZ_Anmeldedatum) = 1 THEN 'am ' + CONVERT(nvarchar, PersFZ_Anmeldedatum, 104) ELSE '' END) +
												' Deine Anmeldung ' + dbo.Präp_Freizeit(F.FZ_ID) + ' ' + F.FZ_Titel + ' vom ' + CONVERT(nvarchar, FZ_Beginn, 104) + ' bis ' + 
												CONVERT(nvarchar, FZ_Ende, 104) + ' in ' + FZ_Ort +  ' erhalten. Schön, dass Du mit dabei bist! ' + 
												'Die Anmeldung ist mit dieser Bestätigung gültig. ' +  CHAR(13) + CHAR(10) + CHAR(13) + CHAR(10) +
												(CASE	WHEN @intBetrag > 0 THEN 'Bitte bring die Teilnahmekosten in Höhe von ' + @strZahlungstext + ' € einfach mit ' + dbo.Präp_Freizeit(F.FZ_ID) + ' ' + F.FZ_Titel + '.' 
														ELSE '' END) + CHAR(13) + CHAR(10) + CHAR(13) + CHAR(10) + 'Liebe Grüße' +  @strBenutzer

										FROM	dbo.Freizeiten F

												INNER JOIN 
												dbo.PersFZ PFZ ON F.FZ_ID = PFZ.FZ_ID
										
										WHERE	PersFZ_ID = @intID) 


	-- Ausgabe der zusammengestellten Werte
	SELECT		PFZ.PersFZ_ID, P.Pers_ID, Pers_Vorname, Pers_Nachname,
				PA.Adr_ID, Adr_Straße, Adr_Nr_von, Adr_Buchstabe, Adr_Zusatz, Adr_PLZ, Adr_Ort, Adr_Land,
				@strAnrede AS Anrede, @strBetreff AS Betreff, @strAusgabetext AS Ausgabetext,
				Kto_IBAN, Kto_Bank, Kto_Inhaber

	FROM		dbo.PersFZ PFZ

				INNER JOIN
				dbo.Personen P ON P.Pers_ID = PFZ.Pers_ID

				INNER JOIN
				dbo.Freizeiten F ON F.FZ_ID = PFZ.FZ_ID				
	
				LEFT OUTER JOIN
				Akt_Adresse(0, NULL) AS PA ON PA.Pers_ID = P.Pers_ID  

				LEFT OUTER JOIN
				dbo.Akt_Konto_Anmeldung(@intDE_ID, @intFZ_ID, @intID) AS PK ON PK.PersFZ_ID = PFZ.PersFZ_ID

	WHERE		PFZ.PersFZ_ID = @intID

	RETURN

	END



-- Anmeldebestätigung Event + Überweisung + Elternbestätigung
IF	@intBericht = 210

	BEGIN

	-- Text zusammenstellen
	SELECT		@strAnrede = [dbo].[Anrede](@intID, 2)
	
	SELECT		@intBetrag = [dbo].[Offene_Restzahlung](@intID)

	SELECT		@strZahlungstext = 	[dbo].[Zahlungstext](@intID) 
	
	SELECT		@strBetreff =		(	SELECT	'Anmeldebestätigung ' + dbo.Präp_Freizeit(F.FZ_ID) + ' ' + F.FZ_Titel + ' in ' + FZ_Ort + ' (Nr. ' + CONVERT(nvarchar, @intID) + ')'
										FROM	dbo.Freizeiten F INNER JOIN dbo.PersFZ PFZ ON F.FZ_ID = PFZ.FZ_ID WHERE PersFZ_ID = @intID)
	

	SELECT		@strAusgabetext =	(	SELECT	'wir haben ' + (CASE WHEN ISDATE(PersFZ_Anmeldedatum) = 1 THEN 'am ' + CONVERT(nvarchar, PersFZ_Anmeldedatum, 104) ELSE '' END) +
												' Deine Anmeldung ' + dbo.Präp_Freizeit(F.FZ_ID) + ' ' + F.FZ_Titel + ' vom ' + CONVERT(nvarchar, FZ_Beginn, 104) + ' bis ' + 
												CONVERT(nvarchar, FZ_Ende, 104) + ' in ' + FZ_Ort +  ' erhalten. Schön, dass Du mit dabei bist! ' + 
												@strZahlungstext +  CHAR(13) + CHAR(10) + CHAR(13) + CHAR(10) + 'Da Du am ' + CONVERT(nvarchar, FZ_Beginn, 104) + 
												' noch nicht volljährig bist, brauchen wir außerdem die Bestätigung Deiner Eltern oder Erziehungsberechtigen, dass du nach ' +
												FZ_Ort + ' fahren darfst. Bitte schicke uns daher die beigefügte Elternbestätigung unterschrieben sobald es geht per Post, eingescannt per E-Mail oder Fax zu.' +
												CHAR(13) + CHAR(10) + CHAR(13) + CHAR(10) + 'Liebe Grüße' +  @strBenutzer

										FROM	dbo.Freizeiten F
												INNER JOIN 
												dbo.PersFZ PFZ ON F.FZ_ID = PFZ.FZ_ID
										
										WHERE	PersFZ_ID = @intID) 


	-- Ausgabe der zusammengestellten Werte
	SELECT		PFZ.PersFZ_ID, P.Pers_ID, Pers_Vorname, Pers_Nachname,
				PA.Adr_ID, Adr_Straße, Adr_Nr_von, Adr_Buchstabe, Adr_Zusatz, Adr_PLZ, Adr_Ort, Adr_Land,
				@strAnrede AS Anrede, @strBetreff AS Betreff, @strAusgabetext AS Ausgabetext,
				Kto_IBAN, Kto_Bank, Kto_Inhaber

	FROM		dbo.PersFZ PFZ

				INNER JOIN
				dbo.Personen P ON P.Pers_ID = PFZ.Pers_ID

				INNER JOIN
				dbo.Freizeiten F ON F.FZ_ID = PFZ.FZ_ID				
	
				LEFT OUTER JOIN
				Akt_Adresse(0, NULL) AS PA ON PA.Pers_ID = P.Pers_ID  

				LEFT OUTER JOIN
				dbo.Akt_Konto_Anmeldung(@intDE_ID, @intFZ_ID, @intID) AS PK ON PK.PersFZ_ID = PFZ.PersFZ_ID

	WHERE		PFZ.PersFZ_ID = @intID

	RETURN

	END


-- Anmeldebestätigung Event + Überweisung
IF	@intBericht = 211

	BEGIN

	-- Text zusammenstellen
	SELECT		@strAnrede = [dbo].[Anrede](@intID, 2)
	
	SELECT		@intBetrag = [dbo].[Offene_Restzahlung](@intID)

	SELECT		@strZahlungstext = 	[dbo].[Zahlungstext](@intID)
	
	SELECT		@strBetreff =		(	SELECT	'Anmeldebestätigung ' + dbo.Präp_Freizeit(F.FZ_ID) + ' ' + F.FZ_Titel + ' in ' + FZ_Ort + ' (Nr. ' + CONVERT(nvarchar, @intID) + ')'
										FROM	dbo.Freizeiten F INNER JOIN dbo.PersFZ PFZ ON F.FZ_ID = PFZ.FZ_ID WHERE PersFZ_ID = @intID)
	

	SELECT		@strAusgabetext =	(	SELECT	'wir haben ' + (CASE WHEN ISDATE(PersFZ_Anmeldedatum) = 1 THEN 'am ' + CONVERT(nvarchar, PersFZ_Anmeldedatum, 104) ELSE '' END) +
												' Deine Anmeldung ' + dbo.Präp_Freizeit(F.FZ_ID) + ' ' + F.FZ_Titel + ' vom ' + CONVERT(nvarchar, FZ_Beginn, 104) + ' bis ' + 
												CONVERT(nvarchar, FZ_Ende, 104) + ' in ' + FZ_Ort +  ' erhalten. Schön, dass Du mit dabei bist! ' + 
												@strZahlungstext +  CHAR(13) + CHAR(10) + CHAR(13) + CHAR(10) + 'Liebe Grüße' +  @strBenutzer

										FROM	dbo.Freizeiten F
												INNER JOIN 
												dbo.PersFZ PFZ ON F.FZ_ID = PFZ.FZ_ID
										
										WHERE	PersFZ_ID = @intID) 


	-- Ausgabe der zusammengestellten Werte
	SELECT		PFZ.PersFZ_ID, P.Pers_ID, Pers_Vorname, Pers_Nachname,
				PA.Adr_ID, Adr_Straße, Adr_Nr_von, Adr_Buchstabe, Adr_Zusatz, Adr_PLZ, Adr_Ort, Adr_Land,
				@strAnrede AS Anrede, @strBetreff AS Betreff, @strAusgabetext AS Ausgabetext,
				Kto_IBAN, Kto_Bank, Kto_Inhaber

	FROM		dbo.PersFZ PFZ

				INNER JOIN
				dbo.Personen P ON P.Pers_ID = PFZ.Pers_ID

				INNER JOIN
				dbo.Freizeiten F ON F.FZ_ID = PFZ.FZ_ID				
	
				LEFT OUTER JOIN
				dbo.Akt_Adresse(0, NULL) AS PA ON PA.Pers_ID = P.Pers_ID  

				LEFT OUTER JOIN
				dbo.Akt_Konto_Anmeldung(@intDE_ID, @intFZ_ID, @intID) AS PK ON PK.PersFZ_ID = PFZ.PersFZ_ID

	WHERE		PFZ.PersFZ_ID = @intID

	RETURN

	END





-- Stornierungsbestätigung ohne Kosten
IF	@intBericht = 212

	BEGIN

	-- Text zusammenstellen
	SELECT		@strAnrede = [dbo].[Anrede](@intID, 2)
	
	SELECT		@strBetreff =		(	SELECT	'Stornierungsbestätigung ' + dbo.Präp_Freizeit(F.FZ_ID) + ' ' + F.FZ_Titel + ' in ' + FZ_Ort + ' (Nr. ' + CONVERT(nvarchar, @intID) + ')'
										FROM	dbo.Freizeiten F INNER JOIN dbo.PersFZ PFZ ON F.FZ_ID = PFZ.FZ_ID WHERE PersFZ_ID = @intID)
	

	SELECT		@strAusgabetext =	(	SELECT	'wir haben ' + (CASE WHEN ISDATE(PersFZ_Stornierung_am) = 1 THEN 'am ' + CONVERT(nvarchar, PersFZ_Stornierung_am, 104) ELSE '' END) +
												' Deine Stornierung ' + dbo.Präp_Freizeit(F.FZ_ID) + ' ' + F.FZ_Titel + ' vom ' + CONVERT(nvarchar, FZ_Beginn, 104) + ' bis ' + 
												CONVERT(nvarchar, FZ_Ende, 104) + ' in ' + FZ_Ort +  ' erhalten. Schade, dass Du doch nicht mit dabei sein kannst! ' + 
												CHAR(13) + CHAR(10) + CHAR(13) + CHAR(10) + 
												'Natürlich würden wir uns freuen, wenn Du vielleicht bei einer anderen Gelegenheit wieder auf eine unserer Freizeiten fährst, ' +
												'oder wir Dich auf einem unserer Events wiedersehen.' + CHAR(13) + CHAR(10) + CHAR(13) + CHAR(10) +
												'Mit diesem Schreiben bestätigen wir Dir die Stornierung Deiner Anmeldung vom ' + CONVERT(nvarchar, PersFZ_Anmeldedatum, 104) +
												CHAR(13) + CHAR(10) + CHAR(13) + CHAR(10) + 'Liebe Grüße' +  @strBenutzer

										FROM	dbo.Freizeiten F
												INNER JOIN 
												dbo.PersFZ PFZ ON F.FZ_ID = PFZ.FZ_ID
										
										WHERE	PersFZ_ID = @intID) 


	-- Ausgabe der zusammengestellten Werte
	SELECT		PFZ.PersFZ_ID, P.Pers_ID, Pers_Vorname, Pers_Nachname,
				PA.Adr_ID, Adr_Straße, Adr_Nr_von, Adr_Buchstabe, Adr_Zusatz, Adr_PLZ, Adr_Ort, Adr_Land,
				@strAnrede AS Anrede, @strBetreff AS Betreff, @strAusgabetext AS Ausgabetext,
				Kto_IBAN, Kto_Bank, Kto_Inhaber

	FROM		dbo.PersFZ PFZ

				INNER JOIN
				dbo.Personen P ON P.Pers_ID = PFZ.Pers_ID

				INNER JOIN
				dbo.Freizeiten F ON F.FZ_ID = PFZ.FZ_ID				
	
				LEFT OUTER JOIN
				dbo.Akt_Adresse(0, NULL) AS PA ON PA.Pers_ID = P.Pers_ID  

				LEFT OUTER JOIN
				dbo.Akt_Konto_Anmeldung(@intDE_ID, @intFZ_ID, @intID) AS PK ON PK.PersFZ_ID = PFZ.PersFZ_ID

	WHERE		PFZ.PersFZ_ID = @intID

	RETURN

	END



-- Stornierungsbestätigung mit Kosten
IF	@intBericht = 213

	BEGIN

	-- Text zusammenstellen
	SELECT		@strAnrede = [dbo].[Anrede](@intID, 2)
	
	SELECT		@strBetreff =		(	SELECT	'Stornierungsbestätigung ' + dbo.Präp_Freizeit(F.FZ_ID) + ' ' + F.FZ_Titel + ' in ' + FZ_Ort + ' (Nr. ' + CONVERT(nvarchar, @intID) + ')'
										FROM	dbo.Freizeiten F INNER JOIN dbo.PersFZ PFZ ON F.FZ_ID = PFZ.FZ_ID WHERE PersFZ_ID = @intID)
	
	SELECT		@intBetrag = [dbo].[Stornokosten](@intID)

	SELECT		@strAusgabetext =	(	SELECT	'wir haben ' + (CASE WHEN ISDATE(PersFZ_Stornierung_am) = 1 THEN 'am ' + CONVERT(nvarchar, PersFZ_Stornierung_am, 104) ELSE '' END) +
												' Deine Stornierung ' + dbo.Präp_Freizeit(F.FZ_ID) + ' ' + F.FZ_Titel + ' vom ' + CONVERT(nvarchar, FZ_Beginn, 104) + ' bis ' + 
												CONVERT(nvarchar, FZ_Ende, 104) + ' in ' + FZ_Ort +  ' erhalten. Schade, dass Du doch nicht mit dabei sein kannst! ' + 
												CHAR(13) + CHAR(10) + CHAR(13) + CHAR(10) + 
												'Natürlich würden wir uns freuen, wenn Du vielleicht bei einer anderen Gelegenheit wieder auf eine unserer Freizeiten fährst, ' +
												'oder wir Dich auf einem unserer Events wiedersehen.' + CHAR(13) + CHAR(10) + CHAR(13) + CHAR(10) +
												'Mit diesem Schreiben bestätigen wir Dir die Stornierung Deiner Anmeldung vom ' + CONVERT(nvarchar, PersFZ_Anmeldedatum, 104) +
												CHAR(13) + CHAR(10) + CHAR(13) + CHAR(10) + 'Aufgrund der Abmeldung ' +
												CONVERT (nvarchar, CASE WHEN (DATEDIFF(dd, PersFZ_Stornierung_am , FZ_Beginn)) > 0 THEN DATEDIFF(dd , PersFZ_Stornierung_am, FZ_Beginn) ELSE 0 END) +
												 ' Tage vor der Freizeit, wird ein Stornobetrag in Höhe von ' + CONVERT(nvarchar, @intBetrag) + ' € fällig. ' +
												 dbo.Stornierungstext(PFZ.PersFZ_ID) +
												CHAR(13) + CHAR(10) + CHAR(13) + CHAR(10) + 'Liebe Grüße' +  @strBenutzer

										FROM	dbo.Freizeiten F
												
												INNER JOIN
												dbo.PersFZ PFZ ON F.FZ_ID = PFZ.FZ_ID

										WHERE	PersFZ_ID = @intID) 


	-- Ausgabe der zusammengestellten Werte
	SELECT		PFZ.PersFZ_ID, P.Pers_ID, Pers_Vorname, Pers_Nachname,
				PA.Adr_ID, Adr_Straße, Adr_Nr_von, Adr_Buchstabe, Adr_Zusatz, Adr_PLZ, Adr_Ort, Adr_Land,
				@strAnrede AS Anrede, @strBetreff AS Betreff, @strAusgabetext AS Ausgabetext,
				Kto_IBAN, Kto_Bank, Kto_Inhaber

	FROM		dbo.PersFZ PFZ

				INNER JOIN
				dbo.Personen P ON P.Pers_ID = PFZ.Pers_ID

				INNER JOIN
				dbo.Freizeiten F ON F.FZ_ID = PFZ.FZ_ID				
	
				LEFT OUTER JOIN
				dbo.Akt_Adresse(0, NULL) AS PA ON PA.Pers_ID = P.Pers_ID  

				LEFT OUTER JOIN
				dbo.Akt_Konto_Anmeldung(@intDE_ID, @intFZ_ID, @intID) AS PK ON PK.PersFZ_ID = PFZ.PersFZ_ID

	WHERE		PFZ.PersFZ_ID = @intID

	RETURN

	END



-- Anzahlungsaufforderung
IF	@intBericht = 214

	BEGIN

	-- Text zusammenstellen
	SELECT		@strAnrede = [dbo].[Anrede](@intID, 2)
	
	SELECT		@strBetreff =		(	SELECT	'Offene Anzahlung für die Freizeitanmeldung Nr. ' + CONVERT(nvarchar, @intID)
										FROM	dbo.Freizeiten F INNER JOIN dbo.PersFZ PFZ ON F.FZ_ID = PFZ.FZ_ID WHERE PersFZ_ID = @intID)
	

	SELECT		@intBetrag = [dbo].[Offene_Anzahlung](@intID)

	SELECT		@intGesamtbetrag = [dbo].[Offene_Restzahlung](@intID)

	SELECT		@strAusgabetext =	(	SELECT	'am ' + CONVERT(nvarchar, PersFZ_Anmeldedatum, 104) + ' hast Du Dich zu unserer Freizeit Nr. ' + CONVERT(nvarchar, F.FZ_ID) + ' vom ' + CONVERT(nvarchar, FZ_Beginn, 104) + ' bis ' + 
												CONVERT(nvarchar, FZ_Ende, 104) + ' in ' + FZ_Ort +  ' angemeldet. ' + 
												'Laut unseren Unterlagen ist noch die Anzahlung in Höhe von ' + CONVERT(nvarchar, dbo.Geldbetrag(@intBetrag)) +
												' Euro offen. Ggf. hast Du den Termin für die Anzahlung einfach übersehen?' + CHAR(13) + CHAR(10) + CHAR(13) + CHAR(10) + 
												'Falls Deine Anmeldung zusammen mit anderen Teilnehmern erfolgt ist, bitten wir darum, dass jeder Teilnehmerbetrag einzeln überwiesen wird. ' + 
												'Natürlich kannst Du auch sofort den Gesamtbetrag in Höhe von ' + CONVERT(nvarchar, dbo.Geldbetrag(@intGesamtbetrag)) + ' Euro überweisen. Dadurch verringert sich der Verwaltungsaufwand für uns.' + 
												CHAR(13) + CHAR(10) + CHAR(13) + CHAR(10) +
												'Sollte sich diese Zahlungsaufforderung mit Deiner Anzahlung überschnitten haben, so ist dieses Schreiben natürlich hinfällig. ' +
												'Falls Du uns den Betrag bereits vor längerer Zeit überwiesen hast, konnten wir ggf. Deine Zahlung nicht richtig zuordnen. ' +
												'Bitte schreibe uns in diesem Fall per E-Mail, wann und von welchem Konto Du das Geld überwiesen hast.' +
												CHAR(13) + CHAR(10) + CHAR(13) + CHAR(10) + 'Liebe Grüße' +  @strBenutzer

										FROM	dbo.Freizeiten F
												INNER JOIN 
												dbo.PersFZ PFZ ON F.FZ_ID = PFZ.FZ_ID
										
										WHERE	PersFZ_ID = @intID) 


	-- Ausgabe der zusammengestellten Werte
	SELECT		PFZ.PersFZ_ID, P.Pers_ID, Pers_Vorname, Pers_Nachname,
				PA.Adr_ID, Adr_Straße, Adr_Nr_von, Adr_Buchstabe, Adr_Zusatz, Adr_PLZ, Adr_Ort, Adr_Land,
				@strAnrede AS Anrede, @strBetreff AS Betreff, @strAusgabetext AS Ausgabetext,
				Kto_IBAN, Kto_Bank, Kto_Inhaber

	FROM		dbo.PersFZ PFZ

				INNER JOIN
				dbo.Personen P ON P.Pers_ID = PFZ.Pers_ID

				INNER JOIN
				dbo.Freizeiten F ON F.FZ_ID = PFZ.FZ_ID				
	
				LEFT OUTER JOIN
				dbo.Akt_Adresse(0, NULL) AS PA ON PA.Pers_ID = P.Pers_ID  

				LEFT OUTER JOIN
				dbo.Akt_Konto_Anmeldung(@intDE_ID, @intFZ_ID, @intID) AS PK ON PK.PersFZ_ID = PFZ.PersFZ_ID

	WHERE		PFZ.PersFZ_ID = @intID

	RETURN

	END




-- Zahlungserinnerung
IF	@intBericht = 215

	BEGIN

	-- Mitarbeiteranmeldungen
	SELECT		@strAlsMitarbeiter =	(SELECT CASE WHEN PersFZ_Status_Person >= 300 THEN 'als Mitarbeiter ' ELSE '' END FROM dbo.PersFZ WHERE PersFZ_ID=@intID)

	-- Text zusammenstellen
	SELECT		@strAnrede = [dbo].[Anrede](@intID, 2)
	
	SELECT		@strBetreff =		(	SELECT	'Erinnerung an eine in Kürze anstehende Zahlung für die Freizeitanmeldung Nr. ' + CONVERT(nvarchar, @intID)
										FROM	dbo.Freizeiten F INNER JOIN dbo.PersFZ PFZ ON F.FZ_ID = PFZ.FZ_ID WHERE PersFZ_ID = @intID)

	SELECT		@intBetrag = [dbo].[Offene_Restzahlung](@intID)

	SELECT		@strAusgabetext =	(	SELECT	(CASE WHEN ISDATE(PersFZ_Anmeldedatum) = 1 THEN 'am ' + CONVERT(nvarchar, PersFZ_Anmeldedatum, 104) + ' hast Du Dich ' ELSE 'Du hast Dich ' END) +
												@strAlsMitarbeiter + 'zu unserer Freizeit Nr. ' + CONVERT(nvarchar, F.FZ_ID) + ' vom ' + CONVERT(nvarchar, FZ_Beginn, 104) + ' bis ' + 
												CONVERT(nvarchar, FZ_Ende, 104) + ' in ' + FZ_Ort +  ' angemeldet. ' + 
												'Mit diesem Schreiben wollen wir Dich nur daran erinnern, dass ' + (CASE WHEN DATEDIFF(dd, GETDATE(), FZ_Beginn) < 21 then '' ELSE 'in Kürze ' END) +
												'die Zahlung der ' + CONVERT(nvarchar, dbo.Geldbetrag(@intBetrag)) + 										' Euro fällig ist.' + CHAR(13) + CHAR(10) + CHAR(13) + CHAR(10) + 
												'Bitte überweise uns das Geld ' +
												(CASE WHEN DATEDIFF(dd, GETDATE(), FZ_Beginn) < 21 then 'umgehend' ELSE 'bis spätestens ' + CONVERT(nvarchar, FZ_Beginn - 20, 104) END) + 
												' mit folgendem Betreff / Verwendungsgrund:' + CHAR(13) + CHAR(10) + CHAR(13) + CHAR(10) + CHAR(39) +
												'Anmeldung ' + CONVERT(nvarchar, PersFZ_ID) + ' - Freizeit ' + CONVERT(nvarchar, F.FZ_ID) + 
												' - TN ' + Pers_Vorname + ' ' + Pers_Nachname + CHAR(39) + + CHAR(13) + CHAR(10) + CHAR(13) + CHAR(10) + 
												'Falls Deine Anmeldung zusammen mit anderen Teilnehmern erfolgt ist, bitten wir darum, dass jeder Teilnehmerbetrag einzeln überwiesen wird. ' + CHAR(39) + + CHAR(13) + CHAR(10) + CHAR(13) + CHAR(10) +
												'Hinweis: dieses Schreiben ist KEINE Mahnung, sondern nur eine kleine Erinnerung daran, dass die Zahlung des Betrags noch nicht vollständig erfolgt ist.' +
												' Falls Du uns den vollen Betrag bereits vor längerer Zeit überwiesen hast, konnten wir ggf. Deine Zahlung nicht richtig zuordnen. ' +
												'Bitte schreibe uns in diesem Fall per E-Mail, wann und von welchem Konto Du das Geld überwiesen hast.' +
												CHAR(13) + CHAR(10) + CHAR(13) + CHAR(10) + 'Liebe Grüße' +  @strBenutzer

										FROM	dbo.Freizeiten F
												
												INNER JOIN 
												dbo.PersFZ PFZ ON F.FZ_ID = PFZ.FZ_ID

												INNER JOIN
												dbo.Personen P ON PFZ.Pers_ID = P.Pers_ID
										
										WHERE	PersFZ_ID = @intID) 


	-- Ausgabe der zusammengestellten Werte
	SELECT		PFZ.PersFZ_ID, P.Pers_ID, Pers_Vorname, Pers_Nachname,
				PA.Adr_ID, Adr_Straße, Adr_Nr_von, Adr_Buchstabe, Adr_Zusatz, Adr_PLZ, Adr_Ort, Adr_Land,
				@strAnrede AS Anrede, @strBetreff AS Betreff, @strAusgabetext AS Ausgabetext,
				Kto_IBAN, Kto_Bank, Kto_Inhaber

	FROM		dbo.PersFZ PFZ

				INNER JOIN
				dbo.Personen P ON P.Pers_ID = PFZ.Pers_ID

				INNER JOIN
				dbo.Freizeiten F ON F.FZ_ID = PFZ.FZ_ID				
	
				LEFT OUTER JOIN
				dbo.Akt_Adresse(0, NULL) AS PA ON PA.Pers_ID = P.Pers_ID  

				LEFT OUTER JOIN
				dbo.Akt_Konto_Anmeldung(@intDE_ID, @intFZ_ID, @intID) AS PK ON PK.PersFZ_ID = PFZ.PersFZ_ID

	WHERE		PFZ.PersFZ_ID = @intID

	RETURN

	END




-- Zahlungsaufforderung
IF	@intBericht = 216

	BEGIN

	-- Mitarbeiteranmeldungen
	SELECT		@strAlsMitarbeiter =	(SELECT CASE WHEN PersFZ_Status_Person >= 300 THEN 'als Mitarbeiter ' ELSE '' END FROM dbo.PersFZ WHERE PersFZ_ID=@intID)

	-- Text zusammenstellen
	SELECT		@strAnrede = [dbo].[Anrede](@intID, 2)
	
	SELECT		@strBetreff =		(	SELECT	'Offene Zahlung für die Freizeitanmeldung Nr. ' + CONVERT(nvarchar, @intID)
										FROM	dbo.Freizeiten F INNER JOIN dbo.PersFZ PFZ ON F.FZ_ID = PFZ.FZ_ID WHERE PersFZ_ID = @intID)
	

	SELECT		@intBetrag = [dbo].[Offene_Restzahlung](@intID)

	SELECT		@strAusgabetext =	(	SELECT	(CASE WHEN ISDATE(PersFZ_Anmeldedatum) = 1 THEN 'am ' + CONVERT(nvarchar, PersFZ_Anmeldedatum, 104) + ' hast Du Dich ' ELSE 'Du hast Dich ' END) +
												@strAlsMitarbeiter + 'zu unserer Freizeit Nr. ' + CONVERT(nvarchar, F.FZ_ID) + ' vom ' + CONVERT(nvarchar, FZ_Beginn, 104) + ' bis ' + 
												CONVERT(nvarchar, FZ_Ende, 104) + ' in ' + FZ_Ort +  ' angemeldet. ' + 
												'Laut unseren Unterlagen ist noch ein Geldbetrag in Höhe von ' + CONVERT(nvarchar, dbo.Geldbetrag(@intBetrag)) +
												' Euro offen. Ggf. hast Du den Termin für die Bezahlung einfach übersehen?' + CHAR(13) + CHAR(10) + CHAR(13) + CHAR(10) + 
												'Bitte überweise uns das Geld sobald wie möglich mit folgendem Betreff / Verwendungsgrund:' + CHAR(13) + CHAR(10) + CHAR(13) + CHAR(10) + CHAR(39) +
												'Anmeldung ' + CONVERT(nvarchar, PersFZ_ID) + ' - Freizeit ' + CONVERT(nvarchar, F.FZ_ID) + 
												' - TN ' + Pers_Vorname + ' ' + Pers_Nachname + CHAR(39) + + CHAR(13) + CHAR(10) + CHAR(13) + CHAR(10) + 
												'Sollte sich diese Zahlungsaufforderung mit Deiner Bezahlung überschnitten haben, so ist dieses Schreiben natürlich hinfällig. ' +
												'Falls Du uns den Betrag bereits vor längerer Zeit überwiesen hast, konnten wir ggf. Deine Zahlung nicht richtig zuordnen. ' +
												'Bitte schreibe uns in diesem Fall per E-Mail, wann und von welchem Konto Du das Geld überwiesen hast.' +
												CHAR(13) + CHAR(10) + CHAR(13) + CHAR(10) + 'Liebe Grüße' +  @strBenutzer

										FROM	dbo.Freizeiten F
												
												INNER JOIN 
												dbo.PersFZ PFZ ON F.FZ_ID = PFZ.FZ_ID

												INNER JOIN
												dbo.Personen P ON PFZ.Pers_ID = P.Pers_ID
										
										WHERE	PersFZ_ID = @intID) 


	-- Ausgabe der zusammengestellten Werte
	SELECT		PFZ.PersFZ_ID, P.Pers_ID, Pers_Vorname, Pers_Nachname,
				PA.Adr_ID, Adr_Straße, Adr_Nr_von, Adr_Buchstabe, Adr_Zusatz, Adr_PLZ, Adr_Ort, Adr_Land,
				@strAnrede AS Anrede, @strBetreff AS Betreff, @strAusgabetext AS Ausgabetext,
				Kto_IBAN, Kto_Bank, Kto_Inhaber

	FROM		dbo.PersFZ PFZ

				INNER JOIN
				dbo.Personen P ON P.Pers_ID = PFZ.Pers_ID

				INNER JOIN
				dbo.Freizeiten F ON F.FZ_ID = PFZ.FZ_ID				
	
				LEFT OUTER JOIN
				dbo.Akt_Adresse(0, NULL) AS PA ON PA.Pers_ID = P.Pers_ID
				
				LEFT OUTER JOIN
				dbo.Akt_Konto_Anmeldung(@intDE_ID, @intFZ_ID, @intID) AS PK ON PK.PersFZ_ID = PFZ.PersFZ_ID  


	WHERE		PFZ.PersFZ_ID = @intID

	RETURN

	END



-- Übersicht der Zahlungseingänge
IF	@intBericht = 217

	BEGIN

	SELECT		BU_ID, BUA_ID, BU_Datum, BU_Betrag, BU_Text

	FROM		dbo.Buchungen 

	WHERE		PersFZ_ID = @intID

			AND BUA_ID IN (11, 12, 13)

	RETURN

	END




-- Anmeldebestätigung für Mitarbeiter
IF	@intBericht = 218

	BEGIN

	-- Text zusammenstellen
	SELECT		@strAnrede = [dbo].[Anrede](@intID, 2)
	
	SELECT		@strZahlungstext = 	[dbo].[Zahlungstext_Mitarbeiter](@intID)


	SELECT		@strBetreff =		(	SELECT	'Mitarbeiteranmeldung ' + dbo.Präp_Freizeit(F.FZ_ID) + ' ' + F.FZ_Titel + ' in ' + FZ_Ort + ' (Nr. ' + CONVERT(nvarchar, @intID) + ')'
										FROM	dbo.Freizeiten F INNER JOIN dbo.PersFZ PFZ ON F.FZ_ID = PFZ.FZ_ID WHERE PersFZ_ID = @intID)
	

	SELECT		@strAusgabetext =	(	SELECT	'wir haben ' + (CASE WHEN ISDATE(PersFZ_Anmeldedatum) = 1 THEN 'am ' + CONVERT(nvarchar, PersFZ_Anmeldedatum, 104) ELSE '' END) +
												' Deine Anmeldung als Mitarbeiter ' + dbo.Präp_Freizeit(F.FZ_ID) + ' ' + F.FZ_Titel + ' vom ' + CONVERT(nvarchar, FZ_Beginn, 104) + ' bis ' + 
												CONVERT(nvarchar, FZ_Ende, 104) + ' in ' + FZ_Ort +  ' erhalten. ' +
												'Schön, dass Du mit dabei bist und Dich bereit erklärt hast auf unserer Freizeit mitzuarbeiten!' + 
												CHAR(13) + CHAR(10) + CHAR(13) + CHAR(10) + @strZahlungstext +
												CHAR(13) + CHAR(10) + CHAR(13) + CHAR(10) + 'Liebe Grüße' +  @strBenutzer

										FROM	dbo.Freizeiten F
												INNER JOIN 
												dbo.PersFZ PFZ ON F.FZ_ID = PFZ.FZ_ID
										
										WHERE	PersFZ_ID = @intID) 


	-- Ausgabe der zusammengestellten Werte
	SELECT		PFZ.PersFZ_ID, P.Pers_ID, Pers_Vorname, Pers_Nachname,
				PA.Adr_ID, Adr_Straße, Adr_Nr_von, Adr_Buchstabe, Adr_Zusatz, Adr_PLZ, Adr_Ort, Adr_Land,
				@strAnrede AS Anrede, @strBetreff AS Betreff, @strAusgabetext AS Ausgabetext,
				Kto_IBAN, Kto_Bank, Kto_Inhaber

	FROM		dbo.PersFZ PFZ

				INNER JOIN
				dbo.Personen P ON P.Pers_ID = PFZ.Pers_ID

				INNER JOIN
				dbo.Freizeiten F ON F.FZ_ID = PFZ.FZ_ID				
	
				LEFT OUTER JOIN
				dbo.Akt_Adresse(0, NULL) AS PA ON PA.Pers_ID = P.Pers_ID  

				LEFT OUTER JOIN
				dbo.Akt_Konto_Anmeldung(@intDE_ID, @intFZ_ID, @intID) AS PK ON PK.PersFZ_ID = PFZ.PersFZ_ID

	WHERE		PFZ.PersFZ_ID = @intID

	RETURN

	END



-- Anmeldebestätigung Event + Elternbestätigung im Rahmen einer Gruppenanmeldung
IF	@intBericht = 219

	BEGIN

	-- Text zusammenstellen
	SELECT		@strAnrede = [dbo].[Anrede](@intID, 2)
	
	SELECT		@intBetrag = [dbo].[Offene_Restzahlung](@intID)

	SELECT		@strBetreff =		(	SELECT	'Anmeldebestätigung ' + dbo.Präp_Freizeit(F.FZ_ID) + ' ' + F.FZ_Titel + ' in ' + FZ_Ort + ' (Nr. ' + CONVERT(nvarchar, @intID) + ')'
										FROM	dbo.Freizeiten F INNER JOIN dbo.PersFZ PFZ ON F.FZ_ID = PFZ.FZ_ID WHERE PersFZ_ID = @intID)
	

	SELECT		@strAusgabetext =	(	SELECT	'wir haben ' + (CASE WHEN ISDATE(PersFZ_Anmeldedatum) = 1 THEN 'am ' + CONVERT(nvarchar, PersFZ_Anmeldedatum, 104) ELSE '' END) +
												' von Deinem Gruppenleiter Deine Anmeldung ' + dbo.Präp_Freizeit(F.FZ_ID) + ' ' + F.FZ_Titel + ' vom ' + CONVERT(nvarchar, FZ_Beginn, 104) + ' bis ' + 
												CONVERT(nvarchar, FZ_Ende, 104) + ' in ' + FZ_Ort +  ' erhalten. Schön, dass Du mit dabei bist! ' + 
												'Die Anmeldung ist mit dieser Bestätigung gültig. ' +  CHAR(13) + CHAR(10) + CHAR(13) + CHAR(10) +
												'Bitte bring die Teilnahmekosten in Höhe von ' + dbo.Geldbetrag(@intBetrag) + ' € einfach mit ' + dbo.Präp_Freizeit(F.FZ_ID) + ' ' + F.FZ_Titel + '.' +
												CHAR(13) + CHAR(10) + CHAR(13) + CHAR(10) + 'Da Du am ' + CONVERT(nvarchar, FZ_Beginn, 104) + 
												' noch nicht volljährig bist, brauchen wir außerdem die Bestätigung Deiner Eltern oder Erziehungsberechtigen, dass du nach ' +
												FZ_Ort + ' fahren darfst. Bitte bring daher die beigefügte Elternbestätigung unterschrieben mit ' + dbo.Präp_Freizeit(F.FZ_ID) + ' ' + 
												F.FZ_Titel + '.' + CHAR(13) + CHAR(10) + CHAR(13) + CHAR(10) + 'Liebe Grüße' +  @strBenutzer

										FROM	dbo.Freizeiten F
												INNER JOIN 
												dbo.PersFZ PFZ ON F.FZ_ID = PFZ.FZ_ID
										
										WHERE	PersFZ_ID = @intID) 


	-- Ausgabe der zusammengestellten Werte
	SELECT		PFZ.PersFZ_ID, P.Pers_ID, Pers_Vorname, Pers_Nachname,
				PA.Adr_ID, Adr_Straße, Adr_Nr_von, Adr_Buchstabe, Adr_Zusatz, Adr_PLZ, Adr_Ort, Adr_Land,
				@strAnrede AS Anrede, @strBetreff AS Betreff, @strAusgabetext AS Ausgabetext,
				Kto_IBAN, Kto_Bank, Kto_Inhaber

	FROM		dbo.PersFZ PFZ

				INNER JOIN
				dbo.Personen P ON P.Pers_ID = PFZ.Pers_ID

				INNER JOIN
				dbo.Freizeiten F ON F.FZ_ID = PFZ.FZ_ID				
	
				LEFT OUTER JOIN
				dbo.Akt_Adresse(0, NULL) AS PA ON PA.Pers_ID = P.Pers_ID  

				LEFT OUTER JOIN
				dbo.Akt_Konto_Anmeldung(@intDE_ID, @intFZ_ID, @intID) AS PK ON PK.PersFZ_ID = PFZ.PersFZ_ID

	WHERE		PFZ.PersFZ_ID = @intID

	RETURN

	END



-- Anforderung einer Elternbestätigung nach Gruppenanmeldung
IF	@intBericht = 220

	BEGIN

	-- Text zusammenstellen
	SELECT		@strAnrede = [dbo].[Anrede](@intID, 2)
	
	SELECT		@strBetreff =		(	SELECT	'Gruppenanmeldung ' + dbo.Präp_Freizeit(F.FZ_ID) + ' ' + F.FZ_Titel + ' in ' + FZ_Ort + ' - fehlende Elternbestätigung' + ' (Nr. ' + CONVERT(nvarchar, @intID) + ')'
										FROM	dbo.Freizeiten F INNER JOIN dbo.PersFZ PFZ ON F.FZ_ID = PFZ.FZ_ID WHERE PersFZ_ID = @intID)
	

	SELECT		@strAusgabetext =	(	SELECT	'wir haben ' + (CASE WHEN ISDATE(PersFZ_Anmeldedatum) = 1 THEN 'am ' + CONVERT(nvarchar, PersFZ_Anmeldedatum, 104) ELSE '' END) +
												' von Deinem Gruppenleiter Deine Anmeldung ' + dbo.Präp_Freizeit(F.FZ_ID) + ' ' + F.FZ_Titel + ' vom ' + CONVERT(nvarchar, FZ_Beginn, 104) + ' bis ' + 
												CONVERT(nvarchar, FZ_Ende, 104) + ' in ' + FZ_Ort +  ' erhalten. Schön, dass Du mit dabei bist! ' + 
												CHAR(13) + CHAR(10) + CHAR(13) + CHAR(10) + 'Da Du am ' + CONVERT(nvarchar, FZ_Beginn, 104) + 
												' noch nicht volljährig bist, brauchen wir außerdem die Bestätigung Deiner Eltern oder Erziehungsberechtigen, dass Du nach ' +
												FZ_Ort + ' fahren darfst. Ohne diese Bestätigung ist Deine Anmeldung leider noch nicht abgeschlossen.' + CHAR(13) + CHAR(10) + CHAR(13) + CHAR(10) + 
												'Bitte lass Deine Eltern oder Erziehungsberechtigen die beigefügte Bestätigung unterschreiben und schicke sie dann so schnell wie möglich an unser Büro zurück. ' + 
												'Es reicht natürlich auch, wenn Ihr uns die unterschriebene Bestätigung zufaxt oder eingescannt per E-Mail zuschickt.' +
												'Liebe Grüße' +  @strBenutzer

										FROM	dbo.Freizeiten F
												INNER JOIN 
												dbo.PersFZ PFZ ON F.FZ_ID = PFZ.FZ_ID
										
										WHERE	PersFZ_ID = @intID) 


	-- Ausgabe der zusammengestellten Werte
	SELECT		PFZ.PersFZ_ID, P.Pers_ID, Pers_Vorname, Pers_Nachname,
				PA.Adr_ID, Adr_Straße, Adr_Nr_von, Adr_Buchstabe, Adr_Zusatz, Adr_PLZ, Adr_Ort, Adr_Land,
				@strAnrede AS Anrede, @strBetreff AS Betreff, @strAusgabetext AS Ausgabetext,
				Kto_IBAN, Kto_Bank, Kto_Inhaber

	FROM		dbo.PersFZ PFZ

				INNER JOIN
				dbo.Personen P ON P.Pers_ID = PFZ.Pers_ID

				INNER JOIN
				dbo.Freizeiten F ON F.FZ_ID = PFZ.FZ_ID				
	
				LEFT OUTER JOIN
				dbo.Akt_Adresse(0, NULL) AS PA ON PA.Pers_ID = P.Pers_ID  

				LEFT OUTER JOIN
				dbo.Akt_Konto_Anmeldung(@intDE_ID, @intFZ_ID, @intID) AS PK ON PK.PersFZ_ID = PFZ.PersFZ_ID
				
	WHERE		PFZ.PersFZ_ID = @intID

	RETURN

	END





-- Übersicht der Kosten einer Anmeldung
IF	@intBericht = 222

	BEGIN

	SELECT		BU_ID, BUA_ID, BU_Datum, BU_Betrag, BU_Text

	FROM		dbo.Buchungen 

	WHERE		PersFZ_ID = @intID

			AND BUA_ID IN (51, 52, 53, 54, 55, 151, 152, 153, 154, 155)

	RETURN

	END



-- Erinnerung an offene Stornokosten / Zahlungserinnerung
IF	@intBericht = 223

	BEGIN

	-- Text zusammenstellen
	SELECT		@strAnrede = [dbo].[Anrede](@intID, 2)
	
	SELECT		@strBetreff =		(	SELECT	'Offene Stornokosten für die Freizeitanmeldung Nr. ' + CONVERT(nvarchar, @intID)
										FROM	dbo.Freizeiten F INNER JOIN dbo.PersFZ PFZ ON F.FZ_ID = PFZ.FZ_ID WHERE PersFZ_ID = @intID)
	
	SELECT		@intBetrag = [dbo].[Offene_Stornozahlung](@intID)

	SELECT		@strAusgabetext =	(	SELECT	'wir haben ' + (CASE WHEN ISDATE(PersFZ_Stornierung_am) = 1 THEN 'am ' + CONVERT(nvarchar, PersFZ_Stornierung_am, 104) ELSE '' END) +
												' Deine Stornierung ' + dbo.Präp_Freizeit(F.FZ_ID) + ' ' + F.FZ_Titel + ' vom ' + CONVERT(nvarchar, FZ_Beginn, 104) + ' bis ' + 
												CONVERT(nvarchar, FZ_Ende, 104) + ' in ' + FZ_Ort +  ' erhalten. ' + CHAR(13) + CHAR(10) + CHAR(13) + CHAR(10) + 
												'Laut unseren Unterlagen sind noch Stornokosten in Höhe von ' + CONVERT(nvarchar, @intBetrag) + ' € fällig. Ggf. hast Du die Bezahlung einfach übersehen? ' +
												'Bitte überweise uns das Geld sobald wie möglich mit folgendem Betreff / Verwendungsgrund:' + CHAR(13) + CHAR(10) + CHAR(13) + CHAR(10) + CHAR(39) +
												'Stornokosten ' + CONVERT(nvarchar, PersFZ_ID) + ' - Freizeit ' + CONVERT(nvarchar, F.FZ_ID) + 
												' - TN ' + Pers_Vorname + ' ' + Pers_Nachname + CHAR(39) + + CHAR(13) + CHAR(10) + CHAR(13) + CHAR(10) + 
												'Sollte sich diese Zahlungsaufforderung mit Deiner Bezahlung überschnitten haben, so ist dieses Schreiben natürlich hinfällig. ' +
												'Falls Du uns den Betrag bereits vor längerer Zeit überwiesen hast, konnten wir ggf. Deine Zahlung nicht richtig zuordnen. ' +
												'Bitte schreibe uns in diesem Fall per E-Mail, wann und von welchem Konto Du das Geld überwiesen hast.' +
												CHAR(13) + CHAR(10) + CHAR(13) + CHAR(10) + 'Liebe Grüße' +  @strBenutzer

										FROM	dbo.Freizeiten F
												
												INNER JOIN
												dbo.PersFZ PFZ ON F.FZ_ID = PFZ.FZ_ID

												INNER JOIN
												dbo.Personen P ON PFZ.Pers_ID = P.Pers_ID

										WHERE	PersFZ_ID = @intID) 


	-- Ausgabe der zusammengestellten Werte
	SELECT		PFZ.PersFZ_ID, P.Pers_ID, Pers_Vorname, Pers_Nachname,
				PA.Adr_ID, Adr_Straße, Adr_Nr_von, Adr_Buchstabe, Adr_Zusatz, Adr_PLZ, Adr_Ort, Adr_Land,
				@strAnrede AS Anrede, @strBetreff AS Betreff, @strAusgabetext AS Ausgabetext,
				Kto_IBAN, Kto_Bank, Kto_Inhaber

	FROM		dbo.PersFZ PFZ

				INNER JOIN
				dbo.Personen P ON P.Pers_ID = PFZ.Pers_ID

				INNER JOIN
				dbo.Freizeiten F ON F.FZ_ID = PFZ.FZ_ID				
	
				LEFT OUTER JOIN
				dbo.Akt_Adresse(0, NULL) AS PA ON PA.Pers_ID = P.Pers_ID  

				LEFT OUTER JOIN
				dbo.Akt_Konto_Anmeldung(@intDE_ID, @intFZ_ID, @intID) AS PK ON PK.PersFZ_ID = PFZ.PersFZ_ID
				
	WHERE		PFZ.PersFZ_ID = @intID

	RETURN

	END



-- Freizeitticket - Liste der gewählten Zusatzoptionen
IF	@intBericht = 224

	BEGIN

	SELECT			R.Res_ID, Res_Sortierung,  Res_Titel, FZO_Titel,
					(CASE WHEN Res_Buchung = 1 THEN Res_Buchung_Betrag ELSE 0 END) as Kosten

			   
	FROM			dbo.Ressourcen R
			
					INNER JOIN
					dbo.Freizeitoptionen FZO	ON	FZO.FZO_ID = R.FZO_ID

					INNER JOIN
					dbo.PersFZRes PFR		ON	R.Res_ID = PFR.Res_ID

	WHERE			PFR.PersFZ_ID = @intID
				AND	PFR.PersFZRes_inaktuell = 0
	
	ORDER BY		Res_Sortierung, R.Res_ID
	
	RETURN

	END



-- Anmeldebestätigung Event + Überweisung + Elternbestätigung an Gruppenleiter
IF	@intBericht = 226

	BEGIN

	-- Text zusammenstellen
	SELECT		@strAnrede = [dbo].[Anrede](@intID, 2)
	
	SELECT		@intBetrag = [dbo].[Offene_Restzahlung](@intID)

	SELECT		@strZahlungstext = 	[dbo].[Zahlungstext](@intID) 
	
	SELECT		@strBetreff =		(	SELECT	'Anmeldebestätigung ' + dbo.Präp_Freizeit(F.FZ_ID) + ' ' + F.FZ_Titel + ' in ' + FZ_Ort + ' (Nr. ' + CONVERT(nvarchar, @intID) + ')'
										FROM	dbo.Freizeiten F INNER JOIN dbo.PersFZ PFZ ON F.FZ_ID = PFZ.FZ_ID WHERE PersFZ_ID = @intID)
	

	SELECT		@strAusgabetext =	(	SELECT	'wir haben ' + (CASE WHEN ISDATE(PersFZ_Anmeldedatum) = 1 THEN 'am ' + CONVERT(nvarchar, PersFZ_Anmeldedatum, 104) ELSE '' END) +
												' Deine Anmeldung ' + dbo.Präp_Freizeit(F.FZ_ID) + ' ' + F.FZ_Titel + ' vom ' + CONVERT(nvarchar, FZ_Beginn, 104) + ' bis ' + 
												CONVERT(nvarchar, FZ_Ende, 104) + ' in ' + FZ_Ort +  ' erhalten. Schön, dass Du mit dabei bist! ' + 
												@strZahlungstext +  CHAR(13) + CHAR(10) + CHAR(13) + CHAR(10) + 'Da Du am ' + CONVERT(nvarchar, FZ_Beginn, 104) + 
												' noch nicht volljährig bist, brauchen wir außerdem die Bestätigung Deiner Eltern oder Erziehungsberechtigen, dass Du nach ' +
												FZ_Ort + ' fahren darfst. Bitte gib daher das beigefügte Formular unterschrieben so bald wie möglich bei Deinem Gruppenleiter ' + 
												ISNULL(Gruppenleiter, '') + 'ab.' +
												CHAR(13) + CHAR(10) + CHAR(13) + CHAR(10) + 'Liebe Grüße' +  @strBenutzer

										FROM	dbo.Freizeiten F
												
												INNER JOIN 
												dbo.PersFZ PFZ ON F.FZ_ID = PFZ.FZ_ID

												LEFT OUTER JOIN
												dbo.PersFZ_GL(@intID, ' ') AS GL ON PFZ.PersFZ_ID = GL.PersFZ_ID  
										
										WHERE	PFZ.PersFZ_ID = @intID) 


	-- Ausgabe der zusammengestellten Werte
	SELECT		PFZ.PersFZ_ID, P.Pers_ID, Pers_Vorname, Pers_Nachname,
				PA.Adr_ID, Adr_Straße, Adr_Nr_von, Adr_Buchstabe, Adr_Zusatz, Adr_PLZ, Adr_Ort, Adr_Land,
				@strAnrede AS Anrede, @strBetreff AS Betreff, @strAusgabetext AS Ausgabetext,
				Kto_IBAN, Kto_Bank, Kto_Inhaber

	FROM		dbo.PersFZ PFZ

				INNER JOIN
				dbo.Personen P ON P.Pers_ID = PFZ.Pers_ID

				INNER JOIN
				dbo.Freizeiten F ON F.FZ_ID = PFZ.FZ_ID				
	
				LEFT OUTER JOIN
				Akt_Adresse(0, NULL) AS PA ON PA.Pers_ID = P.Pers_ID  

				LEFT OUTER JOIN
				dbo.Akt_Konto_Anmeldung(@intDE_ID, @intFZ_ID, @intID) AS PK ON PK.PersFZ_ID = PFZ.PersFZ_ID

	WHERE		PFZ.PersFZ_ID = @intID

	RETURN

	END


-- Übersicht der Zahlungen einer Anmeldung
IF	@intBericht = 227

	BEGIN

	SELECT		BU_ID, BUA_ID, BU_Datum, BU_Betrag, BU_Text

	FROM		dbo.Buchungen 

	WHERE		PersFZ_ID = @intID

			AND BUA_ID IN (1, 11, 13, 21, 22)

	RETURN

	END


-- Anmeldebestätigung Standard im Rahmen einer Gruppenanmeldung
IF	@intBericht = 228

	BEGIN

	-- Text zusammenstellen
	SELECT		@strAnrede = [dbo].[Anrede](@intID, 2)
	
	SELECT		@intBetrag = [dbo].[Offene_Restzahlung](@intID)

	SELECT		@strZahlungstext = 	[dbo].[Zahlungstext](@intID) 

	SELECT		@strBetreff =		(	SELECT	'Anmeldebestätigung ' + dbo.Präp_Freizeit(F.FZ_ID) + ' ' + F.FZ_Titel + ' in ' + FZ_Ort + ' (Nr. ' + CONVERT(nvarchar, @intID) + ') - Gruppenanmeldung'
										FROM	dbo.Freizeiten F INNER JOIN dbo.PersFZ PFZ ON F.FZ_ID = PFZ.FZ_ID WHERE PersFZ_ID = @intID)
	

	SELECT		@strAusgabetext =	(	SELECT	'wir haben ' + (CASE WHEN ISDATE(PersFZ_Anmeldedatum) = 1 THEN 'am ' + CONVERT(nvarchar, PersFZ_Anmeldedatum, 104) ELSE '' END) +
												' von Deinem Gruppenleiter Deine Anmeldung ' + dbo.Präp_Freizeit(F.FZ_ID) + ' ' + F.FZ_Titel + ' vom ' + CONVERT(nvarchar, FZ_Beginn, 104) + ' bis ' + 
												CONVERT(nvarchar, FZ_Ende, 104) + ' in ' + FZ_Ort +  ' erhalten. Schön, dass Du mit dabei bist! ' + 
												'Die Anmeldung ist mit dieser Bestätigung gültig. '

										FROM	dbo.Freizeiten F
												INNER JOIN 
												dbo.PersFZ PFZ ON F.FZ_ID = PFZ.FZ_ID
										
										WHERE	PersFZ_ID = @intID) + @strZahlungstext +  CHAR(13) + CHAR(10) + CHAR(13) + CHAR(10) + 'Liebe Grüße' + @strBenutzer


	-- Ausgabe der zusammengestellten Werte
	SELECT		PFZ.PersFZ_ID, P.Pers_ID, Pers_Vorname, Pers_Nachname,
				PA.Adr_ID, Adr_Straße, Adr_Nr_von, Adr_Buchstabe, Adr_Zusatz, Adr_PLZ, Adr_Ort, Adr_Land,
				@strAnrede AS Anrede, @strBetreff AS Betreff, @strAusgabetext AS Ausgabetext,
				Kto_IBAN, Kto_Bank, Kto_Inhaber

	FROM		dbo.PersFZ PFZ

				INNER JOIN
				dbo.Personen P ON P.Pers_ID = PFZ.Pers_ID

				INNER JOIN
				dbo.Freizeiten F ON F.FZ_ID = PFZ.FZ_ID				
	
				LEFT OUTER JOIN
				dbo.Akt_Adresse(0, NULL) AS PA ON PA.Pers_ID = P.Pers_ID  

				LEFT OUTER JOIN
				dbo.Akt_Konto_Anmeldung(@intDE_ID, @intFZ_ID, @intID) AS PK ON PK.PersFZ_ID = PFZ.PersFZ_ID

	WHERE		PFZ.PersFZ_ID = @intID

	RETURN

	END







RETURN


GO
