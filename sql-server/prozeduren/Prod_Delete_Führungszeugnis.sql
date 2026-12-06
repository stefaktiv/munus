USE [Munus]
GO
/****** Objekt:  StoredProcedure [dbo].[Prod_Delete_Führungszeugnis]    Skriptdatum: 14.11.2026 23:19:07 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO


CREATE PROCEDURE [dbo].[Prod_Delete_Führungszeugnis] 
           
@intFÜZ_ID			int,
@intPers_ID			int				= 0,
@intVER_ID			int				= 0		


AS

SET NOCOUNT ON

DECLARE	@intTreffer		INT
DECLARE	@intFÜZ_Status	INT
DECLARE	@intZFÜZ_ID		INT


--Zuerst den Status und die ZFÜZ-ID des Eintrags übernehmen
SELECT	@intFÜZ_Status	=	FÜZ_Status,
		@intZFÜZ_ID		=	ZFÜZ_ID
FROM	dbo.Führungszeugnisse FÜZ
WHERE	FÜZ_ID			=	@intFÜZ_ID


-- Zuerst das Führungszeugnis selbst löschen
DELETE FROM	Führungszeugnisse WHERE FÜZ_ID = @intFÜZ_ID

-- Die Trefferzahl übernehmen
SET	@intTreffer = @@ROWCOUNT


-- Zentrale Speicherung löschen, wenn es sich um ein Original handelt
IF	@intFÜZ_Status = 1
	BEGIN
	DELETE FROM	Zentraldateien.dbo.Führungszeugnisse
	WHERE		ZFÜZ_ID = @intZFÜZ_ID
			-- ältere Einträge ohne vermerkte ZFÜZ_ID: über Verband, Führungszeugnis und Person
			OR	(	ISNULL(@intZFÜZ_ID, 0) = 0
				AND	FÜZ_ID = @intFÜZ_ID
				AND	VER_ID = @intVER_ID
				AND	Pers_ID = @intPers_ID)
	END


-- Die Anzahl der gelöschten Zeilen übergeben
SELECT @intTreffer AS Treffer


RETURN









GO
