USE [Munus]
GO
/****** Objekt:  StoredProcedure [dbo].[Prod_Insert_NLA_XML_IDs]    Skriptdatum: 14.11.2026 23:19:07 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO


CREATE PROCEDURE [dbo].[Prod_Insert_NLA_XML_IDs] 


@intNLA_ID					int,
@intBenutzer_ID			int			= NULL
           

AS

DECLARE @Email_Adresse varchar(150)
DECLARE	@Email_ID int



/*************************************************
 * Prüfung auf bereits vorhandene E-Mailadressen *
 *************************************************/

--Zuerst Prüfung, ob alle nötigen Felder der E-Mailadresse befüllt sind
IF (SELECT		COUNT(*)
    FROM		NLA_XML
    WHERE		NLA_ID = @intNLA_ID 
	      AND	Email_Adresse IS NOT NULL
		  AND	Email_Adresse <> ''
    ) > 0

	-- Die Felder sind befüllt - jetzt Prüfung, ob in der Tabelle E-Mailadresse genau eine E-Mailadresse mit identischen Daten ist
	BEGIN

	IF (
	   SELECT	COUNT(*)
	   FROM		NLA_XML NX
				RIGHT OUTER JOIN 
				Emailadressen E ON NX.Email_Adresse = E.Email_Adresse
	   WHERE	NX.NLA_ID = @intNLA_ID
	   ) = 1

	   BEGIN

	   UPDATE	NLA_XML 

	   SET		Email_ID = (	SELECT	E.Email_ID
								FROM	NLA_XML NX 
										RIGHT OUTER JOIN 
										Emailadressen E ON NX.Email_Adresse = E.Email_Adresse
								WHERE	NX.NLA_ID = @intNLA_ID)
                  
       WHERE	NLA_ID = @intNLA_ID

	   END

	   -- Es gibt entweder mehr passende E-Mailadressen oder keine mit identischen Daten
	   ELSE

	   -- Noch nicht vorhandene E-Mailadressen ergänzen
	   IF	(
			SELECT	COUNT(*)
			FROM	NLA_XML NX 
					RIGHT OUTER JOIN 
					Emailadressen E ON NX.Email_Adresse = E.Email_Adresse
			WHERE	NX.NLA_ID = @intNLA_ID
			) = 0

			BEGIN

			
			--E-Mailadresse 
			SET @Email_Adresse = (	SELECT	Email_Adresse
									FROM	NLA_XML
									WHERE	NLA_ID = @intNLA_ID)

			EXEC @Email_ID = Prod_Insert_Emailadresse @Email_Adresse, 0, 1, 0, 1, 0, 0, '', 'Automatisch aufgrund Anmeldung zum Newsletterabo erstellt', @intBenutzer_ID, 0



			UPDATE	NLA_XML

			SET		Email_ID = @Email_ID
                  
			WHERE	NLA_ID = @intNLA_ID

			END


	END



/*******************************
 * Ergänzung fehlender Verbands-IDs *
 *******************************/


--Zuerst Prüfung, ob es Newsletterabos gibt, bei denen keine VER_ID eingetragen ist
IF (SELECT	COUNT(*)
    FROM	NLA_XML
    WHERE	NLA_ID = @intNLA_ID AND	VER_ID = 0
   ) > 0


	-- Es gibt fehlende IDs - dann prüfen, ob es genau einen Newsletter mit der ID gibt
	BEGIN

	UPDATE	NLA_XML

	SET		VER_ID = COALESCE((	SELECT	NL.VER_ID
								FROM	NLA_XML NX 
										LEFT OUTER JOIN 
										Newsletter NL ON NX.NL_ID = NL.NL_ID
								WHERE	NX.NLA_ID = @intNLA_ID),0)
                  
	WHERE NLA_ID = @intNLA_ID AND VER_ID = 0

	END






RETURN






GO
