USE [Munus]
GO
/****** Objekt:  StoredProcedure [dbo].[Prod_Delete_Buchungskonto]    Skriptdatum: 14.11.2026 23:19:07 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO


CREATE PROCEDURE [dbo].[Prod_Delete_Buchungskonto] 
           
@intBK_ID			int
		

AS

SET NOCOUNT ON



DELETE FROM Buchungskonten WHERE BK_ID = @intBK_ID


SELECT @@ROWCOUNT AS Gelöschte_Datensätze


RETURN 









GO
