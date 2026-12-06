USE [Munus]
GO
/****** Objekt:  StoredProcedure [dbo].[Prod_Insert_NLA_XML_temp_Tabelle]    Skriptdatum: 14.11.2026 23:19:07 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO


CREATE PROCEDURE [dbo].[Prod_Insert_NLA_XML_temp_Tabelle] 
           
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

SELECT *
INTO ##NLA_Temp
FROM OPENXML (@hdoc, '/Newsletterabos/Newsletterabo', 2)
WITH (	NLA_ID int,
		NL_ID int,
		VER_ID int,
		Email_Adresse varchar(150),
		NLA_ZC varchar(10),
		NLA_Datum date, 
		NLA_Zeit time,
		NLA_IP varchar(20),
		NLA_Browser	varchar(250),
		NLA_bestaetigt bit
     )


EXEC sp_xml_removedocument @hdoc






RETURN






GO
