USE [Munus]
GO
/****** Objekt:  StoredProcedure [dbo].[Prod_Insert_Qualifikation]    Skriptdatum: 14.11.2026 23:19:07 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

CREATE PROCEDURE [dbo].[Prod_Insert_Qualifikation] 
           
		@intZQF_ID						int					= 0,
		@intPers_ID						int					= 0,
		@intPersFZ_ID					int					= 0,
		@intVER_ID						int					= 0,
		@intQF_Status					int					= 0,
		@intQF_Art						int					= 0,
		@bQF_beschränkte_Gültigkeit		bit					= 0,
		@dQF_gültig_von					date				= NULL,
		@dQF_gültig_bis					date				= NULL,
		@intQF_Stufe					int					= 0,
		@strQF_Hinweistext				nvarchar(255)		= NULL,
		@intBenutzer_ID					int					= 0,
		@bRückgabeID					bit					= 1	

	

AS


SET NOCOUNT ON


DECLARE @intQF_ID						int	



-- Fehler abfangen
IF	@intPers_ID = 0
	RETURN
IF	@intQF_Status = 0
	RETURN




-- Die Qualifikation anlegen
INSERT INTO dbo.Qualifikationen	(	ZQF_ID,
									Pers_ID,
									PersFZ_ID,
									VER_ID,
									QF_Status,
									QF_Art,
									QF_beschränkte_Gültigkeit,
									QF_gültig_von,
									QF_gültig_bis,
									QF_Stufe,
									QF_Hinweistext,
									QF_Anlagedatum,
									QF_angelegt_durch,
									QF_Letzte_Änderung,
									QF_geändert_durch
								)

VALUES							(	@intZQF_ID,
									@intPers_ID,
									@intPersFZ_ID,
									@intVER_ID,
									@intQF_Status,
									@intQF_Art,
									@bQF_beschränkte_Gültigkeit,
									@dQF_gültig_von,
									@dQF_gültig_bis,
									@intQF_Stufe,
									@strQF_Hinweistext,
									CONVERT(DATE, GETDATE()), 
									@intBenutzer_ID, 
									CONVERT(DATE, GETDATE()), 
									@intBenutzer_ID
								)


-- Die ID der erstellten Qualifikation übernehmen
SET  @intQF_ID = SCOPE_IDENTITY();        


-- Abschließend noch die ID zurückgeben
IF	@bRückgabeID = 1
	BEGIN
	SELECT @intQF_ID AS QF_ID
	RETURN
	END
	
	ELSE	
	
	BEGIN
	RETURN @intQF_ID
	END



RETURN @intQF_ID







GO
