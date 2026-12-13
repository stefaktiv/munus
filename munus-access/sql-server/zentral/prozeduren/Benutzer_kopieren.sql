USE [Zentraldateien]
GO
/****** Objekt:  StoredProcedure [dbo].[Benutzer_kopieren]    Skriptdatum: 15.11.2026 16:09:00 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

 
CREATE PROCEDURE [dbo].[Benutzer_kopieren]

@strVER_Quelle				nvarchar(50)	= NULL,
@strVER_Ziel				nvarchar(50)	= NULL,
@strBenutzer_ID_Quelle		int				= 0


AS


DECLARE @SQL nvarchar(Max)
DECLARE	@Parameter nvarchar(4000)
DECLARE	@debug bit = 0



SELECT @SQL = 'INSERT INTO ' + QUOTENAME(@strVER_Ziel) + '.[dbo].[Benutzer]
				
				(	VER_ID,
					Benutzer_Vorname,
					Benutzer_Nachname,
					Benutzer_Funktion,
					Benutzer_Emailadresse,
					Benutzer_Vorwahl,
					Benutzer_Rufnummer,
					Benutzer_Durchwahl,
					Benutzer_Vorwahl_Fax,
					Benutzer_Rufnummer_Fax,
					Benutzer_Durchwahl_Fax,
					Benutzer_Ort,
					Benutzer_Systemname,
					Benutzer_Computername,
					Benutzer_Kennwort,
					Benutzer_Komplettliste,
					Benutzer_Newsletter,
					Benutzer_Geburtstagsmail,
					Benutzer_Berechtigungen_setzen,
					Benutzer_Katalogverwaltung,
					Benutzer_Entwickler,
					Benutzer_Datenimport,
					Benutzer_Onlinerecht,
					Benutzer_Freizeitdokumente,
					Benutzer_Freizeitfinanzen,
					Benutzer_Teilnehmergebühren,
					Benutzer_Kassierer,
					Benutzer_Buchhaltungsdaten_sehen,
					Benutzer_Buchhaltungsdaten_schreiben,
					Benutzer_Buchungskonten_schreiben,
					Benutzer_Vorortanmeldung,
					Benutzer_Datenänderung,
					Benutzer_Datenlöschung,
					Benutzer_Emailversand_über_DB,
					Benutzer_Log_anzeigen,
					Benutzer_Adressexport,
					Benutzer_Führungszeugnis_sehen,
					Benutzer_Führungszeugnis_schreiben,
					Benutzer_Führungszeugnis_email,
					Benutzer_Abrechnungsdaten_sehen,
					Benutzer_Abrechnungsdaten_schreiben,
					Benutzer_Programmpfad,
					Benutzer_Speicherpfad,
					Benutzer_inaktiv,
					Benutzer_Anlagedatum,
					Benutzer_angelegt_durch,
					Benutzer_Letzte_Änderung,
					Benutzer_geändert_durch
					
				)
				
				SELECT	VER_ID,
						Benutzer_Vorname,
						Benutzer_Nachname,
						Benutzer_Funktion,
						Benutzer_Emailadresse,
						Benutzer_Vorwahl,
						Benutzer_Rufnummer,
						Benutzer_Durchwahl,
						Benutzer_Vorwahl_Fax,
						Benutzer_Rufnummer_Fax,
						Benutzer_Durchwahl_Fax,
						Benutzer_Ort,
						Benutzer_Systemname,
						Benutzer_Computername,
						Benutzer_Kennwort,
						Benutzer_Komplettliste,
						Benutzer_Newsletter,
						Benutzer_Geburtstagsmail,
						Benutzer_Berechtigungen_setzen,
						Benutzer_Katalogverwaltung,
						Benutzer_Entwickler,
						Benutzer_Datenimport,
						Benutzer_Onlinerecht,
						Benutzer_Freizeitdokumente,
						Benutzer_Freizeitfinanzen,
						Benutzer_Teilnehmergebühren,
						Benutzer_Kassierer,
						Benutzer_Buchhaltungsdaten_sehen,
						Benutzer_Buchhaltungsdaten_schreiben,
						Benutzer_Buchungskonten_schreiben,
						Benutzer_Vorortanmeldung,
						Benutzer_Datenänderung,
						Benutzer_Datenlöschung,
						Benutzer_Emailversand_über_DB,
						Benutzer_Log_anzeigen,
						Benutzer_Adressexport,
						Benutzer_Führungszeugnis_sehen,
						Benutzer_Führungszeugnis_schreiben,
						Benutzer_Führungszeugnis_email,
						Benutzer_Abrechnungsdaten_sehen,
						Benutzer_Abrechnungsdaten_schreiben,
						Benutzer_Programmpfad,
						Benutzer_Speicherpfad,
						Benutzer_inaktiv,
						Benutzer_Anlagedatum,
						NULL,	-- IDs gelten nur in der Quelldatenbank
						Benutzer_Letzte_Änderung,
						NULL

				FROM	' + QUOTENAME(@strVER_Quelle) + '.[dbo].[Benutzer]

				WHERE	Benutzer_ID = ' + CONVERT(NVARCHAR, @strBenutzer_ID_Quelle)



If @debug = 1
   Print @SQL


EXEC sp_executesql @SQL


RETURN


GO
