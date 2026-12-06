USE [Munus]
GO
/****** Objekt:  StoredProcedure [dbo].[Prod_Insert_FZVER]    Skriptdatum: 14.11.2026 23:19:07 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO



CREATE PROCEDURE [dbo].[Prod_Insert_FZVER] 
           
		@intFZ_ID				int					= 0,
		@intVER_ID				int					= 0,
		@intBenutzer_ID			int					= 0,
		@bRückgabeID			bit					= 0
		

AS

SET NOCOUNT ON

DECLARE @intFZVER_ID	int


INSERT INTO FZVER	(	FZ_ID,
						VER_ID, 
						FZVER_Anlagedatum, 
						FZVER_angelegt_durch
					)

VALUES				(	@intFZ_ID, 
						@intVER_ID, 
						CONVERT(DATE, GETDATE()), 
						@intBenutzer_ID
					)


SET @intFZVER_ID = SCOPE_IDENTITY();


IF	@bRückgabeID = 0
	BEGIN
	RETURN @intFZVER_ID
	END

	ELSE

	BEGIN
	SELECT @intFZVER_ID as FZVER_ID
	END


RETURN @intFZVER_ID






GO
