USE [Munus]
GO
/****** Objekt:  StoredProcedure [dbo].[Prod_Aufruf_EmailNL]    Skriptdatum: 14.11.2026 23:19:07 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO


CREATE PROCEDURE [dbo].[Prod_Aufruf_EmailNL] 
           
@intEmail_ID		int
		

AS


SELECT	EmailNL_ID, dbo.Newsletter.NL_ID, NL_Titel, Email_ID, VER_ID
			   
FROM	[EmailNL] INNER JOIN
		[Newsletter] ON dbo.EmailNL.NL_ID = dbo.Newsletter.NL_ID
		   
WHERE	Email_ID = @intEmail_ID AND
		EmailNL_inaktuell = 0 AND
		NL_aktuell = 1



RETURN






GO
