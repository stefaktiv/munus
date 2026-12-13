USE [Munus]
GO
/****** Objekt:  StoredProcedure [dbo].[Prod_Delete_Datei]    Skriptdatum: 14.11.2026 23:19:07 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO




CREATE PROCEDURE [dbo].[Prod_Delete_Datei] 
           
  		@intFE_ID		int,
		@intTyp			int

AS

DELETE FROM	dbo.Frontendspeicher

WHERE		(	FE_ID = @intFE_ID OR @intFE_ID IS NULL)
			AND	FE_Typ = @intTyp


-- Die Anzahl der gelöschten Datensätze zurückgeben (= 1)
SELECT @@ROWCOUNT AS Gelöschte_Datensätze


RETURN






GO
