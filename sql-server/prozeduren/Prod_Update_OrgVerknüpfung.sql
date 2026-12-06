USE [Munus]
GO
/****** Objekt:  StoredProcedure [dbo].[Prod_Update_OrgVerknüpfung]    Skriptdatum: 14.11.2026 23:19:07 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO




CREATE PROCEDURE [dbo].[Prod_Update_OrgVerknüpfung] 
           
		@intOrgVer_ID				int				= NULL,
		@intOrg_ID					int				= NULL,
		@intPers_ID					int				= NULL,
		@intOrgVer_Art				int				= NULL,
		@bOrgVer_aktuell			bit				= NULL,
		@strOrgVer_Zusatz			nvarchar(255)	= NULL,
		@intBenutzer_ID				int				= 0



AS  





IF 	@intBenutzer_ID = 0
	RETURN








UPDATE	dbo.OrgVerknüpfung 

SET		Org_ID						= COALESCE(@intOrg_ID, Org_ID),
		Pers_ID						= COALESCE(@intPers_ID, Pers_ID),
		OrgVer_Art					= COALESCE(@intOrgVer_Art, OrgVer_Art),
		OrgVer_aktuell				= COALESCE(@bOrgVer_aktuell, OrgVer_aktuell),
		OrgVer_Zusatz				= COALESCE(@strOrgVer_Zusatz, OrgVer_Zusatz),
		OrgVer_Letzte_Änderung		= CONVERT(DATE, GETDATE()), 
		OrgVer_geändert_durch		= @intBenutzer_ID

WHERE	OrgVer_ID = @intOrgVer_ID



-- Anzahl der geänderten Zeilen ausgeben
SELECT @@ROWCOUNT AS Trefferzahl

  

RETURN

GO
