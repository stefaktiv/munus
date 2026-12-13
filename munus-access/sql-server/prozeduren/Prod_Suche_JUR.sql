USE [Munus]
GO
/****** Objekt:  StoredProcedure [dbo].[Prod_Suche_JUR]    Skriptdatum: 14.11.2026 23:19:07 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO



CREATE PROCEDURE [dbo].[Prod_Suche_JUR] 
           
@strJUR_Art				nvarchar(50)	= NULL,
@strJUR_Ort				nvarchar(100)	= NULL,
@strJUR_Bezirk			nvarchar(50)	= NULL,
@intBenutzer_ID 		int				= NULL,
@intAufrufart			int				= 0



AS

DECLARE @intJUR_ID_neu			int

SET NOCOUNT ON



-- Prüfen, ob ein regulärer Treffer erzielt werden kann
IF	(	SELECT	COUNT(*)
   		FROM	Jugendringe
		WHERE			(JUR_Art = @strJUR_Art OR @strJUR_Art IS NULL)
				AND		(JUR_Ort LIKE [dbo].[Suchstring](@strJUR_Ort) OR @strJUR_Ort IS NULL)
				AND		(JUR_Bezirk = @strJUR_Bezirk OR @strJUR_Bezirk IS NULL)) > 0

	BEGIN

	SELECT	JUR_ID, JUR_Art, JUR_Ort, JUR_Bezirk, JUR_Homepage, 0 AS Alternativtreffer, 0 AS JUR_ID_neu
	FROM	Jugendringe
	WHERE			(JUR_Art = @strJUR_Art OR @strJUR_Art IS NULL)
			AND		(JUR_Ort LIKE [dbo].[Suchstring](@strJUR_Ort) OR @strJUR_Ort IS NULL)
			AND		(JUR_Bezirk = @strJUR_Bezirk OR @strJUR_Bezirk IS NULL)
	RETURN
	END




-- ** Es liegt kein regulärer Treffer vor - Alternativsuche starten **

-- 1. Variante - Suchbegriffe erweitern
IF (	SELECT		COUNT(*)
   		FROM		Jugendringe
		WHERE		(JUR_Art = @strJUR_Art OR @strJUR_Art IS NULL)
			AND		(JUR_Ort LIKE [dbo].Suchstring_Alternativ(@strJUR_Ort) OR @strJUR_Ort IS NULL)
			AND		(JUR_Bezirk = @strJUR_Bezirk OR @strJUR_Bezirk IS NULL)) > 0


-- ** Es liegt ein Alternativtreffer vor - entsprechendes Recordset laden und aussteigen **
   BEGIN
   SELECT		JUR_ID, JUR_Art, JUR_Ort, JUR_Bezirk, JUR_Homepage, -1 AS Alternativtreffer, 0 AS JUR_ID_neu
   FROM			Jugendringe
   WHERE			(JUR_Art = @strJUR_Art OR @strJUR_Art IS NULL)
			AND		(JUR_Ort LIKE [dbo].Suchstring_Alternativ(@strJUR_Ort) OR @strJUR_Ort IS NULL)
			AND		(JUR_Bezirk = @strJUR_Bezirk OR @strJUR_Bezirk IS NULL)
   RETURN
   END



-- 2. Variante - Wenn ein Ort vorhanden ist, nur nach diesen suchen
If	@strJUR_Ort IS NOT NULL

	BEGIN

	IF (	SELECT		COUNT(*)
   			FROM		Jugendringe
			WHERE		(JUR_Ort LIKE [dbo].[Suchstring](@strJUR_Ort) OR @strJUR_Ort IS NULL)) > 0

			
			-- ** Es liegt ein Alternativtreffer vor - entsprechendes Recordset laden und aussteigen **
			BEGIN
			SELECT		JUR_ID, JUR_Art, JUR_Ort, JUR_Bezirk, JUR_Homepage, -1 AS Alternativtreffer, 0 AS JUR_ID_neu
			FROM		Jugendringe
			WHERE		(JUR_Ort LIKE [dbo].[Suchstring](@strJUR_Ort) OR @strJUR_Ort IS NULL)

			RETURN
			END
	
	END




-- Prüfen, ob die Jugendring angelegt werden soll
If	@intAufrufart = 2

	BEGIN

	SET @strJUR_Ort = [dbo].[ohne_Sternchen](@strJUR_Ort)

	EXEC @intJUR_ID_neu = Prod_Insert_JUR @strJUR_Art, @strJUR_Ort, @strJUR_Bezirk, @intBenutzer_ID, 0

	-- Dann die Jugendring auswählen und aussteigen
	SELECT	JUR_ID, JUR_Art, JUR_Ort, JUR_Bezirk, JUR_Homepage, 0 AS Alternativtreffer, @intJUR_ID_neu AS JUR_ID_neu
	FROM	Jugendringe
	WHERE	JUR_ID = @intJUR_ID_neu
	RETURN

	END



--Falls gar nichts zugetroffen hat, allgemeinen Suchtreffer laden
SELECT	JUR_ID, JUR_Art, JUR_Ort, JUR_Bezirk, JUR_Homepage, 0 AS Alternativtreffer, @intJUR_ID_neu AS JUR_ID_neu
FROM	Jugendringe
WHERE	JUR_ID = 0



RETURN 





GO
