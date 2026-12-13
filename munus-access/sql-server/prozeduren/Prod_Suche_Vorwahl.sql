USE [Munus]
GO
/****** Objekt:  StoredProcedure [dbo].[Prod_Suche_Vorwahl]    Skriptdatum: 14.11.2026 23:19:07 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

CREATE PROCEDURE [dbo].[Prod_Suche_Vorwahl]
           
		@strVorwahl			nvarchar(10)	= NULL

AS


IF	@strVorwahl IS NULL
	BEGIN
	SELECT 0 AS PLZ_ID
	RETURN
	END


IF	(	SELECT	COUNT(PLZ_ID)
		FROM	[Zentraldateien].[dbo].[PLZVorwahl]
		WHERE	PLZ_Tel_Vorwahl=@strVorwahl) > 0

	
	-- Es gibt Treffer mit dem Suchbegriff der Vorwahl
	BEGIN
	
	IF	(	SELECT	COUNT(PLZ_ID)
		FROM	[Zentraldateien].[dbo].[PLZVorwahl]
		WHERE	PLZ_Tel_Vorwahl=@strVorwahl) = 1

		
		-- Es gibt genau einen Treffer - ID übergeben
		BEGIN
		SELECT	PLZ_ID
		FROM	[Zentraldateien].[dbo].[PLZVorwahl]
		WHERE	PLZ_Tel_Vorwahl=@strVorwahl
		RETURN
		END

		ELSE
		
		-- Es gibt mehrere Treffer
		BEGIN
		SELECT -1 AS PLZ_ID
		RETURN
		END

	END

	ELSE

	-- Es gibt keinen Treffer
	BEGIN
	SELECT 0 AS PLZ_ID
	RETURN
	END




RETURN 




GO
