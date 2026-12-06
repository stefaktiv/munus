USE [Munus]
GO
/****** Objekt:  StoredProcedure [dbo].[Prod_Insert_Anmeldung_temp_Tabelle]    Skriptdatum: 14.11.2026 23:19:07 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO



CREATE PROCEDURE [dbo].[Prod_Insert_Anmeldung_temp_Tabelle] 
           
@strXML				xml
		

AS

DECLARE @hdoc int
DECLARE @strText AS NVARCHAR(MAX)



/* Zuerst einmal Tabulatoren und überflüssige Leerzeichen entfernen */
SET @strText = CAST(@strXML AS NVARCHAR(MAX))

SET @strText = REPLACE(
                       REPLACE(
                               REPLACE(
                                       REPLACE(@strText,'  ',' '+ CHAR(7))
                                       , CHAR(7) + ' ','')
                               , CHAR(7) ,'')
                       , CHAR(9) ,'    ')


/* Ungültige Datumsformate entfernen */
SET @strText = REPLACE(@strText,'0000-00-00','')


/* Ungültige Bit-Formate entfernen */
SET @strText = REPLACE(@strText,'>-1<','>1<')

        
SET @strXML = CONVERT(XML, @strText)



EXEC sp_xml_preparedocument @hdoc OUTPUT, @strXML

SELECT	*
INTO	dbo.##Onlineanmeldungen
FROM OPENXML (@hdoc, '/Anmeldungen/Anmeldung', 2)
WITH (	Anmeldung_ID				int, 
		Anmeldung_Datum				date, 
		Anmeldung_IP				nvarchar(15),
		FZ_ID						int	,
		Pers_Nachname				nvarchar(50),
		Pers_Vorname				nvarchar(50),
		Pers_Geburtsdatum			date,
		Pers_Geschlecht				int,
		Adr_Straße					nvarchar(100),
		Adr_Nr_von					int,
		Adr_Nr_bis					int,
		Adr_Buchstabe				nvarchar(4),
		Adr_Zusatz 					nvarchar(100),
		Adr_PLZ						nvarchar(10),
		Adr_Ort						nvarchar(100),
		Email_Adresse				nvarchar(200),
		Tel_Landesvorwahl			nvarchar(10),
		Tel_Vorwahl					nvarchar(10),
		Tel_Rufnummer				nvarchar(10),
		Handy_Landesvorwahl			nvarchar(10),
		Handy_Vorwahl				nvarchar(10),
		Handy_Rufnummer				nvarchar(10),
		Fax_Landesvorwahl			nvarchar(10),
		Fax_Vorwahl					nvarchar(10),
		Fax_Rufnummer				nvarchar(10),
		Pers_Religion				nvarchar(100),
		Anmeldung_Zusatz			nvarchar(250),
		Anmeldung_Info_von			nvarchar(250),
		Anmeldung_Zeit				time,
		XML_Anzahl_FZO				int,
		XML_Gruppe					nvarchar(100),
		XML_Gruppenleiter			nvarchar(100),
		XML_Gruppenleiter_Code		nvarchar(20),
		XML_Gruppe_ID				nvarchar(20),
		Anmeldung_Quellinfo			nvarchar(250),
		XML_Geschwisterrabatt		bit,
		XML_Optionsfeld_1			nvarchar(255),
		XML_Optionsfeld_1_Beschr	nvarchar(100),
		XML_Optionsfeld_2			nvarchar(255),
		XML_Optionsfeld_2_Beschr	nvarchar(100),
		XML_Optionsfeld_3			nvarchar(255),
		XML_Optionsfeld_3_Beschr	nvarchar(100),
		Anmeldung_Browser			nvarchar(250),
		Anmeldung_Status_Person		nvarchar(20)
     )


EXEC sp_xml_removedocument @hdoc






RETURN





GO
