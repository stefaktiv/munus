USE [Munus]
GO
/****** Objekt:  StoredProcedure [dbo].[Prod_Suche_Freizeiten]    Skriptdatum: 14.11.2026 23:19:07 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO


CREATE PROCEDURE [dbo].[Prod_Suche_Freizeiten] 
           
		@intFZ_ID				int					= NULL,
		@strFZ_Titel			nvarchar(255)		= NULL,
		@intFZ_Art				int					= NULL,
		@strFZ_Ort				nvarchar(50)		= NULL,
		@strFZ_Land				nvarchar(50)		= NULL,
		@dFZ_Beginn_von			date				= NULL,
		@dFZ_Beginn_bis			date				= Null,
		@bFZ_online				bit					= NULL,
		@intBenutzer_ID 		int		= NULL,
		@intAufrufart			int					= NULL



AS

DECLARE @intFZ_ID_neu			int
DECLARE @intTrefferanzahl		int


SET NOCOUNT ON



-- Prüfen, ob ein regulärer Treffer erzielt werden kann
SET @intTrefferanzahl =		(	SELECT	COUNT(*)
   								FROM	Freizeiten
								WHERE			(FZ_ID = @intFZ_ID OR @intFZ_ID IS NULL)
										AND		(FZ_Titel LIKE [dbo].[Suchstring](@strFZ_Titel) OR @strFZ_Titel IS NULL)
										AND		(FZ_Art LIKE [dbo].[Suchstring](@intFZ_Art) OR @intFZ_Art IS NULL)
										AND		(FZ_Ort LIKE [dbo].[Suchstring](@strFZ_Ort) OR @strFZ_Ort IS NULL)
										AND		(FZ_Land LIKE [dbo].[Suchstring](@strFZ_Land) OR @strFZ_Land IS NULL)
										AND		(FZ_Beginn >= @dFZ_Beginn_von OR @dFZ_Beginn_von IS NULL)
										AND		(FZ_Beginn <= @dFZ_Beginn_bis OR @dFZ_Beginn_bis IS NULL)
										AND		(FZ_online = @bFZ_online OR @bFZ_online IS NULL))
										


-- ** Es liegt genau ein regulärer Treffer vor - entsprechendes Recordset laden und aussteigen **
IF	@intTrefferanzahl = 1
	
	BEGIN

	SELECT		FZ_ID, FZ_Titel, FZ_Ort, FZ_Land, FZ_Beginn, 1 AS Ergebnis, 1 AS Treffer
	FROM		Freizeiten
	WHERE		(FZ_ID = @intFZ_ID OR @intFZ_ID IS NULL)
			AND	(FZ_Titel LIKE [dbo].[Suchstring](@strFZ_Titel) OR @strFZ_Titel IS NULL)
			AND	(FZ_Art LIKE [dbo].[Suchstring](@intFZ_Art) OR @intFZ_Art IS NULL)
			AND	(FZ_Ort LIKE [dbo].[Suchstring](@strFZ_Ort) OR @strFZ_Ort IS NULL)
			AND	(FZ_Land LIKE [dbo].[Suchstring](@strFZ_Land) OR @strFZ_Land IS NULL)
			AND	(FZ_Beginn >= @dFZ_Beginn_von OR @dFZ_Beginn_von IS NULL)
			AND	(FZ_Beginn <= @dFZ_Beginn_bis OR @dFZ_Beginn_bis IS NULL)
			AND	(FZ_online = @bFZ_online OR @bFZ_online IS NULL)   

   RETURN
   END


				

-- ** Es liegen mehrere reguläre Treffer vor - entsprechendes Recordset laden und aussteigen **
IF @intTrefferanzahl > 1

   BEGIN
   SELECT		FZ_ID, FZ_Titel, FZ_Ort, FZ_Land, FZ_Beginn, 2 AS Ergebnis, @intTrefferanzahl AS Treffer
   FROM			Freizeiten
   WHERE				(FZ_ID = @intFZ_ID OR @intFZ_ID IS NULL)
				AND		(FZ_Titel LIKE [dbo].[Suchstring](@strFZ_Titel) OR @strFZ_Titel IS NULL)
				AND		(FZ_Art LIKE [dbo].[Suchstring](@intFZ_Art) OR @intFZ_Art IS NULL)
				AND		(FZ_Ort LIKE [dbo].[Suchstring](@strFZ_Ort) OR @strFZ_Ort IS NULL)
				AND		(FZ_Land LIKE [dbo].[Suchstring](@strFZ_Land) OR @strFZ_Land IS NULL)
				AND		(FZ_Beginn >= @dFZ_Beginn_von OR @dFZ_Beginn_von IS NULL)
				AND		(FZ_Beginn <= @dFZ_Beginn_bis OR @dFZ_Beginn_bis IS NULL)
				AND		(FZ_online = @bFZ_online OR @bFZ_online IS NULL)
   RETURN
   END



-- Falls nur nach der ID der Freizeit gesucht wurde, sofort einen leeren Recordset laden und aussteigen
IF @intFZ_ID IS NOT NULL AND @strFZ_Titel IS NULL AND @intFZ_Art IS NULL AND @strFZ_Ort IS NULL AND @strFZ_Land IS NULL AND @dFZ_Beginn_von IS NULL AND @bFZ_online IS NULL
   BEGIN
   SELECT	0 AS Ergebnis
   RETURN
   END




-- ** Es liegt kein regulärer Treffer vor - Alternativsuche starten **
 

-- 1. Variante - Suchbegriffe erweitern
IF (	SELECT	COUNT(*)
		FROM	Freizeiten
		WHERE			(FZ_Titel LIKE [dbo].Suchstring_Alternativ(@strFZ_Titel) OR @strFZ_Titel IS NULL)
				AND		(FZ_Ort LIKE [dbo].Suchstring_Alternativ(@strFZ_Ort) OR @strFZ_Ort IS NULL)
				AND		(FZ_Land LIKE [dbo].Suchstring_Alternativ(@strFZ_Land) OR @strFZ_Land IS NULL)
				AND		(FZ_Beginn >= @dFZ_Beginn_von OR @dFZ_Beginn_von IS NULL)
				AND		(FZ_Beginn <= @dFZ_Beginn_bis OR @dFZ_Beginn_bis IS NULL)) > 0


-- ** Es liegt ein Alternativtreffer vor - entsprechendes Recordset laden und aussteigen **
   BEGIN
   SELECT		FZ_ID, FZ_Titel, FZ_Ort, FZ_Land, FZ_Beginn, 3 AS Ergebnis, @intTrefferanzahl as Treffer
   FROM			Freizeiten
   WHERE				(FZ_Titel LIKE [dbo].Suchstring_Alternativ(@strFZ_Titel) OR @strFZ_Titel IS NULL)
				AND		(FZ_Ort LIKE [dbo].Suchstring_Alternativ(@strFZ_Ort) OR @strFZ_Ort IS NULL)
				AND		(FZ_Land LIKE [dbo].Suchstring_Alternativ(@strFZ_Land) OR @strFZ_Land IS NULL)
				AND		(FZ_Beginn >= @dFZ_Beginn_von OR @dFZ_Beginn_von IS NULL)
				AND		(FZ_Beginn <= @dFZ_Beginn_bis OR @dFZ_Beginn_bis IS NULL)
   RETURN
   END


-- 2. Variante - Datum weglassen
IF @dFZ_Beginn_von IS NOT NULL

   BEGIN
   IF	(	SELECT	COUNT(*)
			FROM	Freizeiten
			WHERE			(FZ_Titel LIKE [dbo].Suchstring_Alternativ(@strFZ_Titel) OR @strFZ_Titel IS NULL)
					AND		(FZ_Ort LIKE [dbo].Suchstring_Alternativ(@strFZ_Ort) OR @strFZ_Ort IS NULL)
					AND		(FZ_Land LIKE [dbo].Suchstring_Alternativ(@strFZ_Land) OR @strFZ_Land IS NULL)) > 0

	    BEGIN

        SELECT		FZ_ID, FZ_Titel, FZ_Ort, FZ_Land, FZ_Beginn, 3 AS Ergebnis, @intTrefferanzahl as Treffer
        FROM		Freizeiten
		WHERE				(FZ_Titel LIKE [dbo].Suchstring_Alternativ(@strFZ_Titel) OR @strFZ_Titel IS NULL)
					AND		(FZ_Ort LIKE [dbo].Suchstring_Alternativ(@strFZ_Ort) OR @strFZ_Ort IS NULL)
					AND		(FZ_Land LIKE [dbo].Suchstring_Alternativ(@strFZ_Land) OR @strFZ_Land IS NULL)
		RETURN
		END

   END


-- 3. Variante - Land weglassen
IF @strFZ_Land IS NOT NULL

   BEGIN
   IF	(	SELECT	COUNT(*)
			FROM	Freizeiten
			WHERE			(FZ_Titel LIKE [dbo].Suchstring_Alternativ(@strFZ_Titel) OR @strFZ_Titel IS NULL)
					AND		(FZ_Ort LIKE [dbo].Suchstring_Alternativ(@strFZ_Ort) OR @strFZ_Ort IS NULL)
					AND		(FZ_Beginn >= @dFZ_Beginn_von OR @dFZ_Beginn_von IS NULL)
					AND		(FZ_Beginn <= @dFZ_Beginn_bis OR @dFZ_Beginn_bis IS NULL)) > 0

	    BEGIN

        SELECT		FZ_ID, FZ_Titel, FZ_Ort, FZ_Land, FZ_Beginn, 3 AS Ergebnis, @intTrefferanzahl AS Treffer
        FROM		Freizeiten
		WHERE		(FZ_Titel LIKE [dbo].Suchstring_Alternativ(@strFZ_Titel) OR @strFZ_Titel IS NULL)
				AND	(FZ_Ort LIKE [dbo].Suchstring_Alternativ(@strFZ_Ort) OR @strFZ_Ort IS NULL)
				AND	(FZ_Beginn > @dFZ_Beginn_von OR @dFZ_Beginn_von IS NULL)
				AND	(FZ_Beginn < @dFZ_Beginn_bis OR @dFZ_Beginn_bis IS NULL)
		RETURN
		END
	END






-- Prüfen, ob die Freizeit angelegt werden soll
If @intAufrufart = 2

   BEGIN

   IF	@intFZ_Art IS NULL
		SET @intFZ_Art = 0


   EXEC @intFZ_ID_neu = Prod_Insert_Freizeit 1, @intFZ_ID_neu, @intFZ_Art, @strFZ_Ort, @strFZ_Land,
											 @dFZ_Beginn_von, @strFZ_Titel, 0, @intBenutzer_ID


   -- Dann die Freizeit auswählen und aussteigen
   SELECT	4 AS Ergebnis, 1 as Treffer, @intFZ_ID_neu AS ID_Einzeltreffer
   RETURN

   END




--Falls gar nichts zugetroffen hat, allgemeinen Suchtreffer laden
SELECT	0 AS Ergebnis, 0 as Treffer



RETURN 





GO
