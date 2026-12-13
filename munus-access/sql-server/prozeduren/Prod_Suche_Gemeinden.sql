USE [Munus]
GO
/****** Objekt:  StoredProcedure [dbo].[Prod_Suche_Gemeinden]    Skriptdatum: 14.11.2026 23:19:07 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO


CREATE PROCEDURE [dbo].[Prod_Suche_Gemeinden] 
           
		@intGmd_ID				int				= NULL,
		@strGmd_Name			nvarchar(50)	= NULL,
		@strGmd_Ort				nvarchar(50)	= NULL,
		@strGmd_Konfession		nvarchar(50)	= NULL,
		@strGmd_Erwachsenenverband	nvarchar(50)	= NULL,
		@strGmd_Bezirk			nvarchar(50)	= NULL,
		@bGmd_inkl_inaktuell	bit				= NULL,
		@intBenutzer_ID 		int	= NULL,
		@intAufrufart			int				= 0



AS

DECLARE @intGmd_ID_neu			int
DECLARE @bGmd_aktuell			bit	=	NULL
DECLARE @intTrefferanzahl		int


SET NOCOUNT ON

-- Zuerst umsetzen, ob auch inaktuelle Gemeinden gefunden werden sollen
IF	@bGmd_inkl_inaktuell = 1
	SET @bGmd_aktuell = 0




-- Prüfen, ob ein regulärer Treffer erzielt werden kann
IF (	SELECT	COUNT(*)
		FROM	dbo.Gemeinden
		WHERE			(Gmd_ID = @intGmd_ID OR @intGmd_ID IS NULL)
				AND		(Gmd_Name LIKE [dbo].[Suchstring](@strGmd_Name) OR @strGmd_Name IS NULL)
				AND		(Gmd_Ort LIKE [dbo].[Suchstring](@strGmd_Ort) OR @strGmd_Ort IS NULL)
				AND		(Gmd_Konfession = @strGmd_Konfession OR @strGmd_Konfession IS NULL)
				AND		(Gmd_Erwachsenenverband = @strGmd_Erwachsenenverband OR @strGmd_Erwachsenenverband IS NULL)
				AND		(Gmd_Bezirk = @strGmd_Bezirk OR @strGmd_Bezirk IS NULL)
				AND		(Gmd_aktuell = 1 OR Gmd_aktuell = @bGmd_aktuell)
				) > 0

	BEGIN

	SELECT	Gmd_ID, Gmd_Name, Gmd_Ort, Gmd_Erwachsenenverband, Gmd_Brüdergemeinde, Gmd_Konfession, Gmd_aktuell, 0 AS Alternativtreffer, 0 AS Gmd_ID_neu
	
	FROM	dbo.Gemeinden
	
	WHERE			(Gmd_ID = @intGmd_ID OR @intGmd_ID IS NULL)
			AND		(Gmd_Name LIKE [dbo].[Suchstring](@strGmd_Name) OR @strGmd_Name IS NULL)
			AND		(Gmd_Ort LIKE [dbo].[Suchstring](@strGmd_Ort) OR @strGmd_Ort IS NULL)
			AND		(Gmd_Konfession = @strGmd_Konfession OR @strGmd_Konfession IS NULL)
			AND		(Gmd_Erwachsenenverband = @strGmd_Erwachsenenverband OR @strGmd_Erwachsenenverband IS NULL)
			AND		(Gmd_Bezirk = @strGmd_Bezirk OR @strGmd_Bezirk IS NULL)
			AND		(Gmd_aktuell = 1 OR Gmd_aktuell = @bGmd_aktuell)
	
	RETURN
	END



				

-- ** Es liegt kein regulärer Treffer vor - Alternativsuche starten **

-- 1. Variante - Nur nach der ID suchen
IF	@intGmd_ID IS NOT NULL AND @intGmd_ID > 0
	BEGIN

	IF (	SELECT	COUNT(*)
			FROM	dbo.Gemeinden
			WHERE	Gmd_ID = @intGmd_ID) > 0

		BEGIN
		SELECT	Gmd_ID, Gmd_Name, Gmd_Ort, Gmd_Erwachsenenverband, Gmd_Brüdergemeinde, Gmd_Konfession, Gmd_aktuell, -1 AS Alternativtreffer, 0 AS Gmd_ID_neu
		FROM	dbo.Gemeinden
		WHERE	Gmd_ID = @intGmd_ID
		RETURN
		END
	END



-- 2. Variante - Suchbegriffe erweitern
IF	(	SELECT		COUNT(*)
   		FROM		dbo.Gemeinden
		WHERE		(Gmd_Name LIKE [dbo].Suchstring_Alternativ(@strGmd_Name) OR @strGmd_Name IS NULL)
				AND	(Gmd_Ort LIKE [dbo].Suchstring_Alternativ(@strGmd_Ort) OR @strGmd_Ort IS NULL)
				AND	(Gmd_Konfession = @strGmd_Konfession OR @strGmd_Konfession IS NULL)
				AND	(Gmd_Erwachsenenverband = @strGmd_Erwachsenenverband OR @strGmd_Erwachsenenverband IS NULL)
				AND	(Gmd_Bezirk = @strGmd_Bezirk OR @strGmd_Bezirk IS NULL)
				AND	(Gmd_aktuell = 1 OR Gmd_aktuell = @bGmd_aktuell)
				) > 0


	-- ** Es liegt ein Alternativtreffer vor - entsprechendes Recordset laden und aussteigen **
	BEGIN
	SELECT		Gmd_ID, Gmd_Name, Gmd_Ort, Gmd_Erwachsenenverband, Gmd_Brüdergemeinde, Gmd_Konfession, Gmd_aktuell, -1 AS Alternativtreffer, 0 AS Gmd_ID_neu
	FROM		dbo.Gemeinden
	WHERE			(Gmd_Name LIKE [dbo].Suchstring_Alternativ(@strGmd_Name) OR @strGmd_Name IS NULL)
				AND	(Gmd_Ort LIKE [dbo].Suchstring_Alternativ(@strGmd_Ort) OR @strGmd_Ort IS NULL)
				AND	(Gmd_Konfession = @strGmd_Konfession OR @strGmd_Konfession IS NULL)
				AND	(Gmd_Erwachsenenverband = @strGmd_Erwachsenenverband OR @strGmd_Erwachsenenverband IS NULL)
				AND	(Gmd_Bezirk = @strGmd_Bezirk OR @strGmd_Bezirk IS NULL)
				AND	(Gmd_aktuell = 1 OR Gmd_aktuell = @bGmd_aktuell)
	RETURN
	END



-- 3. Variante - Konfession, Erwachsenenverband und Bezirk weglassen
IF	(	SELECT		COUNT(*)
   		FROM		dbo.Gemeinden
		WHERE		(Gmd_Name LIKE [dbo].[Suchstring](@strGmd_Name) OR @strGmd_Name IS NULL)
				AND	(Gmd_Ort LIKE [dbo].[Suchstring](@strGmd_Ort) OR @strGmd_Ort IS NULL)
				AND	(Gmd_aktuell = 1 OR Gmd_aktuell = @bGmd_aktuell)
				) > 0



-- ** Es liegt ein Alternativtreffer vor - entsprechendes Recordset laden und aussteigen **
   BEGIN
   SELECT	Gmd_ID, Gmd_Name, Gmd_Ort, Gmd_Erwachsenenverband, Gmd_Brüdergemeinde, Gmd_Konfession, Gmd_aktuell, -1 AS Alternativtreffer, 0 AS Gmd_ID_neu
   FROM		dbo.Gemeinden
   WHERE		(Gmd_Name LIKE [dbo].[Suchstring](@strGmd_Name) OR @strGmd_Name IS NULL)
			AND	(Gmd_Ort LIKE [dbo].[Suchstring](@strGmd_Ort) OR @strGmd_Ort IS NULL)
			AND	(Gmd_aktuell = 1 OR Gmd_aktuell = @bGmd_aktuell)
   RETURN
   END



-- 4. Variante - Ort weglassen
IF	(	SELECT		COUNT(*)
   		FROM		dbo.Gemeinden
		WHERE		(Gmd_Name LIKE [dbo].[Suchstring](@strGmd_Name) OR @strGmd_Name IS NULL)
				AND	(Gmd_Konfession = @strGmd_Konfession OR @strGmd_Konfession IS NULL)
				AND	(Gmd_Erwachsenenverband = @strGmd_Erwachsenenverband OR @strGmd_Erwachsenenverband IS NULL)
				AND	(Gmd_Bezirk = @strGmd_Bezirk OR @strGmd_Bezirk IS NULL)
				AND	(Gmd_aktuell = 1 OR Gmd_aktuell = @bGmd_aktuell)
				) > 0 AND @strGmd_Name IS NOT NULL


	-- ** Es liegt ein Alternativtreffer vor - entsprechendes Recordset laden und aussteigen **
	BEGIN
	SELECT	Gmd_ID, Gmd_Name, Gmd_Ort, Gmd_Erwachsenenverband, Gmd_Brüdergemeinde, Gmd_Konfession, Gmd_aktuell, -1 AS Alternativtreffer, 0 AS Gmd_ID_neu
	FROM	dbo.Gemeinden
	WHERE			(Gmd_Name LIKE [dbo].[Suchstring](@strGmd_Name) OR @strGmd_Name IS NULL)
			AND	(Gmd_Konfession = @strGmd_Konfession OR @strGmd_Konfession IS NULL)
			AND	(Gmd_Erwachsenenverband = @strGmd_Erwachsenenverband OR @strGmd_Erwachsenenverband IS NULL)
			AND	(Gmd_Bezirk = @strGmd_Bezirk OR @strGmd_Bezirk IS NULL)
			AND	(Gmd_aktuell = 1 OR Gmd_aktuell = @bGmd_aktuell)
   RETURN
   END



-- 5. Variante - Name weglassen
IF	(	SELECT		COUNT(*)
   		FROM		dbo.Gemeinden
		WHERE		(Gmd_Ort LIKE [dbo].[Suchstring](@strGmd_Ort) OR @strGmd_Ort IS NULL)
				AND	(Gmd_Konfession = @strGmd_Konfession OR @strGmd_Konfession IS NULL)
				AND	(Gmd_Erwachsenenverband = @strGmd_Erwachsenenverband OR @strGmd_Erwachsenenverband IS NULL)
				AND	(Gmd_Bezirk = @strGmd_Bezirk OR @strGmd_Bezirk IS NULL)
				AND	(Gmd_aktuell = 1 OR Gmd_aktuell = @bGmd_aktuell)
				) > 0 AND @strGmd_Ort IS NOT NULL


	-- ** Es liegt ein Alternativtreffer vor - entsprechendes Recordset laden und aussteigen **
	BEGIN
	SELECT		Gmd_ID, Gmd_Name, Gmd_Ort, Gmd_Erwachsenenverband, Gmd_Brüdergemeinde, Gmd_Konfession, Gmd_aktuell, -1 AS Alternativtreffer, 0 AS Gmd_ID_neu
	FROM		dbo.Gemeinden
	WHERE		(Gmd_Ort LIKE [dbo].[Suchstring](@strGmd_Ort) OR @strGmd_Ort IS NULL)
			AND	(Gmd_Konfession = @strGmd_Konfession OR @strGmd_Konfession IS NULL)
			AND	(Gmd_Erwachsenenverband = @strGmd_Erwachsenenverband OR @strGmd_Erwachsenenverband IS NULL)
			AND	(Gmd_Bezirk = @strGmd_Bezirk OR @strGmd_Bezirk IS NULL)
			AND	(Gmd_aktuell = 1 OR Gmd_aktuell = @bGmd_aktuell)
   RETURN
   END


-- Prüfen, ob die Gemeinde angelegt werden soll
If @intAufrufart = 2

   BEGIN

   SET @strGmd_Name = dbo.ohne_Sternchen(@strGmd_Name)
   SET @strGmd_Ort = dbo.ohne_Sternchen(@strGmd_Ort)

   EXEC @intGmd_ID_neu = Prod_Insert_Gemeinde @strGmd_Name, @strGmd_Ort, @strGmd_Konfession, 
                                              @strGmd_Erwachsenenverband, @strGmd_Bezirk, 0, 0, NULL, NULL, -1, 
											  @intBenutzer_ID, 0

   -- Dann die Gemeinde auswählen und aussteigen
	SELECT	Gmd_ID, Gmd_Name, Gmd_Ort, Gmd_Erwachsenenverband, Gmd_Brüdergemeinde, Gmd_Konfession, Gmd_aktuell, 0 AS Alternativtreffer, @intGmd_ID_neu AS Gmd_ID_neu
	FROM	dbo.Gemeinden
	WHERE	Gmd_ID = @intGmd_ID_neu
	RETURN
	END



--Falls gar nichts zugetroffen hat, allgemeinen Suchtreffer laden
SELECT	Gmd_ID, Gmd_Name, Gmd_Ort, Gmd_Erwachsenenverband, Gmd_Brüdergemeinde, Gmd_Konfession, Gmd_aktuell, 0 AS Alternativtreffer, 0 AS Gmd_ID_neu
FROM	dbo.Gemeinden
WHERE	Gmd_ID=0


RETURN 





GO
