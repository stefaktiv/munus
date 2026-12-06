USE [Munus]
GO
/****** Objekt:  StoredProcedure [dbo].[Prod_Delete_Benutzer]    Skriptdatum: 14.11.2026 23:19:07 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO


CREATE PROCEDURE [dbo].[Prod_Delete_Benutzer] 
           
@intBenutzer_ID			int 

		

AS

SET NOCOUNT ON


DELETE FROM Benutzer 
WHERE		Benutzer_ID = @intBenutzer_ID


SELECT @@ROWCOUNT AS Gelöschte_Zeilen


RETURN








GO
