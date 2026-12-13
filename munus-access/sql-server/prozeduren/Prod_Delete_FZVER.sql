USE [Munus]
GO
/****** Objekt:  StoredProcedure [dbo].[Prod_Delete_FZVER]    Skriptdatum: 14.11.2026 23:19:07 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO




CREATE PROCEDURE [dbo].[Prod_Delete_FZVER] 
           
	@intFZVER_ID				int
		

AS

SET NOCOUNT ON



-- Jetzt erst die eigentliche Löschung durchführen
DELETE FROM FZVER WHERE FZVER_ID = @intFZVER_ID


-- Die Anzahl der gelöschten Datensätze zurückgeben (= 1)
SELECT @@ROWCOUNT AS Gelöschte_Datensätze


RETURN 










GO
