USE [Munus]
GO
/****** Objekt:  StoredProcedure [dbo].[Prod_Suche_PersEmail]    Skriptdatum: 14.11.2026 23:19:07 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO


CREATE PROCEDURE [dbo].[Prod_Suche_PersEmail] 
           
		@intPers_ID						int				= NULL,  
		@intGmd_ID						int				= NULL,  
		@intJUR_ID						int				= NULL,  
		@intVER_ID						int				= NULL,  
		@intEmail_ID 					int				= NULL


AS




-- Prüfen, ob genau ein Treffer erzielt werden kann
IF (SELECT	COUNT(*) 
	FROM	PersEmail
	WHERE		(Email_ID = @intEmail_ID OR @intEmail_ID IS NULL)
			AND	(Pers_ID = @intPers_ID OR @intPers_ID IS NULL)
			AND	(Gmd_ID = @intGmd_ID OR @intGmd_ID IS NULL)
			AND	(JUR_ID = @intJUR_ID OR @intJUR_ID IS NULL)
			AND	(VER_ID = @intVER_ID OR @intVER_ID IS NULL)) = 1 

   
	-- Es liegt genau ein Treffer vor - ID laden
	BEGIN

	SELECT		PersEmail_ID
	FROM		PersEmail
	WHERE		(Email_ID = @intEmail_ID OR @intEmail_ID IS NULL)
			AND	(Pers_ID = @intPers_ID OR @intPers_ID IS NULL)
			AND	(Gmd_ID = @intGmd_ID OR @intGmd_ID IS NULL)
			AND	(JUR_ID = @intJUR_ID OR @intJUR_ID IS NULL)
			AND	(VER_ID = @intVER_ID OR @intVER_ID IS NULL)

   END


   -- Kein eindeutiger Treffer vorhanden
   ELSE

   BEGIN

   SELECT 0 AS PersEmail_ID

   END

   



RETURN 





GO
