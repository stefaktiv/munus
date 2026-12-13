USE [Munus]
GO
/****** Objekt:  StoredProcedure [dbo].[Prod_Insert_Freizeit]    Skriptdatum: 14.11.2026 23:19:07 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO


CREATE PROCEDURE [dbo].[Prod_Insert_Freizeit] 
           
		@intAufrufart			int					= 1,
		@intFZ_ID				int					= NULL,
		@intFZ_Art				nvarchar(255)		= 1000,
		@strFZ_Ort				nvarchar(50)		= NULL,
		@strFZ_Land				nvarchar(50)		= NULL,
		@dFZ_Beginn				date				= NULL,
		@strFZ_Titel			nvarchar(255)		= NULL,
        @bRückgabewert			bit					= 0,
		@intBenutzer_ID		int		= NULL


AS


SET NOCOUNT ON


DECLARE @intFZ_ID_neu	int



-- Neue Freizeit anhand der übergebenen Daten
IF	@intAufrufart = 1

	BEGIN

	INSERT INTO Freizeiten (FZ_Art, FZ_Ort, FZ_Land, FZ_Beginn, FZ_Titel, 
							FZ_Anlagedatum, FZ_angelegt_durch, FZ_Letzte_Änderung, FZ_geändert_durch)

	VALUES (@intFZ_Art, @strFZ_Ort, @strFZ_Land, @dFZ_Beginn, @strFZ_Titel, 
			CONVERT(DATE, GETDATE()), @intBenutzer_ID, CONVERT(DATE, GETDATE()), @intBenutzer_ID)

	SET  @intFZ_ID_neu = SCOPE_IDENTITY();

	If	@bRückgabewert > 0
		BEGIN
		SELECT @intFZ_ID_neu as FZ_ID
		END
	
	RETURN @intFZ_ID_neu
	END



-- Erzeugt eine neue Freizeit anhand einer Vorlage
IF	@intAufrufart = 2

	BEGIN

	INSERT INTO		Freizeiten (VER_ID,
								BUK_ID_Einnahmen,
								BUK_ID_Ausgaben,
								FZ_Art,
								QF_Art,
								FZ_Ort,
								FZ_Land,
								FZ_Abfahrtsort,
								FZ_Alter_min,
								FZ_Alter_max,
								FZ_Preis,
								FZ_Anzahlung,
								FZ_Mitarbeiterpreis,
								FZ_Frühbucherrabatt,
								FZ_Frühbucherrabatt_Preis,
								FZ_Gruppenrabatt,
								FZ_Gruppenrabatt_Preis,
								FZ_TN_max,
								FZ_TN_min,
								FZ_TN_Geschlecht_egal,
								FZ_TN_max_männlich,
								FZ_TN_max_weiblich,
								FZ_Titel,
								FZ_Titel_Geschlecht,
								FZ_Leitung,
								FZ_Beschreibung,
								FZ_Bestätigungsart,
								FZ_Gruppen,
								FZ_Schwimmbadbesuch,
								FZ_online_Mail_VER,
								FZ_online_Mail_TN,
								FZ_online_Status_Person,
								FZ_online_Gruppe,
								FZ_online_Pflichtfeldreduzierung,
								FZ_online_Geschwisterrabatt,
								FZ_online_Optionsfeld_1,
								FZ_online_Optionsfeld_1_Beschr,
								FZ_online_Optionsfeld_2,
								FZ_online_Optionsfeld_2_Beschr,
								FZ_online_Optionsfeld_3,
								FZ_online_Optionsfeld_3_Beschr,
								FZ_online_Einzelanmeldung,
								FZ_online_Gruppenanmeldung,
								FZ_online_Fahrgemeinschaften,
								FZ_online_MA_ZC,
								FZ_online_Zusatztext_1,
								FZ_online_Zusatztext_2,
								FZ_online_Zusatztext_3,
								FZ_online_Zusatztext_4,
								FZ_online_Zusatztext_5,
								FZ_online_Zusatztext_6, 
								FZ_Anlagedatum, 
								FZ_angelegt_durch, 
								FZ_Letzte_Änderung, 
								FZ_geändert_durch)
	
					SELECT	VER_ID,
							BUK_ID_Einnahmen,
							BUK_ID_Ausgaben,
							FZ_Art,
							QF_Art,
							FZ_Ort,
							FZ_Land,
							FZ_Abfahrtsort,
							FZ_Alter_min,
							FZ_Alter_max,
							FZ_Preis,
							FZ_Anzahlung,
							FZ_Mitarbeiterpreis,
							FZ_Frühbucherrabatt,
							FZ_Frühbucherrabatt_Preis,
							FZ_Gruppenrabatt,
							FZ_Gruppenrabatt_Preis,
							FZ_TN_max,
							FZ_TN_min,
							FZ_TN_Geschlecht_egal,
							FZ_TN_max_männlich,
							FZ_TN_max_weiblich,
							FZ_Titel,
							FZ_Titel_Geschlecht,
							FZ_Leitung,
							FZ_Beschreibung,
							FZ_Bestätigungsart,
							FZ_Gruppen,
							FZ_Schwimmbadbesuch,
							FZ_online_Mail_VER,
							FZ_online_Mail_TN,
							FZ_online_Status_Person,
							FZ_online_Gruppe,
							FZ_online_Pflichtfeldreduzierung,
							FZ_online_Geschwisterrabatt,
							FZ_online_Optionsfeld_1,
							FZ_online_Optionsfeld_1_Beschr,
							FZ_online_Optionsfeld_2,
							FZ_online_Optionsfeld_2_Beschr,
							FZ_online_Optionsfeld_3,
							FZ_online_Optionsfeld_3_Beschr,
							FZ_online_Einzelanmeldung,
							FZ_online_Gruppenanmeldung,
							FZ_online_Fahrgemeinschaften,
							FZ_online_MA_ZC,
							FZ_online_Zusatztext_1,
							FZ_online_Zusatztext_2,
							FZ_online_Zusatztext_3,
							FZ_online_Zusatztext_4,
							FZ_online_Zusatztext_5,
							FZ_online_Zusatztext_6, 
							CONVERT(DATE, GETDATE()), 
							@intBenutzer_ID, 
							CONVERT(DATE, GETDATE()), 
							@intBenutzer_ID
	
					FROM	Freizeiten

					WHERE	FZ_ID = @intFZ_ID


	SET  @intFZ_ID_neu = SCOPE_IDENTITY();

	If	@bRückgabewert > 0
		BEGIN
		SELECT @intFZ_ID_neu as FZ_ID
		END
	
	RETURN @intFZ_ID_neu
	END



RETURN @intFZ_ID_neu






GO
