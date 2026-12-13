USE [Munus]
GO
/****** Objekt:  StoredProcedure [dbo].[Prod_Aufruf_Buchungskategorie]    Skriptdatum: 14.11.2026 23:19:07 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO


CREATE PROCEDURE [dbo].[Prod_Aufruf_Buchungskategorie] 
           
@intBUK_ID		int
		

AS


SELECT *
			   
FROM	Buchungskategorien
		   
WHERE	BUK_ID = @intBUK_ID



RETURN





GO
