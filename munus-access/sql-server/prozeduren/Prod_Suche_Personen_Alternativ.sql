USE [Munus]
GO
/****** Objekt:  StoredProcedure [dbo].[Prod_Suche_Personen_Alternativ]    Skriptdatum: 14.11.2026 23:19:07 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO


CREATE PROCEDURE [dbo].[Prod_Suche_Personen_Alternativ] 
           
		@intPers_ID				int				= NULL,
		@strPers_Vorname		nvarchar(50)	= NULL,
		@strPers_Nachname		nvarchar(50)	= NULL,
		@dPers_Geburtsdatum		date			= NULL,
		@intPers_Geschlecht		int				= NULL

AS





IF @strPers_Vorname IS NOT NULL AND @strPers_Nachname IS NOT NULL AND @dPers_Geburtsdatum IS NOT NULL

   BEGIN

   SELECT Pers_ID, Pers_Nachname, Pers_Vorname, Pers_Geburtsdatum, Pers_Geschlecht
		  
          FROM  [Personen]
		   
          WHERE	        (
		                Pers_Vorname LIKE [dbo].[Suchstring_Alternativ](@strPers_Vorname)        

		      AND		Pers_Nachname LIKE [dbo].[Suchstring_Alternativ](@strPers_Nachname)
        
		      AND		Pers_Geburtsdatum = @dPers_Geburtsdatum

		                )

				        OR

          				(

		                Pers_Vorname = @strPers_Vorname

		      AND		Pers_Geburtsdatum = @dPers_Geburtsdatum

				        )  


				        OR

          				(

		                Pers_Nachname = @strPers_Nachname

		      AND		Pers_Geburtsdatum = @dPers_Geburtsdatum

				        )  


				        OR

          				(

		                Pers_Nachname = @strPers_Nachname

		      AND		Pers_Vorname = @strPers_Vorname

				        )  

						OR

						(

		                Pers_Vorname = @strPers_Nachname

		      AND		Pers_Nachname = @strPers_Vorname 
        
		      AND		Pers_Geburtsdatum = @dPers_Geburtsdatum

		                )


   END

   ELSE

   BEGIN

   IF @strPers_Vorname IS NOT NULL AND @strPers_Nachname IS NOT NULL

      BEGIN

      IF object_id('tempdb.dbo.##Personensuche') IS NOT NULL
         DROP TABLE ##Personensuche

      SELECT Pers_ID, Pers_Nachname, Pers_Vorname, Pers_Geburtsdatum, Pers_Geschlecht
			 
			 INTO ##Personensuche
			   
             FROM  [Personen]
		   
             WHERE	        (
			 
			                Pers_Vorname LIKE [dbo].[Suchstring_Alternativ](@strPers_Vorname)        

		         AND		Pers_Nachname LIKE [dbo].[Suchstring_Alternativ](@strPers_Nachname)
				 
				            )

							OR

							(

			                Pers_Vorname = @strPers_Nachname

		         AND		Pers_Nachname = @strPers_Vorname
				 
				            )



             OPTION (RECOMPILE)   
       
	   END           

	   ELSE

	   BEGIN

	   IF @intPers_ID IS NOT NULL AND @strPers_Vorname IS NULL AND @strPers_Nachname IS NULL AND @dPers_Geburtsdatum IS NULL
	      
		  BEGIN
		  SELECT Pers_ID, Pers_Nachname, Pers_Vorname, Pers_Geburtsdatum, Pers_Geschlecht

		  FROM [Personen]
		  WHERE Pers_ID = 0
		  END


		  ELSE

		  BEGIN

	      SELECT Pers_ID, Pers_Nachname, Pers_Vorname, Pers_Geburtsdatum, Pers_Geschlecht
			     

				  
                 FROM  [Personen]
		         
                 WHERE	        (Pers_Vorname LIKE [dbo].[Suchstring_Alternativ](@strPers_Vorname) OR @strPers_Vorname IS NULL)        

		                        AND		(Pers_Nachname LIKE [dbo].[Suchstring_Alternativ](@strPers_Nachname) OR @strPers_Nachname IS NULL)
        
		                        AND		(Pers_Geburtsdatum = @dPers_Geburtsdatum OR @dPers_Geburtsdatum IS NULL)
			         
		                        AND		(Pers_Geschlecht = @intPers_Geschlecht OR @intPers_Geschlecht IS NULL)


			 END

	   END


   END









RETURN





GO
