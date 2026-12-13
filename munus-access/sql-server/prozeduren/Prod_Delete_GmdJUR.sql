USE [Munus]
GO
/****** Objekt:  StoredProcedure [dbo].[Prod_Delete_GmdJUR]    Skriptdatum: 14.11.2026 23:19:07 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO


CREATE PROCEDURE [dbo].[Prod_Delete_GmdJUR] 
           
@intGmdJUR_ID			int
		


AS  


DELETE 

FROM	dbo.GmdJUR 

WHERE	GmdJUR_ID = @intGmdJUR_ID



SELECT @@ROWCOUNT AS Gelöschte_Zeilen




GO
