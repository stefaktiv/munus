USE [Munus]
GO
/****** Objekt:  StoredProcedure [dbo].[Prod_Aufruf_PersGmd_umschreiben]    Skriptdatum: 14.11.2026 23:19:07 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE PROCEDURE [dbo].[Prod_Aufruf_PersGmd_umschreiben] 
           
@intBenutzer_ID				int
		

AS  



SELECT		*
			   
FROM		dbo.PersGmd PG

WHERE		PersGmd_ID > 0


RETURN





GO
