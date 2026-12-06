USE [Munus]
GO
/****** Objekt:  StoredProcedure [dbo].[Prod_Suche_Personen]    Skriptdatum: 14.11.2026 23:19:07 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO


CREATE PROCEDURE [dbo].[Prod_Suche_Personen] 
           
		@intPers_ID			int				= NULL,
		@strPers_Vorname	nvarchar(50)	= NULL,
		@strPers_Nachname	nvarchar(50)	= NULL,
		@dPers_Geburtsdatum	date			= NULL,
		@intPers_Geschlecht	int				= NULL,
		@strPers_Religion	nvarchar(50)	= NULL,
		@intBenutzer_ID 	int	= NULL,
		@intAufrufart		int				= 0


AS


DECLARE	@intPers_ID_neu			int					= 0


-- Prüfen, ob ein regulärer Treffer erzielt werden kann
IF (SELECT	COUNT(*)
    FROM	Personen
    WHERE			Pers_Status = 1
		   AND		(Pers_ID = @intPers_ID OR @intPers_ID IS NULL)
		   AND		(Pers_Vorname LIKE [dbo].[Suchstring](@strPers_Vorname)  OR @strPers_Vorname IS NULL)        
		   AND		(Pers_Nachname LIKE [dbo].[Suchstring](@strPers_Nachname)  OR @strPers_Nachname IS NULL)
  		   AND		(Pers_Geburtsdatum = @dPers_Geburtsdatum OR @dPers_Geburtsdatum IS NULL)
		   AND		(Pers_Geschlecht = @intPers_Geschlecht OR @intPers_Geschlecht IS NULL)) > 0
          

     
   -- ** Es liegt ein regulärer Treffer vor - entsprechendes Recordset laden und aussteigen **
   BEGIN
   SELECT	Pers_ID, Pers_Nachname, Pers_Vorname, Pers_Geburtsdatum, Pers_Geschlecht, Kat_Klartext AS Pers_Geschlecht_Klartext, 0 AS Alternativtreffer, 0 AS Pers_ID_neu
   
   FROM		dbo.Personen P

			LEFT OUTER JOIN
			dbo.Katalogwerte K23	ON	Kat_Schlüssel = 23
									AND	Kat_Wert = P.Pers_Geschlecht

   WHERE	Pers_Status = 1
			AND		(Pers_ID = @intPers_ID OR @intPers_ID IS NULL)
			AND		(Pers_Vorname LIKE [dbo].[Suchstring](@strPers_Vorname)  OR @strPers_Vorname IS NULL)        
			AND		(Pers_Nachname LIKE [dbo].[Suchstring](@strPers_Nachname)  OR @strPers_Nachname IS NULL)
			AND		(Pers_Geburtsdatum = @dPers_Geburtsdatum OR @dPers_Geburtsdatum IS NULL)
			AND		(Pers_Geschlecht = @intPers_Geschlecht OR @intPers_Geschlecht IS NULL)

   RETURN

   END





-- ** Es liegt kein regulärer Treffer vor - Alternativsuche starten **
 
-- 1. Alternative - Vorname, Nachname und Geburtsdatum sind vorhanden
IF @strPers_Vorname IS NOT NULL AND @strPers_Nachname IS NOT NULL AND @dPers_Geburtsdatum IS NOT NULL

   BEGIN

   -- Gibt es Alternativtreffer der 1. Alternative?
   IF (SELECT	COUNT(*)
       FROM		dbo.Personen
       WHERE	Pers_Status = 1
					AND	(	Pers_Vorname LIKE [dbo].[Suchstring_Alternativ](@strPers_Vorname)        
					AND		Pers_Nachname LIKE [dbo].[Suchstring_Alternativ](@strPers_Nachname)
  					AND		Pers_Geburtsdatum = @dPers_Geburtsdatum)
		        OR 		   (Pers_Vorname = @strPers_Vorname
					AND		Pers_Geburtsdatum = @dPers_Geburtsdatum)  
		        OR		   (Pers_Nachname = @strPers_Nachname
					AND		Pers_Geburtsdatum = @dPers_Geburtsdatum)  
		        OR			(Pers_Nachname = @strPers_Nachname
					AND		Pers_Vorname = @strPers_Vorname)  
				OR		   (Pers_Vorname = @strPers_Nachname
					AND		Pers_Nachname = @strPers_Vorname
					AND		Pers_Geburtsdatum = @dPers_Geburtsdatum)) > 0    
	  
       BEGIN

       -- Ja - dann Alternativtreffer der 1. Alternative auswählen und aussteigen
       SELECT	Pers_ID, Pers_Nachname, Pers_Vorname, Pers_Geburtsdatum, Pers_Geschlecht, Kat_Klartext AS Pers_Geschlecht_Klartext, 1 AS Alternativtreffer, 0 AS Pers_ID_neu
       
	   FROM		dbo.Personen P
	   			
				LEFT OUTER JOIN
				dbo.Katalogwerte K23	ON	Kat_Schlüssel = 23
										AND	Kat_Wert = P.Pers_Geschlecht

       WHERE	Pers_Status = 1
					AND	(	Pers_Vorname LIKE [dbo].[Suchstring_Alternativ](@strPers_Vorname)        
					AND		Pers_Nachname LIKE [dbo].[Suchstring_Alternativ](@strPers_Nachname)
  					AND		Pers_Geburtsdatum = @dPers_Geburtsdatum)
		        OR 		   (Pers_Vorname = @strPers_Vorname
					AND		Pers_Geburtsdatum = @dPers_Geburtsdatum)  
		        OR		   (Pers_Nachname = @strPers_Nachname
					AND		Pers_Geburtsdatum = @dPers_Geburtsdatum)  
		        OR			(Pers_Nachname = @strPers_Nachname
					AND		Pers_Vorname = @strPers_Vorname)  
				OR		   (Pers_Vorname = @strPers_Nachname
					AND		Pers_Nachname = @strPers_Vorname
					AND		Pers_Geburtsdatum = @dPers_Geburtsdatum)
		 
       RETURN

       END
   END




-- 2. Alternative - Vorname und Nachname sind vorhanden
IF @strPers_Vorname IS NOT NULL AND @strPers_Nachname IS NOT NULL
   
   BEGIN
   	     
   -- Gibt es Alternativtreffer der 2. Alternative?
   IF (SELECT	COUNT(*)
       FROM		dbo.Personen
       WHERE	Pers_Status = 1
	   			AND (Pers_Vorname LIKE [dbo].[Suchstring_Alternativ](@strPers_Vorname)
						AND  Pers_Nachname LIKE [dbo].[Suchstring_Alternativ](@strPers_Nachname))
					OR		(Pers_Vorname = @strPers_Nachname
						AND	 Pers_Nachname = @strPers_Vorname)) > 0
             

       -- Ja - dann Alternativtreffer der 2. Alternative auswählen und aussteigen
       BEGIN

       SELECT	Pers_ID, Pers_Nachname, Pers_Vorname, Pers_Geburtsdatum, Pers_Geschlecht, Kat_Klartext AS Pers_Geschlecht_Klartext, 1 AS Alternativtreffer, 0 AS Pers_ID_neu

       FROM		dbo.Personen P

				LEFT OUTER JOIN
				dbo.Katalogwerte K23	ON	Kat_Schlüssel = 23
										AND	Kat_Wert = P.Pers_Geschlecht

       WHERE	Pers_Status = 1		
				AND (Pers_Vorname LIKE [dbo].[Suchstring_Alternativ](@strPers_Vorname)
						AND  Pers_Nachname LIKE [dbo].[Suchstring_Alternativ](@strPers_Nachname))
					OR		(Pers_Vorname = @strPers_Nachname
						AND	 Pers_Nachname = @strPers_Vorname)

	   RETURN

       END
   END




-- Falls nur nach der ID der Person gesucht wurde, sofort einen leeren Recordset laden und aussteigen
IF @intPers_ID IS NOT NULL AND @strPers_Vorname IS NULL AND @strPers_Nachname IS NULL AND @dPers_Geburtsdatum IS NULL
   
   BEGIN
   SELECT	Pers_ID, Pers_Nachname, Pers_Vorname, Pers_Geburtsdatum, Pers_Geschlecht, '' AS Pers_Geschlecht_Klartext, 0 AS Alternativtreffer, 0 AS Pers_ID_neu
   FROM		Personen
   WHERE	Pers_ID = 0
   RETURN
   END




-- Prüfen, ob die Person angelegt werden soll
If @intAufrufart = 2

   BEGIN

   EXEC @intPers_ID_neu = Prod_Insert_Person	@strPers_Nachname, NULL, @strPers_Vorname, NULL, @dPers_Geburtsdatum, 
												NULL, NULL, @intPers_Geschlecht, @strPers_Religion, '301100', @intBenutzer_ID, 0


   -- Dann die Person auswählen und aussteigen
   SELECT	Pers_ID, Pers_Nachname, Pers_Vorname, Pers_Geburtsdatum, Pers_Geschlecht, Kat_Klartext AS Pers_Geschlecht_Klartext, 0 AS Alternativtreffer, @intPers_ID_neu AS Pers_ID_neu
   
   FROM		dbo.Personen P

			LEFT OUTER JOIN
			dbo.Katalogwerte K23	ON	Kat_Schlüssel = 23
										AND	Kat_Wert = P.Pers_Geschlecht

   WHERE	Pers_ID = @intPers_ID_neu
   RETURN

   END





--Falls gar nichts zugetroffen hat, allgemeinen Suchtreffer laden
SELECT	Pers_ID, Pers_Nachname, Pers_Vorname, Pers_Geburtsdatum, Pers_Geschlecht, '' AS Pers_Geschlecht_Klartext, 0 AS Alternativtreffer, 0 AS Pers_ID_neu
FROM	Personen
WHERE	Pers_ID = 0



RETURN





GO
