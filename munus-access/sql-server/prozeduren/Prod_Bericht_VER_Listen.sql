USE [Munus]
GO
/****** Objekt:  StoredProcedure [dbo].[Prod_Bericht_VER_Listen]    Skriptdatum: 14.11.2026 23:19:07 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
-- Adresslisten eines Verbands (Reiter "Listen" im Verband Menü)
--   150 = Vorstand, 155 = Ehrenamtliche Mitarbeiter, 156 = nach Funktion (LIKE),
--   157 = Hauptamtliche Mitarbeiter, 158 = nach Arbeitsbereich
CREATE PROCEDURE [dbo].[Prod_Bericht_VER_Listen] 

@intVER_ID				int,
@intBericht				int,
@strPersVER_Funktion	nvarchar(50) = NULL

AS


DECLARE	@bVorstand			bit
DECLARE	@bHauptamtlich		bit
DECLARE	@strFunktion		nvarchar(50)
DECLARE	@strArbeitsbereich	nvarchar(50)


IF	@intBericht = 150
	SET @bVorstand = 1

IF	@intBericht = 155
	BEGIN
	SET @bVorstand		= 0
	SET @bHauptamtlich	= 0
	END

IF	@intBericht = 156
	SET @strFunktion = @strPersVER_Funktion

IF	@intBericht = 157
	SET @bHauptamtlich = 1

IF	@intBericht = 158
	SET @strArbeitsbereich = @strPersVER_Funktion


IF	@intBericht IN (150, 155, 156, 157, 158)

	BEGIN

	SELECT		V.VER_ID, VER_Name, 
				PersVER_ID, PersVER_Arbeitsbereich, PersVER_Funktion,
				P.Pers_ID, Pers_Nachname, Pers_Vorname, Pers_Geburtsdatum, 
				PA.Adr_ID, Adr_Straße, Adr_Nr_von, Adr_Buchstabe, Adr_PLZ, Adr_Ort,
				PT.Tel_ID, Tel_Vorwahl, Tel_Rufnummer,
				PE.PersEmail_ID, Email_Adresse,
				Gmd_ID, Gmd_Name, Gmd_Ort

	FROM		Verbände V

				INNER JOIN
				PersVER AS PV ON V.VER_ID = PV.VER_ID  

				INNER JOIN      
				Personen AS P ON PV.Pers_ID = P.Pers_ID 

				LEFT OUTER JOIN
				Akt_Adresse(0, NULL) AS PA ON PA.Pers_ID = P.Pers_ID  

				LEFT OUTER JOIN
				Akt_Rufnummer(0, NULL, 0) AS PT ON PT.Pers_ID = P.Pers_ID 

				LEFT OUTER JOIN
				Akt_Emailadresse(0, NULL, NULL, NULL) AS PE ON PE.Pers_ID = P.Pers_ID 

				LEFT OUTER JOIN
				Akt_Gemeinde(0) AS PG ON PG.Pers_ID = P.Pers_ID 

	WHERE		V.VER_ID = @intVER_ID 
			AND	PV.PersVER_inaktuell = 0 
			AND PV.PersVER_aktuell = 1 
			AND	(PV.PersVER_Vorstand = @bVorstand OR @bVorstand IS NULL)
			AND	(PV.PersVER_Hauptamtlich = @bHauptamtlich OR @bHauptamtlich IS NULL)
			AND	(PersVER_Funktion LIKE @strFunktion OR @strFunktion IS NULL)
			AND	(PersVER_Arbeitsbereich LIKE @strArbeitsbereich OR @strArbeitsbereich IS NULL)

	ORDER BY	Pers_Nachname, Pers_Vorname

	RETURN

	END


RETURN

GO
