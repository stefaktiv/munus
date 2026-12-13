USE [Munus]
GO
/****** Objekt:  StoredProcedure [dbo].[Prod_Delete_OrgVerknüpfung]    Skriptdatum: 14.11.2026 23:19:07 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO




CREATE PROCEDURE [dbo].[Prod_Delete_OrgVerknüpfung] 
           
		@intOrgVer_ID			int




AS  


IF 	@intOrgVer_ID = 0
	RETURN


DELETE 
FROM	dbo.OrgVerknüpfung 
WHERE	OrgVer_ID = @intOrgVer_ID


SELECT @@ROWCOUNT AS Gelöschte_Zeilen



GO
