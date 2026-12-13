USE [Munus]
GO
/****** Objekt:  StoredProcedure [dbo].[Prod_Insert_NLA_XML_Abarbeitung]    Skriptdatum: 14.11.2026 23:19:07 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO


CREATE PROCEDURE [dbo].[Prod_Insert_NLA_XML_Abarbeitung] 


@intVER_ID					int,
@intBenutzer_ID			int		= NULL
           

AS

DECLARE @strAusgabe varchar(max)
DECLARE @intBearbeitet int


SET NOCOUNT on 


--** Zuerst die Anzahl der zu bearbeitenden E-Mailadressen ermitteln
SET @intBearbeitet = (	SELECT	COUNT(DISTINCT Email_Adresse)
						FROM	NLA_XML
						WHERE	NLA_abgearbeitet = 0)


-- *** 1. Die zu löschenden Newsletterabos bearbeiten ***

-- Alle früheren Newsletterabos auf inaktuell stellen
UPDATE		EmailNL

SET			EmailNL_inaktuell = 1, 
			EmailNL_inaktuell_seit = CONVERT(DATE, GETDATE())

FROM		EmailNL ENL
		
			INNER JOIN 
			Newsletter NL ON ENL.NL_ID = NL.NL_ID 
		
			INNER JOIN 
			NLA_XML NX ON ENL.Email_ID = NX.Email_ID

WHERE		NX.NL_ID = 0 
		AND	NX.NLA_abgearbeitet = 0 
		AND	NL.VER_ID = @intVER_ID



-- Jetzt alle erledigten Abos updaten
UPDATE		NLA_XML

SET			NLA_abgearbeitet = 1

FROM		EmailNL ENL

			INNER JOIN 
			Newsletter NL ON ENL.NL_ID = NL.NL_ID 
			
			INNER JOIN 
			NLA_XML NX ON ENL.Email_ID = NX.Email_ID

WHERE		NX.NL_ID = 0 
		AND	NX.NLA_abgearbeitet = 0 
		AND	NL.VER_ID = @intVER_ID



-- *** 2. Newsletterabos bearbeiten, die nicht mehr erneuert wurden ***

-- Alle Abos auf inaktuell stellen, deren E-Mailadressen erneuert wurden, bestehende Abos aber nicht erneuert wurden
UPDATE		EmailNL 

SET			EmailNL_inaktuell = 1, 
			EmailNL_inaktuell_seit = CONVERT(DATE, GETDATE())

FROM		EmailNL ENL

			INNER JOIN
			NLA_XML NX ON ENL.Email_ID = NX.Email_ID

WHERE		EmailNL_ID NOT IN (	SELECT		ENL.EmailNL_ID
								FROM		EmailNL ENL
											INNER JOIN 
											NLA_XML NX	ON	ENL.Email_ID = NX.Email_ID 
														AND	ENL.NL_ID = NX.NL_ID
								WHERE		NX.NLA_abgearbeitet = 0 
										AND NX.NL_ID > 0) AND
		
			NX.NLA_abgearbeitet = 0 
		AND NX.NL_ID > 0


-- Jetzt noch die Änderungen nachtragen
UPDATE		NLA_XML 

SET			NLA_abgearbeitet = 1

FROM		EmailNL ENL
			
			INNER JOIN 
			NLA_XML NX ON ENL.Email_ID = NX.Email_ID

WHERE		EmailNL_ID NOT IN (	SELECT		ENL.EmailNL_ID
								FROM		EmailNL ENL
										
											INNER JOIN 
											NLA_XML NX	ON	ENL.Email_ID = NX.Email_ID 
														AND ENL.NL_ID = NX.NL_ID
								WHERE		NX.NLA_abgearbeitet = 0 
										AND NX.NL_ID > 0) AND
		
			NLA_ID NOT IN (	SELECT		NX.NLA_ID
							FROM		EmailNL ENL
									
										RIGHT OUTER JOIN 
										NLA_XML NX	ON	ENL.Email_ID = NX.Email_ID 
													AND ENL.NL_ID = NX.NL_ID
							WHERE		NX.NLA_abgearbeitet = 0
									AND NX.NL_ID > 0 
									AND ENL.EmailNL_ID IS NULL) 
									
		AND	NX.NLA_abgearbeitet = 0 
		AND NX.NL_ID > 0



-- *** 3. Inaktive Newsletterabos bearbeiten, die wieder erneuert wurden ***

-- Alle Abos auf akutell stellen, die zuvor deaktiviert waren
UPDATE		EmailNL 

SET			EmailNL_inaktuell = 0, 
			EmailNL_inaktuell_seit = NULL

FROM		EmailNL ENL

			INNER JOIN 
			NLA_XML NX	ON	ENL.Email_ID = NX.Email_ID 
						AND ENL.NL_ID = NX.NL_ID

WHERE		ENL.EmailNL_inaktuell = 1 
		AND	NX.NLA_abgearbeitet = 0 
		AND NX.NL_ID > 0



-- *** 4. Bereits bestehende Newsletterabos ignorieren und auf erledigt stellen ***
UPDATE		NLA_XML

SET			NLA_abgearbeitet = 1

FROM		EmailNL ENL
		
			INNER JOIN 
			NLA_XML NX	ON	ENL.Email_ID = NX.Email_ID 
						AND ENL.NL_ID = NX.NL_ID

WHERE		NX.NL_ID > 0 
		AND	NX.NLA_abgearbeitet = 0 



-- *** 5. Neue Newsletterabos eintragen ***
INSERT INTO EmailNL (Email_ID, NL_ID,
                     EmailNL_inaktuell, EmailNL_inaktuell_seit, EmailNL_Anlagedatum, EmailNL_angelegt_durch, 
		    		 EmailNL_Letzte_Änderung, EmailNL_geändert_durch)

SELECT		Email_ID, NL_ID, 0, Null, CONVERT(DATE, GETDATE()), @intBenutzer_ID, CONVERT(DATE, GETDATE()), @intBenutzer_ID

FROM		NLA_XML

WHERE		Email_ID > 0 AND
			NL_ID > 0 AND
			NLA_abgearbeitet = 0



-- Jetzt noch die Abarbeitung eintragen -> entspricht Ziffer 4
UPDATE		NLA_XML

SET			NLA_abgearbeitet = 1

FROM		EmailNL ENL
		
			INNER JOIN 
			NLA_XML NX	ON	ENL.Email_ID = NX.Email_ID 
						AND ENL.NL_ID = NX.NL_ID

WHERE		NX.NL_ID > 0 
		AND	NX.NLA_abgearbeitet = 0 



RETURN @intBearbeitet






GO
