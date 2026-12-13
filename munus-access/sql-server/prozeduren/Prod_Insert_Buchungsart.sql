USE [Munus]
GO
/****** Objekt:  StoredProcedure [dbo].[Prod_Insert_Buchungsart]    Skriptdatum: 14.11.2026 23:19:07 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

CREATE PROCEDURE [dbo].[Prod_Insert_Buchungsart]

	@intBUA_ID					int				= NULL,
	@strBUA_Titel				nvarchar(50)	= NULL,
	@intBUA_Wert				int				= 0,
	@bBUA_PersFZ				bit				= 0,
	@bBUA_PersFZ_manuell		bit				= 0,
	@bBUA_PersFZ_Storno			bit				= 0,
	@bBUA_PersFZ_Zielgruppe		int				= 0,
	@bBUA_pro_PersFZ			bit				= 0,
	@bBUA_Titelübernahme		bit				= 0,
	@bBUA_FZ					bit				= 0,
	@bBUA_JUR					bit				= 0,
	@bBUA_Pers					bit				= 0,
	@bBUA_Pers_Pflicht			bit				= 0,
	@bBUA_EÜR					bit				= 0,
	@bBUA_Spendenquittung		bit				= 0,
	@bBUA_Kostenvoranschlag		bit				= 0,
	@intBenutzer_ID			int	= NULL,
	@bRückgabeID				bit				= 1	


AS

SET NOCOUNT ON


INSERT INTO	Buchungsart	(	BUA_ID,
							BUA_Titel,
							BUA_Wert,
							BUA_PersFZ,
							BUA_PersFZ_manuell,
							BUA_PersFZ_Storno,
							BUA_PersFZ_Zielgruppe,
							BUA_pro_PersFZ,
							BUA_Titelübernahme,
							BUA_FZ,
							BUA_JUR,
							BUA_Pers,
							BUA_Pers_Pflicht,
							BUA_EÜR,
							BUA_Spendenquittung,
							BUA_Kostenvoranschlag) 

 VALUES					(	@intBUA_ID,
							@strBUA_Titel,
							@intBUA_Wert,
							@bBUA_PersFZ,
							@bBUA_PersFZ_manuell,
							@bBUA_PersFZ_Storno,
							@bBUA_PersFZ_Zielgruppe,
							@bBUA_pro_PersFZ,
							@bBUA_Titelübernahme,
							@bBUA_FZ,
							@bBUA_JUR,
							@bBUA_Pers,
							@bBUA_Pers_Pflicht,
							@bBUA_EÜR,
							@bBUA_Spendenquittung,
							@bBUA_Kostenvoranschlag)


IF	@intBUA_ID IS NULL
	BEGIN
	SET @intBUA_ID = SCOPE_IDENTITY()
	END


IF	@bRückgabeID = 0
	BEGIN
	RETURN @intBUA_ID
	END

	ELSE

	BEGIN
	SELECT @intBUA_ID AS BUA_ID
	END



RETURN



GO
