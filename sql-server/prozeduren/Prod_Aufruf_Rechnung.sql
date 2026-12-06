USE [Munus]
GO
/****** Objekt:  StoredProcedure [dbo].[Prod_Aufruf_Rechnung]    Skriptdatum: 14.11.2026 23:19:07 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO


CREATE PROCEDURE [dbo].[Prod_Aufruf_Rechnung] 
           
@intRe_ID		int
		

AS


SELECT *
			   
FROM	[Zentraldateien].[dbo].[Rechnungen]
		   
WHERE	Re_ID = @intRe_ID



RETURN





GO
