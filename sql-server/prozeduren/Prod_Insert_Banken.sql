USE [Munus]
GO
/****** Objekt:  StoredProcedure [dbo].[Prod_Insert_Banken]    Skriptdatum: 14.11.2026 23:19:07 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE PROCEDURE [dbo].[Prod_Insert_Banken]


	@strBank_Name						nvarchar(100)	= NULL,
	@strBank_Ort						nvarchar(50)	= NULL,
	@strBank_Ort_Zusatz					nvarchar(50)	= NULL,
	@strBank_PLZ						nvarchar(10)	= NULL,
	@strBank_BLZ						nvarchar(15)	= NULL,
	@strBank_BIC						nvarchar(20)	= NULL,
	@intBenutzer_ID					int	= NULL,
	@bRückgabeID						bit				= 1		



AS

SET NOCOUNT ON


DECLARE @intBank_ID int



INSERT INTO [Zentraldateien].[dbo].Banken 

					(	Bank_Name,
						Bank_Ort,
						Bank_Ort_Zusatz,
						Bank_PLZ,
						Bank_BLZ,
						Bank_BIC		)

VALUES (				@strBank_Name,
						@strBank_Ort,
						@strBank_Ort_Zusatz,
						@strBank_PLZ,
						@strBank_BLZ,
						@strBank_BIC	)


SET @intBank_ID = SCOPE_IDENTITY()



IF	@bRückgabeID = 0
	BEGIN
	RETURN @intBank_ID
	END

	ELSE

	BEGIN
	SELECT @intBank_ID AS Adr_ID
	END



RETURN @intBank_ID



GO
