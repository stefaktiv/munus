USE [Munus]
GO
/****** Objekt:  StoredProcedure [dbo].[Prod_Insert_NLA_XML_Update]    Skriptdatum: 14.11.2026 23:19:07 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO


CREATE PROCEDURE [dbo].[Prod_Insert_NLA_XML_Update]

@intBenutzer_ID	int


AS

Insert Into dbo.NLA_XML 

	(
	NLA_ID_online,
	NL_ID,
	VER_ID,
	Email_Adresse,
	NLA_ZC,
	NLA_Datum,
	NLA_Zeit,
	NLA_IP_Nr,
	NLA_Browser,
	NLA_Anlagedatum	,
	NLA_angelegt_durch
	) 
		 
	(SELECT 
	
	NLA_ID, 
	NL_ID,
	VER_ID,
	Email_Adresse,
	NLA_ZC,
	NLA_Datum, 
	NLA_Zeit,
	NLA_IP,
	NLA_Browser,
    GETDATE() as anldat	,
    @intBenutzer_ID as angld

	FROM ##NLA_Temp)








GO
