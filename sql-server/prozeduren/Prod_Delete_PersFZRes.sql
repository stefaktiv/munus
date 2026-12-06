USE [Munus]
GO
/****** Objekt:  StoredProcedure [dbo].[Prod_Delete_PersFZRes]    Skriptdatum: 14.11.2026 23:19:07 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO


CREATE PROCEDURE [dbo].[Prod_Delete_PersFZRes] 
           
@intPersFZRes_ID			int 

		

AS

SET NOCOUNT ON

DECLARE	@intPersFZ_ID	int
DECLARE	@intRes			int



-- Erst einmal alle IDs bestimmen
SELECT	@intPersFZ_ID	= PersFZ_ID,
		@intRes			= Res_ID
FROM	dbo.PersFZRes
WHERE	PersFZRes_ID = @intPersFZRes_ID



-- Jetzt ggf. vorhandene Buchungen löschen
DELETE
FROM		dbo.Buchungen
WHERE		PersFZ_ID	= @intPersFZ_ID
		AND	Res_ID	= @intRes



-- Die Verknüpfungen zur Freizeitanmeldung löschen
DELETE
FROM	dbo.PersFZRes
WHERE	PersFZRes_ID = @intPersFZRes_ID


SELECT @@ROWCOUNT AS Gelöschte_Zeilen


RETURN








GO
