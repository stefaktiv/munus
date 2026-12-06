USE [Munus]
GO
/****** Objekt:  StoredProcedure [dbo].[Prod_Aufruf_Importmenü_Farben]    Skriptdatum: 14.11.2026 23:19:07 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

CREATE PROCEDURE [dbo].[Prod_Aufruf_Importmenü_Farben] 
           
	@intXML_ID			int


AS

DECLARE @intTreffer	int


-- Falls die temporäre Tabelle versehentlich noch existiert, dann löschen
DROP TABLE IF EXISTS [dbo].[##Datenimport]


SELECT		dbo.XML.ID, dbo.XML.Pers_ID AS Pers_ID_temp, dbo.XML.Adr_ID as Adr_ID_temp, dbo.XML.Email_ID as Email_ID_temp, 
			dbo.XML.Tel_ID as Tel_ID_temp, dbo.XML.Handy_ID as Handy_ID_temp, dbo.XML.Fax_ID as Fax_ID_temp, 
			dbo.PersAdr.PersAdr_ID as PersAdr_ID_temp, dbo.PersEmail.PersEmail_ID as PersEmail_ID_temp, 
			PersTel_1.PersTel_ID as PersTel_ID_temp, PersTel_2.PersTel_ID AS PersHandy_ID_temp, dbo.PersTel.PersTel_ID AS PersFax_ID_temp

INTO		##Datenimport

FROM		dbo.XML 

			LEFT OUTER JOIN
			dbo.PersTel					ON	dbo.XML.Fax_ID = dbo.PersTel.Tel_ID 
										AND dbo.XML.Pers_ID = dbo.PersTel.Pers_ID 
			
			LEFT OUTER JOIN
			dbo.PersTel AS PersTel_2	ON dbo.XML.Handy_ID = PersTel_2.Tel_ID 
										AND dbo.XML.Pers_ID = PersTel_2.Pers_ID 
			
			LEFT OUTER JOIN
            dbo.PersTel AS PersTel_1	ON dbo.XML.Pers_ID = PersTel_1.Pers_ID 
										AND dbo.XML.Tel_ID = PersTel_1.Tel_ID 
			
			LEFT OUTER JOIN
			dbo.PersEmail				ON dbo.XML.Pers_ID = dbo.PersEmail.Pers_ID 
										AND dbo.XML.Email_ID = dbo.PersEmail.Email_ID 
			
			LEFT OUTER JOIN
            dbo.PersAdr					ON dbo.XML.Pers_ID = dbo.PersAdr.Pers_ID 
										AND dbo.XML.Adr_ID = dbo.PersAdr.Adr_ID

WHERE		dbo.XML.ID = @intXML_ID






SELECT ID, 
       CASE WHEN Pers_ID_temp IS NULL THEN 0 ELSE Pers_ID_temp END AS Pers_ID, 
       CASE WHEN Pers_ID_temp > 0 THEN 6750105 ELSE 16777215 END AS Pers_Farbe,
       CASE WHEN Adr_ID_temp IS NULL THEN 0 ELSE Adr_ID_temp END AS Adr_ID, 
	   CASE WHEN PersAdr_ID_temp > 0 THEN 6750105 ELSE CASE WHEN Adr_ID_temp > 0 THEN 10092543 ELSE 16777215 END END AS Adr_Farbe,
	   CASE WHEN Email_ID_temp IS NULL THEN 0 ELSE Email_ID_temp END AS Email_ID, 
	   CASE WHEN PersEmail_ID_temp > 0 THEN 6750105 ELSE CASE WHEN Email_ID_temp > 0 THEN 10092543 ELSE 16777215 END END AS Email_Farbe,
	   CASE WHEN Tel_ID_temp IS NULL THEN 0 ELSE Tel_ID_temp END AS Tel_ID, 
	   CASE WHEN PersTel_ID_temp > 0 THEN 6750105 ELSE CASE WHEN Tel_ID_temp > 0 THEN 10092543 ELSE 16777215 END END AS Tel_Farbe,
	   CASE WHEN Handy_ID_temp IS NULL THEN 0 ELSE Handy_ID_temp END AS Handy_ID, 
	   CASE WHEN PersHandy_ID_temp > 0 THEN 6750105 ELSE CASE WHEN Handy_ID_temp > 0 THEN 10092543 ELSE 16777215 END END AS Handy_Farbe,
	   CASE WHEN Fax_ID_temp IS NULL THEN 0 ELSE Fax_ID_temp END AS Fax_ID, 
	   CASE WHEN PersFax_ID_temp > 0 THEN 6750105 ELSE CASE WHEN Fax_ID_temp > 0 THEN 10092543 ELSE 16777215 END END AS Fax_Farbe,
	   CASE WHEN PersAdr_ID_temp IS NULL THEN 0 ELSE PersAdr_ID_temp END AS PersAdr_ID, 
	   CASE WHEN PersAdr_ID_temp > 0 THEN 6750105 ELSE 16777215 END AS PersAdr_Farbe,
	   CASE WHEN PersEmail_ID_temp IS NULL THEN 0 ELSE PersEmail_ID_temp END AS PersEmail_ID, 
	   CASE WHEN PersEmail_ID_temp > 0 THEN 6750105 ELSE 16777215 END AS PersEmail_Farbe,
	   CASE WHEN PersTel_ID_temp IS NULL THEN 0 ELSE PersTel_ID_temp END AS PersTel_ID, 
	   CASE WHEN PersTel_ID_temp > 0 THEN 6750105 ELSE 16777215 END AS PersTel_Farbe,
       CASE WHEN PersHandy_ID_temp IS NULL THEN 0 ELSE PersHandy_ID_temp END AS PersHandy_ID, 
	   CASE WHEN PersHandy_ID_temp > 0 THEN 6750105 ELSE 16777215 END AS PersHandy_Farbe,
       CASE WHEN PersFax_ID_temp IS NULL THEN 0 ELSE PersFax_ID_temp END AS PersFax_ID, 
	   CASE WHEN PersFax_ID_temp > 0 THEN 6750105 ELSE 16777215 END AS PersFax_Farbe

FROM ##Datenimport




RETURN





GO
