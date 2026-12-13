USE [Munus]
GO
/****** Objekt:  StoredProcedure [dbo].[Prod_Insert_NLA_XML_Select]    Skriptdatum: 14.11.2026 23:19:07 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO




CREATE PROCEDURE [dbo].[Prod_Insert_NLA_XML_Select] 
           

AS


SELECT		NLA_ID, NLA_ID_online
FROM		dbo.[NLA_XML] 
WHERE		NLA_ID_online IN (SELECT NLA_ID FROM ##NLA_Temp)
		AND	NLA_abgearbeitet = 0
      


-- Die temporäre Tabelle wieder löschen
Drop table ##NLA_Temp



RETURN






GO
