USE [Munus]
GO
/****** Objekt:  StoredProcedure [dbo].[Prod_Aufruf_Auftrag_Ansprechpartner]    Skriptdatum: 14.11.2026 23:19:07 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO


CREATE PROCEDURE [dbo].[Prod_Aufruf_Auftrag_Ansprechpartner] 
           
@intVER_ID		int
		

AS


SELECT	1, VER_Ansprechpartner_Datenbank
			   
FROM	[Zentraldateien].[dbo].[Verbände]
		   
WHERE	VER_ID = @intVER_ID



RETURN





GO
