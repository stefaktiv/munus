USE [Munus]
GO
/****** Objekt:  StoredProcedure [dbo].[Prod_Aufruf_Logfile]    Skriptdatum: 14.11.2026 23:19:07 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO




CREATE PROCEDURE [dbo].[Prod_Aufruf_Logfile] 
           
		@intLog_ID						int					= NULL,
		@intPers_ID						int					= NULL,
		@intFZ_ID						int					= NULL,
		@intPersFZ_ID					int					= NULL,
		@intBU_ID						int					= NULL,
		@intFÜZ_ID						int					= NULL,
		@intVER_ID						int					= NULL,
		@intBenutzer_ID					int					= NULL,
		@intLog_Art						int					= NULL,
		@strLog_Art_Klartext			nvarchar(100)		= NULL,
		@bLog_Wert_1					bit					= NULL,
		@intLog_Wert_2					int					= NULL,
		@intLog_Wert_3					int					= NULL,
		@strLog_Logtext					nvarchar(255)		= NULL,
		@dLog_Datum_von					date				= NULL,
		@dLog_Datum_bis					date				= NULL,
		@dLog_Zeit_von					time(7)				= NULL,
		@dLog_Zeit_bis					time(7)				= NULL,
		@intAufrufart					int					= 1



AS  



-- Aufruf eines Logwertes anhand der ID
IF	@intAufrufart = 1

	BEGIN

	SELECT			Log_ID
					Pers_ID, 
					FZ_ID,
					PersFZ_ID,
					BU_ID,
					FÜZ_ID,
					VER_ID,
					Benutzer_ID,
					Log_Art, 
					Log_Art_Klartext, 
					Log_Wert_1,
					Log_Wert_2,
					Log_Wert_3,
					Log_Logtext, 
					Log_Datum, 
					Log_Zeit, 
					dbo.Benutzer_Name(Log_Benutzer) AS Log_Benutzer

	FROM	dbo.Logfile

	WHERE	Log_ID = @intLog_ID
	
	RETURN
	
	END



-- Aufruf mehrerer Logwerte anhand von Parametern
IF	@intAufrufart = 2

	BEGIN

	SELECT			Log_ID,
					Pers_ID, 
					FZ_ID,
					PersFZ_ID,
					BU_ID,
					FÜZ_ID,
					VER_ID,
					Benutzer_ID,
					Log_Art, 
					Log_Art_Klartext, 
					Log_Wert_1,
					Log_Wert_2,
					Log_Wert_3,
					Log_Logtext, 
					Log_Datum, 
					Log_Zeit, 
					dbo.Benutzer_Name(Log_Benutzer) AS Log_Benutzer

	FROM	dbo.Logfile

	WHERE		(	Pers_ID			= @intPers_ID		OR @intPers_ID		IS NULL)
			AND	(	FZ_ID			= @intFZ_ID			OR @intFZ_ID		IS NULL)
			AND	(	PersFZ_ID		= @intPersFZ_ID		OR @intPersFZ_ID	IS NULL)
			AND	(	BU_ID			= @intBU_ID			OR @intBU_ID		IS NULL)
			AND	(	FÜZ_ID			= @intFÜZ_ID		OR @intFÜZ_ID		IS NULL)
			AND	(	VER_ID			= @intVER_ID		OR @intVER_ID		IS NULL)
			AND	(	Benutzer_ID		= @intBenutzer_ID	OR @intBenutzer_ID	IS NULL)
			AND	(	Log_Art			= @intLog_Art		OR @intLog_Art		IS NULL)
			AND	(	Log_Wert_1		= @bLog_Wert_1		OR @bLog_Wert_1		IS NULL)
			AND	(	Log_Wert_2		= @intLog_Wert_2	OR @intLog_Wert_2	IS NULL)
			AND	(	Log_Wert_3		= @intLog_Wert_3	OR @intLog_Wert_3	IS NULL)
			AND	(	Log_Logtext		= @strLog_Logtext	OR @strLog_Logtext	IS NULL)
			AND	(	Log_Datum		> @dLog_Datum_von	OR @dLog_Datum_von	IS NULL)
			AND	(	Log_Datum		< @dLog_Datum_bis	OR @dLog_Datum_bis	IS NULL)
			AND	(	Log_Zeit		> @dLog_Zeit_von	OR @dLog_Zeit_von	IS NULL)
			AND	(	Log_Zeit		< @dLog_Zeit_bis	OR @dLog_Zeit_bis	IS NULL)

	RETURN
	END






GO
