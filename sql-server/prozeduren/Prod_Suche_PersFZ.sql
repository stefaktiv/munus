USE [Munus]
GO
/****** Objekt:  StoredProcedure [dbo].[Prod_Suche_PersFZ]    Skriptdatum: 14.11.2026 23:19:07 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO


CREATE PROCEDURE [dbo].[Prod_Suche_PersFZ]
           
		@intPers_ID			int				= NULL,  
		@intFZ_ID			int				= NULL  



AS


DECLARE	@intPersFZ_ID	int



-- Prüfen, ob genau ein Treffer erzielt werden kann
IF (SELECT COUNT(*) 
    FROM [PersFZ]
	WHERE		(FZ_ID = @intFZ_ID OR @intFZ_ID IS NULL)
			AND	(Pers_ID = @intPers_ID OR @intPers_ID IS NULL)
			) = 1 

   
   
   -- Es liegt genau ein Treffer vor - ID laden
   BEGIN

   SET @intPersFZ_ID = (SELECT PersFZ_ID
						FROM [PersFZ]
						WHERE	(FZ_ID = @intFZ_ID OR @intFZ_ID IS NULL)
							AND	(Pers_ID = @intPers_ID OR @intPers_ID IS NULL))


   END


   -- Kein eindeutiger Treffer vorhanden
   ELSE

   BEGIN

   SET @intPersFZ_ID = 0

   END

   
SELECT @intPersFZ_ID AS PersFZ_ID


RETURN @intPersFZ_ID





GO
