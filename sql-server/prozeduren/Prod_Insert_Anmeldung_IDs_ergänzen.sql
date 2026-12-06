USE [Munus]
GO
/****** Objekt:  StoredProcedure [dbo].[Prod_Insert_Anmeldung_IDs_ergänzen]    Skriptdatum: 14.11.2026 23:19:07 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

CREATE PROCEDURE [dbo].[Prod_Insert_Anmeldung_IDs_ergänzen] 


@intXML_ID				int
           

AS

/*****************************************
 * Prüfung auf bereits vorhandene Person *
 *****************************************/


--Zuerst Prüfung, ob alle nötigen Felder der Person befüllt sind
IF (	SELECT		COUNT(*)
		FROM		[dbo].[XML]
		WHERE		ID = @intXML_ID 
				AND XML_Nachname IS NOT NULL
				AND XML_Vorname IS NOT NULL
				AND XML_Geburtstag IS NOT NULL
				AND XML_Geschlecht IS NOT NULL
    ) > 0

	-- Die Felder sind befüllt - jetzt Prüfung, ob in der Tabelle Personen genau eine Person mit identischen Daten ist
	BEGIN

    IF (
    
	    SELECT	COUNT(*) 
        FROM	[dbo].[XML] X 
		
				RIGHT OUTER JOIN 
				Personen P ON		X.XML_Geburtstag	= P.Pers_Geburtsdatum 
								AND X.XML_Geschlecht	= P.Pers_Geschlecht 
								AND X.XML_Vorname		= P.Pers_Vorname 
								AND X.XML_Nachname		= P.Pers_Nachname
        WHERE        (X.ID = @intXML_ID)
        ) = 1

        -- Es gibt genau eine Person mit identischen Daten - dann deren ID übertragen
		BEGIN

        UPDATE	[dbo].[XML]
                   
        SET		Pers_ID = (	SELECT	P.Pers_ID
   				   
							FROM		[dbo].[XML] X 
		
							RIGHT OUTER JOIN 
							Personen P ON		X.XML_Geburtstag	= P.Pers_Geburtsdatum 
											AND X.XML_Geschlecht	= P.Pers_Geschlecht 
											AND X.XML_Vorname		= P.Pers_Vorname 
											AND X.XML_Nachname		= P.Pers_Nachname
							WHERE        (X.ID = @intXML_ID))
           
        WHERE	ID = @intXML_ID

        END

    END



/******************************************
 * Prüfung auf bereits vorhandene Adresse *
 ******************************************/

--Zuerst Prüfung, ob alle nötigen Felder der Adresse befüllt sind
IF (	SELECT		COUNT(*)
		FROM		[dbo].[XML] X
		WHERE		ID = @intXML_ID 
				AND XML_Straße IS NOT NULL
				AND XML_Straße <> ''
				AND XML_Nr_von IS NOT NULL
				AND XML_PLZ IS NOT NULL
				AND XML_PLZ <> ''
				AND XML_Ort IS NOT NULL
				AND XML_Ort <> ''
    ) > 0

	-- Die Felder sind befüllt - jetzt Prüfung, ob in der Tabelle Adressen genau eine Adresse mit identischen Daten ist
	BEGIN

	IF (

	   SELECT	COUNT(*)
       FROM		[dbo].[XML] X 
				RIGHT OUTER JOIN 
				Adressen A	ON		A.Adr_Straße					= X.XML_Straße 
								AND A.Adr_Nr_von					= X.XML_Nr_von
								AND coalesce(A.Adr_Nr_bis, 0)		= coalesce(X.XML_Nr_bis, 0) 
								AND coalesce(A.Adr_Buchstabe,'')	= coalesce(X.XML_Buchstabe, '')
								AND A.Adr_PLZ						= X.XML_PLZ
								AND A.Adr_Ort						= X.XML_Ort  
       WHERE	(ID = @intXML_ID)
       ) = 1

        -- Es gibt genau eine Adresse mit identischen Daten - dann deren ID übertragen
		BEGIN

        UPDATE	[dbo].[XML] 
                   
        SET		Adr_ID = (	SELECT	A.Adr_ID
							FROM	[dbo].[XML] X 
									RIGHT OUTER JOIN 
									Adressen A ON		A.Adr_Straße					= X.XML_Straße 
													AND A.Adr_Nr_von					= X.XML_Nr_von
													AND coalesce(A.Adr_Nr_bis, 0)		= coalesce(X.XML_Nr_bis, 0) 
													AND coalesce(A.Adr_Buchstabe,'')	= coalesce(X.XML_Buchstabe, '')
													AND A.Adr_PLZ = X.XML_PLZ
													AND A.Adr_Ort = X.XML_Ort  
							WHERE	(ID = @intXML_ID))
           
        WHERE	ID = @intXML_ID

		END

	END



/*************************************************
 * Prüfung auf bereits vorhandene E-Mailadressen *
 *************************************************/

--Zuerst Prüfung, ob alle nötigen Felder der E-Mailadresse befüllt sind
IF (	SELECT	COUNT(*)
		FROM	[dbo].[XML]
		WHERE	ID = @intXML_ID 
			AND XML_Emailadresse IS NOT NULL
			AND XML_Emailadresse <> ''
    ) > 0

	-- Die Felder sind befüllt - jetzt Prüfung, ob in der Tabelle E-Mailadresse genau eine E-Mailadresse mit identischen Daten ist
	BEGIN

	IF (
	   SELECT	COUNT(*)
	   FROM		[dbo].[XML] X 
				RIGHT OUTER JOIN 
				Emailadressen E		ON X.XML_Emailadresse = E.Email_Adresse
	   WHERE	ID = @intXML_ID
	   ) = 1

	   BEGIN

	   UPDATE	[dbo].[XML]

	   SET		Email_ID = (	SELECT E.Email_ID
								FROM	[dbo].[XML] X 
										RIGHT OUTER JOIN 
										Emailadressen E	ON	X.XML_Emailadresse = E.Email_Adresse
								WHERE	ID = @intXML_ID)
                  
       WHERE	ID = @intXML_ID 

	   END

	END



/*************************************************
 * Prüfung auf bereits vorhandene Telefonnummern *
 *************************************************/

--Zuerst Prüfung, ob alle nötigen Felder der Telefonnummer befüllt sind
IF (	SELECT		COUNT(*)
		FROM		[dbo].[XML]
		WHERE		ID = @intXML_ID 
				AND XML_Telefon IS NOT NULL
				AND XML_Telefon <> ''
    ) > 0

	-- Die Felder sind befüllt - jetzt Prüfung, ob in der Tabelle Rufnummern genau eine Rufnummer mit identischen Daten ist
	BEGIN

	IF (
	   SELECT	COUNT(*)
       FROM		[dbo].[XML] X 
				RIGHT OUTER JOIN 
				Rufnummern R	ON		X.XML_Telefon		= R.Tel_Rufnummer 
									AND X.XML_Tel_Vorwahl	= R.Tel_Vorwahl
	   WHERE	X.ID = @intXML_ID
	   ) = 1

	   BEGIN

	   UPDATE	[dbo].[XML]

	   SET		Tel_ID = (	SELECT	R.Tel_ID
							FROM	[dbo].[XML] X 
									RIGHT OUTER JOIN 
									Rufnummern  R ON		X.XML_Telefon		= R.Tel_Rufnummer 
														AND X.XML_Tel_Vorwahl	= R.Tel_Vorwahl
							WHERE	ID = @intXML_ID)
                  
       WHERE	ID = @intXML_ID 

	   END

	END



/**********************************************
 * Prüfung auf bereits vorhandene Handynummer *
 **********************************************/

--Zuerst Prüfung, ob alle nötigen Felder der Telefonnummer befüllt sind
IF (SELECT		COUNT(*)
    FROM		[dbo].[XML]
    WHERE		ID = @intXML_ID 
			AND XML_Handy IS NOT NULL
			AND XML_Handy <> ''
    ) > 0

	-- Die Felder sind befüllt - jetzt Prüfung, ob in der Tabelle Rufnummern genau eine Rufnummer mit identischen Daten ist
	BEGIN

	IF (
	   SELECT	COUNT(*)
       FROM		[dbo].[XML] X 
				RIGHT OUTER JOIN 
				Rufnummern R	ON		X.XML_Handy				= R.Tel_Rufnummer 
									AND X.XML_Handy_Vorwahl		= R.Tel_Vorwahl
	   WHERE	ID = @intXML_ID
	   ) = 1

	   BEGIN

	   UPDATE	[dbo].[XML]

	   SET		Handy_ID = (	SELECT	R.Tel_ID
								FROM	[dbo].[XML] X 
										RIGHT OUTER JOIN 
										Rufnummern R	ON		X.XML_Handy			= R.Tel_Rufnummer 
															AND X.XML_Handy_Vorwahl = R.Tel_Vorwahl
								WHERE	ID = @intXML_ID)
                  
       WHERE	ID = @intXML_ID 

	   END

	END




/********************************************
 * Prüfung auf bereits vorhandene Faxnummer *
 ********************************************/

--Zuerst Prüfung, ob alle nötigen Felder der Telefonnummer befüllt sind
IF (SELECT		COUNT(*)
    FROM		[dbo].[XML]
    WHERE		ID = @intXML_ID 
			AND XML_Fax IS NOT NULL
			AND XML_Fax <> ''
    ) > 0

	-- Die Felder sind befüllt - jetzt Prüfung, ob in der Tabelle Rufnummern genau eine Rufnummer mit identischen Daten ist
	BEGIN

	IF (
	   SELECT	COUNT(*)
       FROM		[dbo].[XML] X
				RIGHT OUTER JOIN 
				Rufnummern R	ON		X.XML_Fax			= R.Tel_Rufnummer 
									AND X.XML_Fax_Vorwahl	= R.Tel_Vorwahl
	   WHERE	ID = @intXML_ID
	   ) = 1

	   BEGIN

	   UPDATE	[dbo].[XML]

	   SET		Fax_ID = (	SELECT	R.Tel_ID
							FROM	[dbo].[XML] X
									RIGHT OUTER JOIN 
									Rufnummern R	ON		X.XML_Fax			= R.Tel_Rufnummer 
														AND X.XML_Fax_Vorwahl	= R.Tel_Vorwahl
							WHERE	ID = @intXML_ID)
                  
       WHERE	ID = @intXML_ID 

	   END

	END



/****************************************************
 * Prüfung auf bereits vorhandene Freizeitanmeldung *
 ****************************************************/

 --Zuerst Prüfung, ob sowohl eine Pers_ID als auch eine FZ_ID vorhanden ist
IF (SELECT		COUNT(*)
    FROM		[dbo].[XML]
    WHERE		ID = @intXML_ID 
			AND Pers_ID > 0
			AND XML_FZ_ID > 0
    ) > 0

	-- Die Felder sind befüllt - jetzt Prüfung, ob in der Tabelle PersFZ genau eine Anmeldung mit diesen Daten ist
	BEGIN
	
	IF (
	   SELECT	COUNT(*)
       FROM		[dbo].[XML] X 
				RIGHT OUTER JOIN 
				PersFZ PFZ	ON		X.Pers_ID	= PFZ.Pers_ID 
								AND	X.XML_FZ_ID	= PFZ.FZ_ID
       WHERE	ID = @intXML_ID
	   ) = 1

	   BEGIN

	   UPDATE	[dbo].[XML]

	   SET		PersFZ_ID = (	SELECT	PFZ.PersFZ_ID
								FROM	[dbo].[XML] X
										RIGHT OUTER JOIN 
										PersFZ PFZ	ON		X.Pers_ID	= PFZ.Pers_ID 
														AND	X.XML_FZ_ID	= PFZ.FZ_ID
								WHERE	ID = @intXML_ID)
		
		WHERE	ID = @intXML_ID

		END



	END




/************************************************
 * Prüfung ob ein Führungszeugnis benötigt wird *
 ************************************************/

  --Zuerst Prüfung, ob es sich um eine Mitarbeiteranmeldung handelt
IF (SELECT		COUNT(*)
    FROM		[dbo].[XML] X
    WHERE		XML_Status_Person >= 300 
			AND	ID = @intXML_ID
    ) > 0

	--Dann prüfen, ob für die Freizeit ein Führungszeugnis benötigt wird
	BEGIN

	IF(	SELECT	COUNT(*)
		FROM	[dbo].[XML] X
				RIGHT OUTER JOIN 
				Freizeiten F ON X.XML_FZ_ID = F.FZ_ID
		WHERE	ID = @intXML_ID AND FZ_Führungszeugnis_erforderlich = 1) > 0

		BEGIN

		--Jetzt prüfen, ob die ID der Person schon eingetragen ist - die Person ist dann bereits vorhanden
		IF (	SELECT	COUNT(*)
				FROM	[dbo].[XML] X
				WHERE	ID = @intXML_ID AND Pers_ID > 0) = 1
			
			BEGIN

			--Jetzt prüfen, ob die Person ein Führungszeugnis hat, das jünger als 5 Jahre ist und keinen relevanten Eintrag hat
			IF (	SELECT		COUNT(*)
					FROM		[dbo].[XML] X 
								RIGHT OUTER JOIN 
								Führungszeugnisse FÜ ON X.Pers_ID = FÜ.Pers_ID
					WHERE		ID = @intXML_ID 
							AND	DATEDIFF(dd, FÜZ_Ausstellungsdatum, GETDATE()) < 1825
							AND FÜZ_72a_Abs1_SGB_8 = 0) > 0

					
					--Führungszeugnis vorhanden
					BEGIN
					UPDATE	[dbo].[XML]
					SET		FÜZ_erforderlich = 0
					WHERE	ID = @intXML_ID
					END

					--Kein Führungszeugnis vorhanden
					ELSE
					
					BEGIN
					UPDATE	[dbo].[XML]
					SET		FÜZ_erforderlich = 1
					WHERE	ID = @intXML_ID
					END



			END

			--Person noch nicht vorhanden, aber Führungszeugnis wird benötigt = auf aktiv stellen
			ELSE

			BEGIN
			UPDATE	[dbo].[XML]
			SET		FÜZ_erforderlich = 1
			WHERE	ID = @intXML_ID
			END

		END
	END




/******************************
 * Erfolgsmeldung zurückgeben *
 ******************************/

SELECT 1 AS Erfolgsmeldung



RETURN






GO
