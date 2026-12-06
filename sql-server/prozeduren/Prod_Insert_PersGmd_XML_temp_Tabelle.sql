USE [Munus]
GO
/****** Objekt:  StoredProcedure [dbo].[Prod_Insert_PersGmd_XML_temp_Tabelle]    Skriptdatum: 14.11.2026 23:19:07 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO



CREATE PROCEDURE [dbo].[Prod_Insert_PersGmd_XML_temp_Tabelle] 
           
@strXML				xml
		

AS

DECLARE @hdoc int


-- XML bereinigen
SELECT @strXML = dbo.XML_Vorbereitung(@strXML)


EXEC sp_xml_preparedocument @hdoc OUTPUT, @strXML



SELECT	*
INTO	##PersGmd_XML_temp
FROM OPENXML (@hdoc, '/Mitarbeiterdaten/Gemeindemitarbeiter', 2)
-- Die Aufgaben stehen unter <Aufgaben> und werden in Prod_Insert_PersGmd_XML gelesen
WITH (	GM_ID							int,
		Pers_ID							int,
		Pers_Nachname					nvarchar(50),
		Pers_Geburtsname				nvarchar(50),
		Pers_Vorname					nvarchar(50),
		Pers_Vorname_Weitere			nvarchar(50),
		Pers_Geburtsdatum				datetime,
		Pers_Geburtsort					nvarchar(50),
		Pers_Geschlecht				    nvarchar(20),
		Pers_Religion			        nvarchar(150),
		Adr_ID							int,
		Adr_Straße						nvarchar(100),
		Adr_Nr_von						int,
		Adr_Buchstabe					nvarchar(5),
		Adr_PLZ							nvarchar(10),
		Adr_Ort							nvarchar(100),
		Adr_Zusatz						nvarchar(150),
		Email_ID						int,
		Email_Adresse					nvarchar(150),
		Tel_ID							int,
		Tel_Landesvorwahl				nvarchar(6),
		Tel_Vorwahl						nvarchar(8),
		Tel_Rufnummer					nvarchar(10),
		Handy_ID						int,
		Handy_Landesvorwahl				nvarchar(6),
		Handy_Vorwahl					nvarchar(8),
		Handy_Rufnummer					nvarchar(10),
		Fax_ID							int,
		Fax_Landesvorwahl				nvarchar(6),
		Fax_Vorwahl						nvarchar(8),
		Fax_Rufnummer					nvarchar(10),
		Gmd_ID							int,
		Gmd_Name						nvarchar(150),
		Gmd_Ort							nvarchar(100),
		Gmd_Konfession					nvarchar(150),
		PersGmd_ID						int,
		GM_Link_ZC						nvarchar(40),
		GM_Link_letzte_Abfrage			datetime,
		GM_Link_letzte_Abfrage_durch	nvarchar(100),
		GM_Link_letzte_Abfrage_IP		nvarchar(20),
		GM_Link_bestätigt_am			datetime,
		GM_Link_bestätigt_IP			nvarchar(20),
		GM_Link_inaktuell_am			datetime,
		GM_Link_inaktuell_IP			nvarchar(20),
		GM_Status						int,
		GM_importiert					bit,
		GM_importiert_am				datetime,
		GM_importiert_durch				nvarchar(100),
		GM_bearbeitet					bit)


EXEC sp_xml_removedocument @hdoc


RETURN





GO
