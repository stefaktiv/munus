USE [Munus]
GO
/****** Objekt:  StoredProcedure [dbo].[Prod_Insert_Benutzer]    Skriptdatum: 14.11.2026 23:19:07 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO


CREATE PROCEDURE [dbo].[Prod_Insert_Benutzer] 
           
@intVER_ID								int					= 0,
@strBenutzer_Vorname					nvarchar(50)		= NULL,
@strBenutzer_Nachname					nvarchar(50)		= NULL,
@strBenutzer_Funktion					nvarchar(100)		= NULL,
@strBenutzer_Emailadresse				nvarchar(100)		= NULL,
@strBenutzer_Vorwahl					nvarchar(10)		= NULL,
@strBenutzer_Rufnummer					nvarchar(10)		= NULL,
@strBenutzer_Durchwahl					nvarchar(10)		= NULL,
@strBenutzer_Vorwahl_Fax				nvarchar(10)		= NULL,
@strBenutzer_Rufnummer_Fax				nvarchar(10)		= NULL,
@strBenutzer_Durchwahl_Fax				nvarchar(10)		= NULL,
@strBenutzer_Ort						nvarchar(50)		= NULL,
@strBenutzer_Systemname					nvarchar(50)		= NULL,
@strBenutzer_Computername				nvarchar(50)		= NULL,
@intBenutzer_Hinweiston					int					= 1,
@strBenutzer_Kennwort					nvarchar(200)		= NULL,
@bBenutzer_Komplettliste				bit					= 0,
@bBenutzer_Newsletter					bit					= 0,
@bBenutzer_Geburtstagsmail				bit					= 0,
@bBenutzer_Berechtigungen_setzen		bit					= 0,
@bBenutzer_Katalogverwaltung			bit					= 0,
@bBenutzer_Entwickler					bit					= 0,
@bBenutzer_Datenimport					bit					= 0,
@bBenutzer_Onlinerecht					bit					= 0,
@bBenutzer_Freizeitfinanzen				bit					= 0,
@bBenutzer_Teilnehmergebühren			bit					= 0,
@bBenutzer_Kassierer					bit					= 0,
@bBenutzer_Vorortanmeldung				bit					= 0,
@bBenutzer_Datenänderung				bit					= 0,
@bBenutzer_Datenlöschung				bit					= 0,
@bBenutzer_Log_anzeigen					bit					= 0,
@bBenutzer_Adressexport					bit					= 0,
@bBenutzer_Führungszeugnis_sehen		bit					= 0,
@bBenutzer_Führungszeugnis_schreiben	bit					= 0,
@bBenutzer_Datenübernahme_Anmeldungen	bit					= 0,
@strBenutzer_Programmpfad				nvarchar(255)		= NULL,
@strBenutzer_Speicherpfad				nvarchar(255)		= NULL,
@bBenutzer_inaktiv						bit					= 0,
@intBearbeiter_ID						int		= NULL	-- handelnder Benutzer		
		

AS




SET NOCOUNT ON




INSERT INTO Benutzer (	VER_ID, Benutzer_Vorname, Benutzer_Nachname, Benutzer_Funktion, Benutzer_Emailadresse, 
						Benutzer_Vorwahl, Benutzer_Rufnummer, Benutzer_Durchwahl, Benutzer_Vorwahl_Fax, Benutzer_Rufnummer_Fax,
						Benutzer_Durchwahl_Fax, Benutzer_Ort, Benutzer_Systemname, Benutzer_Computername, Benutzer_Hinweiston, 
						Benutzer_Kennwort, Benutzer_Komplettliste, Benutzer_Newsletter, Benutzer_Geburtstagsmail,
						Benutzer_Berechtigungen_setzen, Benutzer_Katalogverwaltung, Benutzer_Entwickler, Benutzer_Datenimport, Benutzer_Onlinerecht, 
						Benutzer_Freizeitfinanzen, Benutzer_Teilnehmergebühren, Benutzer_Kassierer, Benutzer_Vorortanmeldung,
						Benutzer_Datenänderung, Benutzer_Datenlöschung, Benutzer_Log_anzeigen, Benutzer_Adressexport,
						Benutzer_Führungszeugnis_sehen, Benutzer_Führungszeugnis_schreiben, Benutzer_Datenübernahme_Anmeldungen,
						Benutzer_Programmpfad, Benutzer_Speicherpfad, Benutzer_inaktiv, Benutzer_Anlagedatum, Benutzer_angelegt_durch, 
					    Benutzer_Letzte_Änderung, Benutzer_geändert_durch)

VALUES				(	@intVER_ID, @strBenutzer_Vorname, @strBenutzer_Nachname, @strBenutzer_Funktion, @strBenutzer_Emailadresse, 
						@strBenutzer_Vorwahl, @strBenutzer_Rufnummer, @strBenutzer_Durchwahl, @strBenutzer_Vorwahl_Fax,
						@strBenutzer_Rufnummer_Fax, @strBenutzer_Durchwahl_Fax, @strBenutzer_Ort, @strBenutzer_Systemname,
						@strBenutzer_Computername, @intBenutzer_Hinweiston, @strBenutzer_Kennwort, [dbo].[Null2Bit](@bBenutzer_Komplettliste),
						[dbo].[Null2Bit](@bBenutzer_Newsletter), [dbo].[Null2Bit](@bBenutzer_Geburtstagsmail), [dbo].[Null2Bit](@bBenutzer_Berechtigungen_setzen), [dbo].[Null2Bit](@bBenutzer_Katalogverwaltung), [dbo].[Null2Bit](@bBenutzer_Entwickler),
						[dbo].[Null2Bit](@bBenutzer_Datenimport), [dbo].[Null2Bit](@bBenutzer_Onlinerecht), [dbo].[Null2Bit](@bBenutzer_Freizeitfinanzen), [dbo].[Null2Bit](@bBenutzer_Teilnehmergebühren),
						[dbo].[Null2Bit](@bBenutzer_Kassierer), [dbo].[Null2Bit](@bBenutzer_Vorortanmeldung), [dbo].[Null2Bit](@bBenutzer_Datenänderung), [dbo].[Null2Bit](@bBenutzer_Datenlöschung),
						[dbo].[Null2Bit](@bBenutzer_Log_anzeigen), [dbo].[Null2Bit](@bBenutzer_Adressexport), [dbo].[Null2Bit](@bBenutzer_Führungszeugnis_sehen), [dbo].[Null2Bit](@bBenutzer_Führungszeugnis_schreiben),
						[dbo].[Null2Bit](@bBenutzer_Datenübernahme_Anmeldungen),
						@strBenutzer_Programmpfad, @strBenutzer_Speicherpfad, [dbo].[Null2Bit](@bBenutzer_inaktiv), CONVERT(DATE, GETDATE()), @intBearbeiter_ID, CONVERT(DATE, GETDATE()), @intBearbeiter_ID)


SELECT SCOPE_IDENTITY() AS Benutzer_ID


RETURN





GO
