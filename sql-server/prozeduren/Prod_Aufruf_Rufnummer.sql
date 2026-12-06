USE [Munus]
GO
/****** Objekt:  StoredProcedure [dbo].[Prod_Aufruf_Rufnummer]    Skriptdatum: 14.11.2026 23:19:07 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO


CREATE PROCEDURE [dbo].[Prod_Aufruf_Rufnummer] 
           

@intTel_ID		int
		

AS


SELECT	*
			   
FROM	Rufnummern
		   
WHERE	Tel_ID = @intTel_ID



RETURN





GO
