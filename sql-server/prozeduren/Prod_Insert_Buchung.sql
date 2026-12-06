USE [Munus]
GO
/****** Objekt:  StoredProcedure [dbo].[Prod_Insert_Buchung]    Skriptdatum: 14.11.2026 23:19:07 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO


CREATE PROCEDURE [dbo].[Prod_Insert_Buchung]

	@intBK_ID				int				= NULL,
	@intFZ_ID				int				= NULL,
	@intPersFZ_ID			int				= NULL,
	@intPers_ID				int				= NULL,
	@intGmd_ID				int				= NULL,
	@intJUR_ID				int				= NULL,
	@intVER_ID				int				= NULL,
	@intOrg_ID				int				= NULL,
	@intRes_ID				int				= NULL,
	@intBUA_ID				int				= NULL,
	@intUms_ID				int				= NULL,
	@dBU_Datum				datetime		= NULL,
	@intBU_Betrag			money			= NULL,
	@strBU_Text				nvarchar(250)	= NULL,
	@strBU_Belegnummer		nvarchar(50)	= NULL,
	@strBU_Zusatztext		nvarchar(255)	= NULL,
	@intBenutzer_ID			int				= 0,
	@bRückgabeID			bit				= 1	


AS

SET NOCOUNT ON


DECLARE @intBU_ID				int


-- Zuerst einmal die Benutzerangaben holen
IF	@intBenutzer_ID > 0
	BEGIN
	SELECT	@intVER_ID			=	VER_ID
	FROM	Benutzer 
	WHERE	Benutzer_ID = @intBenutzer_ID
	END


-- Fehlerhafte Werte bereinigen
IF	@intBK_ID = 0
	SET @intBK_ID = NULL

IF	@intFZ_ID = 0
	SET @intFZ_ID = NULL

IF	@intPersFZ_ID = 0
	SET @intPersFZ_ID = NULL

IF	@intPers_ID = 0
	SET @intPers_ID = NULL

IF	@intGmd_ID = 0
	SET @intGmd_ID = NULL

IF	@intJUR_ID = 0
	SET @intJUR_ID = NULL

IF	@intVER_ID = 0
	SET @intVER_ID = NULL

IF	@intOrg_ID = 0
	SET @intOrg_ID = NULL

IF	@intRes_ID = 0
	SET @intRes_ID = NULL

IF	@intBUA_ID = 0
	SET @intBUA_ID = NULL

IF	@intUms_ID = 0
	SET @intUms_ID = NULL




INSERT INTO	Buchungen	(	BK_ID, 
							FZ_ID, 
							PersFZ_ID, 
							Pers_ID, 
							Gmd_ID,
							JUR_ID,
							VER_ID,
							Org_ID,
							Res_ID, 
							BUA_ID, 
							Ums_ID,
							BU_Datum, 
							BU_Betrag, 
							BU_Text, 
							BU_Belegnummer, 
							BU_Zusatztext, 
							BU_Anlagedatum, 
							BU_angelegt_durch, 
							BU_Letzte_Änderung, 
							BU_geändert_durch
						) 

 VALUES					(	@intBK_ID, 
							@intFZ_ID, 
							@intPersFZ_ID, 
							@intPers_ID, 
							@intGmd_ID,
							@intJUR_ID,
							@intVER_ID,
							@intOrg_ID,
							@intRes_ID, 
							@intBUA_ID, 
							@intUms_ID,
							@dBU_Datum, 
							@intBU_Betrag, 
							@strBU_Text, 
							@strBU_Belegnummer, 
							@strBU_Zusatztext, 
							CONVERT(DATE, GETDATE()), 
							@intBenutzer_ID, 
							CONVERT(DATE, GETDATE()), 
							@intBenutzer_ID)


SET @intBU_ID = SCOPE_IDENTITY()


-- Jetzt noch einen Logeintrag erzeugen
INSERT INTO	LogBU		(	BU_ID, 
							LogBU_Art, 
							LogBU_Aktion, 
							LogBU_Hinweis, 
							LogBU_Auswirkung_EÜR,
							LogBU_Datum,
							LogBU_Zeit,
							LogBU_Benutzer_ID, 
							LogBU_Benutzer, 
							LogBU_VER_ID
						) 

SELECT						BU_ID, 
							1, 
							'Buchung neu erstellt', 
							'Ums_ID: ' + CONVERT(nvarchar, Ums_ID) + CHAR(13) + CHAR(10) + 
							'BU_Datum: ' + CONVERT(nvarchar, BU_Datum, 104) + CHAR(13) + CHAR(10) + 
							'BU_Betrag: ' + CONVERT(nvarchar, BU_Betrag) + CHAR(13) + CHAR(10) + 
							'BU_Text: ' + LEFT(BU_Text, 150), 
							[dbo].[Buchungsrelevanz](@intBU_ID),
							CONVERT(DATE, GETDATE()), 
							CONVERT(TIME, GETDATE()), 
							@intBenutzer_ID,
							@intBenutzer_ID, 
							@intVER_ID

FROM	Buchungen

WHERE	BU_ID = @intBU_ID




-- ID als Rückgabewert zurückgeben
IF	@bRückgabeID = 0
	BEGIN
	RETURN @intBU_ID
	END

	ELSE

	BEGIN
	SELECT @intBU_ID AS BU_ID
	END



RETURN



GO
