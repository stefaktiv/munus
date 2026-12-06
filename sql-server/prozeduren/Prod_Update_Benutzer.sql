USE [Munus]
GO
/****** Objekt:  StoredProcedure [dbo].[Prod_Update_Benutzer]    Skriptdatum: 14.11.2026 23:19:07 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE PROCEDURE [dbo].[Prod_Update_Benutzer]


	@intBenutzer_ID								int				= 0,
	@intVER_ID									int				= NULL,
	@strBenutzer_Vorname						nvarchar(50)	= NULL,
	@strBenutzer_Nachname						nvarchar(50)	= NULL,
	@strBenutzer_Funktion						nvarchar(100)	= NULL,
	@strBenutzer_Emailadresse					nvarchar(100)	= NULL,
	@strBenutzer_Vorwahl						nvarchar(10)	= NULL,
	@strBenutzer_Rufnummer						nvarchar(10)	= NULL,
	@strBenutzer_Durchwahl						nvarchar(10)	= NULL,
	@strBenutzer_Vorwahl_Fax					nvarchar(10)	= NULL,
	@strBenutzer_Rufnummer_Fax					nvarchar(10)	= NULL,
	@strBenutzer_Durchwahl_Fax					nvarchar(10)	= NULL,
	@strBenutzer_Ort							nvarchar(50)	= NULL,
	@strBenutzer_Systemname						nvarchar(50)	= NULL,
	@strBenutzer_Computername					nvarchar(50)	= NULL,
	@intBenutzer_Hinweiston						int				= NULL,
	@strBenutzer_Kennwort						nvarchar(200)	= NULL,
	@bBenutzer_Komplettliste					bit				= NULL,
	@bBenutzer_Newsletter						bit				= NULL,
	@bBenutzer_Geburtstagsmail					bit				= NULL,
	@bBenutzer_Berechtigungen_setzen			bit				= NULL,
	@bBenutzer_Katalogverwaltung				bit				= NULL,
	@bBenutzer_Entwickler						bit				= NULL,
	@bBenutzer_Datenimport						bit				= NULL,
	@bBenutzer_Onlinerecht						bit				= NULL,
	@bBenutzer_Freizeitdokumente				bit				= NULL,
	@bBenutzer_Freizeitfinanzen					bit				= NULL,
	@bBenutzer_Teilnehmergebühren				bit				= NULL,
	@bBenutzer_Kassierer						bit				= NULL,
	@bBenutzer_Buchhaltungsdaten_sehen			bit				= NULL,
	@bBenutzer_Buchhaltungsdaten_schreiben		bit				= NULL,
	@bBenutzer_Buchungskonten_schreiben			bit				= NULL,
	@bBenutzer_Vorortanmeldung					bit				= NULL,
	@bBenutzer_Datenänderung					bit				= NULL,
	@bBenutzer_Datenlöschung					bit				= NULL,
	@bBenutzer_Emailversand_über_DB				bit				= NULL,
	@bBenutzer_Log_anzeigen						bit				= NULL,
	@bBenutzer_Adressexport						bit				= NULL,
	@bBenutzer_Führungszeugnis_sehen			bit				= NULL,
	@bBenutzer_Führungszeugnis_schreiben		bit				= NULL,
	@bBenutzer_Führungszeugnis_email			bit				= NULL,
	@bBenutzer_Abrechnungsdaten_sehen			bit				= NULL,
	@bBenutzer_Abrechnungsdaten_schreiben		bit				= NULL,
	@bBenutzer_Datenschutz						bit				= NULL,
	@bBenutzer_Datenübernahme_Anmeldungen		bit				= NULL,
	@strBenutzer_Programmpfad					nvarchar(255)	= NULL,
	@strBenutzer_Speicherpfad					nvarchar(255)	= NULL,
	@bBenutzer_inaktiv							bit				= NULL,
	@intBearbeiter_ID							int				= NULL,	-- handelnder Benutzer
	@intAufrufart								int				= 1



AS  



IF 	@intBenutzer_ID = 0
	RETURN


-- Es sollen nur die übergebenen Werte geändert werden - Nullwerte werden ignoriert
IF	@intAufrufart = 1

	BEGIN

	UPDATE dbo.Benutzer

	SET		VER_ID									= COALESCE(@intVER_ID, VER_ID), 
			Benutzer_Vorname						= COALESCE(@strBenutzer_Vorname, Benutzer_Vorname), 
			Benutzer_Nachname						= COALESCE(@strBenutzer_Nachname, Benutzer_Nachname), 
			Benutzer_Funktion						= COALESCE(@strBenutzer_Funktion, Benutzer_Funktion), 
			Benutzer_Emailadresse					= COALESCE(@strBenutzer_Emailadresse, Benutzer_Emailadresse), 
			Benutzer_Vorwahl						= COALESCE(@strBenutzer_Vorwahl, Benutzer_Vorwahl), 
			Benutzer_Rufnummer						= COALESCE(@strBenutzer_Rufnummer, Benutzer_Rufnummer), 
			Benutzer_Durchwahl						= COALESCE(@strBenutzer_Durchwahl, Benutzer_Durchwahl), 
			Benutzer_Vorwahl_Fax					= COALESCE(@strBenutzer_Vorwahl_Fax, Benutzer_Vorwahl_Fax), 
			Benutzer_Rufnummer_Fax					= COALESCE(@strBenutzer_Rufnummer_Fax, Benutzer_Rufnummer_Fax), 
			Benutzer_Durchwahl_Fax					= COALESCE(@strBenutzer_Durchwahl_Fax, Benutzer_Durchwahl_Fax), 
			Benutzer_Ort							= COALESCE(@strBenutzer_Ort, Benutzer_Ort), 
			Benutzer_Systemname						= COALESCE(@strBenutzer_Systemname, Benutzer_Systemname), 
			Benutzer_Computername					= COALESCE(@strBenutzer_Computername, Benutzer_Computername), 
			Benutzer_Hinweiston						= COALESCE(@intBenutzer_Hinweiston, Benutzer_Hinweiston), 
			Benutzer_Kennwort						= COALESCE(@strBenutzer_Kennwort, Benutzer_Kennwort), 
			Benutzer_Komplettliste					= COALESCE(@bBenutzer_Komplettliste, Benutzer_Komplettliste), 
			Benutzer_Newsletter						= COALESCE(@bBenutzer_Newsletter, Benutzer_Newsletter), 
			Benutzer_Geburtstagsmail				= COALESCE(@bBenutzer_Geburtstagsmail, Benutzer_Geburtstagsmail), 
			Benutzer_Berechtigungen_setzen			= COALESCE(@bBenutzer_Berechtigungen_setzen, Benutzer_Berechtigungen_setzen), 
			Benutzer_Katalogverwaltung				= COALESCE(@bBenutzer_Katalogverwaltung, Benutzer_Katalogverwaltung), 
			Benutzer_Entwickler						= COALESCE(@bBenutzer_Entwickler, Benutzer_Entwickler), 
			Benutzer_Datenimport					= COALESCE(@bBenutzer_Datenimport, Benutzer_Datenimport), 
			Benutzer_Onlinerecht					= COALESCE(@bBenutzer_Onlinerecht, Benutzer_Onlinerecht), 
			Benutzer_Freizeitdokumente				= COALESCE(@bBenutzer_Freizeitdokumente, Benutzer_Freizeitdokumente), 
			Benutzer_Freizeitfinanzen				= COALESCE(@bBenutzer_Freizeitfinanzen, Benutzer_Freizeitfinanzen), 
			Benutzer_Teilnehmergebühren				= COALESCE(@bBenutzer_Teilnehmergebühren, Benutzer_Teilnehmergebühren), 
			Benutzer_Kassierer						= COALESCE(@bBenutzer_Kassierer, Benutzer_Kassierer), 
			Benutzer_Buchhaltungsdaten_sehen		= COALESCE(@bBenutzer_Buchhaltungsdaten_sehen, Benutzer_Buchhaltungsdaten_sehen), 
			Benutzer_Buchhaltungsdaten_schreiben	= COALESCE(@bBenutzer_Buchhaltungsdaten_schreiben, Benutzer_Buchhaltungsdaten_schreiben), 
			Benutzer_Buchungskonten_schreiben		= COALESCE(@bBenutzer_Buchungskonten_schreiben, Benutzer_Buchungskonten_schreiben), 
			Benutzer_Vorortanmeldung				= COALESCE(@bBenutzer_Vorortanmeldung, Benutzer_Vorortanmeldung), 
			Benutzer_Datenänderung					= COALESCE(@bBenutzer_Datenänderung, Benutzer_Datenänderung), 
			Benutzer_Datenlöschung					= COALESCE(@bBenutzer_Datenlöschung, Benutzer_Datenlöschung), 
			Benutzer_Emailversand_über_DB			= COALESCE(@bBenutzer_Emailversand_über_DB, Benutzer_Emailversand_über_DB), 
			Benutzer_Log_anzeigen					= COALESCE(@bBenutzer_Log_anzeigen, Benutzer_Log_anzeigen), 
			Benutzer_Adressexport					= COALESCE(@bBenutzer_Adressexport, Benutzer_Adressexport), 
			Benutzer_Führungszeugnis_sehen			= COALESCE(@bBenutzer_Führungszeugnis_sehen, Benutzer_Führungszeugnis_sehen), 
			Benutzer_Führungszeugnis_schreiben		= COALESCE(@bBenutzer_Führungszeugnis_schreiben, Benutzer_Führungszeugnis_schreiben), 
			Benutzer_Führungszeugnis_email			= COALESCE(@bBenutzer_Führungszeugnis_email, Benutzer_Führungszeugnis_email), 
			Benutzer_Abrechnungsdaten_sehen			= COALESCE(@bBenutzer_Abrechnungsdaten_sehen, Benutzer_Abrechnungsdaten_sehen), 
			Benutzer_Abrechnungsdaten_schreiben		= COALESCE(@bBenutzer_Abrechnungsdaten_schreiben, Benutzer_Abrechnungsdaten_schreiben), 
			Benutzer_Datenschutz					= COALESCE(@bBenutzer_Datenschutz, Benutzer_Datenschutz), 
			Benutzer_Datenübernahme_Anmeldungen		= COALESCE(@bBenutzer_Datenübernahme_Anmeldungen, Benutzer_Datenübernahme_Anmeldungen),
			Benutzer_Programmpfad					= COALESCE(@strBenutzer_Programmpfad, Benutzer_Programmpfad), 
			Benutzer_Speicherpfad					= COALESCE(@strBenutzer_Speicherpfad, Benutzer_Speicherpfad), 
			Benutzer_inaktiv						= COALESCE(@bBenutzer_inaktiv, Benutzer_inaktiv), 
			Benutzer_Letzte_Änderung				= CONVERT(DATE, GETDATE()), 
			Benutzer_geändert_durch					= @intBearbeiter_ID

	WHERE	Benutzer_ID= @intBenutzer_ID

	SELECT @@ROWCOUNT AS Treffer

	RETURN

	END


-- Es sollen alle Werte geändert werden - Nullwerte werden auch geschrieben
IF	@intAufrufart = 2

	BEGIN

	UPDATE dbo.Benutzer

	SET		VER_ID									= @intVER_ID, 
			Benutzer_Vorname						= @strBenutzer_Vorname, 
			Benutzer_Nachname						= @strBenutzer_Nachname, 
			Benutzer_Funktion						= @strBenutzer_Funktion, 
			Benutzer_Emailadresse					= @strBenutzer_Emailadresse, 
			Benutzer_Vorwahl						= @strBenutzer_Vorwahl, 
			Benutzer_Rufnummer						= @strBenutzer_Rufnummer, 
			Benutzer_Durchwahl						= @strBenutzer_Durchwahl, 
			Benutzer_Vorwahl_Fax					= @strBenutzer_Vorwahl_Fax, 
			Benutzer_Rufnummer_Fax					= @strBenutzer_Rufnummer_Fax, 
			Benutzer_Durchwahl_Fax					= @strBenutzer_Durchwahl_Fax, 
			Benutzer_Ort							= @strBenutzer_Ort, 
			Benutzer_Systemname						= @strBenutzer_Systemname, 
			Benutzer_Computername					= @strBenutzer_Computername, 
			Benutzer_Hinweiston						= @intBenutzer_Hinweiston, 
			Benutzer_Kennwort						= @strBenutzer_Kennwort, 
			Benutzer_Komplettliste					= @bBenutzer_Komplettliste, 
			Benutzer_Newsletter						= @bBenutzer_Newsletter, 
			Benutzer_Geburtstagsmail				= @bBenutzer_Geburtstagsmail, 
			Benutzer_Berechtigungen_setzen			= @bBenutzer_Berechtigungen_setzen, 
			Benutzer_Katalogverwaltung				= @bBenutzer_Katalogverwaltung, 
			Benutzer_Entwickler						= @bBenutzer_Entwickler, 
			Benutzer_Datenimport					= @bBenutzer_Datenimport, 
			Benutzer_Onlinerecht					= @bBenutzer_Onlinerecht, 
			Benutzer_Freizeitdokumente				= @bBenutzer_Freizeitdokumente, 
			Benutzer_Freizeitfinanzen				= @bBenutzer_Freizeitfinanzen, 
			Benutzer_Teilnehmergebühren				= @bBenutzer_Teilnehmergebühren, 
			Benutzer_Kassierer						= @bBenutzer_Kassierer, 
			Benutzer_Buchhaltungsdaten_sehen		= @bBenutzer_Buchhaltungsdaten_sehen, 
			Benutzer_Buchhaltungsdaten_schreiben	= @bBenutzer_Buchhaltungsdaten_schreiben, 
			Benutzer_Buchungskonten_schreiben		= @bBenutzer_Buchungskonten_schreiben, 
			Benutzer_Vorortanmeldung				= @bBenutzer_Vorortanmeldung, 
			Benutzer_Datenänderung					= @bBenutzer_Datenänderung, 
			Benutzer_Datenlöschung					= @bBenutzer_Datenlöschung, 
			Benutzer_Emailversand_über_DB			= @bBenutzer_Emailversand_über_DB, 
			Benutzer_Log_anzeigen					= @bBenutzer_Log_anzeigen, 
			Benutzer_Adressexport					= @bBenutzer_Adressexport, 
			Benutzer_Führungszeugnis_sehen			= @bBenutzer_Führungszeugnis_sehen, 
			Benutzer_Führungszeugnis_schreiben		= @bBenutzer_Führungszeugnis_schreiben, 
			Benutzer_Führungszeugnis_email			= @bBenutzer_Führungszeugnis_email, 
			Benutzer_Abrechnungsdaten_sehen			= @bBenutzer_Abrechnungsdaten_sehen, 
			Benutzer_Abrechnungsdaten_schreiben		= @bBenutzer_Abrechnungsdaten_schreiben, 
			Benutzer_Datenschutz					= @bBenutzer_Datenschutz, 
			Benutzer_Datenübernahme_Anmeldungen		= @bBenutzer_Datenübernahme_Anmeldungen, 
			Benutzer_Programmpfad					= @strBenutzer_Programmpfad, 
			Benutzer_Speicherpfad					= @strBenutzer_Speicherpfad, 
			Benutzer_inaktiv						= @bBenutzer_inaktiv, 
			Benutzer_Letzte_Änderung				= CONVERT(DATE, GETDATE()), 
			Benutzer_geändert_durch					= @intBearbeiter_ID

	WHERE	Benutzer_ID= @intBenutzer_ID

	SELECT @@ROWCOUNT AS Treffer

	RETURN

	END



RETURN


GO
