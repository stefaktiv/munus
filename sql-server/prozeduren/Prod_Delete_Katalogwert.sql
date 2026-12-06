USE [Munus]
GO
/****** Objekt:  StoredProcedure [dbo].[Prod_Delete_Katalogwert]    Skriptdatum: 14.11.2026 23:19:07 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO


CREATE PROCEDURE [dbo].[Prod_Delete_Katalogwert] 
           
@intKat_ID			int
		

AS

SET NOCOUNT ON


DELETE FROM Katalogwerte WHERE Kat_ID = @intKat_ID


SELECT @@ROWCOUNT AS Gelöschte_Datensätze


RETURN 









GO
