USE [Munus]
GO
/****** Objekt:  StoredProcedure [dbo].[Prod_Delete_Anmeldung]    Skriptdatum: 14.11.2026 23:19:07 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE PROCEDURE [dbo].[Prod_Delete_Anmeldung] 
           
@intPersFZ_ID			int
		

AS  

SET NOCOUNT ON

DECLARE	@intFZ_ID	int
DECLARE	@intPers_ID	int


-- Zuerst die anderen IDs holen
SELECT	@intFZ_ID	= FZ_ID,
		@intPers_ID	= Pers_ID
FROM	dbo.PersFZ
WHERE	PersFZ_ID = @intPersFZ_ID



/**********************************************
 * 1.  Gruppenleitungen zur Anmeldung löschen *
 **********************************************/

UPDATE		dbo.Ressourcen
SET			Pers_ID = NULL
WHERE		Pers_ID = @intPers_ID
		AND	FZ_ID = @intFZ_ID


/*******************************************
 * 2.  Verknüpfungen zur Anmeldung löschen *
 *******************************************/

DELETE FROM dbo.PersFZRes 
WHERE		PersFZ_ID = @intPersFZ_ID



/***************************************************************
 * 3.  Für die EÜR unrelevante Buchungen der Anmeldung löschen *
 ***************************************************************/
DELETE FROM		Buchungen
WHERE			PersFZ_ID = @intPersFZ_ID
			AND	BU_gesperrt = 0
			AND	BUA_ID	IN	(	SELECT	BUA_ID
								FROM	Buchungsart
								WHERE	BUA_EÜR = 0
							)


/*****************************************************
 * 4.  ID der Anmeldung aus der Importabelle löschen *
 *****************************************************/

 UPDATE	[XML]
 SET	PersFZ_ID = NULL
 WHERE	PersFZ_ID = @intPersFZ_ID



/********************************
 * 5.  Anmeldung selbst löschen *
 ********************************/
DELETE FROM	dbo.PersFZ 
WHERE		PersFZ_ID = @intPersFZ_ID


SELECT @@ROWCOUNT AS Anzahl_gelöschte


RETURN 







GO
