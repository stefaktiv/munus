USE [Munus]
GO
/****** Objekt:  StoredProcedure [dbo].[Prod_Aufruf_Freizeit]    Skriptdatum: 14.11.2026 23:19:07 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE PROCEDURE [dbo].[Prod_Aufruf_Freizeit] 
           
@intFZ_ID		int
		


AS  




SELECT	FZ_ID, VER_ID, BUK_ID_Einnahmen, BUK_ID_Ausgaben, FZ_Profil, FZ_Art, QF_Art, FZ_Status, FZ_Logo, FZ_Ort, FZ_Land, FZ_Abfahrtsort, FZ_Anreise,  
		FZ_Alter_min, FZ_Alter_max, FZ_Beginn, FZ_Ende, FZ_Anmeldeschluss, FZ_Preis, FZ_Anzahlung, FZ_Mitarbeiterpreis, FZ_Preis_Info, FZ_Frühbucherrabatt, 
		FZ_Frühbucherrabatt_Datum, FZ_Frühbucherrabatt_Preis, FZ_Gruppenrabatt, FZ_Gruppenrabatt_Preis, FZ_TN_max, 
		FZ_TN_min, FZ_TN_Geschlecht_egal, FZ_TN_max_männlich, FZ_TN_max_weiblich, FZ_Titel, FZ_Titel_Geschlecht, FZ_Titel_Zusatz, FZ_Leitung,
		FZ_Beschreibung, FZ_Leistungen, FZ_Leistungen_extern, FZ_Bestätigungsart, FZ_Gruppen, FZ_Schwimmbadbesuch, FZ_Führungszeugnis_erforderlich, 
		FZ_weitere_Veranstalter, FZ_separates_Konto,
		FZ_online, FZ_online_am, FZ_online_durch, FZ_online_URL, FZ_online_URL_extern, FZ_online_Mail_VER, FZ_online_Mail_TN, 
		FZ_online_Status_Person, FZ_online_Gruppe, FZ_online_Pflichtfeldreduzierung, 
		FZ_online_Geschwisterrabatt, FZ_online_Optionsfeld_1, FZ_online_Optionsfeld_1_Beschr, FZ_online_Optionsfeld_2, 
		FZ_online_Optionsfeld_2_Beschr, FZ_online_Optionsfeld_3, FZ_online_Optionsfeld_3_Beschr, FZ_online_Einzelanmeldung, 
		FZ_online_Gruppenanmeldung, FZ_online_Pflichtfeldreduzierung, FZ_online_Fahrgemeinschaften, FZ_online_MA_ZC, FZ_online_MA_Code, FZ_online_Zusatztext_1, 
		FZ_online_Zusatztext_2, FZ_online_Zusatztext_3, FZ_online_Zusatztext_4, FZ_online_Zusatztext_5, 
		FZ_online_Zusatztext_6, FZ_Anlagedatum, FZ_angelegt_durch, FZ_Letzte_Änderung, FZ_geändert_durch
			   
FROM	dbo.Freizeiten
		   
WHERE	FZ_ID = @intFZ_ID


RETURN





GO
