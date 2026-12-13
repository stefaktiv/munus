USE [Munus]
GO
/****** Objekt:  StoredProcedure [dbo].[Prod_Suche_Rufnummer]    Skriptdatum: 14.11.2026 23:19:07 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO





CREATE PROCEDURE [dbo].[Prod_Suche_Rufnummer] 
           
		@intTel_ID				int					= NULL,
		@strTel_Landesvorwahl	nvarchar(10)		= NULL,
		@strTel_Vorwahl			nvarchar(10)		= NULL,
		@strTel_Rufnummer		nvarchar(10)		= NULL,
		@strTel_Durchwahl		nvarchar(10)		= NULL,
		@bTel_Dienstlich		bit					= NULL,
		@bTel_Privat			bit					= NULL,
		@bTel_Handy				bit					= NULL,
		@bTel_Fax				bit					= NULL,
		@bTel_aktuell			bit					= NULL,
		@intBenutzer_ID		int		= NULL,
		@intID					int					= 0,
		@intVerknüpfungsart		int					= 0,
		@bRufnummer_anlegen		bit					= 0



AS

DECLARE	@intPersTel_ID_neu		int					= 0
DECLARE	@intTel_ID_neu			int					= 0

DECLARE	@strTel_Landesvorwahl_SU	nvarchar(15)
DECLARE	@strTel_Vorwahl_SU			nvarchar(15)
DECLARE	@strTel_Rufnummer_SU		nvarchar(15)
DECLARE	@strTel_Durchwahl_SU		nvarchar(15)
DECLARE	@strTel_Landesvorwahl_ALT	nvarchar(15)
DECLARE	@strTel_Vorwahl_ALT			nvarchar(15)
DECLARE	@strTel_Rufnummer_ALT		nvarchar(15)
DECLARE	@strTel_Durchwahl_ALT		nvarchar(15)


SELECT	@strTel_Landesvorwahl_SU	=	[dbo].[Suchstring](@strTel_Landesvorwahl)
SELECT	@strTel_Vorwahl_SU			=	[dbo].[Suchstring](@strTel_Vorwahl)
SELECT	@strTel_Rufnummer_SU		=	[dbo].[Suchstring](@strTel_Rufnummer)
SELECT	@strTel_Durchwahl_SU		=	[dbo].[Suchstring](@strTel_Durchwahl)

SELECT	@strTel_Landesvorwahl_ALT	=	[dbo].[Suchstring_Alternativ](@strTel_Landesvorwahl)
SELECT	@strTel_Vorwahl_ALT			=	[dbo].[Suchstring_Alternativ](@strTel_Vorwahl)
SELECT	@strTel_Rufnummer_ALT		=	[dbo].[Suchstring_Alternativ](@strTel_Rufnummer)
SELECT	@strTel_Durchwahl_ALT		=	[dbo].[Suchstring_Alternativ](@strTel_Durchwahl)




-- Prüfen, ob ein regulärer Treffer erzielt werden kann
IF (	SELECT	COUNT(*) 
		FROM	dbo.Rufnummern
		WHERE		(Tel_ID = @intTel_ID OR @intTel_ID IS NULL)
				AND	(Tel_Landesvorwahl LIKE @strTel_Landesvorwahl_SU OR @strTel_Landesvorwahl IS NULL)        
				AND	(Tel_Vorwahl LIKE @strTel_Vorwahl_SU OR @strTel_Vorwahl IS NULL)        
				AND	(Tel_Rufnummer LIKE @strTel_Rufnummer_SU OR @strTel_Rufnummer IS NULL)        
				AND	(Tel_Durchwahl LIKE @strTel_Durchwahl_SU OR @strTel_Durchwahl IS NULL)        
				AND	(Tel_Dienstlich = @bTel_Dienstlich OR @bTel_Dienstlich IS NULL)
				AND	(Tel_Privat = @bTel_Privat OR @bTel_Privat IS NULL)		
				AND	(Tel_Handy = @bTel_Handy OR @bTel_Handy IS NULL)		
				AND	(Tel_Fax = @bTel_Fax OR @bTel_Fax IS NULL)		
				AND	(Tel_aktuell = @bTel_aktuell OR @bTel_aktuell IS NULL)) > 0
   
   
   -- Es liegt ein regulärer Treffer vor - entsprechendes Recordset laden
   BEGIN
         
         SELECT		Tel_ID, Tel_Landesvorwahl, Tel_Vorwahl, Tel_Rufnummer, Tel_Durchwahl, Tel_Dienstlich, Tel_Privat, Tel_Handy, Tel_Fax, Tel_aktuell,
					0 AS Alternativtreffer, @intTel_ID_neu AS Tel_ID_neu, 0 AS PersTel_ID_neu
			   
         FROM		dbo.Rufnummern
		   
         WHERE		(Tel_ID = @intTel_ID OR @intTel_ID IS NULL)
				AND	(Tel_Landesvorwahl LIKE @strTel_Landesvorwahl_SU OR @strTel_Landesvorwahl IS NULL)        
				AND	(Tel_Vorwahl LIKE @strTel_Vorwahl_SU OR @strTel_Vorwahl IS NULL)        
				AND	(Tel_Rufnummer LIKE @strTel_Rufnummer_SU OR @strTel_Rufnummer IS NULL)        
				AND	(Tel_Durchwahl LIKE @strTel_Durchwahl_SU OR @strTel_Durchwahl IS NULL)        
				AND	(Tel_Dienstlich = @bTel_Dienstlich OR @bTel_Dienstlich IS NULL)
				AND	(Tel_Privat = @bTel_Privat OR @bTel_Privat IS NULL)		
				AND	(Tel_Handy = @bTel_Handy OR @bTel_Handy IS NULL)		
				AND	(Tel_Fax = @bTel_Fax OR @bTel_Fax IS NULL)		
				AND	(Tel_aktuell = @bTel_aktuell OR @bTel_aktuell IS NULL)

		RETURN
		END

   
   -- Es liegt kein regulärer Treffer vor - Alternativsuche starten
   ELSE

   BEGIN

		 IF @strTel_Vorwahl IS NOT NULL AND @strTel_Rufnummer IS NOT NULL
		    
			BEGIN
			          
				  IF (SELECT	COUNT(*) 
                      FROM		dbo.Rufnummern
                      WHERE		(Tel_Vorwahl LIKE @strTel_Vorwahl_ALT OR @strTel_Vorwahl IS NULL)        
							AND	(Tel_Rufnummer LIKE @strTel_Rufnummer_ALT OR @strTel_Rufnummer IS NULL)) > 0
                      
				      
					  -- Es gibt einen Alternativtreffer - Recordset laden
					  BEGIN   
                      SELECT	Tel_ID, Tel_Landesvorwahl, Tel_Vorwahl, Tel_Rufnummer, Tel_Durchwahl, Tel_Dienstlich, Tel_Privat, Tel_Handy, Tel_Fax, Tel_aktuell,
								-1 AS Alternativtreffer, @intTel_ID_neu AS Tel_ID_neu
			          FROM		dbo.Rufnummern
				      WHERE		(Tel_Vorwahl LIKE @strTel_Vorwahl_ALT OR @strTel_Vorwahl IS NULL)        
							AND	(Tel_Rufnummer LIKE @strTel_Rufnummer_ALT OR @strTel_Rufnummer IS NULL)		              
         	          RETURN
				      END

            
			-- Auch die Alternativsuche bringt kein Ergebnis ggf. neuen Datensatz
		    ELSE

			If @bRufnummer_anlegen <> 0
  
               BEGIN
         
					 EXEC @intTel_ID_neu = Prod_Insert_Rufnummer @strTel_Landesvorwahl, @strTel_Vorwahl, @strTel_Rufnummer, @strTel_Durchwahl,
					                                             @bTel_Dienstlich, @bTel_Privat, @bTel_Handy, @bTel_Fax, @bTel_aktuell, NULL, @intBenutzer_ID, 0 


					 -- Ggf. die Verknüpfung zur Person herstellen // 04.03.2018
					 IF @intID > 0 AND @intVerknüpfungsart = 1
					    BEGIN
						EXEC @intPersTel_ID_neu = Prod_Insert_PersTel @intID, NULL, NULL, NULL, NULL, NULL, NULL, @intTel_ID_neu, NULL, NULL, 0, NULL, @intBenutzer_ID, 0
						END

					 -- Ggf. die Verknüpfung zur Gemeinde herstellen // 04.03.2018
					 IF @intID > 0 AND @intVerknüpfungsart = 2
					    BEGIN
						EXEC @intPersTel_ID_neu = Prod_Insert_PersTel NULL, @intID, NULL, NULL, NULL, NULL, NULL, @intTel_ID_neu, NULL, NULL, 0, NULL, @intBenutzer_ID, 0
						END

					 -- Ggf. die Verknüpfung zum Jugendring herstellen // 04.03.2018
					 IF @intID > 0 AND @intVerknüpfungsart = 3
					    BEGIN
						EXEC @intPersTel_ID_neu = Prod_Insert_PersTel NULL, NULL, @intID, NULL, NULL, NULL, NULL, @intTel_ID_neu, NULL, NULL, 0, NULL, @intBenutzer_ID, 0
						END

					 -- Ggf. die Verknüpfung zum Verband / Erwachsenenverband herstellen // 04.03.2018
					 IF @intID > 0 AND @intVerknüpfungsart = 4
					    BEGIN
						EXEC @intPersTel_ID_neu = Prod_Insert_PersTel NULL, NULL, NULL, @intID, NULL, NULL, NULL, @intTel_ID_neu, NULL, NULL, 0, NULL, @intBenutzer_ID, 0
						END

					 -- Ggf. die Verknüpfung zu einer Organisation herstellen // 04.03.2018
					 IF @intID > 0 AND @intVerknüpfungsart = 5
					    BEGIN
						EXEC @intPersTel_ID_neu = Prod_Insert_PersTel NULL, NULL, NULL, NULL, @intID, NULL, NULL, @intTel_ID_neu, NULL, NULL, 0, NULL, @intBenutzer_ID, 0
						END

					 -- Ggf. die Verknüpfung zu einer Freizeit herstellen // 04.03.2018
					 IF @intID > 0 AND @intVerknüpfungsart = 6
					    BEGIN
						EXEC @intPersTel_ID_neu = Prod_Insert_PersTel NULL, NULL, NULL, NULL, NULL, @intID, NULL, @intTel_ID_neu, NULL, NULL, 0, NULL, @intBenutzer_ID, 0
						END

					 -- Ggf. die Verknüpfung zu einer Datenbankeinstellung herstellen // 04.03.2018
					 IF @intID > 0 AND @intVerknüpfungsart = 7
					    BEGIN
						EXEC @intPersTel_ID_neu = Prod_Insert_PersTel NULL, NULL, NULL, NULL, NULL, NULL, @intID, @intTel_ID_neu, NULL, NULL, 0, NULL, @intBenutzer_ID, 0
						END


					 -- Jetzt neu erstellten Datensatz als Recordset laden
					 SELECT		0 AS Alternativtreffer, @intTel_ID_neu AS Tel_ID_neu, @intPersTel_ID_neu AS PersTel_ID_neu

					 END
               
			   ELSE

			   BEGIN
                        
                     SELECT Tel_ID, Tel_Landesvorwahl, Tel_Vorwahl, Tel_Rufnummer, Tel_Durchwahl, Tel_Dienstlich, Tel_Privat, Tel_Handy, Tel_Fax, Tel_aktuell,
							0 AS Alternativtreffer, @intTel_ID_neu AS Tel_ID_neu, 0 AS PersTel_ID_neu
                     FROM	Rufnummern
                     WHERE	Tel_ID=0

                     END 
			     END

			ELSE

			BEGIN

				  If @bRufnummer_anlegen <> 0
  
                     BEGIN

					 EXEC @intTel_ID_neu = Prod_Insert_Rufnummer @strTel_Landesvorwahl, @strTel_Vorwahl, @strTel_Rufnummer, @strTel_Durchwahl,
					                                             @bTel_Dienstlich, @bTel_Privat, @bTel_Handy, @bTel_Fax, @bTel_aktuell, NULL, @intBenutzer_ID, 0
                     

					 -- Ggf. die Verknüpfung zur Person herstellen // 04.03.2018
					 IF @intID > 0 AND @intVerknüpfungsart = 1
					    BEGIN
						EXEC @intPersTel_ID_neu = Prod_Insert_PersTel @intID, NULL, NULL, NULL, NULL, NULL, NULL, @intTel_ID_neu, NULL, NULL, 0, NULL, @intBenutzer_ID, 0
						END

					 -- Ggf. die Verknüpfung zur Gemeinde herstellen // 04.03.2018
					 IF @intID > 0 AND @intVerknüpfungsart = 2
					    BEGIN
						EXEC @intPersTel_ID_neu = Prod_Insert_PersTel NULL, @intID, NULL, NULL, NULL, NULL, NULL, @intTel_ID_neu, NULL, NULL, 0, NULL, @intBenutzer_ID, 0
						END

					 -- Ggf. die Verknüpfung zum Jugendring herstellen // 04.03.2018
					 IF @intID > 0 AND @intVerknüpfungsart = 3
					    BEGIN
						EXEC @intPersTel_ID_neu = Prod_Insert_PersTel NULL, NULL, @intID, NULL, NULL, NULL, NULL, @intTel_ID_neu, NULL, NULL, 0, NULL, @intBenutzer_ID, 0
						END

					 -- Ggf. die Verknüpfung zum Verband / Erwachsenenverband herstellen // 04.03.2018
					 IF @intID > 0 AND @intVerknüpfungsart = 4
					    BEGIN
						EXEC @intPersTel_ID_neu = Prod_Insert_PersTel NULL, NULL, NULL, @intID, NULL, NULL, NULL, @intTel_ID_neu, NULL, NULL, 0, NULL, @intBenutzer_ID, 0
						END

					 -- Ggf. die Verknüpfung zu einer Organisation herstellen // 04.03.2018
					 IF @intID > 0 AND @intVerknüpfungsart = 5
					    BEGIN
						EXEC @intPersTel_ID_neu = Prod_Insert_PersTel NULL, NULL, NULL, NULL, @intID, NULL, NULL, @intTel_ID_neu, NULL, NULL, 0, NULL, @intBenutzer_ID, 0
						END

					 -- Ggf. die Verknüpfung zu einer Freizeit herstellen // 04.03.2018
					 IF @intID > 0 AND @intVerknüpfungsart = 6
					    BEGIN
						EXEC @intPersTel_ID_neu = Prod_Insert_PersTel NULL, NULL, NULL, NULL, NULL, @intID, NULL, @intTel_ID_neu, NULL, NULL, 0, NULL, @intBenutzer_ID, 0
						END

					 -- Ggf. die Verknüpfung zu einer Datenbankeinstellung herstellen // 04.03.2018
					 IF @intID > 0 AND @intVerknüpfungsart = 7
					    BEGIN
						EXEC @intPersTel_ID_neu = Prod_Insert_PersTel NULL, NULL, NULL, NULL, NULL, NULL, @intID, @intTel_ID_neu, NULL, NULL, 0, NULL, @intBenutzer_ID, 0
						END

					 -- Jetzt neu erstellten Rufnummern-Datensatz als Recordset laden
					 SELECT		0 AS Alternativtreffer, @intTel_ID_neu AS Tel_ID_neu, @intPersTel_ID_neu AS PersTel_ID_neu
  				     
					 END
               
			   ELSE

			         BEGIN
                        
                     SELECT	Tel_ID, Tel_Landesvorwahl, Tel_Vorwahl, Tel_Rufnummer, Tel_Durchwahl, Tel_Dienstlich, Tel_Privat, Tel_Handy, Tel_Fax, Tel_aktuell,
							0 AS Alternativtreffer, @intTel_ID_neu AS Tel_ID_neu
                     
					 FROM	dbo.Rufnummern
                     
					 WHERE	Tel_ID=0

                     END 

			     END


   END






RETURN 






GO
