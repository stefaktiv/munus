USE [Munus]
GO
/****** Objekt:  StoredProcedure [dbo].[Prod_Bericht_Adresse_Listen]    Skriptdatum: 14.11.2026 23:19:07 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO




CREATE PROCEDURE [dbo].[Prod_Bericht_Adresse_Listen] 
           
@intID					int,
@intBericht				int,
@intVER_ID				int = 0,
@intBenutzer_ID			int = 0
		


AS  


DECLARE	@strVER_Anschrift		nvarchar(255)	= NULL


-- Fehler abfangen
IF 	@intVER_ID = 0
	RETURN

IF	@intBenutzer_ID = 0
	RETURN



-- Adressaufkleber / Adresskuvert für eine Gemeinde
IF	@intBericht = 102

	BEGIN

	--Die Absenderangabe des Verbands bestimmen
	SET	@strVER_Anschrift = (	SELECT	VER_Name + ', ' + DE_VER_Straße + ', ' + DE_VER_Ort
								FROM	Datenbankeinstellungen DE
										INNER JOIN
										Verbände G ON DE.DE_VER_ID = G.VER_ID
								WHERE	DE_VER_ID = @intVER_ID
							)

	--Die Adresse der Gemeinde ausgeben
	SELECT		G.Gmd_ID, GA.PersAdr_ID, Gmd_Name, Gmd_Ort, Gmd_Name AS Empfänger,
				Adr_Straße, Adr_Nr_von, Adr_Buchstabe, Adr_Zusatz, Adr_PLZ, Adr_Ort, Adr_Land
			   
	FROM		Gemeinden AS G
		
				LEFT OUTER JOIN
				Akt_Adresse_Gmd(0, NULL) AS GA ON GA.Gmd_ID = G.Gmd_ID

	WHERE		G.Gmd_ID = @intID
   
	RETURN

	END



-- Adressaufkleber / Adresskuvert für eine Organisation
IF	@intBericht = 181

	BEGIN

	--Die Absenderangabe des Verbands bestimmen
	SET	@strVER_Anschrift = (	SELECT	VER_Name + ', ' + DE_VER_Straße + ', ' + DE_VER_Ort
								FROM	Datenbankeinstellungen DE
										INNER JOIN
										Verbände G ON DE.DE_VER_ID = G.VER_ID
								WHERE	DE_VER_ID = @intVER_ID
							)

	--Die Adresse der Organisation ausgeben
	SELECT		O.Org_ID, OA.PersAdr_ID, Org_Name AS Empfänger,
				Adr_Straße, Adr_Nr_von, Adr_Buchstabe, Adr_Zusatz, Adr_PLZ, Adr_Ort, Adr_Land
			   
	FROM		Organisationen AS O
		
				LEFT OUTER JOIN
				Akt_Adresse_Org(0, NULL) AS OA ON OA.Org_ID = O.Org_ID

	WHERE		O.Org_ID = @intID
   
	RETURN

	END



-- Adressaufkleber / Adresskuvert für eine Person
IF	@intBericht = 303 OR @intBericht = 305

	BEGIN

	SELECT		P.Pers_ID, PA.PersAdr_ID, Pers_Nachname, Pers_Vorname, Kat_Klartext AS Pers_Geschlecht, 
				Adr_Straße, Adr_Nr_von, Adr_Buchstabe, Adr_Zusatz, Adr_PLZ, Adr_Ort, Adr_Land
			   
	FROM		dbo.Personen P
			
				LEFT OUTER JOIN
				dbo.Akt_Adresse(0, NULL) AS PA ON PA.Pers_ID = P.Pers_ID  

				LEFT OUTER JOIN
				dbo.Katalogwerte Kat	ON	Kat_Schlüssel = 23
										AND	Kat_Wert = P.Pers_Geschlecht

	WHERE		P.Pers_ID = @intID
   
	RETURN

	END



		

RETURN




GO
