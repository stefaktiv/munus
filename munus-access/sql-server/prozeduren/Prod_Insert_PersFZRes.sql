USE [Munus]
GO
/****** Objekt:  StoredProcedure [dbo].[Prod_Insert_PersFZRes]    Skriptdatum: 14.11.2026 23:19:07 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO


CREATE PROCEDURE [dbo].[Prod_Insert_PersFZRes] 
           
		@intRes_ID					int					= NULL,
		@intPersFZ_ID				int					= NULL,
		@strPersFZRes_Hinweistext	nvarchar(255)		= NULL,
		@bPersFZRes_inaktuell		bit					= NULL,
		@dPersFZRes_inaktuell_seit	date				= NULL,
		@intBenutzer_ID			int		= NULL


AS


SET NOCOUNT ON



INSERT INTO		PersFZRes	(	Res_ID, PersFZ_ID, PersFZRes_Hinweistext, PersFZRes_inaktuell, PersFZRes_inaktuell_seit,
								PersFZRes_Anlagedatum, PersFZRes_angelegt_durch, PersFZRes_Letzte_Änderung, PersFZRes_geändert_durch)

				VALUES		(	@intRes_ID, @intPersFZ_ID, @strPersFZRes_Hinweistext, @bPersFZRes_inaktuell, @dPersFZRes_inaktuell_seit,
								CONVERT(DATE, GETDATE()), @intBenutzer_ID, CONVERT(DATE, GETDATE()), @intBenutzer_ID)


-- ID des neu erstellten Datensatzes zurückgeben
SELECT SCOPE_IDENTITY() AS PersFZRes_ID


RETURN





GO
