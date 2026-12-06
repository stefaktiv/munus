USE [Munus]
GO
/****** Objekt:  StoredProcedure [dbo].[Prod_Suche_Konto]    Skriptdatum: 14.11.2026 23:19:07 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO



CREATE PROCEDURE [dbo].[Prod_Suche_Konto] 
           
		@intKto_ID				int					= NULL,
		@strKto_Inhaber			nvarchar(100)		= NULL,	
		@strKto_Nr				nvarchar(15)		= NULL,
		@strKto_BLZ				nvarchar(10)		= NULL,
		@strKto_IBAN			nvarchar(50)		= NULL,
		@strKto_BIC				nvarchar(20)		= NULL,
		@strKto_Bank			nvarchar(100)		= NULL,
		@strKto_Bank_Ort		nvarchar(100)		= NULL,
		@bKto_Barkonto			bit					= NULL,
		@bKto_Onlinebanking		bit					= NULL,
		@bKto_aktuell			bit					= NULL,
		@intBenutzer_ID		int		= NULL,
		@intID					int					= 0,
		@intVerknüpfungsart		int					= 0,
		@bKonto_anlegen			bit					= 0,
		@strÄnderungshinweis	nvarchar(200)		= NULL	-- Hinweis zur Änderung, z. B. automatischer Vorgang




AS  


DECLARE	@intPersKto_ID_neu		int					= 0
DECLARE	@intKto_ID_neu			int					= 0
DECLARE	@intAnzahl				int					= 0

DECLARE	@strKto_Nr_SU			nvarchar(15)
DECLARE	@strKto_BLZ_SU			nvarchar(10)
DECLARE	@strKto_IBAN_SU			nvarchar(50)
DECLARE	@strKto_BIC_SU			nvarchar(20)
DECLARE	@strKto_Bank_SU			nvarchar(100)
DECLARE	@strKto_Bank_Ort_SU		nvarchar(100)

SELECT	@strKto_Nr_SU		=	[dbo].[Suchstring](@strKto_Nr)
SELECT	@strKto_BLZ_SU		=	[dbo].[Suchstring](@strKto_BLZ)
SELECT	@strKto_IBAN_SU		=	[dbo].[Suchstring](@strKto_IBAN)
SELECT	@strKto_BIC_SU		=	[dbo].[Suchstring](@strKto_BIC)
SELECT	@strKto_Bank_SU		=	[dbo].[Suchstring](@strKto_Bank)
SELECT	@strKto_Bank_Ort_SU	=	[dbo].[Suchstring](@strKto_Bank_Ort)





-- BIC leeren, falls unplausibel
IF	LEN(@strKto_BIC) = 8
	SET @strKto_BIC = @strKto_BIC + 'XXX'

IF	LEN(@strKto_BIC) <> 11
	SET	@strKto_BIC = NULL


-- Prüfen, ob ein regulärer Treffer erzielt werden kann
SET @intAnzahl = (	SELECT			COUNT(*) 
					FROM			dbo.Konten
					WHERE			(Kto_ID = @intKto_ID OR @intKto_ID IS NULL)
							AND		(Kto_Nr LIKE @strKto_Nr_SU OR @strKto_Nr IS NULL) 
							AND		(Kto_BLZ LIKE @strKto_BLZ_SU OR @strKto_BLZ IS NULL) 
							AND		(Kto_IBAN LIKE @strKto_IBAN_SU OR @strKto_IBAN IS NULL) 
							AND		(Kto_BIC LIKE @strKto_BIC_SU OR @strKto_BIC IS NULL) 
							AND		(Kto_Bank LIKE @strKto_Bank_SU OR @strKto_Bank IS NULL) 
							AND		(Kto_Bank_Ort LIKE @strKto_Bank_Ort_SU OR @strKto_Bank_Ort IS NULL) 
							AND		(Kto_Barkonto = @bKto_Barkonto OR @bKto_Barkonto IS NULL)
							AND		(Kto_Onlinebanking = @bKto_Onlinebanking OR @bKto_Onlinebanking IS NULL)
							AND		(Kto_aktuell = @bKto_aktuell OR @bKto_aktuell IS NULL)

				)



IF @intAnzahl > 0
   
   
   -- Es liegt ein oder mehrere reguläre Treffer vor - entsprechendes Recordset laden
   BEGIN

         SELECT Kto_ID, Kto_Nr, Kto_BLZ, Kto_Bank, 0 AS Alternativtreffer, 0 AS Kto_ID_neu
			   
         FROM	dbo.Konten
		   
         WHERE			(Kto_ID = @intKto_ID OR @intKto_ID IS NULL)
				AND		(Kto_Nr LIKE @strKto_Nr_SU OR @strKto_Nr IS NULL) 
				AND		(Kto_BLZ LIKE @strKto_BLZ_SU OR @strKto_BLZ IS NULL) 
				AND		(Kto_IBAN LIKE @strKto_IBAN_SU OR @strKto_IBAN IS NULL) 
				AND		(Kto_BIC LIKE @strKto_BIC_SU OR @strKto_BIC IS NULL) 
				AND		(Kto_Bank LIKE @strKto_Bank_SU OR @strKto_Bank IS NULL) 
				AND		(Kto_Bank_Ort LIKE @strKto_Bank_Ort_SU OR @strKto_Bank_Ort IS NULL) 
				AND		(Kto_Barkonto = @bKto_Barkonto OR @bKto_Barkonto IS NULL)
				AND		(Kto_Onlinebanking = @bKto_Onlinebanking OR @bKto_Onlinebanking IS NULL)
				AND		(Kto_aktuell = @bKto_aktuell OR @bKto_aktuell IS NULL)

		RETURN
		END


   
   -- Es liegt kein regulärer Treffer vor - Alternativsuche starten
   ELSE

   BEGIN

		 IF (@strKto_Nr IS NOT NULL AND @strKto_BLZ IS NOT NULL AND @intVerknüpfungsart<>-1) OR (@strKto_IBAN IS NOT NULL AND @intVerknüpfungsart<>-1)
		    
			BEGIN
			          
				  IF (SELECT	COUNT(*) 
                      FROM		dbo.Konten
                      WHERE		(		Kto_Nr LIKE @strKto_Nr_SU AND @strKto_Nr IS NOT NULL
									AND Kto_BLZ LIKE @strKto_BLZ_SU AND @strKto_BLZ IS NOT NULL
								)
								OR 
								(		Kto_IBAN LIKE @strKto_IBAN_SU AND @strKto_IBAN IS NOT NULL) ) > 0


				  BEGIN   

                        SELECT	Kto_ID, Kto_Nr, Kto_BLZ, Kto_Bank, -1 AS Alternativtreffer, 0 AS Kto_ID_neu
	   		   
                        FROM	dbo.Konten
		      
                        WHERE	(		Kto_Nr LIKE @strKto_Nr_SU AND @strKto_Nr IS NOT NULL
									AND Kto_BLZ LIKE @strKto_BLZ_SU AND @strKto_BLZ IS NOT NULL
								)
								OR 
								(		Kto_IBAN LIKE @strKto_IBAN_SU AND @strKto_IBAN IS NOT NULL)        


					  RETURN

				  END


            
			-- Auch die Alternativsuche bringt kein Ergebnis ggf. neuen Datensatz
		    ELSE

			If @bKonto_anlegen <> 0
  
               BEGIN
         
					 EXEC	@intKto_ID_neu = Prod_Insert_Konto @strKto_Inhaber, @strKto_Nr, @strKto_IBAN, @strKto_BIC, @strKto_Bank, @strKto_Bank_Ort, NULL,
																@strKto_BLZ, 0, 0, -1, NULL, @intBenutzer_ID, 0, @strÄnderungshinweis = @strÄnderungshinweis


					 -- Ggf. die Verknüpfung zur Person herstellen // 04.03.2018
					 IF @intID > 0 AND @intVerknüpfungsart = 1
					    BEGIN
						EXEC @intPersKto_ID_neu = Prod_Insert_PersKto @intID, NULL, NULL, NULL, NULL, NULL, NULL, @intKto_ID_neu, NULL, NULL, 0, NULL, @intBenutzer_ID, 0, @strÄnderungshinweis = @strÄnderungshinweis
						END

					 -- Ggf. die Verknüpfung zur Gemeinde herstellen // 04.03.2018
					 IF @intID > 0 AND @intVerknüpfungsart = 2
					    BEGIN
						EXEC @intPersKto_ID_neu = Prod_Insert_PersKto NULL, @intID, NULL, NULL, NULL, NULL, NULL, @intKto_ID_neu, NULL, NULL, 0, NULL, @intBenutzer_ID, 0, @strÄnderungshinweis = @strÄnderungshinweis
						END

					 -- Ggf. die Verknüpfung zum Jugendring herstellen // 04.03.2018
					 IF @intID > 0 AND @intVerknüpfungsart = 3
					    BEGIN
						EXEC @intPersKto_ID_neu = Prod_Insert_PersKto NULL, NULL, @intID, NULL, NULL, NULL, NULL, @intKto_ID_neu, NULL, NULL, 0, NULL, @intBenutzer_ID, 0, @strÄnderungshinweis = @strÄnderungshinweis
						END

					 -- Ggf. die Verknüpfung zum Verband / Erwachsenenverband herstellen // 04.03.2018
					 IF @intID > 0 AND @intVerknüpfungsart = 4
					    BEGIN
						EXEC @intPersKto_ID_neu = Prod_Insert_PersKto NULL, NULL, NULL, @intID, NULL, NULL, NULL, @intKto_ID_neu, NULL, NULL, 0, NULL, @intBenutzer_ID, 0, @strÄnderungshinweis = @strÄnderungshinweis
						END

					 -- Ggf. die Verknüpfung zu einer Organisation herstellen // 04.03.2018
					 IF @intID > 0 AND @intVerknüpfungsart = 5
					    BEGIN
						EXEC @intPersKto_ID_neu = Prod_Insert_PersKto NULL, NULL, NULL, NULL, @intID, NULL, NULL, @intKto_ID_neu, NULL, NULL, 0, NULL, @intBenutzer_ID, 0, @strÄnderungshinweis = @strÄnderungshinweis
						END

					 -- Ggf. die Verknüpfung zu einer Freizeit herstellen // 04.03.2018
					 IF @intID > 0 AND @intVerknüpfungsart = 6
					    BEGIN
						EXEC @intPersKto_ID_neu = Prod_Insert_PersKto NULL, NULL, NULL, NULL, NULL, @intID, NULL, @intKto_ID_neu, NULL, NULL, 0, NULL, @intBenutzer_ID, 0, @strÄnderungshinweis = @strÄnderungshinweis
						END

					 -- Ggf. die Verknüpfung zu einer Datenbankeinstellung herstellen // 04.03.2018
					 IF @intID > 0 AND @intVerknüpfungsart = 7
					    BEGIN
						EXEC @intPersKto_ID_neu = Prod_Insert_PersKto NULL, NULL, NULL, NULL, NULL, NULL, @intID, @intKto_ID_neu, NULL, NULL, 0, NULL, @intBenutzer_ID, 0, @strÄnderungshinweis = @strÄnderungshinweis
						END

					 -- Jetzt neu erstellten Datensatz als Recordset laden
					 SELECT		0 AS Kto_ID, 0 AS Alternativtreffer, @intKto_ID_neu AS Kto_ID_neu, @intPersKto_ID_neu AS PersKto_ID_neu

					 END
               
			   ELSE

			   BEGIN
                        
                     SELECT		Kto_ID, Kto_Nr, Kto_BLZ, Kto_Bank, 0 AS Alternativtreffer, @intKto_ID_neu AS Kto_ID_neu
	   		   
                     FROM		dbo.Konten
		      
                     WHERE		Kto_ID=0

                     END 
			     END

			ELSE

			BEGIN

				  If @bKonto_anlegen <> 0
  
                     BEGIN
                     
					 EXEC @intKto_ID_neu = Prod_Insert_Konto	@strKto_Inhaber, @strKto_Nr, @strKto_IBAN, @strKto_BIC, @strKto_Bank, @strKto_Bank_Ort, NULL,
																@strKto_BLZ, 0, 0, -1, NULL, @intBenutzer_ID, 0, @strÄnderungshinweis = @strÄnderungshinweis

					 -- Ggf. die Verknüpfung zur Person herstellen // 04.03.2018
					 IF @intID > 0 AND @intVerknüpfungsart = 1
					    BEGIN
						EXEC @intPersKto_ID_neu = Prod_Insert_PersKto @intID, NULL, NULL, NULL, NULL, NULL, NULL, @intKto_ID_neu, NULL, NULL, 0, NULL, @intBenutzer_ID, 0, @strÄnderungshinweis = @strÄnderungshinweis
						END

					 -- Ggf. die Verknüpfung zur Gemeinde herstellen // 04.03.2018
					 IF @intID > 0 AND @intVerknüpfungsart = 2
					    BEGIN
						EXEC @intPersKto_ID_neu = Prod_Insert_PersKto NULL, @intID, NULL, NULL, NULL, NULL, NULL, @intKto_ID_neu, NULL, NULL, 0, NULL, @intBenutzer_ID, 0, @strÄnderungshinweis = @strÄnderungshinweis
						END

					 -- Ggf. die Verknüpfung zum Jugendring herstellen // 04.03.2018
					 IF @intID > 0 AND @intVerknüpfungsart = 3
					    BEGIN
						EXEC @intPersKto_ID_neu = Prod_Insert_PersKto NULL, NULL, @intID, NULL, NULL, NULL, NULL, @intKto_ID_neu, NULL, NULL, 0, NULL, @intBenutzer_ID, 0, @strÄnderungshinweis = @strÄnderungshinweis
						END

					 -- Ggf. die Verknüpfung zum Verband / Erwachsenenverband herstellen // 04.03.2018
					 IF @intID > 0 AND @intVerknüpfungsart = 4
					    BEGIN
						EXEC @intPersKto_ID_neu = Prod_Insert_PersKto NULL, NULL, NULL, @intID, NULL, NULL, NULL, @intKto_ID_neu, NULL, NULL, 0, NULL, @intBenutzer_ID, 0, @strÄnderungshinweis = @strÄnderungshinweis
						END

					 -- Ggf. die Verknüpfung zu einer Organisation herstellen // 04.03.2018
					 IF @intID > 0 AND @intVerknüpfungsart = 5
					    BEGIN
						EXEC @intPersKto_ID_neu = Prod_Insert_PersKto NULL, NULL, NULL, NULL, @intID, NULL, NULL, @intKto_ID_neu, NULL, NULL, 0, NULL, @intBenutzer_ID, 0, @strÄnderungshinweis = @strÄnderungshinweis
						END

					 -- Ggf. die Verknüpfung zu einer Freizeit herstellen // 04.03.2018
					 IF @intID > 0 AND @intVerknüpfungsart = 6
					    BEGIN
						EXEC @intPersKto_ID_neu = Prod_Insert_PersKto NULL, NULL, NULL, NULL, NULL, @intID, NULL, @intKto_ID_neu, NULL, NULL, 0, NULL, @intBenutzer_ID, 0, @strÄnderungshinweis = @strÄnderungshinweis
						END

					 -- Ggf. die Verknüpfung zu einer Datenbankeinstellung herstellen // 04.03.2018
					 IF @intID > 0 AND @intVerknüpfungsart = 7
					    BEGIN
						EXEC @intPersKto_ID_neu = Prod_Insert_PersKto NULL, NULL, NULL, NULL, NULL, NULL, @intID, @intKto_ID_neu, NULL, NULL, 0, NULL, @intBenutzer_ID, 0, @strÄnderungshinweis = @strÄnderungshinweis
						END


					 -- Jetzt neu erstellten Datensatz als Recordset laden
					 SELECT		0 AS Kto_ID, 0 AS Alternativtreffer, @intKto_ID_neu AS Kto_ID_neu, @intPersKto_ID_neu AS PersKto_ID_neu

					 END
               
			   ELSE

			         BEGIN
                        
                     SELECT		Kto_ID, Kto_Nr, Kto_BLZ, Kto_Bank, 0 AS Alternativtreffer, @intKto_ID_neu AS Kto_ID_neu
	   		   
                     FROM		dbo.Konten
		      
                     WHERE		Kto_ID=0

                     END 

			     END


   END






RETURN 

GO
