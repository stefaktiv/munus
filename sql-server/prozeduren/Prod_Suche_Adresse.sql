USE [Munus]
GO
/****** Objekt:  StoredProcedure [dbo].[Prod_Suche_Adresse]    Skriptdatum: 14.11.2026 23:19:07 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO


CREATE PROCEDURE [dbo].[Prod_Suche_Adresse] 
           
		@intAdr_ID				int					= NULL,
		@strAdr_Straße			nvarchar(50)		= NULL,
		@intAdr_Nr_von			int					= NULL,
		@intAdr_Nr_bis			int					= NULL,
		@strAdr_Buchstabe		nvarchar(10)		= NULL,
		@strAdr_PLZ				nvarchar(10)		= NULL,
		@strAdr_Ort				nvarchar(50)		= NULL,
		@strAdr_Land			nvarchar(50)		= NULL,
		@strAdr_Zusatz			nvarchar(50)		= NULL,
		@bAdr_aktuell			bit					= NULL,
		@intBenutzer_ID		int		= NULL,
		@intID					int					= 0,
		@intVerknüpfungsart		int					= 0,
		@bAdresse_anlegen		bit					= 0


AS

DECLARE	@intPersAdr_ID_neu		int					= 0
DECLARE	@intAdr_ID_neu			int					= 0
DECLARE @strStraße_verkürzt		nvarchar(50)
DECLARE @strStraße_Bezeichnung	nvarchar(50)
DECLARE @strStraße_Teil_1		nvarchar(50)
DECLARE @strStraße_Teil_2		nvarchar(50)

DECLARE	@strAdr_Straße_SU		nvarchar(50)
DECLARE	@strAdr_PLZ_SU			nvarchar(10)
DECLARE	@strAdr_Ort_SU			nvarchar(50)
DECLARE	@strAdr_Land_SU			nvarchar(50)
DECLARE	@strAdr_Zusatz_SU		nvarchar(50)
DECLARE	@strAdr_Straße_ALT		nvarchar(50)
DECLARE	@strAdr_PLZ_ALT			nvarchar(10)
DECLARE	@strAdr_Ort_ALT			nvarchar(50)
DECLARE	@strAdr_Land_ALT		nvarchar(50)
DECLARE	@strAdr_Zusatz_ALT		nvarchar(50)



SELECT	@strAdr_Straße_SU	=	[dbo].[Suchstring](@strAdr_Straße)
SELECT	@strAdr_PLZ_SU		=	[dbo].[Suchstring](@strAdr_PLZ)
SELECT	@strAdr_Ort_SU		=	[dbo].[Suchstring](@strAdr_Ort)
SELECT	@strAdr_Land_SU		=	[dbo].[Suchstring](@strAdr_Land)
SELECT	@strAdr_Zusatz_SU	=	[dbo].[Suchstring](@strAdr_Zusatz)
SELECT	@strAdr_Straße_ALT	=	[dbo].[Suchstring_Alternativ](@strAdr_Straße)
SELECT	@strAdr_PLZ_ALT		=	[dbo].[Suchstring_Alternativ](@strAdr_PLZ)
SELECT	@strAdr_Ort_ALT		=	[dbo].[Suchstring_Alternativ](@strAdr_Ort)
SELECT	@strAdr_Land_ALT	=	[dbo].[Suchstring_Alternativ](@strAdr_Land)
SELECT	@strAdr_Zusatz_ALT	=	[dbo].[Suchstring_Alternativ](@strAdr_Zusatz)



-- Prüfen, ob ein regulärer Treffer erzielt werden kann
IF (	SELECT			COUNT(*) 
		FROM			dbo.Adressen
		WHERE			(Adr_ID = @intAdr_ID OR @intAdr_ID IS NULL)
				AND		(Adr_Straße LIKE @strAdr_Straße_SU OR @strAdr_Straße IS NULL)        
				AND		(Adr_Nr_von = @intAdr_Nr_von OR @intAdr_Nr_von IS NULL)
				AND		(Adr_Nr_bis = @intAdr_Nr_bis OR @intAdr_Nr_bis IS NULL)
				AND		(Adr_Buchstabe = @strAdr_Buchstabe OR @strAdr_Buchstabe IS NULL)
				AND		(Adr_PLZ LIKE @strAdr_PLZ_SU OR @strAdr_PLZ IS NULL)
				AND		(Adr_Ort LIKE @strAdr_Ort_SU OR @strAdr_Ort IS NULL)
				AND		(Adr_Land LIKE @strAdr_Land_SU OR @strAdr_Land IS NULL)
				AND		(Adr_Zusatz LIKE @strAdr_Zusatz_SU OR @strAdr_Zusatz IS NULL)
				AND		(Adr_aktuell = @bAdr_aktuell OR @bAdr_aktuell IS NULL)) > 0
   
   
   -- Es liegt ein oder mehrere reguläre Treffer vor - entsprechendes Recordset laden
   BEGIN

         SELECT Adr_ID, Adr_Straße, Adr_Nr_von, Adr_Nr_bis, Adr_Buchstabe, Adr_PLZ, Adr_Ort, Adr_Land, 
				0 AS Alternativtreffer, 0 AS Adr_ID_neu, 0 AS PersAdr_ID_neu
			   
         FROM	dbo.Adressen
		   
         WHERE (Adr_ID = @intAdr_ID OR @intAdr_ID IS NULL)
                   
               AND  (Adr_Straße LIKE @strAdr_Straße_SU OR @strAdr_Straße IS NULL)        
			              
               AND  (Adr_Nr_von = @intAdr_Nr_von OR @intAdr_Nr_von IS NULL)
			              
               AND  (Adr_Nr_bis = @intAdr_Nr_bis OR @intAdr_Nr_bis IS NULL)
			             
               AND  (Adr_Buchstabe = @strAdr_Buchstabe OR @strAdr_Buchstabe IS NULL)
			             
               AND  (Adr_PLZ LIKE @strAdr_PLZ_SU OR @strAdr_PLZ IS NULL)
			              
               AND  (Adr_Ort LIKE @strAdr_Ort_SU OR @strAdr_Ort IS NULL)

               AND  (Adr_Land LIKE @strAdr_Land_SU OR @strAdr_Land IS NULL)

               AND  (Adr_Zusatz LIKE @strAdr_Zusatz_SU OR @strAdr_Zusatz IS NULL)
        
               AND  (Adr_aktuell = @bAdr_aktuell OR @bAdr_aktuell IS NULL)

		RETURN

		END


   
   -- Es liegt kein regulärer Treffer vor - Alternativsuche starten
   ELSE

   BEGIN

		 -- Straße, Platz etc. für die verkürzte Suche entfernen

		 IF Right(@strAdr_Straße, 6) = 'Straße'
		    BEGIN
		 	SELECT @strStraße_verkürzt	= SUBSTRING(@strAdr_Straße, 1, Len(@strAdr_Straße) - 6)
			SELECT @strStraße_Bezeichnung = 'Straße'
			END

		 IF Right(@strAdr_Straße, 5) = 'Platz'
		    BEGIN 
		 	SELECT @strStraße_verkürzt	= SUBSTRING(@strAdr_Straße, 1, Len(@strAdr_Straße) - 5)
			SELECT @strStraße_Bezeichnung = 'Platz'
			END

		 IF Right(@strAdr_Straße, 5) = 'Gasse'
		    BEGIN
			SELECT @strStraße_verkürzt	= SUBSTRING(@strAdr_Straße, 1, Len(@strAdr_Straße) - 5)
			SELECT @strStraße_Bezeichnung = 'Gasse'
			END

		 IF Right(@strAdr_Straße, 5) = 'Allee'
		    BEGIN
		 	SELECT @strStraße_verkürzt	= SUBSTRING(@strAdr_Straße, 1, Len(@strAdr_Straße) - 5)
			SELECT @strStraße_Bezeichnung = 'Allee'
			END

		 IF Right(@strAdr_Straße, 4) = 'Ring'
		    BEGIN 
		 	SELECT @strStraße_verkürzt	= SUBSTRING(@strAdr_Straße, 1, Len(@strAdr_Straße) - 4)
			SELECT @strStraße_Bezeichnung = 'Ring'
			END

		 IF Right(@strAdr_Straße, 3) = 'Weg'
		    BEGIN 
		 	SELECT @strStraße_verkürzt	= SUBSTRING(@strAdr_Straße, 1, Len(@strAdr_Straße) - 3)
			SELECT @strStraße_Bezeichnung = 'Weg'
			END

		 IF @strStraße_verkürzt = ''
		    BEGIN
		    SELECT @strStraße_verkürzt	= @strAdr_Straße
			SELECT @strStraße_Bezeichnung = ''
			END

         IF LEN(@strStraße_verkürzt) > 4
		    BEGIN
			SELECT @strStraße_Teil_1 = LEFT(@strStraße_verkürzt, Round((Len(@strStraße_verkürzt)) / 2, 0))
            SELECT @strStraße_Teil_2 = RIGHT(@strStraße_verkürzt, Len(@strStraße_verkürzt) - Len(@strStraße_Teil_1))
			END


		 IF @strAdr_Straße IS NOT NULL AND @intAdr_Nr_von IS NOT NULL AND @strAdr_PLZ IS NOT NULL  AND @strAdr_Ort IS NOT NULL
		    
			BEGIN
			          
				  IF (SELECT COUNT(*) 
                      FROM	dbo.Adressen
                      WHERE	
                      ((Adr_Straße LIKE @strAdr_Straße_SU OR @strAdr_Straße IS NULL)
				       AND (Adr_PLZ LIKE @strAdr_PLZ_SU OR @strAdr_PLZ IS NULL)
                       AND (Adr_Ort LIKE @strAdr_Ort_SU OR @strAdr_Ort IS NULL))
                       OR
                     ((Adr_Straße LIKE @strAdr_Ort_SU OR @strAdr_Ort IS NULL)
                       AND (Adr_PLZ LIKE @strAdr_PLZ_SU OR @strAdr_PLZ IS NULL)
                       AND (Adr_Ort LIKE @strAdr_Straße_SU OR @strAdr_Straße IS NULL))
                       OR
                     ((Adr_Straße LIKE @strAdr_Straße_SU OR @strAdr_Straße IS NULL)
                       AND (Adr_Nr_von = @intAdr_Nr_von OR @intAdr_Nr_von IS NULL)                  
                       AND (Adr_Ort LIKE @strAdr_Ort_SU OR @strAdr_Ort IS NULL))
                       OR
					 ((Adr_Straße LIKE @strAdr_Straße_SU OR @strAdr_Straße IS NULL)
                       AND (Adr_Nr_von = @intAdr_Nr_von OR @intAdr_Nr_von IS NULL)
					   AND (Adr_PLZ LIKE @strAdr_PLZ_SU OR @strAdr_PLZ IS NULL))
                       OR
                     ((Adr_Straße LIKE @strAdr_Ort_SU OR @strAdr_Ort IS NULL)
                       AND (Adr_Nr_von = @intAdr_Nr_von OR @intAdr_Nr_von IS NULL)
					   AND (Adr_PLZ LIKE @strAdr_PLZ_SU OR @strAdr_PLZ IS NULL)
                       AND (Adr_Ort LIKE @strAdr_Straße_SU OR @strAdr_Straße IS NULL))
                       OR
                     ((Adr_Straße LIKE @strAdr_Straße_ALT OR @strAdr_Straße IS NULL)
                       AND (Adr_Nr_von = @intAdr_Nr_von OR @intAdr_Nr_von IS NULL)
					   AND (Adr_PLZ LIKE @strAdr_PLZ_SU OR @strAdr_PLZ IS NULL)
                       AND (Adr_Ort LIKE @strAdr_Ort_ALT OR @strAdr_Ort IS NULL))
                       OR
                     ((Adr_Straße LIKE [dbo].[Suchstring_Alternativ](@strStraße_verkürzt)  OR @strStraße_verkürzt IS NULL)
                       AND (Adr_Nr_von = @intAdr_Nr_von OR @intAdr_Nr_von IS NULL)
					   AND (Adr_PLZ LIKE @strAdr_PLZ_SU OR @strAdr_PLZ IS NULL)
                       AND (Adr_Ort LIKE @strAdr_Ort_SU OR @strAdr_Ort IS NULL))			   
                       OR
                     ((Adr_Straße LIKE [dbo].[Suchstring](@strStraße_Teil_1 + '%' + @strStraße_Bezeichnung)  OR @strStraße_Teil_1 IS NULL)
                       AND (Adr_Nr_von = @intAdr_Nr_von OR @intAdr_Nr_von IS NULL)
					   AND (Adr_PLZ LIKE @strAdr_PLZ_SU OR @strAdr_PLZ IS NULL)
                       AND (Adr_Ort LIKE @strAdr_Ort_SU OR @strAdr_Ort IS NULL))					   
                       OR
                     ((Adr_Straße LIKE [dbo].[Suchstring]('%' + @strStraße_Teil_2 + @strStraße_Bezeichnung)  OR @strStraße_Teil_2 IS NULL)
                       AND (Adr_Nr_von = @intAdr_Nr_von OR @intAdr_Nr_von IS NULL)
					   AND (Adr_PLZ LIKE @strAdr_PLZ_SU OR @strAdr_PLZ IS NULL)
                       AND (Adr_Ort LIKE @strAdr_Ort_SU OR @strAdr_Ort IS NULL))
                       OR
                     ((Adr_Straße LIKE (LEFT(@strStraße_verkürzt, 2) + '%' + RIGHT(@strStraße_verkürzt, 2) + @strStraße_Bezeichnung)  OR @strStraße_verkürzt IS NULL)
                       AND (Adr_Nr_von = @intAdr_Nr_von OR @intAdr_Nr_von IS NULL)
					   AND (Adr_PLZ LIKE @strAdr_PLZ_SU OR @strAdr_PLZ IS NULL)
                       AND (Adr_Ort LIKE @strAdr_Ort_SU OR @strAdr_Ort IS NULL))					   				   
					   ) > 0


				  BEGIN   

                        SELECT	Adr_ID, Adr_Straße, Adr_Nr_von, Adr_Nr_bis, Adr_Buchstabe, Adr_PLZ, Adr_Ort, Adr_Land,
								-1 AS Alternativtreffer, 0 AS Adr_ID_neu, 0 AS PersAdr_ID_neu
	   		   
                        FROM	dbo.Adressen
		      
                        WHERE	
                        ((Adr_Straße LIKE @strAdr_Straße_SU OR @strAdr_Straße IS NULL)
				       AND (Adr_PLZ LIKE @strAdr_PLZ_SU OR @strAdr_PLZ IS NULL)
                       AND (Adr_Ort LIKE @strAdr_Ort_SU OR @strAdr_Ort IS NULL))
                       OR
                     ((Adr_Straße LIKE @strAdr_Ort_SU OR @strAdr_Ort IS NULL)
                       AND (Adr_PLZ LIKE @strAdr_PLZ_SU OR @strAdr_PLZ IS NULL)
                       AND (Adr_Ort LIKE @strAdr_Straße_SU OR @strAdr_Straße IS NULL))
                       OR
                     ((Adr_Straße LIKE @strAdr_Straße_SU OR @strAdr_Straße IS NULL)
                       AND (Adr_Nr_von = @intAdr_Nr_von OR @intAdr_Nr_von IS NULL)                  
                       AND (Adr_Ort LIKE @strAdr_Ort_SU OR @strAdr_Ort IS NULL))
                       OR
					 ((Adr_Straße LIKE @strAdr_Straße_SU OR @strAdr_Straße IS NULL)
                       AND (Adr_Nr_von = @intAdr_Nr_von OR @intAdr_Nr_von IS NULL)
					   AND (Adr_PLZ LIKE @strAdr_PLZ_SU OR @strAdr_PLZ IS NULL))
                       OR
                     ((Adr_Straße LIKE @strAdr_Ort_SU OR @strAdr_Ort IS NULL)
                       AND (Adr_Nr_von = @intAdr_Nr_von OR @intAdr_Nr_von IS NULL)
					   AND (Adr_PLZ LIKE @strAdr_PLZ_SU OR @strAdr_PLZ IS NULL)
                       AND (Adr_Ort LIKE @strAdr_Straße_SU OR @strAdr_Straße IS NULL))
                       OR
                     ((Adr_Straße LIKE @strAdr_Straße_ALT OR @strAdr_Straße IS NULL)
                       AND (Adr_Nr_von = @intAdr_Nr_von OR @intAdr_Nr_von IS NULL)
					   AND (Adr_PLZ LIKE @strAdr_PLZ_SU OR @strAdr_PLZ IS NULL)
                       AND (Adr_Ort LIKE @strAdr_Ort_ALT OR @strAdr_Ort IS NULL))
					   OR
                     ((Adr_Straße LIKE [dbo].[Suchstring_Alternativ](@strStraße_verkürzt)  OR @strStraße_verkürzt IS NULL)
                       AND (Adr_Nr_von = @intAdr_Nr_von OR @intAdr_Nr_von IS NULL)
					   AND (Adr_PLZ LIKE @strAdr_PLZ_SU OR @strAdr_PLZ IS NULL)
                       AND (Adr_Ort LIKE @strAdr_Ort_SU OR @strAdr_Ort IS NULL))			   
                       OR
                     ((Adr_Straße LIKE [dbo].[Suchstring](@strStraße_Teil_1 + '%' + @strStraße_Bezeichnung)  OR @strStraße_Teil_1 IS NULL)
                       AND (Adr_Nr_von = @intAdr_Nr_von OR @intAdr_Nr_von IS NULL)
					   AND (Adr_PLZ LIKE @strAdr_PLZ_SU OR @strAdr_PLZ IS NULL)
                       AND (Adr_Ort LIKE @strAdr_Ort_SU OR @strAdr_Ort IS NULL))					   
                       OR
                     ((Adr_Straße LIKE [dbo].[Suchstring]('%' + @strStraße_Teil_2 + @strStraße_Bezeichnung)  OR @strStraße_Teil_2 IS NULL)
                       AND (Adr_Nr_von = @intAdr_Nr_von OR @intAdr_Nr_von IS NULL)
					   AND (Adr_PLZ LIKE @strAdr_PLZ_SU OR @strAdr_PLZ IS NULL)
                       AND (Adr_Ort LIKE @strAdr_Ort_SU OR @strAdr_Ort IS NULL))	
                       OR
                     ((Adr_Straße LIKE (LEFT(@strStraße_verkürzt, 2) + '%' + RIGHT(@strStraße_verkürzt, 2) + @strStraße_Bezeichnung)  OR @strStraße_verkürzt IS NULL)
                       AND (Adr_Nr_von = @intAdr_Nr_von OR @intAdr_Nr_von IS NULL)
					   AND (Adr_PLZ LIKE @strAdr_PLZ_SU OR @strAdr_PLZ IS NULL)
                       AND (Adr_Ort LIKE @strAdr_Ort_SU OR @strAdr_Ort IS NULL))	            


					  RETURN

				  END


            
			-- Auch die Alternativsuche bringt kein Ergebnis ggf. neuen Datensatz
		    ELSE

			If @bAdresse_anlegen <> 0
  
               BEGIN
         
					 EXEC	@intAdr_ID_neu = Prod_Insert_Adresse	@strAdr_Straße, @intAdr_Nr_von, @intAdr_Nr_bis, @strAdr_Buchstabe, @strAdr_PLZ,
																	@strAdr_Ort, @strAdr_Land, @strAdr_Zusatz, -1, 0, NULL, @intBenutzer_ID, 0

					 
					 -- Ggf. die Verknüpfung zur Person herstellen // 04.03.2018
					 IF @intID > 0 AND @intVerknüpfungsart = 1
					    BEGIN
						EXEC @intPersAdr_ID_neu = Prod_Insert_PersAdr @intID, NULL, NULL, NULL, NULL, NULL, NULL, @intAdr_ID_neu, NULL, NULL, 0, NULL, @intBenutzer_ID, 0
						END

					 -- Ggf. die Verknüpfung zur Gemeinde herstellen // 04.03.2018
					 IF @intID > 0 AND @intVerknüpfungsart = 2
					    BEGIN
						EXEC @intPersAdr_ID_neu = Prod_Insert_PersAdr NULL, @intID, NULL, NULL, NULL, NULL, NULL, @intAdr_ID_neu, NULL, NULL, 0, NULL, @intBenutzer_ID, 0
						END

					 -- Ggf. die Verknüpfung zum Jugendring herstellen // 04.03.2018
					 IF @intID > 0 AND @intVerknüpfungsart = 3
					    BEGIN
						EXEC @intPersAdr_ID_neu = Prod_Insert_PersAdr NULL, NULL, @intID, NULL, NULL, NULL, NULL, @intAdr_ID_neu, NULL, NULL, 0, NULL, @intBenutzer_ID, 0
						END

					 -- Ggf. die Verknüpfung zum Verband / Erwachsenenverband herstellen // 04.03.2018
					 IF @intID > 0 AND @intVerknüpfungsart = 4
					    BEGIN
						EXEC @intPersAdr_ID_neu = Prod_Insert_PersAdr NULL, NULL, NULL, @intID, NULL, NULL, NULL, @intAdr_ID_neu, NULL, NULL, 0, NULL, @intBenutzer_ID, 0
						END

					 -- Ggf. die Verknüpfung zu einer Organisation herstellen // 04.03.2018
					 IF @intID > 0 AND @intVerknüpfungsart = 5
					    BEGIN
						EXEC @intPersAdr_ID_neu = Prod_Insert_PersAdr NULL, NULL, NULL, NULL, @intID, NULL, NULL, @intAdr_ID_neu, NULL, NULL, 0, NULL, @intBenutzer_ID, 0
						END

					 -- Ggf. die Verknüpfung zu einer Freizeit herstellen // 04.03.2018
					 IF @intID > 0 AND @intVerknüpfungsart = 6
					    BEGIN
						EXEC @intPersAdr_ID_neu = Prod_Insert_PersAdr NULL, NULL, NULL, NULL, NULL, @intID, NULL, @intAdr_ID_neu, NULL, NULL, 0, NULL, @intBenutzer_ID, 0
						END

					 -- Ggf. die Verknüpfung zu einer Datenbankeinstellung herstellen // 04.03.2018
					 IF @intID > 0 AND @intVerknüpfungsart = 7
					    BEGIN
						EXEC @intPersAdr_ID_neu = Prod_Insert_PersAdr NULL, NULL, NULL, NULL, NULL, NULL, @intID, @intAdr_ID_neu, NULL, NULL, 0, NULL, @intBenutzer_ID, 0
						END

					 -- Jetzt neu erstellten Datensatz als Recordset laden
					 SELECT		0 AS Alternativtreffer, @intAdr_ID_neu AS Adr_ID_neu, @intPersAdr_ID_neu AS PersAdr_ID_neu

					 END
               
			   ELSE

			   BEGIN
                        
                     SELECT		Adr_ID, Adr_Straße, Adr_Nr_von, Adr_Nr_bis, Adr_Buchstabe, Adr_PLZ, Adr_Ort, Adr_Land, 
								0 AS Alternativtreffer, @intAdr_ID_neu AS Adr_ID_neu, 0 AS PersAdr_ID_neu
	   		   
                     FROM		dbo.Adressen
		      
                     WHERE		Adr_ID=0

                     END 
			     END

			ELSE

			BEGIN

				  If @bAdresse_anlegen <> 0
  
                     BEGIN
                     
					 EXEC @intAdr_ID_neu = Prod_Insert_Adresse	@strAdr_Straße, @intAdr_Nr_von, @intAdr_Nr_bis, @strAdr_Buchstabe, @strAdr_PLZ,
																@strAdr_Ort, @strAdr_Land, @strAdr_Zusatz, -1, 0, NULL, @intBenutzer_ID, 0


					 -- Ggf. die Verknüpfung zur Person herstellen // 04.03.2018
					 IF @intID > 0 AND @intVerknüpfungsart = 1
					    BEGIN
						EXEC @intPersAdr_ID_neu = Prod_Insert_PersAdr @intID, NULL, NULL, NULL, NULL, NULL, NULL, @intAdr_ID_neu, NULL, NULL, 0, NULL, @intBenutzer_ID, 0
						END

					 -- Ggf. die Verknüpfung zur Gemeinde herstellen // 04.03.2018
					 IF @intID > 0 AND @intVerknüpfungsart = 2
					    BEGIN
						EXEC @intPersAdr_ID_neu = Prod_Insert_PersAdr NULL, @intID, NULL, NULL, NULL, NULL, NULL, @intAdr_ID_neu, NULL, NULL, 0, NULL, @intBenutzer_ID, 0
						END

					 -- Ggf. die Verknüpfung zum Jugendring herstellen // 04.03.2018
					 IF @intID > 0 AND @intVerknüpfungsart = 3
					    BEGIN
						EXEC @intPersAdr_ID_neu = Prod_Insert_PersAdr NULL, NULL, @intID, NULL, NULL, NULL, NULL, @intAdr_ID_neu, NULL, NULL, 0, NULL, @intBenutzer_ID, 0
						END

					 -- Ggf. die Verknüpfung zum Verband / Erwachsenenverband herstellen // 04.03.2018
					 IF @intID > 0 AND @intVerknüpfungsart = 4
					    BEGIN
						EXEC @intPersAdr_ID_neu = Prod_Insert_PersAdr NULL, NULL, NULL, @intID, NULL, NULL, NULL, @intAdr_ID_neu, NULL, NULL, 0, NULL, @intBenutzer_ID, 0
						END

					 -- Ggf. die Verknüpfung zu einer Organisation herstellen // 04.03.2018
					 IF @intID > 0 AND @intVerknüpfungsart = 5
					    BEGIN
						EXEC @intPersAdr_ID_neu = Prod_Insert_PersAdr NULL, NULL, NULL, NULL, @intID, NULL, NULL, @intAdr_ID_neu, NULL, NULL, 0, NULL, @intBenutzer_ID, 0
						END

					 -- Ggf. die Verknüpfung zu einer Freizeit herstellen // 04.03.2018
					 IF @intID > 0 AND @intVerknüpfungsart = 6
					    BEGIN
						EXEC @intPersAdr_ID_neu = Prod_Insert_PersAdr NULL, NULL, NULL, NULL, NULL, @intID, NULL, @intAdr_ID_neu, NULL, NULL, 0, NULL, @intBenutzer_ID, 0
						END

					 -- Ggf. die Verknüpfung zu einer Datenbankeinstellung herstellen // 04.03.2018
					 IF @intID > 0 AND @intVerknüpfungsart = 7
					    BEGIN
						EXEC @intPersAdr_ID_neu = Prod_Insert_PersAdr NULL, NULL, NULL, NULL, NULL, NULL, @intID, @intAdr_ID_neu, NULL, NULL, 0, NULL, @intBenutzer_ID, 0
						END

					 -- Jetzt neu erstellten Datensatz als Recordset laden
					 SELECT		0 AS Alternativtreffer, @intAdr_ID_neu AS Adr_ID_neu, @intPersAdr_ID_neu AS PersAdr_ID_neu

					 END
               
			   ELSE

			         BEGIN
                        
                     SELECT		Adr_ID, Adr_Straße, Adr_Nr_von, Adr_Nr_bis, Adr_Buchstabe, Adr_PLZ, Adr_Ort, Adr_Land, 
								0 AS Alternativtreffer, @intAdr_ID_neu AS Adr_ID_neu, 0 AS PersAdr_ID_neu
	   		   
                     FROM		dbo.Adressen
		      
                     WHERE		Adr_ID=0

                     END 

			     END


   END




RETURN 






GO
