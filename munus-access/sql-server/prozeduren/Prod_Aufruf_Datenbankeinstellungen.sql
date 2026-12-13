USE [Munus]
GO
/****** Objekt:  StoredProcedure [dbo].[Prod_Aufruf_Datenbankeinstellungen]    Skriptdatum: 14.11.2026 23:19:07 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO


CREATE PROCEDURE [dbo].[Prod_Aufruf_Datenbankeinstellungen] 
           
	@intID				int	= NULL,
	@intAufrufart		int = 1,
	@bFE_gesperrt		bit	= 0
		

AS


-- Aufruf aller Datenbankeinstellungen für das Datenbankmenü
IF	@intAufrufart = 1

	BEGIN
	SELECT		*
	FROM		dbo.Datenbankeinstellungen
	WHERE		DE_VER_ID = @intID
	END


-- Aufruf ausgewählter Datenbankeinstellungen, damit diese online gestellt werden können
IF	@intAufrufart = 2

	BEGIN
	SELECT		DE.DE_ID, DE_VER_ID, DE_VER_Bezeichnung, DE_VER_Bezeichnung_mittel, 
				DE_VER_Bezeichnung_kurz, 
				Adr_Straße, Adr_Nr_von, Adr_Buchstabe, Adr_PLZ, Adr_Ort, Email_Adresse, Email_Adresse AS Email_Adresse_Kassierer, 
				AR.Tel_Vorwahl AS Tel_Vorwahl, AR.Tel_Rufnummer AS Tel_Rufnummer, AF.Tel_Vorwahl AS Fax_Vorwahl, AF.Tel_Rufnummer AS Fax_Rufnummer,	
				DE_VER_URL, 
				DE_Online_URL, DE_PersGmd_bestätigen_URL AS DE_PersGmd_bestaetigen_URL, DE_NLS_URL, 
				DE_Pers_Religion_Anzeige, 0 AS DE_Format_Bestaetigungsmails, DE_VER_Datenschutzerklaerung
				
	FROM		dbo.Datenbankeinstellungen DE
				
				LEFT OUTER JOIN
				dbo.Akt_Adresse_DE(0)			AA	ON AA.DE_ID = DE.DE_ID

				LEFT OUTER JOIN
				dbo.Akt_Emailadresse_DE(0)		AE	ON AE.DE_ID = DE.DE_ID

				LEFT OUTER JOIN
				dbo.Akt_Rufnummer_DE(0, 0, 0)	AR	ON AR.DE_ID = DE.DE_ID

				LEFT OUTER JOIN
				dbo.Akt_Rufnummer_DE(0, 0, 1)	AF	ON AF.DE_ID = DE.DE_ID


	WHERE		DE_VER_ID = @intID
	END



-- Aufruf der zusammengestellten Datenbankeinstellungen für die Datenbanknutzung
IF	@intAufrufart = 3

	BEGIN


	SELECT	Benutzer_ID, B.VER_ID, Benutzer_Vorname, Benutzer_Nachname, Benutzer_Funktion, Benutzer_Emailadresse, Benutzer_Vorwahl, Benutzer_Rufnummer, 
			Benutzer_Durchwahl, Benutzer_Vorwahl_Fax, Benutzer_Rufnummer_Fax, Benutzer_Durchwahl_Fax, Benutzer_Ort, Benutzer_Systemname, Benutzer_Computername, 
			Benutzer_Hinweiston, Benutzer_Kennwort, Benutzer_Komplettliste, Benutzer_Newsletter, Benutzer_Geburtstagsmail, Benutzer_Berechtigungen_setzen, 
			Benutzer_Katalogverwaltung, Benutzer_Entwickler, Benutzer_Datenimport, Benutzer_Onlinerecht, Benutzer_Freizeitdokumente, Benutzer_Freizeitfinanzen, 
			Benutzer_Teilnehmergebühren, Benutzer_Kassierer, Benutzer_Buchhaltungsdaten_sehen, Benutzer_Buchhaltungsdaten_schreiben, 
			Benutzer_Buchungskonten_schreiben, Benutzer_Vorortanmeldung, Benutzer_Datenänderung, Benutzer_Datenlöschung, Benutzer_Emailversand_über_DB, 
			Benutzer_Log_anzeigen, Benutzer_Adressexport, Benutzer_Führungszeugnis_sehen, Benutzer_Führungszeugnis_schreiben, 
			Benutzer_Führungszeugnis_email, Benutzer_Abrechnungsdaten_sehen, Benutzer_Abrechnungsdaten_schreiben, 
			Benutzer_Programmpfad, Benutzer_Speicherpfad, Benutzer_Datenschutz, Benutzer_Datenübernahme_Anmeldungen, Benutzer_inaktiv, 
			DE.DE_ID, DE_VER_ID, DE_VER_URL, DE_DB_Nutzungsart, DE_HMAC_Schluessel, DE_Emailversand_DB, DE_Emailversand_smtpserver, DE_Emailversand_smtpserverport, 
			DE_Emailversand_smtpauthenticate, DE_Emailversand_sendusing, DE_Emailversand_smtpusessl, DE_Emailversand_smtpconnectiontimeout, 
			DE_Emailversand_smtpaccountname, DE_Emailversand_sendemailaddress, DE_Emailversand_smtpuserreplyemailaddress, DE_Emailversand_sendusername,
			DE_Emailversand_sendpassword, DE_Emailversand_Kopie_BCC_an, DE_VER_Bezeichnung, DE_VER_Bezeichnung_mittel, DE_VER_Bezeichnung_kurz, 
			DE_VER_Bezeichnung_Zusatz, 
		
			Email_Adresse AS DE_VER_Email, 
			ISNULL(Adr_Straße, '') + ' ' + ISNULL(CONVERT(NVARCHAR, Adr_Nr_von), '') + ISNULL(Adr_Buchstabe, '') AS DE_VER_Straße,
			Adr_PLZ + ' ' + Adr_Ort AS DE_VER_Ort,
			Adr_Bundesland_Klartext AS DE_VER_Bundesland,
			'T (' + AR.Tel_Vorwahl + ') ' +  AR.Tel_Rufnummer AS DE_VER_Telefon,
			'F (' + AF.Tel_Vorwahl + ') ' +  AF.Tel_Rufnummer AS DE_VER_Fax,
			Kto_IBAN AS DE_VER_IBAN, Kto_BIC AS DE_VER_BIC, Kto_Bank AS DE_VER_Bank, 

			DE_Online_URL, DE_Internetforum, DE_Superuser_Kennwort, 
			DE_Anmeldung, DE_Anmeldung_URL, DE_Anmeldung_URL_online,
			DE_Anmeldung_importiert, DE_Freizeit_URL, DE_Freizeitoption_URL, DE_Ressource_URL, DE_Ressource_einlesen_URL, DE_Ressource_importiert_URL, 
			DE_Freizeit_Gruppe_einlesen_URL, DE_Freizeit_Gruppe_importiert_URL, DE_PersFZ, DE_PersFZ_Link_URL, DE_PersFZ_Link_bestätigen_URL, 
			DE_PersFZ_Link_einlesen_URL, DE_PersFZ_Link_importiert_URL, DE_PersGmd, DE_PersGmd_URL, DE_PersGmd_bestätigen_URL, 
			DE_PersGmd_einlesen_URL, DE_PersGmd_importiert_URL, DE_TLA, DE_TLA_URL, DE_TLA_bestätigen_URL, DE_TLA_einlesen_URL, DE_TLA_importiert_URL, DE_NLS, 
			DE_NLS_URL, DE_NLS_bestätigen_URL, DE_NLS_einlesen_URL, DE_NLS_importiert_URL, DE_NLS_Fehler_URL, DE_Newsletter_URL, DE_Newsletterabos, 
			DE_Newsletterabos_einlesen_URL, DE_Newsletterabos_importiert_URL, DE_JUR_anzeigen, VER_Name, VER_Kürzel, VER_Homepage

	FROM	dbo.Benutzer B

			INNER JOIN 
			dbo.Datenbankeinstellungen DE ON B.VER_ID = DE.DE_VER_ID

			INNER JOIN
			dbo.Verbände G	ON B.VER_ID = G.VER_ID

			LEFT OUTER JOIN
			dbo.Akt_Adresse_DE(0) AA			ON AA.DE_ID = DE.DE_ID

			LEFT OUTER JOIN
			dbo.Akt_Emailadresse_DE(0) AE		ON AE.DE_ID = DE.DE_ID

			LEFT OUTER JOIN
			dbo.Akt_Konto_DE(0) AK				ON AK.DE_ID = DE.DE_ID

			LEFT OUTER JOIN
			dbo.Akt_Rufnummer_DE(0, 0, 0) AR	ON AR.DE_ID = DE.DE_ID

			LEFT OUTER JOIN
			dbo.Akt_Rufnummer_DE(0, 0, 1) AF	ON AF.DE_ID = DE.DE_ID

			CROSS JOIN
			(SELECT @bFE_gesperrt AS FE_gesperrt) AS Gesperrt

	WHERE	Benutzer_ID = @intID

	END






RETURN





GO
