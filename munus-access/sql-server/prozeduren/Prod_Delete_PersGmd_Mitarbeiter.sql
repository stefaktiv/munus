USE [Munus]
GO
/****** Objekt:  StoredProcedure [dbo].[Prod_Delete_PersGmd_Mitarbeiter]    Skriptdatum: 14.11.2026 23:19:07 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO


CREATE PROCEDURE [dbo].[Prod_Delete_PersGmd_Mitarbeiter] 
           
@intPGMA_ID			int
		

AS

SET NOCOUNT ON


DELETE 
FROM	dbo.PersGmd_Mitarbeiter 
WHERE	PGMA_ID = @intPGMA_ID


SELECT @@ROWCOUNT AS Gelöschte_Zeilen



RETURN








GO
