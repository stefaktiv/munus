USE [Munus]
GO
/****** Objekt:  StoredProcedure [dbo].[Prod_Aufruf_Konto]    Skriptdatum: 14.11.2026 23:19:07 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO


CREATE PROCEDURE [dbo].[Prod_Aufruf_Konto] 
           

@intKto_ID		int
		

AS


SELECT	*
			   
FROM	Konten
		   
WHERE	Kto_ID = @intKto_ID



RETURN





GO
