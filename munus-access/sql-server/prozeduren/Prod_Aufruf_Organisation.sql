USE [Munus]
GO
/****** Objekt:  StoredProcedure [dbo].[Prod_Aufruf_Organisation]    Skriptdatum: 14.11.2026 23:19:07 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO


CREATE PROCEDURE [dbo].[Prod_Aufruf_Organisation] 
           
@intOrg_ID		int
		


AS  



SELECT	Org_ID, Org_Name, Org_Rechtsform, Org_Art, Org_Homepage, Org_Zusatz, Org_aktuell, 
		Org_Anlagedatum, Org_angelegt_durch, Org_Letzte_Änderung, Org_geändert_durch
			   
FROM	dbo.Organisationen
		   
WHERE	Org_ID = @intOrg_ID



RETURN




GO
