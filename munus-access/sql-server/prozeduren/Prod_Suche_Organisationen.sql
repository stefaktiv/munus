USE [Munus]
GO
/****** Objekt:  StoredProcedure [dbo].[Prod_Suche_Organisationen]    Skriptdatum: 14.11.2026 23:19:07 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO



CREATE PROCEDURE [dbo].[Prod_Suche_Organisationen] 
           
		@intOrg_ID				int				= NULL,
		@strOrg_Name			nvarchar(100)	= NULL,
		@intOrg_Art				int				= NULL,
		@intOrg_Rechtsform		int				= NULL,
		@intBenutzer_ID 		int	= NULL,
		@intAufrufart			int				= 0


AS


DECLARE @intAnzahl				int
DECLARE @intOrg_ID_neu			int
DECLARE @intTrefferanzahl		int





-- Prüfen, ob ein regulärer Treffer erzielt werden kann
SET	@intAnzahl	=	(	SELECT		COUNT(*)
						FROM		dbo.Organisationen
						WHERE		(Org_ID = @intOrg_ID OR @intOrg_ID IS NULL)
								AND	(Org_Name LIKE [dbo].[Suchstring](@strOrg_Name) OR @strOrg_Name IS NULL)
								AND	(Org_Art = @intOrg_Art OR @intOrg_Art IS NULL)
								AND	(Org_Rechtsform = @intOrg_Rechtsform OR @intOrg_Rechtsform IS NULL)
					)	



IF	@intAnzahl > 0

	BEGIN

	SELECT	Org_ID, Org_Name, KA.Kat_Klartext AS Org_Art, KR.Kat_Klartext AS Org_Rechtsform, Org_aktuell, 0 AS Alternativtreffer, 0 AS Org_ID_neu
	
	FROM	dbo.Organisationen	O

			LEFT OUTER JOIN
			dbo.Katalogwerte	KA	ON	KA.Kat_Schlüssel = 15
									AND	Org_Art = KA.Kat_Wert

			LEFT OUTER JOIN
			dbo.Katalogwerte	KR	ON	KR.Kat_Schlüssel = 16
									AND	Org_Rechtsform = KR.Kat_Wert
	
	WHERE				(Org_ID = @intOrg_ID OR @intOrg_ID IS NULL)
				AND		(Org_Name LIKE [dbo].[Suchstring](@strOrg_Name) OR @strOrg_Name IS NULL)
				AND		(Org_Art = @intOrg_Art OR @intOrg_Art IS NULL)
				AND		(Org_Rechtsform = @intOrg_Rechtsform OR @intOrg_Rechtsform IS NULL)
	
	RETURN
	END




-- ** Es liegt kein regulärer Treffer vor - Alternativsuche starten **

-- 1. Variante - Nur nach der ID suchen
IF	@intOrg_ID IS NOT NULL AND @intOrg_ID > 0
	BEGIN

	SET	@intAnzahl	=	(	SELECT		COUNT(*)
							FROM		dbo.Organisationen
							WHERE		Org_ID = @intOrg_ID
						)

	IF	@intAnzahl > 0

		BEGIN

		SELECT	Org_ID, Org_Name, Org_Art, Org_Rechtsform, Org_aktuell, 0 AS Alternativtreffer, 0 AS Org_ID_neu
		FROM	dbo.Organisationen
		WHERE	Org_ID = @intOrg_ID

		RETURN
		END

	END



-- 2. Variante - Nur nach dem Namen der Organisation suchen
IF	@strOrg_Name IS NOT NULL
	BEGIN
	
	SET	@intAnzahl	=	(	SELECT		COUNT(*)
							FROM		dbo.Organisationen
							WHERE		(Org_Name LIKE [dbo].[Suchstring](@strOrg_Name) OR @strOrg_Name IS NULL)
						)

	IF	@intAnzahl > 0
		BEGIN
		SELECT		Org_ID, Org_Name, Org_Art, Org_Rechtsform, Org_aktuell, 1 AS Alternativtreffer, 0 AS Org_ID_neu
		FROM		dbo.Organisationen
		WHERE		(Org_Name LIKE [dbo].[Suchstring](@strOrg_Name) OR @strOrg_Name IS NULL)
		RETURN
		END

	END


-- Prüfen, ob die Organisation angelegt werden soll
If @intAufrufart = 2

   BEGIN

   SET @strOrg_Name = dbo.ohne_Sternchen(@strOrg_Name)

   EXEC @intOrg_ID_neu = Prod_Insert_Organisation	@strOrg_Name, @intOrg_Art, @intOrg_Rechtsform, NULL, 
													NULL, -1, 0, @intBenutzer_ID


   -- Dann die Organisation auswählen und aussteigen
	SELECT	Org_Name, Org_Art, Org_Rechtsform, Org_aktuell, 0 AS Alternativtreffer, @intOrg_ID_neu AS Org_ID_neu
	FROM	Organisationen
	WHERE	Org_ID = @intOrg_ID_neu
	RETURN
	
	END



--Falls gar nichts zugetroffen hat, allgemeinen Suchtreffer laden
SELECT	Org_Name, Org_Art, Org_Rechtsform, Org_aktuell, 0 AS Alternativtreffer, 0 AS Org_ID_neu
FROM	Organisationen
WHERE	Org_ID = @intOrg_ID_neu
RETURN

GO
