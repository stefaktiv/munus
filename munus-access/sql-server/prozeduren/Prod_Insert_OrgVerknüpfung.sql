USE [Munus]
GO
/****** Objekt:  StoredProcedure [dbo].[Prod_Insert_OrgVerknüpfung]    Skriptdatum: 14.11.2026 23:19:07 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO




CREATE PROCEDURE [dbo].[Prod_Insert_OrgVerknüpfung] 
           
		@intOrg_ID					int				= NULL,
		@intPers_ID					int				= NULL,
		@intOrgVer_Art				int				= 1,
		@bOrgVer_aktuell			bit				= 1,
		@strOrgVer_Zusatz			nvarchar(255)	= NULL,
		@intBenutzer_ID				int				= 0,
		@bRückgabeID				bit				= 1




AS  

	DECLARE	@intOrgVer_ID			int


IF 	@intBenutzer_ID = 0
	RETURN







INSERT INTO dbo.OrgVerknüpfung (	Org_ID, 
									Pers_ID, 
									OrgVer_Art, 
									OrgVer_aktuell, 
									OrgVer_Zusatz, 
									OrgVer_Anlagedatum, 
									OrgVer_angelegt_durch,
									OrgVer_Letzte_Änderung, 
									OrgVer_geändert_durch
								)
						                          
VALUES							(	@intOrg_ID,
									@intPers_ID, 
									@intOrgVer_Art, 
									@bOrgVer_aktuell, 
									@strOrgVer_Zusatz, 
									CONVERT(DATE, GETDATE()), 
									@intBenutzer_ID, 
									CONVERT(DATE, GETDATE()), 
									@intBenutzer_ID
								)


SET  @intOrgVer_ID = SCOPE_IDENTITY();        

IF	@bRückgabeID = 0
	BEGIN
	RETURN @intOrgVer_ID
	END

	ELSE

	BEGIN
	SELECT @intOrgVer_ID AS OrgVer_ID
	RETURN
	END



GO
