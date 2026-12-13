USE [Munus]
GO
/****** Objekt:  StoredProcedure [dbo].[Prod_Aufruf_FÜZ_FZ_ohne_Klassifizierung]    Skriptdatum: 14.11.2026 23:19:07 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

CREATE PROCEDURE [dbo].[Prod_Aufruf_FÜZ_FZ_ohne_Klassifizierung] 
           

@intVER_ID				int
	

AS


SELECT		FZ_ID, FZ_Titel, FZ_Ort, FZ_Land, FZ_Beginn 
			   
FROM		Freizeiten
		   
WHERE		(FZ_Führungszeugnis_erforderlich IS NULL) AND
			(VER_ID = @intVER_ID OR @intVER_ID IS NULL)


RETURN






GO
