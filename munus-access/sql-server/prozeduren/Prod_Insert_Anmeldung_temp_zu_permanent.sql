USE [Munus]
GO
/****** Objekt:  StoredProcedure [dbo].[Prod_Insert_Anmeldung_temp_zu_permanent]    Skriptdatum: 14.11.2026 23:19:07 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO



CREATE PROCEDURE [dbo].[Prod_Insert_Anmeldung_temp_zu_permanent]

@intBenutzer_ID	int


AS

Insert Into dbo.XML 

	(
	XML_ID, 
	XML_FZ_ID,
	XML_Status_Person,
	XML_Nachname,
	XML_Vorname,
	XML_Geburtstag,
	XML_Geschlecht,
	XML_Straße,
	XML_Nr_von,
	XML_Nr_bis,
	XML_Buchstabe,
	XML_Zusatz,
	XML_PLZ,
	XML_Ort,
	XML_Emailadresse,
	XML_Tel_Landesvorwahl	,
	XML_Tel_Vorwahl	,
	XML_Telefon	,
	XML_Handy_Landesvorwahl	,
	XML_Handy_Vorwahl	,
	XML_Handy	,
	XML_Fax_Landesvorwahl	,
	XML_Fax_Vorwahl	,
	XML_Fax	,
	XML_Anzahl_FZO,
	XML_Gruppe_ID	,
	XML_Gruppe	,
	XML_Gruppenleiter	,
	XML_Gruppenleiter_Code	,
	XML_Geschwisterrabatt	,
	XML_Optionsfeld_1	,
	XML_Optionsfeld_1_Beschr	,
	XML_Optionsfeld_2	,
	XML_Optionsfeld_2_Beschr	,
	XML_Optionsfeld_3	,
	XML_Optionsfeld_3_Beschr	,
	XML_Anmeldedatum	,
	XML_Anmeldezeit	,
	XML_IP	,
	XML_Browser	,
	XML_Konfession	,
	XML_Hinweis	,
	XML_Aufmerksam	,
	XML_Quellinfo	,
	XML_Anlagedatum	,
	XML_angelegt_durch	,
	XML_Letzte_Änderung	,
	XML_geändert_durch
	) 
		 
	(SELECT 
	Anmeldung_ID, 
	FZ_ID,
	Anmeldung_Status_Person,
	Pers_Nachname,
	Pers_Vorname,
	NULLIF(Pers_Geburtsdatum,''),
	Pers_Geschlecht,
	Adr_Straße,
	NULLIF(Adr_Nr_von,0),
	NULLIF(Adr_Nr_bis,0),
	Adr_Buchstabe,
	Adr_Zusatz,
	Adr_PLZ,
	Adr_Ort,
	Email_Adresse,
	CASE WHEN Tel_Rufnummer IS NULL OR Tel_Rufnummer='' THEN NULL ELSE Tel_Landesvorwahl END,
	Tel_Vorwahl 	,
	Tel_Rufnummer 	,
	CASE WHEN Handy_Rufnummer IS NULL OR Handy_Rufnummer='' THEN NULL ELSE Handy_Landesvorwahl END,
	Handy_Vorwahl 	,
	Handy_Rufnummer 	,
	CASE WHEN Fax_Rufnummer IS NULL OR Fax_Rufnummer = '' THEN NULL ELSE Fax_Landesvorwahl END,
	Fax_Vorwahl 	,
	Fax_Rufnummer 	,
    XML_Anzahl_FZO	,
	XML_Gruppe_ID	,
    XML_Gruppe 	,
    XML_Gruppenleiter	,
    XML_Gruppenleiter_Code 	,
    XML_Geschwisterrabatt	,
    XML_Optionsfeld_1	,
    XML_Optionsfeld_1_Beschr 	,
    XML_Optionsfeld_2	,
    XML_Optionsfeld_2_Beschr 	,
    XML_Optionsfeld_3 	,
    XML_Optionsfeld_3_Beschr 	,
    NULLIF(Anmeldung_Datum,''),
    Anmeldung_Zeit	,
    Anmeldung_IP	,
    Anmeldung_Browser	,
    Pers_Religion	,
    Anmeldung_Zusatz	,
    TRY_CONVERT(int, Anmeldung_Info_von) 	,	-- Katalog 44 "Aufmerksam geworden durch"
    Anmeldung_Quellinfo 	,
    GETDATE() as anldat	,
    @intBenutzer_ID as angld	,
    GETDATE() as aendd	,
    @intBenutzer_ID as aendd

	FROM dbo.##Onlineanmeldungen
	
	WHERE Anmeldung_ID NOT IN (	SELECT XML_ID FROM dbo.XML)
		
	)







GO
