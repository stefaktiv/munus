USE [Munus]
GO
/****** Objekt:  StoredProcedure [dbo].[Prod_Aufruf_Gemeinde]    Skriptdatum: 14.11.2026 23:19:07 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO


CREATE PROCEDURE [dbo].[Prod_Aufruf_Gemeinde] 
           
@intGmd_ID		int
		

AS


SELECT	*
			   
FROM	Gemeinden
		   
WHERE	Gmd_ID = @intGmd_ID



RETURN





GO
