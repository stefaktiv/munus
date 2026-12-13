USE [Munus]
GO
/****** Objekt:  StoredProcedure [dbo].[Prod_Aufruf_Mailtext]    Skriptdatum: 14.11.2026 23:19:07 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO






CREATE PROCEDURE [dbo].[Prod_Aufruf_Mailtext] 
           
@intID					int,
@intBericht				int,
@strBetreff				nvarchar(250)	= NULL,
@strMailtext			nvarchar(Max)	= NULL,
@strEmpfänger			nvarchar(250)	= NULL,
@strEmpfängerCC			nvarchar(250)	= NULL,
@strAnlage				nvarchar(250)	= NULL,
@intBenutzer_ID			int				= 0
		

AS


DECLARE	@intVER_ID						int
DECLARE	@strDE_VER_Bezeichnung_mittel	nvarchar(50)
DECLARE @strAnrede						nvarchar(50)
DECLARE @strURL							nvarchar(MAX)
DECLARE @strPersFZ_Link_ZC				nvarchar(50)
DECLARE	@strBenutzer					nvarchar(MAX)
DECLARE @strBestätigungsart				nvarchar(250)
DECLARE	@strPräp_Freizeit				nvarchar(10)
DECLARE @strText1						nvarchar(MAX)
DECLARE @strZahlungstext				nvarchar(MAX)
DECLARE @intAnzahl						int
DECLARE @intEmail_ID					int



IF	@intBenutzer_ID > 0
	BEGIN

	--Den Verband des Benutzers holen
	SELECT	@intVER_ID	= VER_ID 
	FROM	Benutzer 
	WHERE	Benutzer_ID = @intBenutzer_ID

	--Die Bezeichnung des Verbands aus den Einstellungen holen
	SELECT	@strDE_VER_Bezeichnung_mittel = DE_VER_Bezeichnung_mittel
	FROM	Datenbankeinstellungen
	WHERE	DE_VER_ID = @intVER_ID

	END


--Zuerst die Benutzersignatur holen
IF	@intBenutzer_ID > 0
	SELECT @strBenutzer = [dbo].[Benutzersignatur](@intBenutzer_ID, 1)

--Fehlt die Signatur, einen leeren Text verwenden, damit der Mailtext nicht NULL wird
SET @strBenutzer = ISNULL(@strBenutzer, '')




-- Teilnehmer-, Mitarbeiter- oder sonstige Liste einer Freizeit an den Freizeitleiter
-- (Bericht 10, 74 und 75 haben eigene Blöcke weiter unten)
IF	@intBericht > 0 AND @intBericht < 99 AND @intBericht NOT IN (10, 74, 75)

	BEGIN

	IF	@intBericht > 0 AND @intBericht < 50
		SET @strText1 = 'Teilnehmerliste'

	IF	@intBericht = 50
		SET @strText1 = 'Freizeitübersicht'

	IF	@intBericht > 50 AND @intBericht < 70
		SET @strText1 = 'Mitarbeiterliste'

	IF	@intBericht = 71
		SET @strText1 = 'Finanzübersicht'

	IF	@intBericht = 72
		SET @strText1 = 'Buchungsliste EÜR'

	IF	@intBericht = 73
		SET @strText1 = 'Workshopübersicht'

	IF	@intBericht = 77
		SET @strText1 = 'Freizeitstatistik'

	IF	@intBericht = 79
		SET @strText1 = 'Liste mit dem Belegungsstand einer Freizeitoption'

	IF	@intBericht = 82
		SET @strText1 = 'Freizeitstatistik (Verteilung nach Verbänden)'



	-- Jetzt weitere Variablen & Betreff bestimmen
	SELECT		@strAnrede = dbo.Anrede(@intID, 2) + ' ' + Pers_Vorname FROM Personen P INNER JOIN PersFZ PFZ ON P.Pers_ID = PFZ.Pers_ID WHERE PersFZ_ID = @intID

	-- Text zusammenstellen
	SELECT	@strMailtext =	'<html><title>' + @strText1 + ' für Freizeitleiter</title>' + 
							'<style type="text/css">body { background-color:#FFFFFF; margin-left:10px; } p,li,td { font-size:85%; line-height:100%; font-family:Arial,sans-serif; }</style></head><BODY><p>' +
							'<font face="Arial" size="2"><u><b>' + @strAnrede + ',</b></u><br><br>' + 
							'im Anhang erhältst Du die aktuelle ' + @strText1 + ' für ' + ISNULL(FZ_Titel_Geschlecht, 'die/der/das')  + ' ' + FZ_Titel + ' in ' + FZ_Ort + '. ' +
							
							'Derzeit ' + (CASE WHEN Count(CASE WHEN TN.PersFZ_Status_Person < 300 then 1 End) = 1 THEN 'ist ein ' ELSE 'sind ' +
								Convert(nvarchar, Count(CASE WHEN TN.PersFZ_Status_Person < 300 then 1 End)) END) + ' Teilnehmer angemeldet.<br><br>' + 
							
							'Für die Freizeit ' + (CASE WHEN Count(CASE WHEN TN.PersFZ_Status_Person >= 300 then 1 End) = 1 THEN 'ist ein ' ELSE 'sind ' +
								Convert(nvarchar, Count(CASE WHEN TN.PersFZ_Status_Person >= 300 then 1 End)) END) + ' Mitarbeiter eingetragen. ' + 
							
							(CASE WHEN FZ_Führungszeugnis_erforderlich = 1 THEN 
								(CASE WHEN (Count(CASE WHEN TN.PersFZ_Status_Person >= 300 then 1 End) - Count(CASE WHEN FÜZ.FÜZ_ID > 0 then 1 End)) > 0 THEN
									(	CASE WHEN (Count(CASE WHEN TN.PersFZ_Status_Person >= 300 then 1 End) - Count(CASE WHEN FÜZ.FÜZ_ID > 0 then 1 End)) = 1 THEN
												'<b>Davon hat einer noch <u>kein</u> Führungszeugnis vorgelegt.</b> ' + 
														(CASE WHEN @intBericht = 50 OR @intBericht = 55 then 'Wer noch fehlt, siehst Du in der beigefügten Mitarbeiterliste.' ELSE '' END)
											ELSE
											(	'<b>Davon haben ' + Convert(nvarchar, Count(CASE WHEN TN.PersFZ_Status_Person >= 300 then 1 End) - Count(CASE WHEN FÜZ.FÜZ_ID > 0 then 1 End)) + 
												' noch <u>kein</u> Führungszeugnis vorgelegt.</b> ' + 
														(CASE WHEN @intBericht = 50 OR @intBericht = 55 then 'Wer noch fehlt, siehst Du in der beigefügten Mitarbeiterliste.' ELSE '' END)
											) 
											END
									) ELSE '' END) ELSE '' END) + 							
							
							'<br><br><br>Viele Grüße<br><br>' + @strBenutzer + 
								(CASE WHEN @intBericht = 50 THEN '<br><br><br>PS: falls der E-Mail keine Teilnehmerliste beigefügt ist, so war diese Listen noch leer und wurde daher nicht mit verschickt' ELSE '' END) +
							'</font></p></BODY></html>',

			@strBetreff =	@strText1 + ' für ' + ISNULL(FZ_Titel_Geschlecht, 'die/der/das')  + ' ' + FZ_Titel + ' in ' + FZ_Ort,

			@strBestätigungsart = @strText1 + ' für FZ-Leiter,' + 'PersFZ_ID ' + CONVERT(nvarchar, @intID) + ',' + Kat2.Kat_Klartext + ',' + FZ_Titel + ', ' + 'FZ-ID ' + CONVERT(nvarchar, F.FZ_ID)
	
	FROM	PersFZ PFZ

			INNER JOIN
			Freizeiten F	ON	F.FZ_ID = PFZ.FZ_ID

			LEFT OUTER JOIN
			dbo.Katalogwerte Kat2	ON	Kat_Schlüssel = 2
									AND	Kat_Wert = F.FZ_Art
			
			LEFT OUTER JOIN
			PersFZ TN		ON	F.FZ_ID = TN.FZ_ID
							AND	TN.PersFZ_Absage = 0
							AND TN.PersFZ_Stornierung = 0
							AND	TN.PersFZ_Warteliste = 0
			
			LEFT OUTER JOIN
			Personen P		ON	TN.Pers_ID = P.Pers_ID
							AND	TN.PersFZ_Status_Person >= 300

			LEFT OUTER JOIN
			(SELECT * FROM Führungszeugnisse	WHERE		FÜZ_72a_Abs1_SGB_8 = 0
															AND DATEDIFF(dd, FÜZ_Ausstellungsdatum, GETDATE()) < 1825) AS FÜZ ON P.Pers_ID = FÜZ.Pers_ID
															
			WHERE	PFZ.PersFZ_ID = @intID

					AND

					((FÜZ_ID IS NULL) OR
					(FÜZ_Ausstellungsdatum = (	SELECT		MAX(FÜZ_Ausstellungsdatum) AS Expr1
															FROM	(SELECT * FROM Führungszeugnisse WHERE		FÜZ_72a_Abs1_SGB_8 = 0
																											AND DATEDIFF(dd, FÜZ_Ausstellungsdatum, GETDATE()) < 1825) AS FÜZ2
															WHERE		Pers_ID = P.Pers_ID)))

			GROUP BY F.FZ_ID, FZ_Titel_Geschlecht, FZ_Titel, FZ_Ort, Kat2.Kat_Klartext, FZ_Führungszeugnis_erforderlich


	-- Empfängeradresse ermitteln
	SELECT @strEmpfänger = 	(	SELECT			Email_Adresse

								FROM			PersFZ PFZ
												
												LEFT OUTER JOIN
												Akt_Emailadresse(0, NULL, NULL, NULL) AS PE ON PE.Pers_ID = PFZ.Pers_ID 

								WHERE			PFZ.PersFZ_ID = @intID 
							
							) 
	
	-- E-Mailadresse bereinigen, falls leer
	IF @strEmpfänger = '; ' SET @strEmpfänger = NULL

	-- Ausgabe der zusammengestellten Werte
	SELECT	@intID AS Res_ID, @strBetreff AS Betreff, @strMailtext AS Mailtext, @strEmpfänger AS Empfänger,
			@strEmpfängerCC AS EmpfängerCC, @strAnlage AS Anlage, @strBestätigungsart AS Bestätigungsart


	END





-- TN-Liste einer Gruppe an den Gruppenleiter
IF	@intBericht = 10

	BEGIN

	-- Jetzt weitere Variablen & Betreff sowie die Bestätigungsart bestimmen
	SELECT		@strAnrede = [dbo].[Anrede](@intID, 4)
	                                        
	SELECT		@strBetreff			=	'Teilnehmer der Gruppe ' + Res_Titel  + ' für die Freizeit Nr. ' + CONVERT(nvarchar, F.FZ_ID) + ' in ' + FZ_Ort + ' (Stand: ' + CONVERT(nvarchar, GETDATE(), 104) + ')',
				@strBestätigungsart	=	'TN-Liste Gruppenleiter,' + 'Gruppe ID ' + CONVERT(nvarchar, @intID) + ',' + Kat2.Kat_Klartext + ',' + FZ_Titel + ', ' + 'FZ-ID ' + CONVERT(nvarchar, F.FZ_ID),
				@strPräp_Freizeit	=	[dbo].[Präp_Freizeit](F.FZ_ID)
	
	FROM		dbo.Ressourcen R 
	
				INNER JOIN 
				dbo.Freizeiten F ON R.FZ_ID = F.FZ_ID 

				LEFT OUTER JOIN
				dbo.Katalogwerte Kat2	ON	Kat_Schlüssel = 2
										AND	Kat_Wert = F.FZ_Art
	
	WHERE Res_ID = @intID



	-- Text zusammenstellen
	SELECT		@strMailtext =		(	SELECT	'<html><title>Teilnehmerliste für Gruppenleiter</title>' + 
												'<style type="text/css">body { background-color:#FFFFFF; margin-left:10px; } p,li,td { font-size:85%; line-height:100%; font-family:Arial,sans-serif; }</style></head><BODY><p>' +
												'<font face="Arial" size="2"><u><b>' + @strAnrede + ' ' + P.Pers_Vorname + ',</b></u><br><br>' + 
												'im Anhang erhältst Du die aktuelle Teilnehmerliste aller Mitglieder Deiner Gruppe "' + Res_Titel + '" ' + @strPräp_Freizeit + ' ' + 
												FZ_Titel + ' in ' + FZ_Ort + '.<br><br>' + 
												'Derzeit sind ' + Convert(nvarchar, Count(PFZ.PersFZ_ID)) + ' Gruppenmitglieder angemeldet<br><br><br>' +
												'Viele Grüße<br><br>' + @strBenutzer + '</font></p></BODY></html>'
	
										FROM	Ressourcen R
												
												INNER JOIN
												Personen P					ON R.Pers_ID = P.Pers_ID
												
												INNER JOIN 
												Freizeiten F				ON F.FZ_ID = R.FZ_ID
												
												LEFT OUTER JOIN
												PersFZRes PFR				ON R.Res_ID = PFR.Res_ID

												LEFT OUTER JOIN
												dbo.IS_Anmeldungen_Aktuell	PFZ		ON PFR.PersFZ_ID = PFZ.PersFZ_ID

										WHERE	R.Res_ID = @intID
										
										GROUP BY R.Res_ID, Res_Titel, F.FZ_ID, FZ_Titel, FZ_Ort, P.Pers_Vorname)

	-- Empfängeradresse ermitteln
	SELECT @strEmpfänger = 	(	SELECT			Email_Adresse

								FROM			Ressourcen R

												LEFT OUTER JOIN
												Akt_Emailadresse(0, NULL, NULL, NULL) AS PE ON PE.Pers_ID = R.Pers_ID 

								WHERE			R.Res_ID = @intID
							
							)
					
	
	-- E-Mailadresse bereinigen, falls leer
	IF @strEmpfänger = '; ' SET @strEmpfänger = NULL

	-- Ausgabe der zusammengestellten Werte
	SELECT	@intID AS Res_ID, @strBetreff AS Betreff, @strMailtext AS Mailtext, @strEmpfänger AS Empfänger,
			@strEmpfängerCC AS EmpfängerCC, @strAnlage AS Anlage, @strBestätigungsart AS Bestätigungsart


	RETURN
	END




-- Teilnehmer-, Mitarbeiter- oder sonstige Liste einer Freizeit an den Freizeitleiter
IF	@intBericht = 74

	BEGIN

	-- Jetzt weitere Variablen & Betreff bestimmen
	SELECT		@strAnrede = dbo.Anrede(@intID, 2) + ' ' + Pers_Vorname FROM Personen P INNER JOIN PersFZ PFZ ON P.Pers_ID = PFZ.Pers_ID WHERE PersFZ_ID = @intID

	-- Text zusammenstellen
	SELECT	@strMailtext =	'<html><title>Teilnehmerlistenanforderung für Freizeitleiter</title>' + 
							'<style type="text/css">body { background-color:#FFFFFF; margin-left:10px; } p,li,td { font-size:85%; line-height:100%; font-family:Arial,sans-serif; }</style></head><BODY><p>' +
							'<font face="Arial" size="2"><u><b>' + @strAnrede + ',</b></u><br><br>' + 
							'im Anhang erhältst Du die aktuelle Teilnehmerlistenanforderung für ' + ISNULL(FZ_Titel_Geschlecht, 'die/der/das')  + ' ' + ISNULL(FZ_Titel, '') + ' in ' + ISNULL(FZ_Ort, '') + '.<br><br>' +
							'In der beigefügten PDF sind Links hinterlegt, damit Du bei Bedarf jeweils die neuste Teilnehmerliste im gewünschten Format anfordern kannst.<br><br>' +
							'<br><br><br>Viele Grüße<br><br>' + @strBenutzer + 
							'</font></p></BODY></html>',

			@strBetreff =	'Teilnehmerlistenanforderung für ' + ISNULL(FZ_Titel_Geschlecht, 'die/der/das')  + ' ' + ISNULL(FZ_Titel, '') + ' in ' + ISNULL(FZ_Ort, ''),

			@strBestätigungsart = 'Teilnehmerlistenanforderung für FZ-Leiter,' + 'PersFZ_ID ' + CONVERT(nvarchar, @intID) + ',' + ISNULL(Kat2.Kat_Klartext, '') + ',' + ISNULL(FZ_Titel, '') + ', ' + 'FZ-ID ' + CONVERT(nvarchar, F.FZ_ID)
	
	FROM	PersFZ PFZ

			INNER JOIN
			Freizeiten F	ON	F.FZ_ID = PFZ.FZ_ID

			LEFT OUTER JOIN
			dbo.Katalogwerte Kat2	ON	Kat_Schlüssel = 2
									AND	Kat_Wert = F.FZ_Art
															
			WHERE	PFZ.PersFZ_ID = @intID

			GROUP BY F.FZ_ID, FZ_Titel_Geschlecht, FZ_Titel, FZ_Ort, Kat2.Kat_Klartext


	-- Empfängeradresse ermitteln
	SELECT @strEmpfänger = 	(	SELECT			Email_Adresse

								FROM			PersFZ PFZ
												
												LEFT OUTER JOIN
												Akt_Emailadresse(0, NULL, NULL, NULL) AS PE ON PE.Pers_ID = PFZ.Pers_ID 

								WHERE			PFZ.PersFZ_ID = @intID 
							
							) 
	
	-- E-Mailadresse bereinigen, falls leer
	IF @strEmpfänger = '; ' SET @strEmpfänger = NULL

	-- Ausgabe der zusammengestellten Werte
	SELECT	@intID AS Res_ID, @strBetreff AS Betreff, @strMailtext AS Mailtext, @strEmpfänger AS Empfänger,
			@strEmpfängerCC AS EmpfängerCC, @strAnlage AS Anlage, @strBestätigungsart AS Bestätigungsart


	END



-- Übersicht der Führungszeugnisse
IF	@intBericht = 75

	BEGIN

	-- Jetzt weitere Variablen & Betreff bestimmen
	SELECT		@strAnrede = dbo.Anrede(@intID, 2) + ' ' + Pers_Vorname FROM Personen P INNER JOIN PersFZ PFZ ON P.Pers_ID = PFZ.Pers_ID WHERE PersFZ_ID = @intID

	-- Text zusammenstellen
	SELECT	@strMailtext =	'<html><title>Übersicht der Führungszeugnisse der Mitarbeiter des </title>' + 
							'<style type="text/css">body { background-color:#FFFFFF; margin-left:10px; } p,li,td { font-size:85%; line-height:100%; font-family:Arial,sans-serif; }</style></head><BODY><p>' +
							'<font face="Arial" size="2"><u><b>' + @strAnrede + ',</b></u><br><br>' + 
							'anbei die Übersicht der Führungszeugnisse der Mitarbeiter für ' + ISNULL(FZ_Titel_Geschlecht, 'die/der/das')  + ' ' + FZ_Titel + ' in ' + FZ_Ort + '.<br><br>' +
							'In der beigefügten PDF siehst Du, welche Deiner Mitarbeiter bereits die nötigen Führungszeugnisse vorgelegt haben.<br><br>' +
							'<br><br><br>Viele Grüße<br><br>' + @strBenutzer + 
							'</font></p></BODY></html>',

			@strBetreff =	'Übersicht der Führungszeugnisse für ' + ISNULL(FZ_Titel_Geschlecht, 'die/der/das')  + ' ' + FZ_Titel + ' in ' + FZ_Ort,

			@strBestätigungsart = 'Übersicht der Führungszeugnisse,' + 'PersFZ_ID ' + CONVERT(nvarchar, @intID) + ',' + Kat2.Kat_Klartext + ',' + FZ_Titel + ', ' + 'FZ-ID ' + CONVERT(nvarchar, F.FZ_ID)
	
	FROM	PersFZ PFZ

			INNER JOIN
			Freizeiten F	ON	F.FZ_ID = PFZ.FZ_ID

			LEFT OUTER JOIN
			dbo.Katalogwerte Kat2	ON	Kat_Schlüssel = 2
									AND	Kat_Wert = F.FZ_Art
															
			WHERE	PFZ.PersFZ_ID = @intID

			GROUP BY F.FZ_ID, FZ_Titel_Geschlecht, FZ_Titel, FZ_Ort, Kat2.Kat_Klartext


	-- Empfängeradresse ermitteln
	SELECT @strEmpfänger = 	(	SELECT			Email_Adresse

								FROM			PersFZ PFZ
												
												LEFT OUTER JOIN
												Akt_Emailadresse(0, NULL, NULL, NULL) AS PE ON PE.Pers_ID = PFZ.Pers_ID 

								WHERE			PFZ.PersFZ_ID = @intID 
							
							) 
	
	-- E-Mailadresse bereinigen, falls leer
	IF @strEmpfänger = '; ' SET @strEmpfänger = NULL

	-- Ausgabe der zusammengestellten Werte
	SELECT	@intID AS Res_ID, @strBetreff AS Betreff, @strMailtext AS Mailtext, @strEmpfänger AS Empfänger,
			@strEmpfängerCC AS EmpfängerCC, @strAnlage AS Anlage, @strBestätigungsart AS Bestätigungsart


	END





-- Gemeindemitarbeiter Übersichtsblatt
IF	@intBericht = 130

	BEGIN

	SELECT		@strAnrede = [dbo].[Anrede](@intID, 2)
	
	SELECT		@strBetreff =		(	SELECT	'Aktualisierung von Gemeindemitarbeiterdaten (' +  Pers_Vorname + ' ' + Pers_Nachname + ')'
										FROM	Personen P INNER JOIN PersGmd PG ON P.Pers_ID = PG.Pers_ID WHERE PersGmd_ID = @intID)


	-- Text zusammenstellen
	SELECT		@strMailtext =		(	SELECT	'<html><title>Aktualisierung von Mitarbeiterdaten von ' + Pers_Vorname + ' ' + Pers_Nachname + ' per E-Mail versenden</title>' + 
												'<style type="text/css">body { background-color:#FFFFFF; margin-left:10px; } p,li,td { font-size:85%; line-height:100%; font-family:Arial,sans-serif; }</style></head><BODY><p>' +
												'<font face="Arial" size="2"><u><b>' + @strAnrede + ' ' + Pers_Vorname + ' ' + Pers_Nachname + ',</b></u><br><br>' + 
												'im Anhang erhältst Du das aktuelle Übersichtsblatt Deiner bei uns gespeicherten Erreichbarkeit bzw. Mitarbeiterdaten.<br><br>' + 
												'Mit dieser E-Mail wollen wir nachfragen, ob unsere Datenbank noch auf dem neusten Stand ist. ' + 
												'Insbesondere bei den Gemeindemitarbeitern ist es sehr wichtig für uns, dass unsere Newsletter und Informationen bei den richtigen Personen ankommen.<br><br>' + 
												'Damit Du keinen großen Aufwand mit der Antwort hast, haben wir im Übersichtsblatt drei Links hinterlegt. Mit einem einzigen Mausklick kannst Du uns ' + 
												'damit die Aktualität der Angaben bestätigen oder Änderungen mitteilen.<br><br>' + 
												'Vielen Dank im Voraus für Deine Unterstützung.<br><br><br>' + 
												'Viele Grüße<br><br>' + @strBenutzer + '<br><br>' + 
												'PS: Zum Öffnen des Anhangs brauchst du den kostenlosen Acrobate Reader von Adobe. Dieses Programm ist auf fast allen PCs bereits installiert. ' + 
												'Sollte es auf Deinem Rechner fehlen, so kannst du es hier kostenlos herunterladen: <a href=http://get.adobe.com/de/reader/>http://get.adobe.com/de/reader/</a>' +
												'</font></p></BODY></html>'
	
										FROM	Personen P

												INNER JOIN
												PersGmd PG ON P.Pers_ID = PG.Pers_ID

										WHERE	PersGmd_ID = @intID)

	-- Empfängeradresse ermitteln
	SELECT @strEmpfänger = 	(	SELECT			Email_Adresse

								FROM			Personen P
												
												INNER JOIN
												PersGmd PG ON P.Pers_ID = PG.Pers_ID

												LEFT OUTER JOIN
												Akt_Emailadresse(0, NULL, NULL, NULL) AS PE ON PE.Pers_ID = P.Pers_ID

								WHERE			PersGmd_ID = @intID

							)
					
	
	-- E-Mailadresse bereinigen, falls leer
	IF @strEmpfänger = '; ' SET @strEmpfänger = NULL

	-- Bestätigungsart für die E-Mailkategorisierung Bestimmen
	SELECT @strBestätigungsart = (SELECT 'Aktualisierungsabfrage,' + 'PersGmd_ID ' + CONVERT(nvarchar, @intID))


	-- Ausgabe der zusammengestellten Werte
	SELECT	@intID AS PersGmd_ID, @strBetreff AS Betreff, @strMailtext AS Mailtext, @strEmpfänger AS Empfänger,
			@strEmpfängerCC AS EmpfängerCC, @strAnlage AS Anlage, @strBestätigungsart AS Bestätigungsart


	END




-- Übersicht der Freizeitanmeldung
IF	@intBericht = 201

	BEGIN

	SELECT @strMailtext As Ausgabetext

   
	RETURN

	END





-- Freizeitanmeldung
IF	@intBericht = 203

	BEGIN

	-- Den Zahlungstext zusammenstellen
	SELECT		@strZahlungstext = 	[dbo].[Zahlungstext](@intID)


	-- Zuerst einmal den Linktext zusammenstellen - zuletzt geändert am: 13.05.2021
	SELECT	@strURL = (	SELECT	DE_Online_URL + DE_PersFZ_Link_bestätigen_URL 
						FROM	Datenbankeinstellungen D INNER JOIN Benutzer B ON B.VER_ID = D.DE_VER_ID 
						WHERE	Benutzer_ID=@intBenutzer_ID) + '?ZC='
	
	SELECT	@strPersFZ_Link_ZC = (SELECT PersFZ_Link_ZC FROM PersFZ WHERE PersFZ_ID = @intID)


	IF	@strURL <> '' AND @strURL IS NOT NULL AND @strPersFZ_Link_ZC <> '' AND @strPersFZ_Link_ZC IS NOT NULL
		
		BEGIN
		SET @strURL = @strURL + @strPersFZ_Link_ZC + '&PersFZ_ID=' + CONVERT(nvarchar, @intID)
		SET @strURL =	'Bitte klicke einfach auf den nachfolgenden Link:<br><br>' + 
						'<a href=' + CHAR(34) + @strURL + Char(34) + '>' + @strURL + '</a><br><br>' + 
						'Wir wissen dann, dass Du die E-Mail bekommen hast. <br><br>Wenn Du die E-Mail nicht bestätigst,'
		END

		ELSE

		BEGIN
		SET @strURL =	'Bitte klicke einfach auf ' + CHAR(39) + 'antworten' + CHAR(39) + ' und schicke uns damit diese E-Mail zurück. ' +
						'Wir wissen dann, dass Du die E-Mail bekommen hast. Einen Text brauchst du nicht eingeben - es geht also blitzschnell!' +
						'<br><br>Wenn wir kein Antwortemail von dir bekommen,'
		END


	-- Jetzt weitere Variablen & Betreff bestimmen
	SELECT		@strAnrede = [dbo].[Anrede](@intID, 2)


	-- Betreff, Bestätigungsart, Text zusammenstellen
	SELECT	@strBetreff =			'Anmeldebestätigung ' + dbo.Präp_Freizeit(F.FZ_ID) + ' ' + F.FZ_Titel + ' (Nr. ' + CONVERT(nvarchar, F.FZ_ID) + ') in ' + FZ_Ort,
			@strBestätigungsart	=	'Anmeldebestätigung,' + Kat2.Kat_Klartext + ',' + FZ_Titel + ', ' + 'FZ-ID ' + CONVERT(nvarchar, F.FZ_ID),
				
			@strMailtext		=	'<font face="Arial" size="2"><u><b>' + @strAnrede + ' ' + Pers_Vorname + ' ' + Pers_Nachname + ',</b></u><br><br>wir haben ' + 
									(CASE WHEN ISDATE(PersFZ_Anmeldedatum) = 1 THEN 'am <b>' + CONVERT(nvarchar, PersFZ_Anmeldedatum, 104) + '</b> ' ELSE '' END) +
									'Deine Anmeldung zur Freizeit Nr. <b>' + CONVERT(nvarchar, F.FZ_ID) + '</b> vom ' + CONVERT(nvarchar, FZ_Beginn, 104) + 
									' bis ' + CONVERT(nvarchar, FZ_Ende, 104) + ' in ' + FZ_Ort + ' erhalten. ' + 
									'Schön, dass Du mit dabei bist! ' + @strZahlungstext + '<br><br>' + 
									'Anbei schicken wir Dir die Anmeldebestätigung ' + 
									'als E-Mailanhang. ' + @strURL + ' dann schicken wir automatisch in zwei Wochen die schriftliche ' + 
									'Anmeldebestätigung los. Das gilt natürlich auch, wenn du auf jeden Fall eine Bestätigung per Post haben willst! <br><br>' + 
									'Viele Grüße<br><br>' + @strBenutzer + '</font></p></BODY></html>'
	
	FROM	PersFZ PFZ
												
			INNER JOIN 
			Freizeiten F ON F.FZ_ID = PFZ.FZ_ID
												
			INNER JOIN
			Personen P ON P.Pers_ID = PFZ.Pers_ID

			LEFT OUTER JOIN
			dbo.Katalogwerte Kat2	ON	Kat_Schlüssel = 2
									AND	Kat_Wert = F.FZ_Art

	WHERE	PersFZ_ID = @intID


	-- Empfängeradresse ermitteln
	SELECT @strEmpfänger = 	(	SELECT			Email_Adresse

								FROM			PersFZ PFZ
			
												LEFT OUTER JOIN
												Akt_Emailadresse(0, NULL, NULL, NULL) AS PE ON PE.Pers_ID = PFZ.Pers_ID

								WHERE			PFZ.PersFZ_ID = @intID 
					
							) 
	
	-- E-Mailadresse bereinigen, falls leer
	IF @strEmpfänger = '; ' SET @strEmpfänger = NULL

	-- Ausgabe der zusammengestellten Werte
	SELECT	@intID AS PersFZ_ID, @strBetreff AS Betreff, @strMailtext AS Mailtext, @strEmpfänger AS Empfänger,
			@strEmpfängerCC AS EmpfängerCC, @strAnlage AS Anlage, @strBestätigungsart AS Bestätigungsart


	END



-- Verbindliche Anmeldung zu einer Freizeit
IF	@intBericht = 204

	BEGIN

	-- Jetzt weitere Variablen & Betreff bestimmen
	SELECT		@strAnrede = [dbo].[Anrede](@intID, 2)
	                                        
	SELECT		@strText1	=		(	SELECT CASE WHEN PersFZ_Status_Person >= 300 THEN 'als Mitarbeiter ' ELSE '' END
										FROM	Freizeiten F INNER JOIN PersFZ PFZ ON F.FZ_ID = PFZ.FZ_ID WHERE PersFZ_ID = @intID)
	
	-- Text zusammenstellen
	SELECT	@strMailtext			=	'<font face="Arial" size="2"><u><b>' + @strAnrede + ' ' + Pers_Vorname + ' ' + Pers_Nachname + ',</b></u><br><br>' + 
										'mit dem beigefügten Formular kannst Du Dich verbindlich '  + @strText1 +
										'zur Freizeit Nr. <b>' + CONVERT(nvarchar, F.FZ_ID) + '</b> vom ' + CONVERT(nvarchar, FZ_Beginn, 104) + 
										' bis ' + CONVERT(nvarchar, FZ_Ende, 104) + ' in ' + FZ_Ort + ' anmelden.<br><br>' + 
										'Viele Grüße<br><br>' + @strBenutzer + '</font></p></BODY></html>',

			@strBetreff				=	'Schriftliche Anmeldung ' + dbo.Präp_Freizeit(F.FZ_ID) + ' ' + F.FZ_Titel + ' (Nr. ' + CONVERT(nvarchar, F.FZ_ID) + ') in ' + FZ_Ort,

			@strBestätigungsart		=	'Verbindliche Anmeldung,' + Kat2.Kat_Klartext + ',' + FZ_Titel + ', ' + 'FZ-ID ' + CONVERT(nvarchar, F.FZ_ID) 
	
	FROM	PersFZ PFZ
			
			INNER JOIN 
			Freizeiten F ON F.FZ_ID = PFZ.FZ_ID
			
			INNER JOIN
			Personen P ON P.Pers_ID = PFZ.Pers_ID

			LEFT OUTER JOIN
			dbo.Katalogwerte Kat2	ON	Kat_Schlüssel = 2
									AND	Kat_Wert = F.FZ_Art

	WHERE	PersFZ_ID = @intID


	-- Empfängeradresse ermitteln
	SELECT @strEmpfänger = 	(	SELECT			Email_Adresse

								FROM			PersFZ PFZ
			
												LEFT OUTER JOIN
												Akt_Emailadresse(0, NULL, NULL, NULL) AS PE ON PE.Pers_ID = PFZ.Pers_ID

								WHERE			PFZ.PersFZ_ID = @intID 
					
							) 
	
	-- E-Mailadresse bereinigen, falls leer
	IF @strEmpfänger = '; ' SET @strEmpfänger = NULL


	-- Ausgabe der zusammengestellten Werte
	SELECT	@intID AS PersFZ_ID, @strBetreff AS Betreff, @strMailtext AS Mailtext, @strEmpfänger AS Empfänger,
			@strEmpfängerCC AS EmpfängerCC, @strAnlage AS Anlage, @strBestätigungsart AS Bestätigungsart


	END



-- Elternbestätigung anfordern
IF	@intBericht = 205

	BEGIN

	-- Jetzt weitere Variablen & Betreff bestimmen
	SELECT		@strAnrede = [dbo].[Anrede](@intID, 2)

	SELECT		@strText1	=		(	SELECT CASE WHEN PersFZ_Status_Person >= 300 THEN 'als Mitarbeiter ' ELSE '' END
										FROM	Freizeiten F INNER JOIN PersFZ PFZ ON F.FZ_ID = PFZ.FZ_ID WHERE PersFZ_ID = @intID)

	-- Text zusammenstellen
	SELECT	@strMailtext					=	'<font face="Arial" size="2"><u><b>' + @strAnrede + ' ' + Pers_Vorname + ' ' + Pers_Nachname + ',</b></u><br><br>wir haben ' + 
												(CASE WHEN ISDATE(PersFZ_Anmeldedatum) = 1 THEN 'am <b>' + CONVERT(nvarchar, PersFZ_Anmeldedatum, 104) + '</b> ' ELSE '' END) +
												'Deine Anmeldung ' + @strText1 + 'zur Freizeit Nr. <b>' + CONVERT(nvarchar, F.FZ_ID) + '</b> vom ' + CONVERT(nvarchar, FZ_Beginn, 104) + 
												' bis ' + CONVERT(nvarchar, FZ_Ende, 104) + ' in ' + FZ_Ort + ' erhalten. ' + 
												'Schön, dass Du mit dabei bist!<br><br>Da Du bis zum Beginn der Freizeit noch minderjährig bist, brauchen wir dringend ' + 
												'eine Bestätigung Deiner Eltern oder Erziehungsberechtigten, dass Du ' + @strText1 + 'mit auf die Freizeit fahren darfst. ' +
												'Ohne diese Bestätigung ist Deine Anmeldung noch nicht abgeschlossen.<br><br>' + 
												'Bitte lass Deine Eltern oder Erziehungsberechtigten die beigefügte Bestätigung unterschreiben und schicke sie dann so schnell wie möglich an uns zurück. ' + 
												'Es reicht natürlich auch, wenn Ihr die unterschriebene Bestätigung einfach an unser Büro faxt oder eingescannt per E-Mail schickt.<br><br><br>' + 
												'Viele Grüße<br><br>' + @strBenutzer + '</font></p></BODY></html>',

			@strBetreff						=	'Anmeldung ' + @strText1 + dbo.Präp_Freizeit(F.FZ_ID) + ' ' + F.FZ_Titel + ' (Nr. ' + CONVERT(nvarchar, F.FZ_ID) + ') in ' + FZ_Ort + ' - fehlende Elternbestätigung für ' + Pers_Vorname + ' ' + Pers_Nachname,
			
			@strBestätigungsart				=	'Anforderung Elternbestätigung,' + Kat2.Kat_Klartext + ',' + FZ_Titel + ', ' + 'FZ-ID ' + CONVERT(nvarchar, F.FZ_ID)

	FROM	PersFZ PFZ
			
			INNER JOIN 
			Freizeiten F ON F.FZ_ID = PFZ.FZ_ID
			
			INNER JOIN
			Personen P ON P.Pers_ID = PFZ.Pers_ID

			LEFT OUTER JOIN
			dbo.Katalogwerte Kat2	ON	Kat_Schlüssel = 2
									AND	Kat_Wert = F.FZ_Art

	WHERE	PersFZ_ID = @intID


	-- Empfängeradresse ermitteln
	SELECT @strEmpfänger = 	(	SELECT			Email_Adresse

								FROM			PersFZ PFZ
			
												LEFT OUTER JOIN
												Akt_Emailadresse(0, NULL, NULL, NULL) AS PE ON PE.Pers_ID = PFZ.Pers_ID

								WHERE			PFZ.PersFZ_ID = @intID 
					
							) 
	
	-- E-Mailadresse bereinigen, falls leer
	IF @strEmpfänger = '; ' SET @strEmpfänger = NULL


	-- Ausgabe der zusammengestellten Werte
	SELECT	@intID AS PersFZ_ID, @strBetreff AS Betreff, @strMailtext AS Mailtext, @strEmpfänger AS Empfänger,
			@strEmpfängerCC AS EmpfängerCC, @strAnlage AS Anlage, @strBestätigungsart AS Bestätigungsart


	END




-- Elternbestätigung anmahnen
IF	@intBericht = 206

	BEGIN

	-- Jetzt weitere Variablen & Betreff bestimmen
	SELECT		@strAnrede = [dbo].[Anrede](@intID, 2)

	SELECT		@strText1	=		(	SELECT CASE WHEN PersFZ_Status_Person >= 300 THEN 'als Mitarbeiter ' ELSE '' END
										FROM	Freizeiten F INNER JOIN PersFZ PFZ ON F.FZ_ID = PFZ.FZ_ID WHERE PersFZ_ID = @intID)

	-- Text zusammenstellen
	SELECT		@strMailtext				=	'<font face="Arial" size="2"><u><b>' + @strAnrede + ' ' + Pers_Vorname + ' ' + Pers_Nachname + ',</b></u><br><br>' + 
												'Deine Anmeldung ' + @strText1 + 'zur Freizeit Nr. <b>' + CONVERT(nvarchar, F.FZ_ID) + '</b> vom ' + CONVERT(nvarchar, FZ_Beginn, 104) + 
												' bis ' + CONVERT(nvarchar, FZ_Ende, 104) + ' in ' + FZ_Ort + ' liegt nun schon einige Zeit zurück.<br><br>' + 
												'Da Du bis zum Beginn der Freizeit noch minderjährig bist, brauchen wir dringend ' + 
												'eine Bestätigung Deiner Eltern oder Erziehungsberechtigten, dass Du ' + @strText1 + 'mit auf die Freizeit fahren darfst.<br><br>' +
												(CASE WHEN PersFZ_Elternbestätigung_angefordert_am IS NULL THEN '' ELSE 'Das Anmeldeformular haben wir Dir schon einmal am ' +
												CONVERT(nvarchar, PersFZ_Elternbestätigung_angefordert_am, 104) + ' zugeschickt. Zur Sicherheit fügen wir es Dir noch einmal als Anlage dieses Schreibens zu. ' END) +
												(SELECT CASE WHEN PersFZ_Status_Person >= 300 THEN 'Ohne die unterschriebene Bestätigung kannst Du leider nicht als Mitarbeiter mit zur Freizeit kommen!<br><br>'
												ELSE 'Ohne die unterschriebene Bestätigung ist Deine Anmeldung leider noch nicht abgeschlossen und wir behalten uns vor, den ' +
												'Platz auf der Freizeit anderweitig zu vergeben.<br><br>' END) + 
												'Darum ist es ganz wichtig, dass Deine Eltern oder Erziehungsberechtigten die beigefügte Bestätigung unterschreiben und sie dann so schnell wie ' +
												'möglich an uns zurückschicken. Es reicht natürlich auch, wenn Ihr die unterschriebene Bestätigung einfach an unser Büro faxt oder eingescannt per E-Mail schickt.<br><br>' +
												'Viele Grüße<br><br>' + @strBenutzer + '</font></p></BODY></html>',

				@strBetreff					=	'Anmeldung ' + @strText1 + dbo.Präp_Freizeit(F.FZ_ID) + ' ' + F.FZ_Titel + ' (Nr. ' + CONVERT(nvarchar, F.FZ_ID) + ') in ' + FZ_Ort + ' - fehlende Elternbestätigung für ' + Pers_Vorname + ' ' + Pers_Nachname,

				@strBestätigungsart			=	'Mahnung Elternbestätigung,' + Kat2.Kat_Klartext + ',' + FZ_Titel + ', ' + 'FZ-ID ' + CONVERT(nvarchar, F.FZ_ID) 

	
	FROM	PersFZ PFZ
	
			INNER JOIN 
			Freizeiten F ON F.FZ_ID = PFZ.FZ_ID

			INNER JOIN
			Personen P ON P.Pers_ID = PFZ.Pers_ID

			LEFT OUTER JOIN
			dbo.Katalogwerte Kat2	ON	Kat_Schlüssel = 2
									AND	Kat_Wert = F.FZ_Art
			
	WHERE	PersFZ_ID = @intID


	-- Empfängeradresse ermitteln
	SELECT @strEmpfänger = 	(	SELECT			Email_Adresse

								FROM			PersFZ PFZ
			
												LEFT OUTER JOIN
												Akt_Emailadresse(0, NULL, NULL, NULL) AS PE ON PE.Pers_ID = PFZ.Pers_ID

								WHERE			PFZ.PersFZ_ID = @intID 
					
							) 
	
	-- E-Mailadresse bereinigen, falls leer
	IF @strEmpfänger = '; ' SET @strEmpfänger = NULL

	-- Ausgabe der zusammengestellten Werte
	SELECT	@intID AS PersFZ_ID, @strBetreff AS Betreff, @strMailtext AS Mailtext, @strEmpfänger AS Empfänger,
			@strEmpfängerCC AS EmpfängerCC, @strAnlage AS Anlage, @strBestätigungsart AS Bestätigungsart


	END




-- Anmeldebestätigung Warteliste
IF	@intBericht = 207

	BEGIN

	-- Jetzt weitere Variablen & Betreff bestimmen
	SELECT		@strAnrede = [dbo].[Anrede](@intID, 2)
	
	-- Anzahl der Personen auf der WL ohne den TN selbst bestimmen
	SELECT		@intAnzahl =		(	SELECT	COUNT(PF.PersFZ_ID)
										FROM	PersFZ PFZ
												INNER JOIN
												PersFZ PF ON PFZ.FZ_ID = PF.FZ_ID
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
                                                    'bekommst du von uns automatisch die Mitteilung, dass Du doch noch mitfahren kannst.<br><br>'
										WHEN 1 THEN ' Vor dir steht noch eine Person auf der Warteliste. Falls sich zwei andere Teilnehmer abmelden, ' +
                                                    'bekommst Du von uns automatisch die Mitteilung, dass Du doch noch mitfahren kannst.<br><br>'
										ELSE		' Vor dir stehen noch ' + CONVERT(nvarchar, @intAnzahl) + ' Personen auf der Warteliste. Falls sich noch mehrere Teilnehmer abmelden, ' +
                                                    'bekommst Du von uns automatisch die Mitteilung, dass Du doch noch mitfahren kannst.<br><br>' END)
            

	-- Text zusammenstellen
	SELECT		@strMailtext				=	'<font face="Arial" size="2"><u><b>' + @strAnrede + ' ' + Pers_Vorname + ' ' + Pers_Nachname + ',</b></u><br><br>wir haben ' + 
												(CASE WHEN ISDATE(PersFZ_Anmeldedatum) = 1 THEN 'am <b>' + CONVERT(nvarchar, PersFZ_Anmeldedatum, 104) + '</b> ' ELSE '' END) +
												'Deine Anmeldung zur Freizeit Nr. <b>' + CONVERT(nvarchar, F.FZ_ID) + '</b> vom ' + CONVERT(nvarchar, FZ_Beginn, 104) + 
												' bis ' + CONVERT(nvarchar, FZ_Ende, 104) + ' in ' + FZ_Ort + ' erhalten.<br><br>' +  
												'Leider ist die Freizeit schon komplett voll. <b>Wir haben Dich deshalb auf die Warteliste gesetzt.</b>' + @strText1 +
												'Neben der vollen Freizeit haben wir aber möglicherweise noch andere Angebote für Deine Altersgruppe - wenn du Interesse ' +
												'daran hast, dann schick uns einfach ein kurzes Email - wir schreiben Dir dann, wo noch ein Platz ' +
												'frei ist!<br><br>Es tut mir leid, dass wir Dir keine bessere Nachricht zuschicken können.<br><br>' +
												'Viele Grüße<br><br>' + @strBenutzer + '</font></p></BODY></html>',

				@strBetreff					=	'Warteliste der Freizeit Nr.  ' + CONVERT(nvarchar, F.FZ_ID) + ' in ' + FZ_Ort + ' - Anmeldung von: ' + Pers_Vorname + ' ' + Pers_Nachname,

				@strBestätigungsart			=	'Bestätigung Warteliste,' + Kat2.Kat_Klartext + ',' + FZ_Titel + ', ' + 'FZ-ID ' + CONVERT(nvarchar, F.FZ_ID)

	FROM	PersFZ PFZ
												
			INNER JOIN 
			Freizeiten F ON F.FZ_ID = PFZ.FZ_ID
												
			INNER JOIN
			Personen P ON P.Pers_ID = PFZ.Pers_ID

			LEFT OUTER JOIN
			dbo.Katalogwerte Kat2	ON	Kat_Schlüssel = 2
									AND	Kat_Wert = F.FZ_Art

			WHERE	PersFZ_ID = @intID



	-- Empfängeradresse ermitteln
	SELECT @strEmpfänger = 	(	SELECT			Email_Adresse

								FROM			PersFZ PFZ
			
												LEFT OUTER JOIN
												Akt_Emailadresse(0, NULL, NULL, NULL) AS PE ON PE.Pers_ID = PFZ.Pers_ID

								WHERE			PFZ.PersFZ_ID = @intID 
					
							) 
	
	-- E-Mailadresse bereinigen, falls leer
	IF @strEmpfänger = '; ' SET @strEmpfänger = NULL



	-- Ausgabe der zusammengestellten Werte
	SELECT	@intID AS PersFZ_ID, @strBetreff AS Betreff, @strMailtext AS Mailtext, @strEmpfänger AS Empfänger,
			@strEmpfängerCC AS EmpfängerCC, @strAnlage AS Anlage, @strBestätigungsart AS Bestätigungsart


	END



-- Anmeldebestätigung Event + Elternbestätigung
IF	@intBericht = 208

	BEGIN

	-- Zuerst einmal den Linktext zusammenstellen - zuletzt geändert am: 13.05.2021
	SELECT	@strURL = (	SELECT	DE_Online_URL + DE_PersFZ_Link_bestätigen_URL 
						FROM	Datenbankeinstellungen D INNER JOIN Benutzer B ON B.VER_ID = D.DE_VER_ID 
						WHERE	Benutzer_ID=@intBenutzer_ID) + '?ZC='
	
	
	SELECT	@strPersFZ_Link_ZC = (SELECT PersFZ_Link_ZC FROM PersFZ WHERE PersFZ_ID = @intID)


	IF	@strURL <> '' AND @strURL IS NOT NULL AND @strPersFZ_Link_ZC <> '' AND @strPersFZ_Link_ZC IS NOT NULL
		
		BEGIN
		SET @strURL = @strURL + @strPersFZ_Link_ZC + '&PersFZ_ID=' + CONVERT(nvarchar, @intID)
		SET @strURL =	'Bitte klicke einfach auf den nachfolgenden Link:<br><br><a href=' + CHAR(34) + 
						@strURL + Char(34) + '>' + @strURL + '</a><br><br>Wir wissen dann, dass Du die E-Mail bekommen hast.<br><br>'
		END

		ELSE

		BEGIN
		SET @strURL =	'<br><br>'
		END


	-- Jetzt weitere Variablen & Betreff bestimmen
	SELECT		@strAnrede = [dbo].[Anrede](@intID, 2)

	-- Text zusammenstellen
	SELECT		@strMailtext			=		'<font face="Arial" size="2"><u><b>' + @strAnrede + ' ' + Pers_Vorname + ' ' + Pers_Nachname + ',</b></u><br><br>wir haben ' + 
												(CASE WHEN ISDATE(PersFZ_Anmeldedatum) = 1 THEN 'am <b>' + CONVERT(nvarchar, PersFZ_Anmeldedatum, 104) + '</b> ' ELSE '' END) +
												'Deine Anmeldung zur Freizeit Nr. <b>' + CONVERT(nvarchar, F.FZ_ID) + '</b> vom ' + CONVERT(nvarchar, FZ_Beginn, 104) + 
												' bis ' + CONVERT(nvarchar, FZ_Ende, 104) + ' in ' + FZ_Ort + ' erhalten. ' + 
												'Schön, dass Du mit dabei bist!<br><br>Anbei schicken wir Dir die Anmeldebestätigung ' + 
												'als E-Mailanhang. ' + @strURL + 'Da Du am ' + CONVERT(nvarchar, FZ_Beginn, 104) + ' noch nicht volljährig bist, brauchen wir außerdem die Bestätigung Deiner Eltern oder Erziehungsberechtigen, dass du nach ' +
												FZ_Ort + ' fahren darfst. Bitte bring daher die beigefügte Elternbestätigung unterschrieben mit ' + dbo.Präp_Freizeit(F.FZ_ID) + F.FZ_Titel + '.<br><br>' + 
												'Viele Grüße<br><br>' + @strBenutzer + '</font></p></BODY></html>',
				
				@strBetreff				=		'Anmeldebestätigung ' + dbo.Präp_Freizeit(F.FZ_ID) + ' ' + F.FZ_Titel + ' in ' + FZ_Ort,
	
				@strBestätigungsart		=		'Anmeldebestätigung,' + Kat2.Kat_Klartext + ',' + FZ_Titel + ', ' + 'FZ-ID ' + CONVERT(nvarchar, F.FZ_ID)


	FROM	PersFZ PFZ
	
			INNER JOIN 
			Freizeiten F ON F.FZ_ID = PFZ.FZ_ID
		
			INNER JOIN
			Personen P ON P.Pers_ID = PFZ.Pers_ID

			LEFT OUTER JOIN
			dbo.Katalogwerte Kat2	ON	Kat_Schlüssel = 2
									AND	Kat_Wert = F.FZ_Art

	WHERE	PersFZ_ID = @intID


	-- Empfängeradresse ermitteln
	SELECT @strEmpfänger = 	(	SELECT			Email_Adresse

								FROM			PersFZ PFZ
			
												LEFT OUTER JOIN
												Akt_Emailadresse(0, NULL, NULL, NULL) AS PE ON PE.Pers_ID = PFZ.Pers_ID

								WHERE			PFZ.PersFZ_ID = @intID 
					
							) 
	
	-- E-Mailadresse bereinigen, falls leer
	IF @strEmpfänger = '; ' SET @strEmpfänger = NULL

	-- Ausgabe der zusammengestellten Werte
	SELECT	@intID AS PersFZ_ID, @strBetreff AS Betreff, @strMailtext AS Mailtext, @strEmpfänger AS Empfänger,
			@strEmpfängerCC AS EmpfängerCC, @strAnlage AS Anlage, @strBestätigungsart AS Bestätigungsart


	END



-- Anmeldebestätigung Event + Barzahlung
IF	@intBericht = 209

	BEGIN

	-- Zuerst einmal den Linktext zusammenstellen - zuletzt geändert am: 13.05.2021
	SELECT	@strURL = (	SELECT	DE_Online_URL + DE_PersFZ_Link_bestätigen_URL 
						FROM	Datenbankeinstellungen D INNER JOIN Benutzer B ON B.VER_ID = D.DE_VER_ID 
						WHERE	Benutzer_ID=@intBenutzer_ID) + '?ZC='
	
	SELECT	@strPersFZ_Link_ZC = (SELECT PersFZ_Link_ZC FROM PersFZ WHERE PersFZ_ID = @intID)


	IF	@strURL <> '' AND @strURL IS NOT NULL AND @strPersFZ_Link_ZC <> '' AND @strPersFZ_Link_ZC IS NOT NULL
		
		BEGIN
		SET @strURL = @strURL + @strPersFZ_Link_ZC + '&PersFZ_ID=' + CONVERT(nvarchar, @intID)
		SET @strURL =	'Bitte klicke einfach auf den nachfolgenden Link:<br><br><a href=' + CHAR(34) + 
						@strURL + Char(34) + '>' + @strURL + '</a><br><br>Wir wissen dann, dass Du die E-Mail bekommen hast.<br><br>'
		END

		ELSE

		BEGIN
		SET @strURL =	'<br><br>'
		END


	-- Jetzt weitere Variablen & Betreff bestimmen
	SELECT		@strAnrede = [dbo].[Anrede](@intID, 2)

	-- Text zusammenstellen
	SELECT		@strMailtext				=	'<font face="Arial" size="2"><u><b>' + @strAnrede + ' ' + Pers_Vorname + ' ' + Pers_Nachname + ',</b></u><br><br>wir haben ' + 
												(CASE WHEN ISDATE(PersFZ_Anmeldedatum) = 1 THEN 'am <b>' + CONVERT(nvarchar, PersFZ_Anmeldedatum, 104) + '</b> ' ELSE '' END) +
												'Deine Anmeldung zur Freizeit Nr. <b>' + CONVERT(nvarchar, F.FZ_ID) + '</b> vom ' + CONVERT(nvarchar, FZ_Beginn, 104) + 
												' bis ' + CONVERT(nvarchar, FZ_Ende, 104) + ' in ' + FZ_Ort + ' erhalten. ' + 
												'Schön, dass Du mit dabei bist!<br><br>Anbei schicken wir Dir die Anmeldebestätigung als E-Mailanhang. ' + @strURL +  
												'Viele Grüße<br><br>' + @strBenutzer + '</font></p></BODY></html>',

				@strBetreff					=	'Anmeldebestätigung ' + dbo.Präp_Freizeit(F.FZ_ID) + ' ' + F.FZ_Titel + ' in ' + FZ_Ort,

				@strBestätigungsart			=	'Anmeldebestätigung,' + Kat2.Kat_Klartext + ',' + FZ_Titel + ', ' + 'FZ-ID ' + CONVERT(nvarchar, F.FZ_ID)
	
	
	FROM	PersFZ PFZ
												
			INNER JOIN 
			Freizeiten F ON F.FZ_ID = PFZ.FZ_ID
			
			INNER JOIN
			Personen P ON P.Pers_ID = PFZ.Pers_ID

			LEFT OUTER JOIN
			dbo.Katalogwerte Kat2	ON	Kat_Schlüssel = 2
									AND	Kat_Wert = F.FZ_Art

	WHERE	PersFZ_ID = @intID


	-- Empfängeradresse ermitteln
	SELECT @strEmpfänger = 	(	SELECT			Email_Adresse

								FROM			PersFZ PFZ
			
												LEFT OUTER JOIN
												Akt_Emailadresse(0, NULL, NULL, NULL) AS PE ON PE.Pers_ID = PFZ.Pers_ID

								WHERE			PFZ.PersFZ_ID = @intID 
					
							) 
	

	-- E-Mailadresse bereinigen, falls leer
	IF @strEmpfänger = '; ' SET @strEmpfänger = NULL

	-- Ausgabe der zusammengestellten Werte
	SELECT	@intID AS PersFZ_ID, @strBetreff AS Betreff, @strMailtext AS Mailtext, @strEmpfänger AS Empfänger,
			@strEmpfängerCC AS EmpfängerCC, @strAnlage AS Anlage, @strBestätigungsart AS Bestätigungsart


	END


-- Anmeldebestätigung Event + Überweisung + Elternbestätigung
IF	@intBericht = 210

	BEGIN

	-- Zuerst einmal den Linktext zusammenstellen - zuletzt geändert am: 13.05.2021
	SELECT	@strURL = (	SELECT	DE_Online_URL + DE_PersFZ_Link_bestätigen_URL 
						FROM	Datenbankeinstellungen D INNER JOIN Benutzer B ON B.VER_ID = D.DE_VER_ID 
						WHERE Benutzer_ID=@intBenutzer_ID) + '?ZC='
	
	SELECT	@strPersFZ_Link_ZC = (SELECT PersFZ_Link_ZC FROM PersFZ WHERE PersFZ_ID = @intID)


	IF	@strURL <> '' AND @strURL IS NOT NULL AND @strPersFZ_Link_ZC <> '' AND @strPersFZ_Link_ZC IS NOT NULL
		
		BEGIN
		SET @strURL = @strURL + @strPersFZ_Link_ZC + '&PersFZ_ID=' + CONVERT(nvarchar, @intID)
		SET @strURL =	'Bitte klicke einfach auf den nachfolgenden Link:<br><br><a href=' + CHAR(34) + 
						@strURL + Char(34) + '>' + @strURL + '</a><br><br>Wir wissen dann, dass Du die E-Mail bekommen hast.<br><br>'
		END

		ELSE

		BEGIN
		SET @strURL =	'<br><br>'
		END


	-- Jetzt weitere Variablen & Betreff bestimmen
	SELECT		@strAnrede = [dbo].[Anrede](@intID, 2)


	-- Text zusammenstellen
	SELECT	@strMailtext				=		'<font face="Arial" size="2"><u><b>' + @strAnrede + ' ' + Pers_Vorname + ' ' + Pers_Nachname + ',</b></u><br><br>wir haben ' + 
												(CASE WHEN ISDATE(PersFZ_Anmeldedatum) = 1 THEN 'am <b>' + CONVERT(nvarchar, PersFZ_Anmeldedatum, 104) + '</b> ' ELSE '' END) +
												'Deine Anmeldung zur Freizeit Nr. <b>' + CONVERT(nvarchar, F.FZ_ID) + '</b> vom ' + CONVERT(nvarchar, FZ_Beginn, 104) + 
												' bis ' + CONVERT(nvarchar, FZ_Ende, 104) + ' in ' + FZ_Ort + ' erhalten. ' + 
												'Schön, dass Du mit dabei bist!<br><br>Anbei schicken wir Dir die Anmeldebestätigung als E-Mailanhang. ' + 
												'Bitte beachte auch die Angaben zur Bezahlung in der Bestätigung.<br><br>' + @strURL +
												'Da Du bis zum Beginn der Freizeit noch minderjährig bist, brauchen wir dringend ' + 
												'eine Bestätigung Deiner Eltern oder Erziehungsberechtigten, dass Du mit auf die Freizeit fahren darfst. ' +
												'Ohne diese Bestätigung ist Deine Anmeldung noch nicht abgeschlossen.<br><br>' + 
												'Bitte lass Deine Eltern oder Erziehungsberechtigten die beigefügte Bestätigung unterschreiben und schicke sie dann so schnell wie möglich an uns zurück. ' + 
												'Es reicht natürlich auch, wenn Ihr die unterschriebene Bestätigung einfach an unser Büro faxt oder eingescannt per E-Mail schickt.<br><br><br>' +
												'Viele Grüße<br><br>' + @strBenutzer + '</font></p></BODY></html>',

			@strBetreff					=		'Anmeldebestätigung ' + dbo.Präp_Freizeit(F.FZ_ID) + ' ' + F.FZ_Titel + ' in ' + FZ_Ort,
			
			@strBestätigungsart			=		'Anmeldebestätigung,' + Kat2.Kat_Klartext + ',' + FZ_Titel + ', ' + 'FZ-ID ' + CONVERT(nvarchar, F.FZ_ID)
				
	FROM	PersFZ PFZ
			
			INNER JOIN 
			Freizeiten F ON F.FZ_ID = PFZ.FZ_ID
			
			INNER JOIN
			Personen P ON P.Pers_ID = PFZ.Pers_ID

			LEFT OUTER JOIN
			dbo.Katalogwerte Kat2	ON	Kat_Schlüssel = 2
									AND	Kat_Wert = F.FZ_Art

	WHERE	PersFZ_ID = @intID


	-- Empfängeradresse ermitteln
	SELECT @strEmpfänger = 	(	SELECT			Email_Adresse

								FROM			PersFZ PFZ
			
												LEFT OUTER JOIN
												Akt_Emailadresse(0, NULL, NULL, NULL) AS PE ON PE.Pers_ID = PFZ.Pers_ID

								WHERE			PFZ.PersFZ_ID = @intID 
					
							) 
	
	-- E-Mailadresse bereinigen, falls leer
	IF @strEmpfänger = '; ' SET @strEmpfänger = NULL

	-- Ausgabe der zusammengestellten Werte
	SELECT	@intID AS PersFZ_ID, @strBetreff AS Betreff, @strMailtext AS Mailtext, @strEmpfänger AS Empfänger,
			@strEmpfängerCC AS EmpfängerCC, @strAnlage AS Anlage, @strBestätigungsart AS Bestätigungsart


	END



-- Anmeldebestätigung Event + Überweisung
IF	@intBericht = 211

	BEGIN

	-- Zuerst einmal den Linktext zusammenstellen - zuletzt geändert am: 13.05.2021
	SELECT	@strURL = (	SELECT	DE_Online_URL + DE_PersFZ_Link_bestätigen_URL 
						FROM	Datenbankeinstellungen D INNER JOIN Benutzer B ON B.VER_ID = D.DE_VER_ID 
						WHERE	Benutzer_ID=@intBenutzer_ID) + '?ZC='
	
	SELECT	@strPersFZ_Link_ZC = (SELECT PersFZ_Link_ZC FROM PersFZ WHERE PersFZ_ID = @intID)


	IF	@strURL <> '' AND @strURL IS NOT NULL AND @strPersFZ_Link_ZC <> '' AND @strPersFZ_Link_ZC IS NOT NULL
		
		BEGIN
		SET @strURL = @strURL + @strPersFZ_Link_ZC + '&PersFZ_ID=' + CONVERT(nvarchar, @intID)
		SET @strURL =	'Bitte klicke einfach auf den nachfolgenden Link:<br><br><a href=' + CHAR(34) + 
						@strURL + Char(34) + '>' + @strURL + '</a><br><br>Wir wissen dann, dass Du die E-Mail bekommen hast.<br><br>'
		END

		ELSE

		BEGIN
		SET @strURL =	'<br><br>'
		END


	-- Jetzt weitere Variablen & Betreff bestimmen
	SELECT		@strAnrede = [dbo].[Anrede](@intID, 2)

	-- Text zusammenstellen
	SELECT		@strMailtext			=		'<font face="Arial" size="2"><u><b>' + @strAnrede + ' ' + Pers_Vorname + ' ' + Pers_Nachname + ',</b></u><br><br>wir haben ' + 
												(CASE WHEN ISDATE(PersFZ_Anmeldedatum) = 1 THEN 'am <b>' + CONVERT(nvarchar, PersFZ_Anmeldedatum, 104) + '</b> ' ELSE '' END) +
												'Deine Anmeldung zur Freizeit Nr. <b>' + CONVERT(nvarchar, F.FZ_ID) + '</b> vom ' + CONVERT(nvarchar, FZ_Beginn, 104) + 
												' bis ' + CONVERT(nvarchar, FZ_Ende, 104) + ' in ' + FZ_Ort + ' erhalten. ' + 
												'Schön, dass Du mit dabei bist!<br><br>Anbei schicken wir Dir die Anmeldebestätigung als E-Mailanhang. ' + 
												'Bitte beachte auch die Angaben zur Bezahlung in der Bestätigung ' + @strURL + '<br><br>' +
												'Viele Grüße<br><br>' + @strBenutzer + '</font></p></BODY></html>',
				
				@strBetreff				=		'Anmeldebestätigung ' + dbo.Präp_Freizeit(F.FZ_ID) + ' ' + F.FZ_Titel + ' in ' + FZ_Ort,

				@strBestätigungsart		=		'Anmeldebestätigung,' + Kat2.Kat_Klartext + ',' + FZ_Titel + ', ' + 'FZ-ID ' + CONVERT(nvarchar, F.FZ_ID) 
	
	FROM	PersFZ PFZ
			
			INNER JOIN 
			Freizeiten F ON F.FZ_ID = PFZ.FZ_ID
			
			INNER JOIN
			Personen P ON P.Pers_ID = PFZ.Pers_ID

			LEFT OUTER JOIN
			dbo.Katalogwerte Kat2	ON	Kat_Schlüssel = 2
									AND	Kat_Wert = F.FZ_Art

			WHERE	PersFZ_ID = @intID

	
	-- Empfängeradresse ermitteln
	SELECT @strEmpfänger = 	(	SELECT			Email_Adresse

								FROM			PersFZ PFZ
			
												LEFT OUTER JOIN
												Akt_Emailadresse(0, NULL, NULL, NULL) AS PE ON PE.Pers_ID = PFZ.Pers_ID

								WHERE			PFZ.PersFZ_ID = @intID 
					
							) 
	
	-- E-Mailadresse bereinigen, falls leer
	IF @strEmpfänger = '; ' SET @strEmpfänger = NULL


	-- Ausgabe der zusammengestellten Werte
	SELECT	@intID AS PersFZ_ID, @strBetreff AS Betreff, @strMailtext AS Mailtext, @strEmpfänger AS Empfänger,
			@strEmpfängerCC AS EmpfängerCC, @strAnlage AS Anlage, @strBestätigungsart AS Bestätigungsart


	END




-- Stornierungsbestätigung ohne Kosten
IF	@intBericht = 212

	BEGIN

	-- Jetzt weitere Variablen & Betreff bestimmen
	SELECT		@strAnrede = [dbo].[Anrede](@intID, 2)


	-- Text zusammenstellen
	SELECT	@strMailtext					=	'<font face="Arial" size="2"><u><b>' + @strAnrede + ' ' + Pers_Vorname + ' ' + Pers_Nachname + ',</b></u><br><br>' + 
												'wir haben ' + (CASE WHEN ISDATE(PersFZ_Stornierung_am) = 1 THEN 'am ' + CONVERT(nvarchar, PersFZ_Stornierung_am, 104) ELSE '' END) +
												' Deine Stornierung ' + dbo.Präp_Freizeit(F.FZ_ID) + ' ' + F.FZ_Titel + ' vom ' + CONVERT(nvarchar, FZ_Beginn, 104) + ' bis ' + 
												CONVERT(nvarchar, FZ_Ende, 104) + ' in ' + FZ_Ort +  ' erhalten. Schade, dass Du doch nicht mit dabei sein kannst!<br><br>' +
												'Natürlich würden wir uns freuen, wenn Du vielleicht bei einer anderen Gelegenheit wieder auf eine unserer Freizeiten fährst, ' +
												'oder wir Dich auf einem unserer Events wiedersehen.<br><br>' + 
												'Mit diesem Schreiben bestätigen wir Dir die Stornierung Deiner Anmeldung '  + 
												(CASE WHEN ISDATE(PersFZ_Anmeldedatum) = 1 THEN 'vom ' + CONVERT(nvarchar, PersFZ_Anmeldedatum, 104) + '. ' ELSE '. ' END) +
												'Anbei schicken wir Dir die Stornierungsbestätigung als Emailanhang. Bitte klicke einfach auf "antworten" ' + 
												'und schicke uns damit dieses Email zurück. Wir wissen dann, dass Du die E-Mail bekommen hast. Einen Text brauchst Du nicht ' + 
												' eingeben - es geht also blitzschnell! <br><br>Wenn wir keine Antwort von Dir bekommen, dann schicken wir automatisch in zwei ' + 
												'Wochen die schriftliche Stornierungsbestätigung los. Das gilt natürlich auch, wenn Du auf jeden Fall eine Bestätigung per Post haben willst!<br><br>' +
												'Viele Grüße<br><br>' + @strBenutzer + '</font></p></BODY></html>',

			@strBetreff						=	'Stornierungsbestätigung ' + dbo.Präp_Freizeit(F.FZ_ID) + ' ' + F.FZ_Titel + ' in ' + FZ_Ort,

			@strBestätigungsart				=	'Stornierungsbestätigung,' + Kat2.Kat_Klartext + ',' + FZ_Titel + ', ' + 'FZ-ID ' + CONVERT(nvarchar, F.FZ_ID)
	
	FROM	PersFZ PFZ
												
			INNER JOIN 
			Freizeiten F ON F.FZ_ID = PFZ.FZ_ID
			
			INNER JOIN
			Personen P ON P.Pers_ID = PFZ.Pers_ID

			LEFT OUTER JOIN
			dbo.Katalogwerte Kat2	ON	Kat_Schlüssel = 2
									AND	Kat_Wert = F.FZ_Art

	WHERE	PersFZ_ID = @intID


	-- Empfängeradresse ermitteln
	SELECT @strEmpfänger = 	(	SELECT			Email_Adresse

								FROM			PersFZ PFZ
			
												LEFT OUTER JOIN
												Akt_Emailadresse(0, NULL, NULL, NULL) AS PE ON PE.Pers_ID = PFZ.Pers_ID

								WHERE			PFZ.PersFZ_ID = @intID 
					
							) 
	
	-- E-Mailadresse bereinigen, falls leer
	IF @strEmpfänger = '; ' SET @strEmpfänger = NULL

	-- Ausgabe der zusammengestellten Werte
	SELECT	@intID AS PersFZ_ID, @strBetreff AS Betreff, @strMailtext AS Mailtext, @strEmpfänger AS Empfänger,
			@strEmpfängerCC AS EmpfängerCC, @strAnlage AS Anlage, @strBestätigungsart AS Bestätigungsart


	END


-- Stornierungsbestätigung mit Kosten
IF	@intBericht = 213

	BEGIN

	-- Jetzt weitere Variablen & Betreff bestimmen
	SELECT		@strAnrede = [dbo].[Anrede](@intID, 2)

	-- Text zusammenstellen
	SELECT	@strMailtext				=		'<font face="Arial" size="2"><u><b>' + @strAnrede + ' ' + Pers_Vorname + ' ' + Pers_Nachname + ',</b></u><br><br>' + 
												'wir haben ' + (CASE WHEN ISDATE(PersFZ_Stornierung_am) = 1 THEN 'am ' + CONVERT(nvarchar, PersFZ_Stornierung_am, 104) ELSE '' END) +
												' Deine Stornierung ' + dbo.Präp_Freizeit(F.FZ_ID) + ' ' + F.FZ_Titel + ' vom ' + CONVERT(nvarchar, FZ_Beginn, 104) + ' bis ' + 
												CONVERT(nvarchar, FZ_Ende, 104) + ' in ' + FZ_Ort +  ' erhalten. Schade, dass Du doch nicht mit dabei sein kannst!<br><br>' +
												'Mit diesem Schreiben bestätigen wir Dir die Stornierung Deiner Anmeldung ' + 
												(CASE WHEN ISDATE(PersFZ_Anmeldedatum) = 1 THEN 'vom ' + CONVERT(nvarchar, PersFZ_Anmeldedatum, 104) + '. ' ELSE '. ' END) +
												'<b>Bitte beachte die Details zu den Stornokosten in der Stornierungsbestätigung im E-Mailanhang!</b><br><br>' +
												'Bitte klicke einfach auf "antworten" ' + 
												'und schicke uns damit dieses Email zurück. Wir wissen dann, dass Du die E-Mail bekommen hast. Einen Text brauchst Du nicht ' + 
												' eingeben - es geht also blitzschnell! <br><br>Wenn wir keine Antwort von Dir bekommen, dann schicken wir automatisch in zwei ' + 
												'Wochen die schriftliche Stornierungsbestätigung los. Das gilt natürlich auch, wenn Du auf jeden Fall eine Bestätigung per Post haben willst!<br><br>' +
												'Viele Grüße<br><br>' + @strBenutzer + '</font></p></BODY></html>',

			@strBetreff					=		'Stornierungsbestätigung ' + dbo.Präp_Freizeit(F.FZ_ID) + ' ' + F.FZ_Titel + ' in ' + FZ_Ort,

			@strBestätigungsart			=		'Stornierungsbestätigung,' + Kat2.Kat_Klartext + ',' + FZ_Titel + ', ' + 'FZ-ID ' + CONVERT(nvarchar, F.FZ_ID) 

	
	FROM	PersFZ PFZ
			
			INNER JOIN 
			Freizeiten F ON F.FZ_ID = PFZ.FZ_ID
			
			INNER JOIN
			Personen P ON P.Pers_ID = PFZ.Pers_ID

			LEFT OUTER JOIN
			dbo.Katalogwerte Kat2	ON	Kat_Schlüssel = 2
									AND	Kat_Wert = F.FZ_Art


	WHERE	PersFZ_ID = @intID

	-- Empfängeradresse ermitteln
	SELECT @strEmpfänger = 	(	SELECT			Email_Adresse

								FROM			PersFZ PFZ
			
												LEFT OUTER JOIN
												Akt_Emailadresse(0, NULL, NULL, NULL) AS PE ON PE.Pers_ID = PFZ.Pers_ID

								WHERE			PFZ.PersFZ_ID = @intID 
					
							) 
	
	-- E-Mailadresse bereinigen, falls leer
	IF @strEmpfänger = '; ' SET @strEmpfänger = NULL


	-- Ausgabe der zusammengestellten Werte
	SELECT	@intID AS PersFZ_ID, @strBetreff AS Betreff, @strMailtext AS Mailtext, @strEmpfänger AS Empfänger,
			@strEmpfängerCC AS EmpfängerCC, @strAnlage AS Anlage, @strBestätigungsart AS Bestätigungsart


	END




-- Anzahlungsaufforderung
IF	@intBericht = 214

	BEGIN

	-- Jetzt weitere Variablen & Betreff bestimmen
	SELECT		@strAnrede = [dbo].[Anrede](@intID, 2)

	-- Text zusammenstellen
	SELECT		@strMailtext				=	'<font face="Arial" size="2"><u><b>' + @strAnrede + ' ' + Pers_Vorname + ' ' + Pers_Nachname + ',</b></u><br><br>' + 
												'am ' + CONVERT(nvarchar, PersFZ_Anmeldedatum, 104) + ' hast Du Dich zu unserer Freizeit Nr. ' + CONVERT(nvarchar, F.FZ_ID) + ' vom ' + CONVERT(nvarchar, FZ_Beginn, 104) + ' bis ' + 
												CONVERT(nvarchar, FZ_Ende, 104) + ' in ' + FZ_Ort +  ' angemeldet. Laut unseren Unterlagen ist noch die Anzahlung in Höhe von <b>' +
												CONVERT(nvarchar, dbo.Geldbetrag([dbo].[Offene_Anzahlung](@intID))) +
												'</b> Euro offen. Ggf. hast Du den Termin für die Anzahlung einfach übersehen? ' +
												'Bitte überweise das Geld sobald wie möglich. Im Anhang findest Du noch alle Zahlungsdetails.<br><br>' +
												'Viele Grüße<br><br>' + @strBenutzer + '</font></p></BODY></html>',

				@strBetreff					=	'Offene Anzahlung für die Freizeitanmeldung Nr. ' + CONVERT(nvarchar, @intID) + ' (' + F.FZ_Titel + ' in ' + FZ_Ort + ')',

				@strBestätigungsart			=	'Anzahlungsaufforderung,' + Kat2.Kat_Klartext + ',' + FZ_Titel + ', ' + 'FZ-ID ' + CONVERT(nvarchar, F.FZ_ID)
	
	FROM	PersFZ PFZ
												
			INNER JOIN 
			Freizeiten F ON F.FZ_ID = PFZ.FZ_ID
			
			INNER JOIN
			Personen P ON P.Pers_ID = PFZ.Pers_ID

			LEFT OUTER JOIN
			dbo.Katalogwerte Kat2	ON	Kat_Schlüssel = 2
									AND	Kat_Wert = F.FZ_Art

	WHERE	PersFZ_ID = @intID




	-- Empfängeradresse ermitteln
	SELECT @strEmpfänger = 	(	SELECT			Email_Adresse

								FROM			PersFZ PFZ
			
												LEFT OUTER JOIN
												Akt_Emailadresse(0, NULL, NULL, NULL) AS PE ON PE.Pers_ID = PFZ.Pers_ID

								WHERE			PFZ.PersFZ_ID = @intID 
					
							) 
	
	-- E-Mailadresse bereinigen, falls leer
	IF @strEmpfänger = '; ' SET @strEmpfänger = NULL

	-- Ausgabe der zusammengestellten Werte
	SELECT	@intID AS PersFZ_ID, @strBetreff AS Betreff, @strMailtext AS Mailtext, @strEmpfänger AS Empfänger,
			@strEmpfängerCC AS EmpfängerCC, @strAnlage AS Anlage, @strBestätigungsart AS Bestätigungsart


	END




-- Zahlungserinnerung
IF	@intBericht = 215

	BEGIN

	-- Jetzt weitere Variablen & Betreff bestimmen
	SELECT		@strAnrede = [dbo].[Anrede](@intID, 2)					

	-- Text zusammenstellen
	SELECT		@strMailtext				=	'<font face="Arial" size="2"><u><b>' + @strAnrede + ' ' + Pers_Vorname + ' ' + Pers_Nachname + ',</b></u><br><br>' + 
												(CASE WHEN ISDATE(PersFZ_Anmeldedatum) = 1 THEN 'am ' + CONVERT(nvarchar, PersFZ_Anmeldedatum, 104) + ' hast Du Dich ' ELSE 'Du hast Dich ' END) +
												'zu unserer Freizeit Nr. ' + CONVERT(nvarchar, F.FZ_ID) + ' vom ' + CONVERT(nvarchar, FZ_Beginn, 104) + ' bis ' + 
												CONVERT(nvarchar, FZ_Ende, 104) + ' in ' + FZ_Ort +  ' angemeldet.<br><br>' +
												'Mit diesem Schreiben wollen wir Dich nur kurz daran erinnern, dass ' + (CASE WHEN DATEDIFF(dd, GETDATE(), FZ_Beginn) < 21 then '' ELSE 'in Kürze ' END) +
												'die Zahlung der <b>' +
												CONVERT(nvarchar, dbo.Geldbetrag([dbo].[Offene_Restzahlung](@intID))) +
												' Euro </b> fällig ist.<br><br>Bitte überweise uns das Geld ' +
												(CASE WHEN DATEDIFF(dd, GETDATE(), FZ_Beginn) < 21 then 'umgehend' ELSE 'bis spätestens ' + CONVERT(nvarchar, FZ_Beginn - 20, 104) END) + 
												'. Im Anhang findest Du noch alle Zahlungsdetails.<br><br>' +
												'Diese E-Mail ist keine Mahnung, sondern nur eine Erinnerung daran, dass Deine Zahlung ' + 
												(CASE WHEN DATEDIFF(dd, GETDATE(), FZ_Beginn) < 21 then '' ELSE 'in Kürze ' END) +
												' fällig ist.<br><br>' +
												'Viele Grüße<br><br>' + @strBenutzer + '</font></p></BODY></html>',

				@strBetreff					=	'Erinnerung an eine in Kürze anstehende Zahlung für die Freizeitanmeldung Nr. ' + CONVERT(nvarchar, @intID) + ' (' + F.FZ_Titel + ' in ' + FZ_Ort + ')',

				@strBestätigungsart			=	'Zahlungserinnerung,' + Kat2.Kat_Klartext + ',' + FZ_Titel + ', ' + 'FZ-ID ' + CONVERT(nvarchar, F.FZ_ID) 
	
	FROM	PersFZ PFZ
			
			INNER JOIN 
			Freizeiten F ON F.FZ_ID = PFZ.FZ_ID
			
			INNER JOIN
			Personen P ON P.Pers_ID = PFZ.Pers_ID

			LEFT OUTER JOIN
			dbo.Katalogwerte Kat2	ON	Kat_Schlüssel = 2
									AND	Kat_Wert = F.FZ_Art

	WHERE	PersFZ_ID = @intID


	-- Empfängeradresse ermitteln
	SELECT @strEmpfänger = 	(	SELECT			Email_Adresse

								FROM			PersFZ PFZ
			
												LEFT OUTER JOIN
												Akt_Emailadresse(0, NULL, NULL, NULL) AS PE ON PE.Pers_ID = PFZ.Pers_ID

								WHERE			PFZ.PersFZ_ID = @intID 
					
							) 
	
	-- E-Mailadresse bereinigen, falls leer
	IF @strEmpfänger = '; ' SET @strEmpfänger = NULL


	-- Ausgabe der zusammengestellten Werte
	SELECT	@intID AS PersFZ_ID, @strBetreff AS Betreff, @strMailtext AS Mailtext, @strEmpfänger AS Empfänger,
			@strEmpfängerCC AS EmpfängerCC, @strAnlage AS Anlage, @strBestätigungsart AS Bestätigungsart


	END



-- Zahlungsaufforderung
IF	@intBericht = 216

	BEGIN

	-- Jetzt weitere Variablen & Betreff bestimmen
	SELECT		@strAnrede = [dbo].[Anrede](@intID, 2)

	-- Text zusammenstellen
	SELECT		@strMailtext				=	'<font face="Arial" size="2"><u><b>' + @strAnrede + ' ' + Pers_Vorname + ' ' + Pers_Nachname + ',</b></u><br><br>' + 
	                                            (CASE WHEN ISDATE(PersFZ_Anmeldedatum) = 1 THEN 'am ' + CONVERT(nvarchar, PersFZ_Anmeldedatum, 104) + ' hast Du Dich ' ELSE 'Du hast Dich ' END) +
                                                'zu unserer Freizeit Nr. ' + CONVERT(nvarchar, F.FZ_ID) + ' vom ' + CONVERT(nvarchar, FZ_Beginn, 104) + ' bis ' + 
												CONVERT(nvarchar, FZ_Ende, 104) + ' in ' + FZ_Ort +  ' angemeldet. Laut unseren Unterlagen ist noch ein Geldbetrag in Höhe von <b>' +
												CONVERT(nvarchar, dbo.Geldbetrag([dbo].[Offene_Restzahlung](@intID))) +
												'</b> Euro offen. Ggf. hast Du den Termin für die Bezahlung einfach übersehen? ' +
												'Bitte überweise das Geld sobald wie möglich. Im Anhang findest Du noch alle Zahlungsdetails.<br><br>' +
												'Viele Grüße<br><br>' + @strBenutzer + '</font></p></BODY></html>',

				@strBetreff					=	'Offene Zahlung für die Freizeitanmeldung Nr. ' + CONVERT(nvarchar, @intID) + ' (' + F.FZ_Titel + ' in ' + FZ_Ort + ')',

				@strBestätigungsart			=	'Zahlungsaufforderung,' + Kat2.Kat_Klartext + ',' + FZ_Titel + ', ' + 'FZ-ID ' + CONVERT(nvarchar, F.FZ_ID)
	

	FROM	PersFZ PFZ
	
			INNER JOIN 
			Freizeiten F ON F.FZ_ID = PFZ.FZ_ID
			
			INNER JOIN
			Personen P ON P.Pers_ID = PFZ.Pers_ID

			LEFT OUTER JOIN
			dbo.Katalogwerte Kat2	ON	Kat_Schlüssel = 2
									AND	Kat_Wert = F.FZ_Art

	WHERE	PersFZ_ID = @intID

	
	-- Empfängeradresse ermitteln
	SELECT @strEmpfänger = 	(	SELECT			Email_Adresse

								FROM			PersFZ PFZ
			
												LEFT OUTER JOIN
												Akt_Emailadresse(0, NULL, NULL, NULL) AS PE ON PE.Pers_ID = PFZ.Pers_ID

								WHERE			PFZ.PersFZ_ID = @intID 
					
							) 
	
	-- E-Mailadresse bereinigen, falls leer
	IF @strEmpfänger = '; ' SET @strEmpfänger = NULL


	-- Ausgabe der zusammengestellten Werte
	SELECT	@intID AS PersFZ_ID, @strBetreff AS Betreff, @strMailtext AS Mailtext, @strEmpfänger AS Empfänger,
			@strEmpfängerCC AS EmpfängerCC, @strAnlage AS Anlage, @strBestätigungsart AS Bestätigungsart


	END



-- Übersicht über Zahlungseingänge
IF	@intBericht = 217

	BEGIN

	-- Jetzt weitere Variablen & Betreff bestimmen
	SELECT		@strAnrede	= [dbo].[Anrede](@intID, 2)

	SELECT		@strText1	=		(	SELECT	(CASE WHEN PersFZ_Status_Person >= 300 THEN 'Mitarbeiteranmeldung' ELSE 'Freizeitanmeldung' END)
										FROM	PersFZ
										WHERE	PersFZ_ID = 	@intID
									)
	

	-- Text zusammenstellen
	SELECT		@strMailtext				=	'<font face="Arial" size="2"><u><b>' + @strAnrede + ' ' + Pers_Vorname + ' ' + Pers_Nachname + ',</b></u><br><br>' + 
												'anbei erhältst Du eine aktuelle Übersicht aller Zahlungseingänge für Deine ' + @strText1 + ' Nr. ' + 
												CONVERT(nvarchar, @intID) + ' für die Freizeit Nr. ' + CONVERT(nvarchar, F.FZ_ID) + ' vom ' + CONVERT(nvarchar, FZ_Beginn, 104) + ' bis ' + 
												CONVERT(nvarchar, FZ_Ende, 104) + ' in ' + FZ_Ort +  '.<br><br>' +
												'Alle Angaben in der Übersicht sind ohne Gewähr - entscheidend sind die tatsächlich geleisteten Zahlungen an den Verband.<br><br>' +
												'Möglicherweise sind erst vor kurzem veranlasste Überweisungen noch nicht bei uns eingegangen und daher in der Übersicht noch nicht enthalten. ' +
												'Soweit eine bereits vor längerer Zeit getätigte Zahlung von Dir noch nicht aufgeführt ist, wende Dich bitte umgehend per E-Mail oder Telefax an uns. ' + 
												'In diesem Fall ist für uns wichtig, dass wir die genauen Eckdaten der fehlenden Zahlung erfahren (Datum, Absenderkonto, Betreff, etc.).<br><br>' +
												'Viele Grüße<br><br>' + @strBenutzer + '</font></p></BODY></html>',

				@strBetreff					=	'Übersicht der Zahlungseingänge für die ' + @strText1 + ' Nr. ' + CONVERT(nvarchar, @intID) + ' (' + F.FZ_Titel + ' in ' + FZ_Ort + ')',

				@strBestätigungsart			=	'Übersicht Zahlungseingänge,' + Kat2.Kat_Klartext + ',' + FZ_Titel + ', ' + 'FZ-ID ' + CONVERT(nvarchar, F.FZ_ID)
	

	FROM	PersFZ PFZ
												
			INNER JOIN 
			Freizeiten F ON F.FZ_ID = PFZ.FZ_ID
			
			INNER JOIN
			Personen P ON P.Pers_ID = PFZ.Pers_ID

			LEFT OUTER JOIN
			dbo.Katalogwerte Kat2	ON	Kat_Schlüssel = 2
									AND	Kat_Wert = F.FZ_Art

	WHERE	PersFZ_ID = @intID


	-- Empfängeradresse ermitteln
	SELECT @strEmpfänger = 	(	SELECT			Email_Adresse

								FROM			PersFZ PFZ
			
												LEFT OUTER JOIN
												Akt_Emailadresse(0, NULL, NULL, NULL) AS PE ON PE.Pers_ID = PFZ.Pers_ID

								WHERE			PFZ.PersFZ_ID = @intID 
					
							) 
	
	-- E-Mailadresse bereinigen, falls leer
	IF @strEmpfänger = '; ' SET @strEmpfänger = NULL


	-- Ausgabe der zusammengestellten Werte
	SELECT	@intID AS PersFZ_ID, @strBetreff AS Betreff, @strMailtext AS Mailtext, @strEmpfänger AS Empfänger,
			@strEmpfängerCC AS EmpfängerCC, @strAnlage AS Anlage, @strBestätigungsart AS Bestätigungsart


	END




-- Anmeldebestätigung für Mitarbeiteranmeldungen
IF	@intBericht = 218

	BEGIN

	-- Jetzt weitere Variablen & Betreff bestimmen
	SELECT		@strAnrede = [dbo].[Anrede](@intID, 2)
	                                        
	-- Text zusammenstellen
	SELECT		@strMailtext				=	'<font face="Arial" size="2"><u><b>' + @strAnrede + ' ' + Pers_Vorname + ' ' + Pers_Nachname + ',</b></u><br><br>' + 
												'Deine Anmeldung als Mitarbeiter ' + dbo.Präp_Freizeit(F.FZ_ID) + ' ' + F.FZ_Titel + ' (<b>Nr. ' + CONVERT(nvarchar, F.FZ_ID) + '</b>) ' + 
												' vom ' + CONVERT(nvarchar, FZ_Beginn, 104) + 
												' bis ' + CONVERT(nvarchar, FZ_Ende, 104) + ' in ' + FZ_Ort + ' haben wir erhalten.<br><br>' + 
												'Schön, dass Du mit dabei bist und Dich bereit erklärt hast auf unserer Freizeit mitzuarbeiten!<br><br>' +
												'Viele Grüße<br><br>' + @strBenutzer + '</font></p></BODY></html>',

				@strBetreff					=	'Mitarbeiteranmeldung ' + dbo.Präp_Freizeit(F.FZ_ID) + ' ' + F.FZ_Titel + ' in ' + FZ_Ort,

				@strBestätigungsart			=	'Mitarbeiteranmeldung,' + Kat2.Kat_Klartext + ',' + FZ_Titel + ', ' + 'FZ-ID ' + CONVERT(nvarchar, F.FZ_ID)
	
	
	FROM	PersFZ PFZ
												
			INNER JOIN 
			Freizeiten F ON F.FZ_ID = PFZ.FZ_ID
												
			INNER JOIN
			Personen P ON P.Pers_ID = PFZ.Pers_ID

			LEFT OUTER JOIN
			dbo.Katalogwerte Kat2	ON	Kat_Schlüssel = 2
									AND	Kat_Wert = F.FZ_Art

	WHERE	PersFZ_ID = @intID


	-- Empfängeradresse ermitteln
	SELECT @strEmpfänger = 	(	SELECT			Email_Adresse

								FROM			PersFZ PFZ
			
												LEFT OUTER JOIN
												Akt_Emailadresse(0, NULL, NULL, NULL) AS PE ON PE.Pers_ID = PFZ.Pers_ID

								WHERE			PFZ.PersFZ_ID = @intID 
					
							) 
	
	-- E-Mailadresse bereinigen, falls leer
	IF @strEmpfänger = '; ' SET @strEmpfänger = NULL


	-- Ausgabe der zusammengestellten Werte
	SELECT	@intID AS PersFZ_ID, @strBetreff AS Betreff, @strMailtext AS Mailtext, @strEmpfänger AS Empfänger,
			@strEmpfängerCC AS EmpfängerCC, @strAnlage AS Anlage, @strBestätigungsart AS Bestätigungsart


	END



-- Anmeldebestätigung Event Gruppenanmeldung Elternbestätigung erstellen
IF	@intBericht = 219

	BEGIN

	-- Zuerst einmal den Linktext zusammenstellen - zuletzt geändert am: 13.05.2021
	SELECT	@strURL = (	SELECT	DE_Online_URL + DE_PersFZ_Link_bestätigen_URL 
						FROM	Datenbankeinstellungen D INNER JOIN Benutzer B ON B.VER_ID = D.DE_VER_ID 
						WHERE	Benutzer_ID=@intBenutzer_ID) + '?ZC='
	
	SELECT	@strPersFZ_Link_ZC = (SELECT PersFZ_Link_ZC FROM PersFZ WHERE PersFZ_ID = @intID)


	IF	@strURL <> '' AND @strURL IS NOT NULL AND @strPersFZ_Link_ZC <> '' AND @strPersFZ_Link_ZC IS NOT NULL
		
		BEGIN
		SET @strURL = @strURL + @strPersFZ_Link_ZC + '&PersFZ_ID=' + CONVERT(nvarchar, @intID)
		SET @strURL =	'Bitte klicke einfach auf den nachfolgenden Link:<br><a href=' + CHAR(34) + 
						@strURL + Char(34) + '>' + @strURL + '</a><br><br>Wir wissen dann, dass Du als Gruppenleiter die E-Mail bekommen hast.<br><br>'
		END

		ELSE

		BEGIN
		SET @strURL =	'<br><br>'
		END


	-- Jetzt weitere Variablen & Betreff bestimmen
	SELECT		@strAnrede = [dbo].[Anrede](@intID, 3)

	
	-- Text zusammenstellen
	SELECT		@strMailtext				=	'<font face="Arial" size="2"><u><b>' + @strAnrede + ' ' + GL.Pers_Vorname + ' ' + GL.Pers_Nachname + ',</b></u><br><br>wir haben ' + 
												(CASE WHEN ISDATE(PersFZ_Anmeldedatum) = 1 THEN 'am <b>' + CONVERT(nvarchar, PersFZ_Anmeldedatum, 104) + '</b> ' ELSE '' END) +
												'Deine Gruppenanmeldung für ' + P.Pers_Vorname + ' ' + P.Pers_Nachname + ' ' + 
												dbo.Präp_Freizeit(F.FZ_ID) + ' ' + F.FZ_Titel + ' vom ' + CONVERT(nvarchar, FZ_Beginn, 104) + 
												' bis ' + CONVERT(nvarchar, FZ_Ende, 104) + ' in ' + FZ_Ort + ' erhalten. Schön, dass ' + P.Pers_Vorname +  ' mit dabei ist!<br><br>' +
												'Anbei schicken wir Dir die Anmeldebestätigung als E-Mailanhang. ' + @strURL +
												'Da ' + P.Pers_Vorname + ' am ' + CONVERT(nvarchar, FZ_Beginn, 104) + ' noch nicht volljährig ist, brauchen wir außerdem die Bestätigung ' + 
                                                'der Eltern oder Erziehungsberechtigen, dass ' + P.Pers_Vorname + ' nach ' + FZ_Ort + ' fahren darf. ' + 
                                                'Bitte gib ' + P.Pers_Vorname + ' daher die ausgedruckte Elternbestätigung, ' + 
                                                'damit ' + (CASE P.Pers_Geschlecht WHEN 10 THEN 'er' WHEN 20 THEN 'sie' ELSE 'er/sie' END) + ' sie unterschrieben mit ' + dbo.Präp_Freizeit(F.FZ_ID) + ' ' + F.FZ_Titel + ' bringt.<br><br>' + 
												'Viele Grüße<br><br>' + @strBenutzer + '</font></p></BODY></html>',

				@strBetreff					=	'Anmeldebestätigung ' + dbo.Präp_Freizeit(F.FZ_ID) + ' ' + F.FZ_Titel + ' in ' + FZ_Ort + ' (Gruppenanmeldung)',

				@strBestätigungsart			=	'Anmeldebestätigung GA,' + Kat2.Kat_Klartext + ',' + FZ_Titel + ', ' + 'FZ-ID ' + CONVERT(nvarchar, F.FZ_ID)
	

	FROM	PersFZ PFZ
			
			INNER JOIN 
			Freizeiten F	ON F.FZ_ID = PFZ.FZ_ID
			
			INNER JOIN
			Personen P		ON P.Pers_ID = PFZ.Pers_ID

			LEFT OUTER JOIN
			dbo.Katalogwerte Kat2	ON	Kat_Schlüssel = 2
									AND	Kat_Wert = F.FZ_Art
			
			LEFT OUTER JOIN
			PersFZRes PFR	ON PFR.PersFZ_ID = PFZ.PersFZ_ID
			
			LEFT OUTER JOIN
			Ressourcen R	ON R.Res_ID = PFR.Res_ID
			
			LEFT OUTER JOIN
			Personen GL		ON GL.Pers_ID = R.Pers_ID

	WHERE		PFZ.PersFZ_ID = @intID
			AND R.Res_Kategorie = 100
					

	-- Empfängeradresse ermitteln
	SELECT @strEmpfänger = 	(	SELECT			Email_Adresse
								FROM			PersFZ PFZ
												LEFT OUTER JOIN
												PersFZRes PFR	ON PFR.PersFZ_ID = PFZ.PersFZ_ID
												LEFT OUTER JOIN
												Ressourcen R	ON R.Res_ID = PFR.Res_ID
												LEFT OUTER JOIN
												Akt_Emailadresse(0, NULL, NULL, NULL) AS PE ON PE.Pers_ID = R.Pers_ID

								WHERE			PFZ.PersFZ_ID = @intID 
											AND R.Res_Kategorie = 100
					
							) 
	
	-- E-Mailadresse bereinigen, falls leer
	IF @strEmpfänger = '; ' SET @strEmpfänger = NULL


	-- Ausgabe der zusammengestellten Werte
	SELECT	@intID AS PersFZ_ID, @strBetreff AS Betreff, @strMailtext AS Mailtext, @strEmpfänger AS Empfänger,
			@strEmpfängerCC AS EmpfängerCC, @strAnlage AS Anlage, @strBestätigungsart AS Bestätigungsart


	END



-- Anforderung einer Elternbestätigung nach Gruppenanmeldung
IF	@intBericht = 220

	BEGIN


	-- Jetzt weitere Variablen & Betreff bestimmen
	SELECT		@strAnrede = [dbo].[Anrede](@intID, 3)

	-- Text zusammenstellen
	SELECT			@strMailtext			=	'<font face="Arial" size="2"><u><b>' + @strAnrede + ' ' + GL.Pers_Vorname + ' ' + GL.Pers_Nachname + ',</b></u><br><br>wir haben ' + 
												(CASE WHEN ISDATE(PersFZ_Anmeldedatum) = 1 THEN 'am <b>' + CONVERT(nvarchar, PersFZ_Anmeldedatum, 104) + '</b> ' ELSE '' END) +
												'Deine Gruppenanmeldung für ' + P.Pers_Vorname + ' ' + P.Pers_Nachname + ' ' + 
												dbo.Präp_Freizeit(F.FZ_ID) + ' ' + F.FZ_Titel + ' vom ' + CONVERT(nvarchar, FZ_Beginn, 104) + 
												' bis ' + CONVERT(nvarchar, FZ_Ende, 104) + ' in ' + FZ_Ort + ' erhalten. Schön, dass ' + P.Pers_Vorname +  ' mit dabei ist!<br><br>' +
												'Da ' + P.Pers_Vorname + ' am ' + CONVERT(nvarchar, FZ_Beginn, 104) + ' noch nicht volljährig ist, brauchen wir außerdem die Bestätigung ' + 
                                                'der Eltern oder Erziehungsberechtigen, dass ' + P.Pers_Vorname + ' nach ' + FZ_Ort + ' fahren darf. ' + 
                                                'Bitte gib ' + P.Pers_Vorname + ' daher die ausgedruckte Elternbestätigung, ' + 
                                                'damit ' + (CASE P.Pers_Geschlecht WHEN 10 THEN 'er' WHEN 20 THEN 'sie' ELSE 'er/sie' END) + ' die Bestätigung unterschrieben ' +
												' <b>so schnell wie möglich</b> per Post an uns zurückschickt, per Fax zusendet oder eingescannt per E-Mail schickt.<br><br>' +
												'Viele Grüße<br><br>' + @strBenutzer + '</font></p></BODY></html>',

					@strBetreff				=	'Gruppenanmeldung ' + dbo.Präp_Freizeit(F.FZ_ID) + ' ' + F.FZ_Titel + ' in ' + FZ_Ort + ' - fehlende Elternbestätigung',

					@strBestätigungsart		=	'Elternbestätigung GA,' + Kat2.Kat_Klartext + ',' + FZ_Titel + ', ' + 'FZ-ID ' + CONVERT(nvarchar, F.FZ_ID)
	
		FROM		PersFZ PFZ
				
					INNER JOIN 
					Freizeiten F	ON F.FZ_ID = PFZ.FZ_ID

					INNER JOIN
					Personen P		ON P.Pers_ID = PFZ.Pers_ID

					LEFT OUTER JOIN
					dbo.Katalogwerte Kat2	ON	Kat_Schlüssel = 2
											AND	Kat_Wert = F.FZ_Art
				
					LEFT OUTER JOIN
					PersFZRes PFR	ON PFR.PersFZ_ID = PFZ.PersFZ_ID
				
					LEFT OUTER JOIN
					Ressourcen R	ON R.Res_ID = PFR.Res_ID

					LEFT OUTER JOIN
					Personen GL		ON GL.Pers_ID = R.Pers_ID

		WHERE		PFZ.PersFZ_ID = @intID
				AND R.Res_Kategorie = 100


	-- Empfängeradresse ermitteln
	SELECT @strEmpfänger = 	(	SELECT			Email_Adresse
								FROM			PersFZ PFZ
												LEFT OUTER JOIN
												PersFZRes PFR	ON PFR.PersFZ_ID = PFZ.PersFZ_ID
												LEFT OUTER JOIN
												Ressourcen R	ON R.Res_ID = PFR.Res_ID

												LEFT OUTER JOIN
												Akt_Emailadresse(0, NULL, NULL, NULL) AS PE ON PE.Pers_ID = R.Pers_ID

								WHERE			PFZ.PersFZ_ID = @intID
												AND R.Res_Kategorie = 100
					
							) 
	
	-- E-Mailadresse bereinigen, falls leer
	IF @strEmpfänger = '; ' SET @strEmpfänger = NULL
	

	-- Ausgabe der zusammengestellten Werte
	SELECT	@intID AS PersFZ_ID, @strBetreff AS Betreff, @strMailtext AS Mailtext, @strEmpfänger AS Empfänger,
			@strEmpfängerCC AS EmpfängerCC, @strAnlage AS Anlage, @strBestätigungsart AS Bestätigungsart


	END



-- Bestätigung der empfangenen TN-Bestätigung anzumahnen
IF	@intBericht = 221

	BEGIN

	-- Zuerst einmal den Linktext zusammenstellen - zuletzt geändert am: 13.05.2021
	SELECT	@strURL = (	SELECT	DE_Online_URL + DE_PersFZ_Link_bestätigen_URL 
						FROM	Datenbankeinstellungen D INNER JOIN Benutzer B ON B.VER_ID = D.DE_VER_ID 
						WHERE	Benutzer_ID=@intBenutzer_ID) + '?ZC='
	
	SELECT	@strPersFZ_Link_ZC = (SELECT PersFZ_Link_ZC FROM PersFZ WHERE PersFZ_ID = @intID)


	-- Jetzt weitere Variablen & Betreff bestimmen
	SELECT		@strAnrede = [dbo].[Anrede](@intID, 2)

	
									

	-- Text zusammenstellen
	SELECT		@strMailtext				=	'<font face="Arial" size="2"><u><b>' + @strAnrede + ' ' + Pers_Vorname + ' ' + Pers_Nachname + ',</b></u><br><br>wir haben ' + 
												(CASE WHEN ISDATE(PersFZ_Anmeldedatum) = 1 THEN 'am <b>' + CONVERT(nvarchar, PersFZ_Anmeldedatum, 104) + '</b> ' ELSE '' END) +
												'Deine Anmeldung zur Freizeit Nr. <b>' + CONVERT(nvarchar, F.FZ_ID) + '</b> vom ' + CONVERT(nvarchar, FZ_Beginn, 104) + 
												' bis ' + CONVERT(nvarchar, FZ_Ende, 104) + ' in ' + FZ_Ort + ' erhalten und am ' + CONVERT(nvarchar, PersFZ_Teilnahmebestätigung_Datum, 104) +
												' die Teilnahmebestätigung als E-Mailanhang verschickt. ' + 
												'In unserem E-Mail war auch ein Bestätigungslink enthalten:<br>'+
												'<a href=' + CHAR(34) + @strURL + @strPersFZ_Link_ZC + '&PersFZ_ID=' + CONVERT(nvarchar, @intID) + Char(34) + '>' + @strURL + @strPersFZ_Link_ZC + '&PersFZ_ID=' + CONVERT(nvarchar, @intID) + '</a><br><br>' + 
												'Durch einen Klick auf diesen Link bekommen wir die Rückmeldung, dass du die E-Mail mit der Teilnahmebestätigung bekommen hast.<br><br>' +
												'Bisher wurde der Bestätigungslink durch Dich noch nicht angeklickt. Ggf. hast Du den Link einfach übersehen?<br><br>' +
												'Wenn der Bestätigungslink nicht angeklickt wird, müssen wir die Bestätigung zur Sicherheit per Post verschicken. ' + 
												'Um uns Porto zu sparen wäre es daher nett, wenn Du den Bestätigungslink noch anklicken könntest.<br><br>' + 
												'Viele Grüße<br><br>' + @strBenutzer + '</font></p></BODY></html>',

				@strBetreff					=	'Offene Teilnehmer-Rückmeldung für die Freizeit Nr. ' + CONVERT(nvarchar, F.FZ_ID) + ' in ' + FZ_Ort,

				@strBestätigungsart			=	'Anmeldebestätigung,' + Kat2.Kat_Klartext + ',' + FZ_Titel + ', ' + 'FZ-ID ' + CONVERT(nvarchar, F.FZ_ID)
	
	FROM	PersFZ PFZ
	
			INNER JOIN 
			Freizeiten F ON F.FZ_ID = PFZ.FZ_ID
			
			INNER JOIN
			Personen P ON P.Pers_ID = PFZ.Pers_ID

			LEFT OUTER JOIN
			dbo.Katalogwerte Kat2	ON	Kat_Schlüssel = 2
									AND	Kat_Wert = F.FZ_Art

	WHERE	PersFZ_ID = @intID


	-- Empfängeradresse ermitteln
	SELECT @strEmpfänger = 	(	SELECT			Email_Adresse

								FROM			PersFZ PFZ
			
												LEFT OUTER JOIN
												Akt_Emailadresse(0, NULL, NULL, NULL) AS PE ON PE.Pers_ID = PFZ.Pers_ID

								WHERE			PFZ.PersFZ_ID = @intID 
					
							) 
	
	-- E-Mailadresse bereinigen, falls leer
	IF @strEmpfänger = '; ' SET @strEmpfänger = NULL

	-- Ausgabe der zusammengestellten Werte
	SELECT	@intID AS PersFZ_ID, @strBetreff AS Betreff, @strMailtext AS Mailtext, @strEmpfänger AS Empfänger,
			@strEmpfängerCC AS EmpfängerCC, @strAnlage AS Anlage, @strBestätigungsart AS Bestätigungsart


	END



-- Zahlungserinnerung Stornokosten
IF	@intBericht = 223

	BEGIN

	-- Jetzt weitere Variablen & Betreff bestimmen
	SELECT		@strAnrede = [dbo].[Anrede](@intID, 2)

	-- Text zusammenstellen
	SELECT		@strMailtext				=	'<font face="Arial" size="2"><u><b>' + @strAnrede + ' ' + Pers_Vorname + ' ' + Pers_Nachname + ',</b></u><br><br>' + 
												'wir haben ' + (CASE WHEN ISDATE(PersFZ_Stornierung_am) = 1 THEN 'am ' + CONVERT(nvarchar, PersFZ_Stornierung_am, 104) ELSE '' END) +
												' Deine Stornierung ' + dbo.Präp_Freizeit(F.FZ_ID) + ' ' + F.FZ_Titel + ' vom ' + CONVERT(nvarchar, FZ_Beginn, 104) + ' bis ' + 
												CONVERT(nvarchar, FZ_Ende, 104) + ' in ' + FZ_Ort +  ' erhalten.<br><br>' +
												'Laut unseren Unterlagen sind noch Stornokosten in Höhe von ' + CONVERT(nvarchar, [dbo].[Offene_Stornozahlung](@intID)) + 
												' € fällig. Ggf. hast Du die Bezahlung einfach übersehen?<br><br>' +
												'Bitte überweise das Geld sobald wie möglich. Im Anhang findest Du noch alle Zahlungsdetails.<br><br>' +
												'Viele Grüße<br><br>' + @strBenutzer + '</font></p></BODY></html>',

				@strBetreff					=	'Offene Stornokosten für die Freizeitanmeldung Nr. ' + CONVERT(nvarchar, @intID),

				@strBestätigungsart			=	'Zahlungsaufforderung Storno' + Kat2.Kat_Klartext + ',' + FZ_Titel + ', ' + 'FZ-ID ' + CONVERT(nvarchar, F.FZ_ID) 

	FROM	PersFZ PFZ
	
			INNER JOIN 
			Freizeiten F ON F.FZ_ID = PFZ.FZ_ID
	
			INNER JOIN
			Personen P ON P.Pers_ID = PFZ.Pers_ID

			LEFT OUTER JOIN
			dbo.Katalogwerte Kat2	ON	Kat_Schlüssel = 2
									AND	Kat_Wert = F.FZ_Art

	WHERE	PersFZ_ID = @intID

	
	-- Empfängeradresse ermitteln
	SELECT @strEmpfänger = 	(	SELECT			Email_Adresse

								FROM			PersFZ PFZ
			
												LEFT OUTER JOIN
												Akt_Emailadresse(0, NULL, NULL, NULL) AS PE ON PE.Pers_ID = PFZ.Pers_ID

								WHERE			PFZ.PersFZ_ID = @intID 
					
							) 
	
	-- E-Mailadresse bereinigen, falls leer
	IF @strEmpfänger = '; ' SET @strEmpfänger = NULL


	-- Ausgabe der zusammengestellten Werte
	SELECT	@intID AS PersFZ_ID, @strBetreff AS Betreff, @strMailtext AS Mailtext, @strEmpfänger AS Empfänger,
			@strEmpfängerCC AS EmpfängerCC, @strAnlage AS Anlage, @strBestätigungsart AS Bestätigungsart


	END



-- Versand des Freizeittickets
IF	@intBericht = 224	OR	@intBericht = 225

	BEGIN
											

	-- Text zusammenstellen
	SELECT		@strMailtext				 =	'<font face="Arial" size="2"><u><b>' + [dbo].[Anrede](@intID, 2) + ' ' + Pers_Vorname + ' ' + Pers_Nachname + ',</b></u><br><br>' + 
												'mit dieser E-Mail senden wir Dir das Freizeitticket für ' + + FZ_Titel_Geschlecht + ' ' + F.FZ_Titel + 
												' (Nr. ' + CONVERT(nvarchar, F.FZ_ID) + ') in ' + FZ_Ort + ' zu.<br><br>' + 
												'Viele Grüße<br><br>' + @strBenutzer + '</font></p></BODY></html>',

				@strBetreff					=	'Freizeitticket für ' + FZ_Titel_Geschlecht + ' ' + F.FZ_Titel + ' (Nr. ' + CONVERT(nvarchar, F.FZ_ID) + ') in ' + FZ_Ort,

				@strBestätigungsart			=	'Freizeitticket,' + Kat2.Kat_Klartext + ',' + FZ_Titel + ', ' + 'FZ-ID ' + CONVERT(nvarchar, F.FZ_ID)
	

	FROM	PersFZ PFZ
												
			INNER JOIN 
			Freizeiten F ON F.FZ_ID = PFZ.FZ_ID
												
			INNER JOIN
			Personen P ON P.Pers_ID = PFZ.Pers_ID

			LEFT OUTER JOIN
			dbo.Katalogwerte Kat2	ON	Kat_Schlüssel = 2
									AND	Kat_Wert = F.FZ_Art

	WHERE	PersFZ_ID = @intID


	-- Empfängeradresse ermitteln
	SELECT @strEmpfänger = 	(	SELECT			Email_Adresse

								FROM			PersFZ PFZ
			
												LEFT OUTER JOIN
												Akt_Emailadresse(0, NULL, NULL, NULL) AS PE ON PE.Pers_ID = PFZ.Pers_ID

								WHERE			PFZ.PersFZ_ID = @intID 
					
							) 
	
	-- E-Mailadresse bereinigen, falls leer
	IF @strEmpfänger = '; ' SET @strEmpfänger = NULL


	-- Ausgabe der zusammengestellten Werte
	SELECT	@intID AS PersFZ_ID, @strBetreff AS Betreff, @strMailtext AS Mailtext, @strEmpfänger AS Empfänger,
			@strEmpfängerCC AS EmpfängerCC, @strAnlage AS Anlage, @strBestätigungsart AS Bestätigungsart


	END



-- Anmeldebestätigung Event + Überweisung + Elternbestätigung an den Gruppenleiter
IF	@intBericht = 226

	BEGIN

	-- Zuerst einmal den Linktext zusammenstellen - zuletzt geändert am: 13.05.2021
	SELECT	@strURL = (	SELECT	DE_Online_URL + DE_PersFZ_Link_bestätigen_URL 
						FROM	Datenbankeinstellungen D INNER JOIN Benutzer B ON B.VER_ID = D.DE_VER_ID 
						WHERE	Benutzer_ID=@intBenutzer_ID) + '?ZC='
	
	SELECT	@strPersFZ_Link_ZC = (SELECT PersFZ_Link_ZC FROM PersFZ WHERE PersFZ_ID = @intID)


	IF	@strURL <> '' AND @strURL IS NOT NULL AND @strPersFZ_Link_ZC <> '' AND @strPersFZ_Link_ZC IS NOT NULL
		
		BEGIN
		SET @strURL = @strURL + @strPersFZ_Link_ZC + '&PersFZ_ID=' + CONVERT(nvarchar, @intID)
		SET @strURL =	'Bitte klicke einfach auf den nachfolgenden Link:<br><br><a href=' + CHAR(34) + 
						@strURL + Char(34) + '>' + @strURL + '</a><br><br>Wir wissen dann, dass Du die E-Mail bekommen hast.<br><br>'
		END

		ELSE

		BEGIN
		SET @strURL =	'<br><br>'
		END


	-- Jetzt weitere Variablen & Betreff bestimmen
	SELECT		@strAnrede = [dbo].[Anrede](@intID, 2)

	
						

	-- Text zusammenstellen
	SELECT		@strMailtext				=	'<font face="Arial" size="2"><u><b>' + @strAnrede + ' ' + Pers_Vorname + ' ' + Pers_Nachname + ',</b></u><br><br>wir haben ' + 
												(CASE WHEN ISDATE(PersFZ_Anmeldedatum) = 1 THEN 'am <b>' + CONVERT(nvarchar, PersFZ_Anmeldedatum, 104) + '</b> ' ELSE '' END) +
												'Deine Anmeldung zur Freizeit Nr. <b>' + CONVERT(nvarchar, F.FZ_ID) + '</b> vom ' + CONVERT(nvarchar, FZ_Beginn, 104) + 
												' bis ' + CONVERT(nvarchar, FZ_Ende, 104) + ' in ' + FZ_Ort + ' erhalten. ' + 
												'Schön, dass Du mit dabei bist!<br><br>Anbei schicken wir Dir die Anmeldebestätigung als E-Mailanhang. ' + 
												'Bitte beachte auch die Angaben zur Bezahlung in der Bestätigung.<br><br>' + @strURL +
												'Da Du bis zum Beginn der Freizeit noch minderjährig bist, brauchst Du auf jeden Fall eine Bestätigung Deiner Eltern oder Erziehungsberechtigten, dass Du mit auf die Freizeit fahren darfst. ' +
												'Ohne diese Bestätigung ist Deine Anmeldung noch nicht abgeschlossen. Bitte lass Deine Eltern oder Erziehungsberechtigten das beigefügte Formular unterschreiben und gib es direkt bei <u><b>Deinem Gruppenleiter' + 
												ISNULL(Gruppenleiter, '</b></u> ') + 'ab.<br><br><br>' +
												'Viele Grüße<br><br>' + @strBenutzer + '</font></p></BODY></html>',

				@strBetreff					=	'Anmeldebestätigung ' + dbo.Präp_Freizeit(F.FZ_ID) + ' ' + F.FZ_Titel + ' in ' + FZ_Ort,

				@strBestätigungsart			=	'Anmeldebestätigung,' + Kat2.Kat_Klartext + ',' + FZ_Titel + ', ' + 'FZ-ID ' + CONVERT(nvarchar, F.FZ_ID)

	
	FROM	dbo.PersFZ PFZ
												
			INNER JOIN 
			dbo.Freizeiten F ON F.FZ_ID = PFZ.FZ_ID
												
			INNER JOIN
			dbo.Personen P ON P.Pers_ID = PFZ.Pers_ID

			LEFT OUTER JOIN
			dbo.Katalogwerte Kat2	ON	Kat_Schlüssel = 2
									AND	Kat_Wert = F.FZ_Art

			LEFT OUTER JOIN
			dbo.PersFZ_GL(@intID, '</b></u> ') AS GL ON PFZ.PersFZ_ID = GL.PersFZ_ID      

	WHERE	PFZ.PersFZ_ID = @intID


	-- Empfängeradresse ermitteln
	SELECT @strEmpfänger = 	(	SELECT			Email_Adresse

								FROM			PersFZ PFZ
			
												LEFT OUTER JOIN
												Akt_Emailadresse(0, NULL, NULL, NULL) AS PE ON PE.Pers_ID = PFZ.Pers_ID

								WHERE			PFZ.PersFZ_ID = @intID 
					
							) 
	
	-- E-Mailadresse bereinigen, falls leer
	IF @strEmpfänger = '; ' SET @strEmpfänger = NULL

	-- Ausgabe der zusammengestellten Werte
	SELECT	@intID AS PersFZ_ID, @strBetreff AS Betreff, @strMailtext AS Mailtext, @strEmpfänger AS Empfänger,
			@strEmpfängerCC AS EmpfängerCC, @strAnlage AS Anlage, @strBestätigungsart AS Bestätigungsart


	END




-- Anmeldebestätigung Freizeit Gruppenanmeldung
IF	@intBericht = 228

	BEGIN

	-- Zuerst einmal den Linktext zusammenstellen - zuletzt geändert am: 13.05.2021
	SELECT	@strURL = (	SELECT	DE_Online_URL + DE_PersFZ_Link_bestätigen_URL 
						FROM	Datenbankeinstellungen D INNER JOIN Benutzer B ON B.VER_ID = D.DE_VER_ID 
						WHERE	Benutzer_ID=@intBenutzer_ID) + '?ZC='
	
	SELECT	@strPersFZ_Link_ZC = (SELECT PersFZ_Link_ZC FROM PersFZ WHERE PersFZ_ID = @intID)


	IF	@strURL <> '' AND @strURL IS NOT NULL AND @strPersFZ_Link_ZC <> '' AND @strPersFZ_Link_ZC IS NOT NULL
		
		BEGIN
		SET @strURL = @strURL + @strPersFZ_Link_ZC + '&PersFZ_ID=' + CONVERT(nvarchar, @intID)
		SET @strURL =	'Bitte klicke einfach auf den nachfolgenden Link:<br><a href=' + CHAR(34) + 
						@strURL + Char(34) + '>' + @strURL + '</a><br><br>Wir wissen dann, dass Du als Gruppenleiter die E-Mail bekommen hast.<br><br>'
		END

		ELSE

		BEGIN
		SET @strURL =	'<br><br>'
		END


	-- Jetzt weitere Variablen & Betreff bestimmen
	SELECT		@strAnrede = [dbo].[Anrede](@intID, 3)

	-- Text zusammenstellen
	SELECT		@strMailtext				=	'<font face="Arial" size="2"><u><b>' + @strAnrede + ' ' + GL.Pers_Vorname + ' ' + GL.Pers_Nachname + ',</b></u><br><br>wir haben ' + 
												(CASE WHEN ISDATE(PersFZ_Anmeldedatum) = 1 THEN 'am <b>' + CONVERT(nvarchar, PersFZ_Anmeldedatum, 104) + '</b> ' ELSE '' END) +
												'Deine Gruppenanmeldung für ' + P.Pers_Vorname + ' ' + P.Pers_Nachname + ' ' + 
												dbo.Präp_Freizeit(F.FZ_ID) + ' ' + F.FZ_Titel + ' vom ' + CONVERT(nvarchar, FZ_Beginn, 104) + 
												' bis ' + CONVERT(nvarchar, FZ_Ende, 104) + ' in ' + FZ_Ort + ' erhalten. Schön, dass ' + P.Pers_Vorname +  ' mit dabei ist!<br><br>' +
												'Anbei schicken wir dir die Anmeldebestätigung als E-Mailanhang. ' + @strURL +
												'Bitte gib die beigefügte Anmeldebestätigung direkt an ' + P.Pers_Vorname + ' weiter.<br><br>' +
												'Viele Grüße<br><br>' + @strBenutzer + '</font></p></BODY></html>',

				@strBetreff					=	'Anmeldebestätigung ' + dbo.Präp_Freizeit(F.FZ_ID) + ' ' + F.FZ_Titel + ' in ' + FZ_Ort + ' (Gruppenanmeldung)',

				@strBestätigungsart			=	'Anmeldebestätigung GA,' + Kat2.Kat_Klartext + ',' + FZ_Titel + ', ' + 'FZ-ID ' + CONVERT(nvarchar, F.FZ_ID)
	

	FROM	PersFZ PFZ
	
			INNER JOIN 
			Freizeiten F	ON F.FZ_ID = PFZ.FZ_ID
		
			INNER JOIN
			Personen P		ON P.Pers_ID = PFZ.Pers_ID

			LEFT OUTER JOIN
			dbo.Katalogwerte Kat2	ON	Kat_Schlüssel = 2
									AND	Kat_Wert = F.FZ_Art
		
			LEFT OUTER JOIN
			PersFZRes PFR	ON PFR.PersFZ_ID = PFZ.PersFZ_ID
			
			LEFT OUTER JOIN
			Ressourcen R	ON R.Res_ID = PFR.Res_ID
			
			LEFT OUTER JOIN
			Personen GL		ON GL.Pers_ID = R.Pers_ID

	WHERE		PFZ.PersFZ_ID = @intID
			AND R.Res_Kategorie = 100
	

	-- Empfängeradresse ermitteln
	SELECT @strEmpfänger = 	(	SELECT			Email_Adresse
								FROM			PersFZ PFZ
												LEFT OUTER JOIN
												PersFZRes PFR	ON PFR.PersFZ_ID = PFZ.PersFZ_ID
												LEFT OUTER JOIN
												Ressourcen R	ON R.Res_ID = PFR.Res_ID
												LEFT OUTER JOIN
												Akt_Emailadresse(0, NULL, NULL, NULL) AS PE ON PE.Pers_ID = R.Pers_ID

								WHERE			PFZ.PersFZ_ID = @intID 
											AND R.Res_Kategorie = 100
					
							) 
	
	-- E-Mailadresse bereinigen, falls leer
	IF @strEmpfänger = '; ' SET @strEmpfänger = NULL

	-- Ausgabe der zusammengestellten Werte
	SELECT	@intID AS PersFZ_ID, @strBetreff AS Betreff, @strMailtext AS Mailtext, @strEmpfänger AS Empfänger,
			@strEmpfängerCC AS EmpfängerCC, @strAnlage AS Anlage, @strBestätigungsart AS Bestätigungsart


	END




-- Übersichtsblatt einer Person
IF	@intBericht = 300

	BEGIN

	SELECT		@strAnrede = [dbo].[Anrede](@intID, 2)
	

	-- Text zusammenstellen
	SELECT		@strMailtext				=	'<html><title>Übersichtsblatt von ' + Pers_Vorname + ' ' + Pers_Nachname + ' per E-Mail versenden</title>' + 
												'<style type="text/css">body { background-color:#FFFFFF; margin-left:10px; } p,li,td { font-size:85%; line-height:100%; font-family:Arial,sans-serif; }</style></head><BODY><p>' +
												'<font face="Arial" size="2"><u><b>' + @strAnrede + ' ' + Pers_Vorname + ' ' + Pers_Nachname + ',</b></u><br><br>' + 
												'im Anhang erhältst Du das aktuelle Übersichtsblatt Deiner beim Verband gespeicherten Basisdaten zugeschickt.<br><br>' + 
												'Sollten Angaben auf dem Blatt nicht mehr richtig sein, so lass es uns bitte einfach kurz wissen!<br><br><br>' + 
												'Viele Grüße<br><br>' + @strBenutzer + '</font></p></BODY></html>',

				@strBetreff					=	'Übersichtsblatt von ' +  Pers_Vorname + ' ' + Pers_Nachname
	
	FROM	Personen

	WHERE	Pers_ID = @intID


	-- Empfängeradresse ermitteln
	SELECT	@strEmpfänger =	Email_Adresse, 
			@intEmail_ID = Email_ID

	FROM	Personen P
			
			LEFT OUTER JOIN
			Akt_Emailadresse(0, NULL, NULL, NULL) AS PE ON PE.Pers_ID = P.Pers_ID

	WHERE	P.Pers_ID = @intID 

	-- Bestätigungsart für die E-Mailkategorisierung Bestimmen
	SELECT @strBestätigungsart = (SELECT 'Übersichtsblatt,' + 'Pers_ID ' + CONVERT(nvarchar, @intID))


	-- Ausgabe der zusammengestellten Werte
	SELECT	@intID AS Pers_ID, @strBetreff AS Betreff, @strMailtext AS Mailtext, @intEmail_ID AS Email_ID, @strEmpfänger AS Empfänger,
			@strEmpfängerCC AS EmpfängerCC, @strAnlage AS Anlage, @strBestätigungsart AS Bestätigungsart


	END



-- Freizeit-, Event- oder Schulungsliste einer Person
IF	@intBericht = 301

	BEGIN

	SELECT		@strAnrede = [dbo].[Anrede](@intID, 2)

	SELECT		@strBestätigungsart = (SELECT @strBetreff + 'liste, ' + 'Pers_ID ' + CONVERT(nvarchar, @intID))

	-- Text zusammenstellen
	SELECT		@strMailtext =		(	SELECT	'<html><title>' + @strBetreff + 'liste von ' + Pers_Vorname + ' ' + Pers_Nachname + ' per E-Mail versenden</title>' + 
												'<style type="text/css">body { background-color:#FFFFFF; margin-left:10px; } p,li,td { font-size:85%; line-height:100%; font-family:Arial,sans-serif; }</style></head><BODY><p>' +
												'<font face="Arial" size="2"><u><b>' + @strAnrede + ' ' + Pers_Vorname + ' ' + Pers_Nachname + ',</b></u><br><br>' + 
												'im Anhang erhältst Du Deine aktuellen ' + @strBetreff + 'listen des Verbands zugeschickt.<br><br>' + 
												'Sollten Angaben auf dem Blatt nicht mehr richtig sein, so lass es uns bitte einfach kurz wissen!<br><br><br>' + 
												'Viele Grüße<br><br>' + @strBenutzer + '</font></p></BODY></html>'
	
										FROM	Personen

										WHERE	Pers_ID = @intID)

    -- Betreff bestimmen
	SELECT		@strBetreff =		(	SELECT	@strBetreff + 'liste von ' +  Pers_Vorname + ' ' + Pers_Nachname
										FROM	Personen P WHERE Pers_ID = @intID)

	-- Empfängeradresse ermitteln
	SELECT	@strEmpfänger =	Email_Adresse, 
			@intEmail_ID = Email_ID

	FROM	Personen P

			LEFT OUTER JOIN
			Akt_Emailadresse(0, NULL, NULL, NULL) AS PE ON PE.Pers_ID = P.Pers_ID

	WHERE	P.Pers_ID = @intID 
	

	-- Ausgabe der zusammengestellten Werte
	SELECT	@intID AS Pers_ID, @strBetreff AS Betreff, @strMailtext AS Mailtext, @intEmail_ID AS Email_ID, @strEmpfänger AS Empfänger,
			@strEmpfängerCC AS EmpfängerCC, @strAnlage AS Anlage, @strBestätigungsart AS Bestätigungsart


	END



-- Geburtstagsgrüße
IF	@intBericht = 302

	BEGIN

	SELECT		@strAnrede = [dbo].[Anrede](@intID, 1)

	SET			@strBetreff = 'Herzlichen Glückwunsch zum Geburtstag!'

	SELECT		@strBestätigungsart = (SELECT 'Geburtstagsgrüße, ' + 'Pers_ID ' + CONVERT(nvarchar, @intID))

	-- Ggf. Bibeltext hinzufügen: eigener Text für heute, sonst Standardtext (Jahr 2000)
	DECLARE @dBibeltext date = CAST(GETDATE() AS date)
	IF NOT EXISTS (SELECT 1 FROM [Zentraldateien].dbo.Bibeltexte WHERE Bib_Datum = @dBibeltext)
			SET @dBibeltext = DATEFROMPARTS(2000, MONTH(@dBibeltext), DAY(@dBibeltext))
	SET @strText1 =	(	SELECT TOP 1 'Der Bibeltext für Deinen Geburtstag steht in ' + Bib_Vers + ':<br><br><i>' + Bib_Text + '</i><br><br><br>'
						FROM [Zentraldateien].dbo.Bibeltexte
						WHERE Bib_Datum = @dBibeltext AND Bib_Vers IS NOT NULL AND Bib_Text IS NOT NULL)


	-- Text zusammenstellen
	SELECT		@strMailtext =		(	SELECT	'<html><title>Geburtstagsgrüße für ' + Pers_Vorname + ' ' + Pers_Nachname + '</title>' + 
												'<style type="text/css">body { background-color:#FFFFFF; margin-left:10px; } p,li,td { font-size:85%; line-height:100%; font-family:Arial,sans-serif; }</style></head><BODY><p>' +
												'<font face="Arial" size="2"><u><b>' + @strAnrede + ' ' + Pers_Vorname + ',</b></u><br><br>' + 
												'zu Deinem ' + CONVERT(nvarchar, DATEDIFF(YY,  Pers_Geburtsdatum, CONVERT(date, GETDATE(), 104)) - CASE WHEN (MONTH(Pers_Geburtsdatum) = MONTH(CONVERT(date, GETDATE(), 104)) AND DAY(Pers_Geburtsdatum) > DAY(CONVERT(date, GETDATE(), 104)) OR MONTH(Pers_Geburtsdatum) > MONTH(CONVERT(date, GETDATE(), 104))) THEN 1 ELSE 0 END) +
												'. Geburtstag wünschen wir vom Verband Dir alles Gute, Gottes Segen und viel Glück im kommenden Lebensjahr!<br><br>' +
												'Wir würden uns freuen, wenn wir Dich im kommenden Jahr wieder auf einem unserer Events, einer Freizeit oder einer Schulung wiedersehen.<br><br>' + 
												ISNULL(@strText1, '') + 'Viele Grüße<br><br>' + @strBenutzer + '</font></p></BODY></html>'
	
										FROM	Personen

										WHERE	Pers_ID = @intID)



	-- Empfängeradresse ermitteln
	SELECT	@strEmpfänger =	Email_Adresse, 
			@intEmail_ID = Email_ID

	FROM	Personen P
			
			LEFT OUTER JOIN
			Akt_Emailadresse(0, NULL, NULL, NULL) AS PE ON PE.Pers_ID = P.Pers_ID

			WHERE			P.Pers_ID = @intID 

	
	-- Ausgabe der zusammengestellten Werte
	SELECT	@intID AS Pers_ID, @strBetreff AS Betreff, @strMailtext AS Mailtext, @intEmail_ID AS Email_ID, @strEmpfänger AS Empfänger,
			@strEmpfängerCC AS EmpfängerCC, @strAnlage AS Anlage, @strBestätigungsart AS Bestätigungsart


	END



-- Anforderung eines Führungszeugnisses
IF	@intBericht = 304

	BEGIN

	DECLARE @intAnzahlAktuelle	int
	DECLARE @dLetzes_FÜZ_Datum	date
	DECLARE	@strTemptext		nvarchar(MAX)


	-- Feststellen, ob die Person überhaupt ein Führungszeugnis benötigt
	SELECT		@intAnzahlAktuelle =	COUNT(FÜZ_ID),
				@dLetzes_FÜZ_Datum =	MAX(FÜZ_Ausstellungsdatum)
	FROM		dbo.Führungszeugnisse FÜZ
	WHERE		Pers_ID = @intID
			AND	DATEDIFF(dd, FÜZ_Ausstellungsdatum, GETDATE()) < 1825
			AND FÜZ_72a_Abs1_SGB_8 = 0
	
	IF @intAnzahlAktuelle > 0
		BEGIN
		SELECT	@strTemptext = 'Du hast uns schon ein <b>erweitertes</b> Führungszeugnis vorgelegt (Ausstellungsdatum: ' + CONVERT(nvarchar, @dLetzes_FÜZ_Datum, 104) + '). Für alle Maßnahmen bis ' + 
			                    CONVERT(nvarchar, DATEADD(DAY, 1825, @dLetzes_FÜZ_Datum), 104) + ' ist Dein Führungszeugnis noch gültig. Da die Gültigkeit aber nach 5 Jahren ausläuft, ist es sinnvoll, dass Du schon jetzt ein neues Führungszeugnis für die Mitarbeit bei zukünftigen Veranstaltungen beantragst.<br><br>'
		FROM	dbo.Benutzer B
				LEFT OUTER JOIN
				dbo.Akt_Datenbankeinstellungen() AS DE ON DE.Benutzer_ID = @intBenutzer_ID
		WHERE	b.Benutzer_ID = @intBenutzer_ID
		END
		ELSE
		BEGIN
		SELECT	@strTemptext = 'für deine Mitarbeit im ' + @strDE_VER_Bezeichnung_mittel + ' benötigen wir von Dir ein <b>erweitertes</b> Führungszeugnis.<br><br>'
		FROM	dbo.Benutzer B
				LEFT OUTER JOIN
				dbo.Akt_Datenbankeinstellungen() AS DE ON DE.Benutzer_ID = @intBenutzer_ID
		WHERE	b.Benutzer_ID = @intBenutzer_ID
		END


	SELECT		@strAnrede = [dbo].[Anrede](@intID, 2)
	
	SELECT		@strBetreff =		(	SELECT	'Anforderung eines Führungszeugnis für ' +  Pers_Vorname + ' ' + Pers_Nachname
										FROM	Personen P WHERE Pers_ID = @intID)

	-- Text zusammenstellen
	SELECT		@strMailtext =		(	SELECT	'<html><title>Anforderung eines Führungszeugnis für ' + Pers_Vorname + ' ' + Pers_Nachname + ' per E-Mail versenden</title>' + 
												'<style type="text/css">body { background-color:#FFFFFF; margin-left:10px; } p,li,td { font-size:85%; line-height:100%; font-family:Arial,sans-serif; }</style></head><BODY><p>' +
												'<font face="Arial" size="2"><u><b>' + @strAnrede + ' ' + Pers_Vorname + ' ' + Pers_Nachname + ',</b></u><br><br>' + @strTemptext +
                                                'Alle Details dazu sowie eine Bestätigung, damit Du das erweiterte Führungszeugnis kostenfrei anfordern kannst findest Du in der Anlage als PDF.<br><br><br>' +
												'Viele Grüße<br><br>' + @strBenutzer + '</font></p></BODY></html>'
	
										FROM	Personen

										WHERE	Pers_ID = @intID)

	-- Empfängeradresse ermitteln
	SELECT	@strEmpfänger =	Email_Adresse, 
			@intEmail_ID = Email_ID

	FROM	Personen P
			
			LEFT OUTER JOIN
			Akt_Emailadresse(0, NULL, NULL, NULL) AS PE ON PE.Pers_ID = P.Pers_ID

	WHERE	P.Pers_ID = @intID 

	-- Bestätigungsart für die E-Mailkategorisierung Bestimmen
	SELECT @strBestätigungsart = (SELECT 'Führungszeugnis,' + 'Pers_ID ' + CONVERT(nvarchar, @intID))


	-- Ausgabe der zusammengestellten Werte
	SELECT	@intID AS Pers_ID, @strBetreff AS Betreff, @strMailtext AS Mailtext, @intEmail_ID AS Email_ID, @strEmpfänger AS Empfänger,
			@strEmpfängerCC AS EmpfängerCC, @strAnlage AS Anlage, @strBestätigungsart AS Bestätigungsart

	RETURN
	END




-- Erinnerung an eine noch ausstehende Schulung zum Kinderschutz
IF	@intBericht = 306

	BEGIN

	SELECT		@strAnrede = [dbo].[Anrede](@intID, 2)
	
	SELECT		@strBetreff =		(	SELECT	'Erinnerung an eine fehlende Schulung zum Kinderschutz - ' +  Pers_Vorname + ' ' + Pers_Nachname
										FROM	Personen P
												INNER JOIN
												PersFZ PFZ	ON P.Pers_ID = PFZ.Pers_ID 
										WHERE	PersFZ_ID = @intID)

	-- Text zusammenstellen
	SELECT		@strMailtext =		(	SELECT	'<html><title>Erinnerung an eine fehlende Schulung zum Kinderschutz - ' + Pers_Vorname + ' ' + Pers_Nachname + '</title>' + 
												'<style type="text/css">body { background-color:#FFFFFF; margin-left:10px; } p,li,td { font-size:85%; line-height:100%; font-family:Arial,sans-serif; }</style></head><BODY><p>' +
												'<font face="Arial" size="2"><u><b>' + @strAnrede + ' ' + Pers_Vorname + ' ' + Pers_Nachname + ',</b></u><br><br>' + 
												'schön, dass Du mit dabei bist und Dich bereit erklärt hast, als Mitarbeiter ' + dbo.Präp_Freizeit(F.FZ_ID) + ' ' + F.FZ_Titel + ' (<b>Nr. ' + CONVERT(nvarchar, F.FZ_ID) + '</b>) ' + 
												' vom ' + CONVERT(nvarchar, FZ_Beginn, 104) + ' bis ' + CONVERT(nvarchar, FZ_Ende, 104) + ' in ' + FZ_Ort + ' mitzuarbeiten.<br><br>' + 
												'Mit dieser E-Mail wollen wir Dich noch daran erinnern, dass alle Freizeitmitarbeiter eine Sensibilisierungsschulung und alle Freizeitleiter eine Grundlagenschulung zum Kinderschutz besucht haben sollen.<br><br>' +
												'Falls Du die entsprechende Schulung schon besucht hast, bitten wir Dich um eine kurze Rückmeldung, wann und wo das war.<br><br><br>' +
												'Viele Grüße<br><br>' + @strBenutzer + '</font></p></BODY></html>'
	
										FROM	Personen P

												INNER JOIN
												PersFZ PFZ		ON	P.Pers_ID = PFZ.Pers_ID

												INNER JOIN
												Freizeiten F	ON F.FZ_ID = PFZ.FZ_ID

										WHERE	PersFZ_ID = @intID)


	-- Empfängeradresse ermitteln
	SELECT	@strEmpfänger =	Email_Adresse, 
			@intEmail_ID = Email_ID

	FROM	Personen P

			INNER JOIN
			PersFZ	PFZ	ON P.Pers_ID = PFZ.Pers_ID
			
			LEFT OUTER JOIN
			Akt_Emailadresse(0, NULL, NULL, NULL) AS PE ON PE.Pers_ID = P.Pers_ID

	WHERE	PersFZ_ID = @intID 

	-- Bestätigungsart für die E-Mailkategorisierung Bestimmen
	SELECT @strBestätigungsart = (SELECT 'Erinnerung an fehlende Schulung,' + 'Pers_ID ' + CONVERT(nvarchar, @intID))


	-- Ausgabe der zusammengestellten Werte
	SELECT	@intID AS Pers_ID, @strBetreff AS Betreff, @strMailtext AS Mailtext, @intEmail_ID AS Email_ID, @strEmpfänger AS Empfänger,
			@strEmpfängerCC AS EmpfängerCC, @strAnlage AS Anlage, @strBestätigungsart AS Bestätigungsart


	END


-- Spendenquittung an einzelne Person per E-Mail verschicken
IF	@intBericht = 402

	BEGIN

	-- Jetzt weitere Variablen
	SELECT		@strAnrede = [dbo].[Anrede](@intID, 2)

	-- Text zusammenstellen
	SELECT		@strMailtext =		(	SELECT	'<font face="Arial" size="2"><u><b>' + @strAnrede + ' ' + Pers_Vorname + ' ' + Pers_Nachname + 
												',</b></u><br><br>anbei senden wir Dir den elektronischen Abdruck einer Spendenquittung zu. ' + 
												'Bitte beachte, dass nur Originalquittung auch tatsächlich beim Finanzamt eingereicht werden dürfen! ' +
												'Diese Spendenquittung dient daher nur zur allgemeinen Information<br><br>' + 
												'Viele Grüße<br><br>' + @strBenutzer + '</font></p></BODY></html>'
	
										FROM	Personen P

										WHERE	Pers_ID = @intID)

	-- Empfängeradresse ermitteln
	SELECT	@strEmpfänger = 	Email_Adresse,
			@intEmail_ID = Email_ID

	FROM	Personen P

			LEFT OUTER JOIN
			Akt_Emailadresse(0, NULL, NULL, NULL) AS PE ON PE.Pers_ID = P.Pers_ID

	WHERE	P.Pers_ID = @intID 
					
							 
	
	-- E-Mailadresse bereinigen, falls leer
	IF @strEmpfänger = '; ' SET @strEmpfänger = NULL

	-- Bestätigungsart für die E-Mailkategorisierung Bestimmen
	SELECT @strBestätigungsart = (SELECT 'Spendenquittung,' + 'Pers-ID ' + CONVERT(nvarchar, @intID))


	-- Ausgabe der zusammengestellten Werte
	SELECT	@intID AS Pers_ID, @intEmail_ID AS Email_ID, @strBetreff AS Betreff, @strMailtext AS Mailtext, @strEmpfänger AS Empfänger,
			@strEmpfängerCC AS EmpfängerCC, @strAnlage AS Anlage, @strBestätigungsart AS Bestätigungsart


	END


-- Schulungszertifikat Kinderschutz
IF	@intBericht = 500

	BEGIN

	-- Jetzt weitere Variablen & Betreff bestimmen
	SELECT		@strAnrede = [dbo].[Anrede](@intID, 2)
	                                        



	-- Text zusammenstellen
	SELECT		@strMailtext				=	'<font face="Arial" size="2"><u><b>' + @strAnrede + ' ' + Pers_Vorname + ' ' + Pers_Nachname + ',</b></u><br><br>' + 
												'mit dieser E-Mail schicken wir Dir Dein Schulungszertifikat für folgende Schulung: ' + ' ' + F.FZ_Titel + ' (<b>Nr. ' + CONVERT(nvarchar, F.FZ_ID) + '</b>) ' + 
												' vom ' + CONVERT(nvarchar, FZ_Beginn, 104) + 
												' bis ' + CONVERT(nvarchar, FZ_Ende, 104) + ' in ' + FZ_Ort + '.<br><br>' + 
												'Viele Grüße<br><br>' + @strBenutzer + '</font></p></BODY></html>',

				@strBetreff					=	'Schulungszertifikat ' + dbo.Präp_Freizeit(F.FZ_ID) + ' ' + F.FZ_Titel + ' in ' + FZ_Ort,

				@strBestätigungsart			=	'Schulungszertifikat,' + Kat2.Kat_Klartext + ',' + FZ_Titel + ', ' + 'FZ-ID ' + CONVERT(nvarchar, F.FZ_ID)

	
	FROM	PersFZ PFZ
												
			INNER JOIN 
			Freizeiten F ON F.FZ_ID = PFZ.FZ_ID
												
			INNER JOIN
			Personen P ON P.Pers_ID = PFZ.Pers_ID

			LEFT OUTER JOIN
			dbo.Katalogwerte Kat2	ON	Kat_Schlüssel = 2
									AND	Kat_Wert = F.FZ_Art

	WHERE	PersFZ_ID = @intID

	-- Empfängeradresse ermitteln
	SELECT @strEmpfänger = 	(	SELECT			Email_Adresse

								FROM			PersFZ PFZ
			
												LEFT OUTER JOIN
												Akt_Emailadresse(0, NULL, NULL, NULL) AS PE ON PE.Pers_ID = PFZ.Pers_ID

								WHERE			PFZ.PersFZ_ID = @intID 
					
							) 
	
	-- E-Mailadresse bereinigen, falls leer
	IF @strEmpfänger = '; ' SET @strEmpfänger = NULL

	-- Ausgabe der zusammengestellten Werte
	SELECT	@intID AS PersFZ_ID, @strBetreff AS Betreff, @strMailtext AS Mailtext, @strEmpfänger AS Empfänger,
			@strEmpfängerCC AS EmpfängerCC, @strAnlage AS Anlage, @strBestätigungsart AS Bestätigungsart


	END





-- Benachrichtigung an einen Datenbankbenutzer, wenn ein anderer Nutzer einen Komplettexport veranlasst
IF	@intBericht = 901

	BEGIN

	-- Text zusammenstellen
	SELECT	@strMailtext =		'<font face="Arial" size="2"><u><b>Liebe/r ' + Benutzer_Vorname + ',' + 
								'</b></u><br><br>Du bekommst diese automatisch generierte E-Mail, da ich den Komplettexport ' + 
								'der Daten unserer Munus-Datenbank veranlasst habe.<br><br>' +
								'Viele Grüße<br><br>' + @strBenutzer + '</font></p></BODY></html>',
	
			@strEmpfänger = Benutzer_Emailadresse
	
	FROM	dbo.Benutzer B

	WHERE	Benutzer_ID = @intID
	

	-- Bestätigungsart für die E-Mailkategorisierung Bestimmen
	SELECT @strBestätigungsart = (SELECT 'Benachrichtigung Komplettexport,Notfallfunktion,' + 'Benutzer-ID ' + CONVERT(nvarchar, @intBenutzer_ID))


	-- Ausgabe der zusammengestellten Werte
	SELECT	@intID AS Pers_ID, @strBetreff AS Betreff, @strMailtext AS Mailtext, @strEmpfänger AS Empfänger,
			@strEmpfängerCC AS EmpfängerCC, @strAnlage AS Anlage, @strBestätigungsart AS Bestätigungsart

	
	RETURN

	END




-- Benachrichtigung an einen Datenbankbenutzer, wenn ein anderer Nutzer sich über die Notfallfunktion die Berechtigung "Entwickler" vergeben hat
IF	@intBericht = 904

	BEGIN

	-- Text zusammenstellen
	SELECT	@strMailtext =		'<font face="Arial" size="2"><u><b>Liebe/r ' + Benutzer_Vorname + ',' + 
								'</b></u><br><br>Du bekommst diese automatisch generierte E-Mail, da ich mir über die Notfallfunktion ' + 
								'unserer Munus-Datenbank die Berechtigung "Entwickler" zugeteilt habe.<br><br>' +
								'Viele Grüße<br><br>' + @strBenutzer + '</font></p></BODY></html>',
	
			@strEmpfänger = Benutzer_Emailadresse
	
	FROM	dbo.Benutzer B

	WHERE	Benutzer_ID = @intID
	

	-- Bestätigungsart für die E-Mailkategorisierung Bestimmen
	SELECT @strBestätigungsart = (SELECT 'Benachrichtigung Entwicklerberechtigung,Notfallfunktion,' + 'Benutzer-ID ' + CONVERT(nvarchar, @intBenutzer_ID))


	-- Ausgabe der zusammengestellten Werte
	SELECT	@intID AS Pers_ID, @strBetreff AS Betreff, @strMailtext AS Mailtext, @strEmpfänger AS Empfänger,
			@strEmpfängerCC AS EmpfängerCC, @strAnlage AS Anlage, @strBestätigungsart AS Bestätigungsart

	
	RETURN

	END





		

RETURN







GO
