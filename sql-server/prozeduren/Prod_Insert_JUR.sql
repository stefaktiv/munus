USE [Munus]
GO
/****** Objekt:  StoredProcedure [dbo].[Prod_Insert_JUR]    Skriptdatum: 14.11.2026 23:19:07 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO


CREATE PROCEDURE [dbo].[Prod_Insert_JUR] 
           
@strJUR_Art				nvarchar(50)		= NULL,
@strJUR_Ort				nvarchar(100)		= NULL,
@strJUR_Bezirk			nvarchar(50)		= NULL,
@intBenutzer_ID			int					= 0,
@bRückgabeID			bit					= 1	


AS


SET NOCOUNT ON

DECLARE @intJUR_ID				int







INSERT INTO Jugendringe (	JUR_Art, 
					JUR_Ort, 
					JUR_Bezirk,
					JUR_Anlagedatum, 
					JUR_angelegt_durch, 
					JUR_Letzte_Änderung, 
					JUR_geändert_durch
				)

VALUES			(	@strJUR_Art, 
					@strJUR_Ort,
					@strJUR_Bezirk, 
					CONVERT(DATE, GETDATE()), 
					@intBenutzer_ID, 
					CONVERT(DATE, GETDATE()), 
					@intBenutzer_ID
				)




SET  @intJUR_ID = SCOPE_IDENTITY();        


-- ID als Rückgabewert zurückgeben
IF	@bRückgabeID = 0
	BEGIN
	RETURN @intJUR_ID
	END

	ELSE

	BEGIN
	SELECT @intJUR_ID AS JUR_ID
	END



RETURN @intJUR_ID





GO
