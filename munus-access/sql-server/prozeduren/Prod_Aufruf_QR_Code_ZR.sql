USE [Munus]
GO
/****** Objekt:  StoredProcedure [dbo].[Prod_Aufruf_QR_Code_ZR]    Skriptdatum: 14.11.2026 23:19:07 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO




CREATE PROCEDURE [dbo].[Prod_Aufruf_QR_Code_ZR] 


	@intAufrufart				INT,
	@strEingabetext				NVARCHAR(MAX)	= '',
	@intVersion_ID				INT				= 0,
	@intWert					INT				= 0,
	@intMaske					INT				= 7,
	@intMode_ID					INT				= 3,
	@intErrorCorrectionLevelID	INT				= 1


AS


DECLARE @intQR_Version_ID int



-- Bestimmt die kleine Version des QR-Codes, die für den übergebenen Text mit der Fehlerkorrektur Q = 25 % und dem Modus Byte = Unicode-Text möglich ist
-- In der Tabelle [QR_Maximale_Zeichenzahl] sind nur noch Werte enthalten, die der Stufe der Fehlerkorrektur und dem Modus entsprechen
-- Danach werden die passenden Eckdaten zur ID ausgegeben
IF	@intAufrufart = 1
	BEGIN
	
	SELECT		MIN(VersionID) AS QR_Version_ID 
	FROM		[Zentraldateien].[dbo].[QR_Versionsinformationen]
	WHERE		Maximale_Zeichenzahl >= LEN(@strEingabetext)
			AND	ModeID					=	@intMode_ID
			AND	ErrorCorrectionLevelID	=	@intErrorCorrectionLevelID	

	RETURN
	END


-- Ruft Werte aus der Tabelle QR_Generator_Polynomial auf
IF	@intAufrufart = 2
	BEGIN
	
	SELECT		VersionWidth
	FROM		[Zentraldateien].[dbo].[QR_Versionsinformationen] 
	WHERE		VersionID = @intVersion_ID
			AND	ModeID					=	@intMode_ID
			AND	ErrorCorrectionLevelID	=	@intErrorCorrectionLevelID	

	RETURN
	END






RETURN
GO
