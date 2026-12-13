USE [Munus]
GO
/****** Objekt:  StoredProcedure [dbo].[Prod_Bericht_Datenschutz]    Skriptdatum: 14.11.2026 23:19:07 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO




CREATE PROCEDURE [dbo].[Prod_Bericht_Datenschutz] 
           
@intID					int,
@intBericht				int,
@intBenutzer_ID			int				= 0
		

AS  


DECLARE	@strBetreff				nvarchar(Max)	= NULL
DECLARE	@strAusgabetext			nvarchar(Max)	= NULL






-- Anschreiben vor Datenschutz-Aussonderung
IF	@intBericht = 307

	BEGIN

	-- Text zusammenstellen
	SELECT		@strBetreff =		'Anschreiben vor Datenschutz-Aussonderung ' + Pers_Vorname + ' ' + Pers_Nachname,

				@strAusgabetext =	'wir nehmen das Thema "Datenschutz" sehr ernst. Daher prüfen wir regelmäßig, ob in unserer Datenbank noch Teilnehmer unserer Freizeiten oder andere Personen gespeichert sind, mit denen wir schon seit vielen Jahren keinen Kontakt mehr haben. ' + 
									'Im Rahmen der "Datensparsamkeit" wollen wir niemanden unnötig in unserer Datenbank gespeichert lassen, der ggf. gar keinen Kontakt mehr zu unserer Organisation halten möchte. ' + CHAR(13) + CHAR(10) + CHAR(13) + CHAR(10) +
									'Aus diesem Grund haben wir auch Deinen Datensatz zur Löschung vorgemerkt, da schon lange keine Aktivität (Freizeitanmeldung, Gemeindemitarbeit, etc.) mehr zu dem Kontakt verzeichnet ist. Wenn wir Deine Daten aus unserer Datenbank löschen sollen, musst Du nichts weiter tun. ' + 
									'In zwei Monaten löschen wir dann automatisch alle Daten von Dir. ' + CHAR(13) + CHAR(10) + CHAR(13) + CHAR(10) +
									'Noch viel mehr würden wir uns natürlich darüber freuen, wenn wir von Dir die Rückmeldung bekommen, dass Du weiter Interesse an Informationen von uns hast und Deine Daten daher weiter gespeichert bleiben dürfen. ' + 
									'In diesem Fall genügt eine kurze E-Mail, ein Telefax oder Telefonanruf an die oben rechts genannte Anschrift. Natürlich kannst Du dich auch nach einer fortgesetzten Speicherung trotzdem noch jederzeit dazu entscheiden, dass Deine Daten doch noch gelöscht werden sollen.' + 
									CHAR(13) + CHAR(10) + CHAR(13) + CHAR(10) + 'Liebe Grüße' 
	FROM		dbo.Personen P 
	WHERE		Pers_ID = @intID


	-- Ausgabe der zusammengestellten Werte
	SELECT		@strBetreff AS Betreff, @strAusgabetext AS Ausgabetext

	RETURN

	END


-- Anschreiben zur Datenschutz-Auskunft
IF	@intBericht = 308

	BEGIN

	-- Text zusammenstellen
	SELECT		@strBetreff =		'Datenschutzauskunft zu ' + Pers_Vorname + ' ' + Pers_Nachname,

				@strAusgabetext =	'wir nehmen das Thema "Datenschutz" sehr ernst und haben Dir wie gewünscht eine Auskunft zu den über Dich gespeicherten Daten erstellt. ' + CHAR(13) + CHAR(10) + CHAR(13) + CHAR(10) +
				                    'Alle zu Dir gespeicherten Daten wurden hierbei aus unserer Datenbank exportiert und im Excel-Dateiformat gespeichert, so dass Du die Ergebnisse einfach auf Deinem PC aufrufen kannst. ' +   
									'Damit kannst Du die Daten auch in andere Programme übernehmen ("Daten-Portabilität" entsprechend der DVSGO). Solltest Du Probleme beim Öffnen der Dateien haben, dann lass es uns wissen, damit wir Sie Dir in einem anderen Format zur Verfügung stellen (z.B. Textdatei im CSV-Format). ' + CHAR(13) + CHAR(10) + CHAR(13) + CHAR(10) +
									'Als weitere Anlage zu diesem Anschreiben schicken wir Dir eine kurze Erklärung zum Datenmodell unserer Datenbank. Damit sollen mögliche Fragen zu den übersandten Tabellen geklärt werden.' + CHAR(13) + CHAR(10) + CHAR(13) + CHAR(10) +
									'Hinweis: unsere Datenbank wird täglich gesichert. Die verschlüsselten Backup-Dateien werden für ein Jahr aufbewahrt und danach automatisch gelöscht.' +
									CHAR(13) + CHAR(10) + CHAR(13) + CHAR(10) + CHAR(13) + CHAR(10) + 'Viele Grüße' 
	FROM		dbo.Personen P 
	WHERE		Pers_ID = @intID


	-- Ausgabe der zusammengestellten Werte
	SELECT		@strBetreff AS Betreff, @strAusgabetext AS Ausgabetext

	RETURN

	END



RETURN


GO
