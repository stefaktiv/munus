USE [Munus]
GO
/****** Objekt:  StoredProcedure [dbo].[Prod_Suche_Email]    Skriptdatum: 14.11.2026 23:19:07 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO


CREATE PROCEDURE [dbo].[Prod_Suche_Email] 
           
		@intEmail_ID			int					= NULL,
		@strEmail_Adresse		nvarchar(250)		= NULL,
		@bEmail_Dienstlich		bit					= NULL,
		@bEmail_Privat			bit					= NULL,
		@bEmail_aktuell			bit					= NULL,
		@intBenutzer_ID		int		= NULL,
		@intID					int					= 0,
		@intVerknüpfungsart		int					= 0,
		@bEmail_anlegen			bit					= 0



AS


DECLARE	@intPersEmail_ID_neu	int					= 0
DECLARE	@intEmail_ID_neu		int					= 0
DECLARE	@strEmail_Adresse_SU	nvarchar(250)
DECLARE	@strEmail_Adresse_ALT	nvarchar(250)

SELECT	@strEmail_Adresse_SU	=	[dbo].[Suchstring](@strEmail_Adresse)
SELECT	@strEmail_Adresse_ALT	=	[dbo].[Suchstring_Alternativ](@strEmail_Adresse)



-- Prüfen, ob ein regulärer Treffer erzielt werden kann
IF (	SELECT	COUNT(*) 
		FROM	dbo.Emailadressen
		WHERE		(Email_ID = @intEmail_ID OR @intEmail_ID IS NULL)
				AND	(Email_Adresse LIKE @strEmail_Adresse_SU  OR @strEmail_Adresse IS NULL)        
				AND	(Email_Dienstlich = @bEmail_Dienstlich OR @bEmail_Dienstlich IS NULL)
				AND	(Email_Privat = @bEmail_Privat OR @bEmail_Privat IS NULL)		
				AND	(Email_aktuell = @bEmail_aktuell OR @bEmail_aktuell IS NULL)) > 0
   
   
   -- Es liegt ein regulärer Treffer vor - entsprechendes Recordset laden
   BEGIN
         

         SELECT	Email_ID, Email_Adresse, Email_Dienstlich, Email_Privat, Email_Aktuell,
				0 AS Alternativtreffer, 0 AS Email_ID_neu, 0 AS PersEmail_ID_neu
			   
         FROM	dbo.Emailadressen
		   
         WHERE		(Email_ID = @intEmail_ID OR @intEmail_ID IS NULL)
				AND	(Email_Adresse LIKE @strEmail_Adresse_SU  OR @strEmail_Adresse IS NULL)        
				AND	(Email_Dienstlich = @bEmail_Dienstlich OR @bEmail_Dienstlich IS NULL)
				AND	(Email_Privat = @bEmail_Privat OR @bEmail_Privat IS NULL)		
				AND	(Email_aktuell = @bEmail_aktuell OR @bEmail_aktuell IS NULL)

		RETURN
		END


   
   -- Es liegt kein regulärer Treffer vor - Alternativsuche starten
   ELSE

   BEGIN

		 IF @strEmail_Adresse IS NOT NULL
		    
			BEGIN
			          
				  IF (SELECT	COUNT(*) 
                      FROM		dbo.Emailadressen
                      WHERE		(Email_Adresse LIKE @strEmail_Adresse_ALT  OR @strEmail_Adresse IS NULL)) > 0


					  -- Die Alternativsuche brachte einen Treffer - Recordset laden
				      BEGIN   
                      SELECT	Email_ID, Email_Adresse, Email_Dienstlich, Email_Privat, Email_Aktuell,
								-1 AS Alternativtreffer, 0 AS Email_ID_neu, 0 AS PersEmail_ID_neu     
					  FROM		dbo.Emailadressen
				      WHERE		(Email_Adresse LIKE @strEmail_Adresse_ALT  OR @strEmail_Adresse IS NULL)
         	          RETURN
				      END

            
			-- Auch die Alternativsuche bringt kein Ergebnis ggf. neuen Datensatz
		    ELSE
            
			If @bEmail_anlegen <> 0
  
               BEGIN
                     
					 -- Variablen bereinigen
					 If @bEmail_Dienstlich IS NULL AND @bEmail_Privat IS NULL
					    SET @bEmail_Privat = 1

                     If @bEmail_aktuell IS NULL
					    SET @bEmail_aktuell = 1


                     SET @bEmail_Dienstlich = [dbo].[Null2Bit](@bEmail_Dienstlich) 
					 SET @bEmail_Privat = [dbo].[Null2Bit](@bEmail_Privat)


					 EXEC @intEmail_ID_neu = Prod_Insert_Emailadresse @strEmail_Adresse, @bEmail_Dienstlich, @bEmail_Privat, 0,
					                                                  @bEmail_aktuell, 0, 0, 0, NULL, @intBenutzer_ID, 0 


					 -- Ggf. die Verknüpfung zur Person herstellen // 04.03.2018
					 IF @intID > 0 AND @intVerknüpfungsart = 1
					    BEGIN
						EXEC @intPersEmail_ID_neu = Prod_Insert_PersEmail @intID, NULL, NULL, NULL, NULL, NULL, NULL, @intEmail_ID_neu, NULL, NULL, 0, NULL, @intBenutzer_ID, 0
						END

					 -- Ggf. die Verknüpfung zur Gemeinde herstellen // 04.03.2018
					 IF @intID > 0 AND @intVerknüpfungsart = 2
					    BEGIN
						EXEC @intPersEmail_ID_neu = Prod_Insert_PersEmail NULL, @intID, NULL, NULL, NULL, NULL, NULL, @intEmail_ID_neu, NULL, NULL, 0, NULL, @intBenutzer_ID, 0
						END

					 -- Ggf. die Verknüpfung zum Jugendring herstellen // 04.03.2018
					 IF @intID > 0 AND @intVerknüpfungsart = 3
					    BEGIN
						EXEC @intPersEmail_ID_neu = Prod_Insert_PersEmail NULL, NULL, @intID, NULL, NULL, NULL, NULL, @intEmail_ID_neu, NULL, NULL, 0, NULL, @intBenutzer_ID, 0
						END

					 -- Ggf. die Verknüpfung zum Verband / Erwachsenenverband herstellen // 04.03.2018
					 IF @intID > 0 AND @intVerknüpfungsart = 4
					    BEGIN
						EXEC @intPersEmail_ID_neu = Prod_Insert_PersEmail NULL, NULL, NULL, @intID, NULL, NULL, NULL, @intEmail_ID_neu, NULL, NULL, 0, NULL, @intBenutzer_ID, 0
						END

					 -- Ggf. die Verknüpfung zu einer Organisation herstellen // 04.03.2018
					 IF @intID > 0 AND @intVerknüpfungsart = 5
					    BEGIN
						EXEC @intPersEmail_ID_neu = Prod_Insert_PersEmail NULL, NULL, NULL, NULL, @intID, NULL, NULL, @intEmail_ID_neu, NULL, NULL, 0, NULL, @intBenutzer_ID, 0
						END

					 -- Ggf. die Verknüpfung zu einer Freizeit herstellen // 04.03.2018
					 IF @intID > 0 AND @intVerknüpfungsart = 6
					    BEGIN
						EXEC @intPersEmail_ID_neu = Prod_Insert_PersEmail NULL, NULL, NULL, NULL, NULL, @intID, NULL, @intEmail_ID_neu, NULL, NULL, 0, NULL, @intBenutzer_ID, 0
						END

					 -- Ggf. die Verknüpfung zu einer Datenbankeinstellung herstellen // 04.03.2018
					 IF @intID > 0 AND @intVerknüpfungsart = 7
					    BEGIN
						EXEC @intPersEmail_ID_neu = Prod_Insert_PersEmail NULL, NULL, NULL, NULL, NULL, NULL, @intID, @intEmail_ID_neu, NULL, NULL, 0, NULL, @intBenutzer_ID, 0
						END


					 -- Jetzt neu erstellten Datensatz als Recordset laden
					 SELECT	0 AS Alternativtreffer, @intEmail_ID_neu AS Email_ID_neu, @intPersEmail_ID_neu AS PersEmail_ID_neu

					 END
               
			   ELSE

			   BEGIN
                        
                     SELECT	Email_ID, Email_Adresse, Email_Dienstlich, Email_Privat, Email_Aktuell, 0 AS Email_ID_neu, 0 AS PersEmail_ID_neu
                     FROM	dbo.Emailadressen
                     WHERE	Email_ID=0

                     END 
			     END

			ELSE

			BEGIN

				  If @bEmail_anlegen <> 0
  
                     BEGIN

					 -- Variablen bereinigen
                     SET @bEmail_Dienstlich = [dbo].[Null2Bit](@bEmail_Dienstlich) 
					 SET @bEmail_Privat = [dbo].[Null2Bit](@bEmail_Privat)
					 SET @bEmail_aktuell = [dbo].[Null2Bit](@bEmail_aktuell)


					 EXEC @intEmail_ID_neu = Prod_Insert_Emailadresse @strEmail_Adresse, @bEmail_Dienstlich, @bEmail_Privat, 0,
					                                                  @bEmail_aktuell, 0, 0, 0, NULL, @intBenutzer_ID, 0 
                     

					 -- Ggf. die Verknüpfung zur Person herstellen // 04.03.2018
					 IF @intID > 0 AND @intVerknüpfungsart = 1
					    BEGIN
						EXEC @intPersEmail_ID_neu = Prod_Insert_PersEmail @intID, NULL, NULL, NULL, NULL, NULL, NULL, @intEmail_ID_neu, NULL, NULL, 0, NULL, @intBenutzer_ID, 0
						END

					 -- Ggf. die Verknüpfung zur Gemeinde herstellen // 04.03.2018
					 IF @intID > 0 AND @intVerknüpfungsart = 2
					    BEGIN
						EXEC @intPersEmail_ID_neu = Prod_Insert_PersEmail NULL, @intID, NULL, NULL, NULL, NULL, NULL, @intEmail_ID_neu, NULL, NULL, 0, NULL, @intBenutzer_ID, 0
						END

					 -- Ggf. die Verknüpfung zum Jugendring herstellen // 04.03.2018
					 IF @intID > 0 AND @intVerknüpfungsart = 3
					    BEGIN
						EXEC @intPersEmail_ID_neu = Prod_Insert_PersEmail NULL, NULL, @intID, NULL, NULL, NULL, NULL, @intEmail_ID_neu, NULL, NULL, 0, NULL, @intBenutzer_ID, 0
						END

					 -- Ggf. die Verknüpfung zum Verband / Erwachsenenverband herstellen // 04.03.2018
					 IF @intID > 0 AND @intVerknüpfungsart = 4
					    BEGIN
						EXEC @intPersEmail_ID_neu = Prod_Insert_PersEmail NULL, NULL, NULL, @intID, NULL, NULL, NULL, @intEmail_ID_neu, NULL, NULL, 0, NULL, @intBenutzer_ID, 0
						END

					 -- Ggf. die Verknüpfung zu einer Organisation herstellen // 04.03.2018
					 IF @intID > 0 AND @intVerknüpfungsart = 5
					    BEGIN
						EXEC @intPersEmail_ID_neu = Prod_Insert_PersEmail NULL, NULL, NULL, NULL, @intID, NULL, NULL, @intEmail_ID_neu, NULL, NULL, 0, NULL, @intBenutzer_ID, 0
						END

					 -- Ggf. die Verknüpfung zu einer Freizeit herstellen // 04.03.2018
					 IF @intID > 0 AND @intVerknüpfungsart = 6
					    BEGIN
						EXEC @intPersEmail_ID_neu = Prod_Insert_PersEmail NULL, NULL, NULL, NULL, NULL, @intID, NULL, @intEmail_ID_neu, NULL, NULL, 0, NULL, @intBenutzer_ID, 0
						END

					 -- Ggf. die Verknüpfung zu einer Datenbankeinstellung herstellen // 04.03.2018
					 IF @intID > 0 AND @intVerknüpfungsart = 7
					    BEGIN
						EXEC @intPersEmail_ID_neu = Prod_Insert_PersEmail NULL, NULL, NULL, NULL, NULL, NULL, @intID, @intEmail_ID_neu, NULL, NULL, 0, NULL, @intBenutzer_ID, 0
						END


					 -- Jetzt neu erstellten Adress-Datensatz als Recordset laden
					 SELECT 0 AS Alternativtreffer, @intEmail_ID_neu AS Email_ID_neu, @intPersEmail_ID_neu AS PersEmail_ID_neu

					 END

               
			   ELSE

			         BEGIN
                        
                     SELECT	Email_ID, Email_Adresse, Email_Dienstlich, Email_Privat, Email_Aktuell,
							0 AS Alternativtreffer, @intEmail_ID_neu AS Email_ID_neu, 0 AS PersEmail_ID_neu
                     FROM	dbo.Emailadressen
                     WHERE	Email_ID=0

                     END 

			     END


   END






RETURN 





GO
