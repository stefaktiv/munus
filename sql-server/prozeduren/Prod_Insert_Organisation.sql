USE [Munus]
GO
/****** Objekt:  StoredProcedure [dbo].[Prod_Insert_Organisation]    Skriptdatum: 14.11.2026 23:19:07 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE PROCEDURE [dbo].[Prod_Insert_Organisation] 
           
		@strOrg_Name			nvarchar(100)		= NULL,
		@intOrg_Art				int					= NULL,
		@intOrg_Rechtsform		int					= NULL,
		@strOrg_Homepage		nvarchar(255)		= NULL,
		@strOrg_Zusatz			nvarchar(255)		= NULL,
		@bOrg_aktuell			bit					= 1,
        @bRückgabewert			bit					= 0,
		@intBenutzer_ID		int		= NULL



AS  


DECLARE	@intOrg_ID		int




INSERT INTO dbo.Organisationen	(	Org_Name, 
									Org_Art, 
									Org_Rechtsform, 
									Org_Homepage, 
									Org_Zusatz,
									Org_aktuell,
									Org_Anlagedatum, 
									Org_angelegt_durch, 
									Org_Letzte_Änderung, 
									Org_geändert_durch
								)

VALUES							(	@strOrg_Name, 
									@intOrg_Art, 
									@intOrg_Rechtsform, 
									@strOrg_Homepage, 
									@strOrg_Zusatz,
									@bOrg_aktuell,
									CONVERT(DATE, GETDATE()), 
									@intBenutzer_ID, 
									CONVERT(DATE, GETDATE()), 
									@intBenutzer_ID
								
								)


SET  @intOrg_ID = SCOPE_IDENTITY();        

If @bRückgabewert > 0
   BEGIN
   SELECT @intOrg_ID as Org_ID
   RETURN
   END


RETURN @intOrg_ID


GO
