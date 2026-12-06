USE [Munus]
GO
/****** Objekt:  StoredProcedure [dbo].[Prod_Insert_NLA_XML]    Skriptdatum: 14.11.2026 23:19:07 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO


CREATE PROCEDURE [dbo].[Prod_Insert_NLA_XML] 
           
@strXML				xml,
@intBenutzer_ID	int

		

AS

EXEC Prod_Insert_NLA_XML_temp_Tabelle @strXML


EXEC Prod_Insert_NLA_XML_Update @intBenutzer_ID




SELECT		NLA_ID 
FROM		dbo.[NLA_XML] 
WHERE		NLA_ID_online IN (SELECT NLA_ID FROM ##NLA_Temp)
		AND NLA_abgearbeitet = 0
      



RETURN






GO
