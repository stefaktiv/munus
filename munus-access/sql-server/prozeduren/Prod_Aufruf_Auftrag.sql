USE [Munus]
GO
/****** Objekt:  StoredProcedure [dbo].[Prod_Aufruf_Auftrag]    Skriptdatum: 14.11.2026 23:19:07 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO


CREATE PROCEDURE [dbo].[Prod_Aufruf_Auftrag] 
           
@intAuf_ID		int
		

AS


SELECT *
			   
FROM	[Zentraldateien].[dbo].[Aufträge]
		   
WHERE	Auf_ID = @intAuf_ID



RETURN





GO
