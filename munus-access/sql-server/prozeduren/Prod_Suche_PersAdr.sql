USE [Munus]
GO
/****** Objekt:  StoredProcedure [dbo].[Prod_Suche_PersAdr]    Skriptdatum: 14.11.2026 23:19:07 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO


CREATE PROCEDURE [dbo].[Prod_Suche_PersAdr] 
           
		@intPers_ID						int				= NULL,  
		@intGmd_ID						int				= NULL,  
		@intJUR_ID						int				= NULL,  
		@intVER_ID						int				= NULL,  
		@intAdr_ID 						int				= NULL



AS



-- Prüfen, ob genau ein Treffer erzielt werden kann
IF (SELECT	COUNT(*) 
    FROM	PersAdr
	WHERE			(Adr_ID = @intAdr_ID OR @intAdr_ID IS NULL)
			AND		(Pers_ID = @intPers_ID OR @intPers_ID IS NULL)
			AND		(Gmd_ID = @intGmd_ID OR @intGmd_ID IS NULL)
			AND		(JUR_ID = @intJUR_ID OR @intJUR_ID IS NULL)
			AND		(VER_ID = @intVER_ID OR @intVER_ID IS NULL)) = 1 

   
   
	-- Es liegt genau ein Treffer vor - ID laden
	BEGIN

	SELECT		PersAdr_ID
	FROM		PersAdr
	WHERE		(Adr_ID = @intAdr_ID OR @intAdr_ID IS NULL)
			AND	(Pers_ID = @intPers_ID OR @intPers_ID IS NULL)
			AND	(Gmd_ID = @intGmd_ID OR @intGmd_ID IS NULL)
			AND	(JUR_ID = @intJUR_ID OR @intJUR_ID IS NULL)
			AND	(VER_ID = @intVER_ID OR @intVER_ID IS NULL)

   END


   -- Kein eindeutiger Treffer vorhanden
   ELSE

   BEGIN

   SELECT 0 AS PersAdr_ID

   END

   



RETURN 





GO
