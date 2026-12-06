USE [Munus]
GO
/****** Objekt:  StoredProcedure [dbo].[Prod_Delete_PersJUR]    Skriptdatum: 14.11.2026 23:19:07 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO


CREATE PROCEDURE [dbo].[Prod_Delete_PersJUR] 
           
@intPersJUR_ID			int
		

AS

SET NOCOUNT ON


DELETE 

FROM	PersJUR 

WHERE	PersJUR_ID = @intPersJUR_ID



SELECT @@ROWCOUNT AS Gelöschte_Zeilen


RETURN








GO
