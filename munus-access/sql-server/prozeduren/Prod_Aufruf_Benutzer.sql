USE [Munus]
GO
/****** Objekt:  StoredProcedure [dbo].[Prod_Aufruf_Benutzer]    Skriptdatum: 14.11.2026 23:19:07 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE PROCEDURE [dbo].[Prod_Aufruf_Benutzer] 
           
	@intBenutzer_ID		int		= NULL,
	@intAufrufart		int		= 1,
	@dTimestamp			date	= NULL, 
	@intLogSys_Art		int		= 1
		


AS  


DECLARE	@bBenutzer_Entwickler	bit
DECLARE	@strBenutzer_Klartext	NVARCHAR(100)



-- Alle Benutzer aufrufen
IF	@intAufrufart = 1
	
	BEGIN

	SELECT		Benutzer_ID, VER_ID, Benutzer_Vorname, Benutzer_Nachname, Benutzer_Funktion, Benutzer_Emailadresse, Benutzer_Vorwahl, 
				Benutzer_Rufnummer, Benutzer_Durchwahl, Benutzer_Vorwahl_Fax, Benutzer_Rufnummer_Fax, Benutzer_Durchwahl_Fax, Benutzer_Ort, 
				Benutzer_Systemname, Benutzer_Computername, Benutzer_Hinweiston, Benutzer_Kennwort, Benutzer_Komplettliste, Benutzer_Newsletter, 
				Benutzer_Geburtstagsmail, Benutzer_Berechtigungen_setzen, Benutzer_Katalogverwaltung, Benutzer_Entwickler, Benutzer_Datenimport, 
				Benutzer_Onlinerecht, Benutzer_Freizeitdokumente, Benutzer_Freizeitfinanzen, Benutzer_Teilnehmergebühren, Benutzer_Kassierer, 
				Benutzer_Buchhaltungsdaten_sehen, Benutzer_Buchhaltungsdaten_schreiben, Benutzer_Buchungskonten_schreiben, Benutzer_Vorortanmeldung, 
				Benutzer_Datenänderung, Benutzer_Datenlöschung, Benutzer_Emailversand_über_DB, Benutzer_Log_anzeigen, Benutzer_Adressexport, 
				Benutzer_Führungszeugnis_sehen, Benutzer_Führungszeugnis_schreiben, Benutzer_Führungszeugnis_email, Benutzer_Abrechnungsdaten_sehen, 
				Benutzer_Abrechnungsdaten_schreiben, Benutzer_Datenübernahme_Anmeldungen, Benutzer_Programmpfad, Benutzer_Speicherpfad, Benutzer_Datenschutz, Benutzer_inaktiv, 
				Benutzer_Anlagedatum, Benutzer_angelegt_durch, Benutzer_Letzte_Änderung, Benutzer_geändert_durch
	FROM		dbo.Benutzer
	WHERE		(Benutzer_ID = @intBenutzer_ID OR @intBenutzer_ID IS NULL)
	RETURN
	END


-- Aktive Benutzer aufrufen
IF	@intAufrufart = 2
	
	BEGIN

	SELECT		Benutzer_ID, Benutzer_Nachname, Benutzer_Vorname, Benutzer_Emailadresse
	FROM		dbo.Benutzer
	WHERE		Benutzer_inaktiv = 0
	RETURN
	END


-- Aktive Benutzer aufrufen - aber nicht den aktuellen Benutzer
IF	@intAufrufart = 3
	
	BEGIN

	SELECT		Benutzer_ID
	FROM		dbo.Benutzer
	WHERE		Benutzer_inaktiv = 0
			AND	Benutzer_ID <> @intBenutzer_ID
	RETURN
	END



-- NUR ENTWICKLER: Ruft die Benutzeranmeldungen / die Benutzerstatistik ab einem bestimmten Datum auf
IF	@intAufrufart = 4
	
	BEGIN

	SELECT	@bBenutzer_Entwickler	= Benutzer_Entwickler,
			@strBenutzer_Klartext	= Benutzer_Vorname + ' ' + Benutzer_Nachname
	FROM	dbo.Benutzer 
	WHERE	Benutzer_ID = @intBenutzer_ID

	
	IF	@bBenutzer_Entwickler = 1
		BEGIN

		SELECT			LogSys_ID, LogSys_Art, LogSys_Art_Klartext, VER_Name, LogSys_Benutzer_ID,
						LogSys_Benutzer_Klartext, LogSys_Zusatztext, LogSys_Timestamp

		FROM			[Zentraldateien].[dbo].[LogSys] LS

						LEFT OUTER JOIN
						[Zentraldateien].[dbo].[Verbände] G	ON	LS.LogSys_VER_ID = G.VER_ID

		WHERE			LogSys_Benutzer_Klartext <> @strBenutzer_Klartext
					AND	LogSys_Benutzer_Klartext <> 'Max Mustermann'
					AND (LogSys_Art = @intLogSys_Art OR @intLogSys_Art IS NULL)
					AND	(CONVERT(date, LogSys_Timestamp) >= @dTimestamp OR @dTimestamp IS NULL)

		ORDER BY		LogSys_ID
		RETURN
		END

		-- Die Berechtigung zum Aufruf fehlt
		ELSE

		BEGIN

		SELECT	NULL AS	LogSys_ID, NULL AS LogSys_Art, NULL AS LogSys_Art_Klartext, NULL AS VER_Name, NULL AS LogSys_Benutzer_ID,
				NULL AS LogSys_Benutzer_Klartext, NULL AS LogSys_Zusatztext, NULL AS LogSys_Timestamp

		END

	END





RETURN




GO
