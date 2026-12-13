USE [Munus]
GO
/****** Objekt:  StoredProcedure [dbo].[Prod_Delete_Qualifikation]    Skriptdatum: 14.11.2026 23:19:07 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO


CREATE PROCEDURE [dbo].[Prod_Delete_Qualifikation] 
           
@intQF_ID			int


AS

SET NOCOUNT ON

DECLARE	@intTreffer		INT
DECLARE	@intQF_Status	INT
DECLARE	@intZQF_ID		INT


--Den Status und die ZQF-ID des Eintrags übernehmen
SELECT	@intQF_Status	=	QF_Status,
		@intZQF_ID		=	ZQF_ID
FROM	dbo.Qualifikationen QF
WHERE	QF_ID			=	@intQF_ID


-- Die Qualifikation selbst löschen
DELETE FROM	Qualifikationen WHERE QF_ID = @intQF_ID

-- Die Trefferzahl übernehmen
SET	@intTreffer = @@ROWCOUNT


-- Zentrale Speicherung löschen, wenn es sich um ein Original handelt
IF	@intQF_Status = 1
	BEGIN
	DELETE FROM	Zentraldateien.dbo.Qualifikationen
	WHERE		ZQF_ID = @intZQF_ID
	END


-- Die Anzahl der gelöschten Zeilen übergeben
SELECT @intTreffer AS Treffer


RETURN









GO
