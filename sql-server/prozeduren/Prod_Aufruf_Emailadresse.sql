USE [Munus]
GO
/****** Objekt:  StoredProcedure [dbo].[Prod_Aufruf_Emailadresse]    Skriptdatum: 14.11.2026 23:19:07 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO


CREATE PROCEDURE [dbo].[Prod_Aufruf_Emailadresse] 
           
@intEmail_ID		int
		

AS


SELECT	*
			   
FROM	Emailadressen
		   
WHERE	Email_ID = @intEmail_ID



RETURN





GO
