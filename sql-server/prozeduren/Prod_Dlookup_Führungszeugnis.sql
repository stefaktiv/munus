USE [Munus]
GO
/****** Objekt:  StoredProcedure [dbo].[Prod_Dlookup_Führungszeugnis]    Skriptdatum: 14.11.2026 23:19:07 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO


CREATE PROCEDURE [dbo].[Prod_Dlookup_Führungszeugnis] 

	@intID			int,
	@intAufrufart	int	= 1

AS


DECLARE @bFZ_Führungszeugnis_erforderlich	bit



IF	@intAufrufart = 1

	BEGIN

	IF (	SELECT		COUNT(*)
			FROM		Führungszeugnisse
			WHERE		Pers_ID = @intID 
					AND DATEDIFF(dd, FÜZ_Ausstellungsdatum, GETDATE()) < 1825
					AND FÜZ_72a_Abs1_SGB_8 = 0) > 0

		BEGIN
		SELECT 0 AS FÜZ_erforderlich
		END

		ELSE

		BEGIN
		SELECT 1 AS FÜZ_erforderlich
		END
	
	RETURN
	END 



IF	@intAufrufart = 2

	BEGIN

	SELECT @bFZ_Führungszeugnis_erforderlich = (	SELECT FZ_Führungszeugnis_erforderlich FROM Freizeiten WHERE FZ_ID = @intID)


	IF	@bFZ_Führungszeugnis_erforderlich IS NULL
		BEGIN
		SELECT 1 AS Treffer
		END
		ELSE
		BEGIN
		SELECT 0 AS Treffer
		END

	RETURN

	END



RETURN






GO
