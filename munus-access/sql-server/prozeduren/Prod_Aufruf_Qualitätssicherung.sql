USE [Munus]
GO
/****** Objekt:  StoredProcedure [dbo].[Prod_Aufruf_Qualitätssicherung]    Skriptdatum: 14.11.2026 23:19:07 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO



CREATE PROCEDURE [dbo].[Prod_Aufruf_Qualitätssicherung]
           
@intQS_Art		int	
	

AS





-- Doppelte Adressen 
IF	@intQS_Art = 1
	BEGIN

	SELECT		A.Adr_ID, A.Adr_Straße, A.Adr_Nr_von, A.Adr_Nr_bis, A.Adr_Buchstabe, A.Adr_PLZ, A.Adr_Ort, 
				A.Adr_Land, A.Adr_Zusatz, A.Adr_aktuell, A.Adr_Quelle, AU.Anzahl, A.Adr_Anlagedatum, 
				A.Adr_angelegt_durch, A.Adr_Letzte_Änderung, A.Adr_geändert_durch
	
	FROM		dbo.Adressen A
	
				INNER JOIN
			(	SELECT		*
				FROM	(	SELECT	A.Adr_ID, A.Adr_Straße, A.Adr_Nr_von, A.Adr_PLZ, A.Adr_Ort, A.Adr_Land, QSStrA.Anzahl
							
							FROM	dbo.Adressen A
									
									INNER JOIN							
								(	SELECT		Adr_Straße, Adr_Nr_von, Adr_PLZ, COUNT(Adr_Straße) AS Anzahl
									FROM		dbo.Adressen
									GROUP BY	Adr_Straße, Adr_PLZ, Adr_Nr_von
									HAVING		(COUNT(Adr_Straße) > 1)) AS QSStrA
									
									ON		QSStrA.Adr_Straße = A.Adr_Straße 
										AND QSStrA.Adr_Nr_von = A.Adr_Nr_von 
										AND	QSStrA.Adr_PLZ = A.Adr_PLZ) AS QSStr


				UNION
				SELECT		*
				FROM	(	SELECT	A.Adr_ID, A.Adr_Straße, A.Adr_Nr_von, A.Adr_PLZ, A.Adr_Ort, A.Adr_Land, 
									QSOA.Anzahl
							
							FROM	dbo.Adressen A
							
									INNER JOIN
									(	SELECT	Adr_PLZ + N' ' + Adr_Ort + N' ' + CAST(Adr_Nr_von AS char(20)) AS Adresse, Adr_ID FROM Adressen) AS QSO ON QSO.Adr_ID = A.Adr_ID 
									
									INNER JOIN
									(	SELECT		Adresse, COUNT(Adresse) AS Anzahl
										FROM		( SELECT Adr_PLZ + N' ' + Adr_Ort + N' ' + CAST(Adr_Nr_von AS char(20)) AS Adresse, Adr_ID FROM Adressen) AS ZR1
										GROUP BY	Adresse
										HAVING		(COUNT(Adresse) > 1)) AS QSOA ON QSO.Adresse = QSOA.Adresse

						) AS QSOrt

			)	AS AU ON AU.Adr_ID = A.Adr_ID
	
	ORDER BY A.Adr_PLZ, A.Adr_Straße, A.Adr_Ort, A.Adr_Nr_von

	END




-- Doppelte E-Mailadressen 
IF	@intQS_Art = 2
	BEGIN

	SELECT		E.Email_ID, E.Email_Adresse, E.Email_Dienstlich, E.Email_Privat, E.Email_VER, 
				E.Email_Aktuell, E.Email_Newslettersperre, E.Email_Sperre_Mitarbeiteraktualisierung, E.Email_Sperre_Geburtstagsmails
	
	FROM		dbo.Emailadressen E
	
				INNER JOIN
				(SELECT	Email_Adresse FROM dbo.Emailadressen GROUP BY Email_Adresse HAVING (COUNT(Email_ID) > 1)) AS EA ON EA.Email_Adresse = E.Email_Adresse
	
	ORDER BY	E.Email_Adresse, E.Email_ID

	END




-- Doppelte Rufnummern
IF	@intQS_Art = 3
	BEGIN

	SELECT	R.Tel_ID, R.Tel_Landesvorwahl, R.Tel_Vorwahl, R.Tel_Rufnummer, R.Tel_Durchwahl, 
			R.Tel_Dienstlich, R.Tel_Privat, R.Tel_Handy, R.Tel_Fax, R.Tel_Aktuell
	
	FROM	dbo.Rufnummern R 
	
			INNER JOIN
			(SELECT Tel_Rufnummer FROM dbo.Rufnummern GROUP BY Tel_Rufnummer HAVING (COUNT(Tel_ID) > 1)) AS RA ON R.Tel_Rufnummer = RA.Tel_Rufnummer
	
	ORDER BY R.Tel_Rufnummer, R.Tel_Vorwahl

	END



-- Adresse ohne Verknüpfung / Nulltreffer
IF	@intQS_Art = 4
	BEGIN
	SELECT		A.Adr_ID
	FROM		dbo.Adressen A 
				LEFT OUTER JOIN
                dbo.PersAdr PA ON A.Adr_ID = PA.Adr_ID
	GROUP BY	A.Adr_ID
	HAVING		COUNT(PA.PersAdr_ID) = 0 OR COUNT(PA.PersAdr_ID) IS NULL
	END


-- E-Mailadresse ohne Verknüpfung / Nulltreffer
IF	@intQS_Art = 5
	BEGIN
	SELECT		E.Email_ID
	FROM		dbo.Emailadressen E 
				LEFT OUTER JOIN
                dbo.PersEmail PE ON E.Email_ID = PE.Email_ID
	GROUP BY	E.Email_ID
	HAVING		COUNT(PE.PersEmail_ID) = 0 OR COUNT(PE.PersEmail_ID) IS NULL
	END


-- Rufnummer ohne Verknüpfung / Nulltreffer
IF	@intQS_Art = 6
	BEGIN
	SELECT		R.Tel_ID
	FROM		dbo.Rufnummern R 
				LEFT OUTER JOIN
                dbo.PersTel PT ON R.Tel_ID = PT.Tel_ID
	GROUP BY	R.Tel_ID
	HAVING		COUNT(PT.PersTel_ID) = 0 OR COUNT(PT.PersTel_ID) IS NULL
	END


-- Doppelte Adressverknüpfungen
IF	@intQS_Art = 7
	BEGIN

	SELECT		QSPA2.PersAdr_ID, P.Pers_ID, P.Pers_Nachname, P.Pers_Vorname, P.Pers_Geburtsdatum, A.Adr_ID, A.Adr_Straße, 
				A.Adr_Nr_von, A.Adr_Buchstabe, A.Adr_PLZ, A.Adr_Ort, QSPA1.Anzahl
	
	FROM		dbo.Adressen A 
	
				INNER JOIN
			(	SELECT	PersAdr_ID, Adr_ID, Pers_ID, CAST(Pers_ID AS varchar(20)) + N'-' + CAST(Adr_ID AS varchar(20)) AS Pers_ID_Adr_ID
				FROM	dbo.PersAdr) AS QSPA2 ON A.Adr_ID = QSPA2.Adr_ID 
			
			INNER JOIN
			(	SELECT		CAST(Pers_ID AS varchar(20)) + N'-' + CAST(Adr_ID AS varchar(20)) AS Pers_ID_Adr_ID, COUNT(CAST(Pers_ID AS varchar(20)) + N'-' + CAST(Adr_ID AS varchar(20))) AS Anzahl
				FROM		dbo.PersAdr
				GROUP BY	CAST(Pers_ID AS varchar(20)) + N'-' + CAST(Adr_ID AS varchar(20))
				HAVING		COUNT(CAST(Pers_ID AS varchar(20)) + N'-' + CAST(Adr_ID AS varchar(20))) > 1) AS QSPA1 ON QSPA2.Pers_ID_Adr_ID = QSPA1.Pers_ID_Adr_ID 
			
			INNER JOIN
			dbo.Personen P ON QSPA2.Pers_ID = P.Pers_ID

	END



-- Doppelte E-Mailverknüpfung
IF	@intQS_Art = 8
	BEGIN

	SELECT		QSPE2.PersEmail_ID, P.Pers_ID, P.Pers_Nachname, P.Pers_Vorname, P.Pers_Geburtsdatum, E.Email_ID, 
				E.Email_Adresse, E.Email_Dienstlich, E.Email_Privat, E.Email_Aktuell, QSPE1.Anzahl
	
	FROM		dbo.Emailadressen E
	
				INNER JOIN
			(	SELECT	PersEmail_ID, Email_ID, Pers_ID, CAST(Pers_ID AS varchar(20)) + N'-' + CAST(Email_ID AS varchar(20)) AS Pers_ID_Email_ID
				FROM	dbo.PersEmail) AS QSPE2 ON E.Email_ID = QSPE2.Email_ID 
			
			INNER JOIN
			(	SELECT		CAST(Pers_ID AS varchar(20)) + N'-' + CAST(Email_ID AS varchar(20)) AS Pers_ID_Email_ID, COUNT(CAST(Pers_ID AS varchar(20)) + N'-' + CAST(Email_ID AS varchar(20))) AS Anzahl
				FROM		dbo.PersEmail
				GROUP BY	CAST(Pers_ID AS varchar(20)) + N'-' + CAST(Email_ID AS varchar(20))
				HAVING		COUNT(CAST(Pers_ID AS varchar(20)) + N'-' + CAST(Email_ID AS varchar(20))) > 1) AS QSPE1 ON QSPE2.Pers_ID_Email_ID = QSPE1.Pers_ID_Email_ID 
			
			INNER JOIN
			dbo.Personen P ON QSPE2.Pers_ID = P.Pers_ID

	END


-- Doppelte Rufnummerverbindungen
IF	@intQS_Art = 9
	BEGIN

	SELECT		QSPR2.PersTel_ID, P.Pers_ID, P.Pers_Nachname, P.Pers_Vorname, P.Pers_Geburtsdatum, R.Tel_ID, 
				R.Tel_Landesvorwahl, R.Tel_Vorwahl, R.Tel_Rufnummer, QSPR1.Anzahl
	
	FROM		dbo.Rufnummern R
	
				INNER JOIN
			(	SELECT	PersTel_ID, Tel_ID, Pers_ID, CAST(Pers_ID AS varchar(20)) + N'-' + CAST(Tel_ID AS varchar(20)) AS Pers_ID_Tel_ID
				FROM	dbo.PersTel) AS QSPR2 ON R.Tel_ID = QSPR2.Tel_ID 
			
			INNER JOIN
			(	SELECT		CAST(Pers_ID AS varchar(20)) + N'-' + CAST(Tel_ID AS varchar(20)) AS Pers_ID_Tel_ID, COUNT(CAST(Pers_ID AS varchar(20)) + N'-' + CAST(Tel_ID AS varchar(20))) AS Anzahl
				FROM		dbo.PersTel
				GROUP BY	CAST(Pers_ID AS varchar(20)) + N'-' + CAST(Tel_ID AS varchar(20))
				HAVING		COUNT(CAST(Pers_ID AS varchar(20)) + N'-' + CAST(Tel_ID AS varchar(20))) > 1) AS QSPR1 ON QSPR2.Pers_ID_Tel_ID = QSPR1.Pers_ID_Tel_ID 
			
			INNER JOIN
			dbo.Personen P ON QSPR2.Pers_ID = P.Pers_ID

	END


-- Doppelte Geburtsdaten
IF	@intQS_Art = 10
	BEGIN

	SELECT		AnzGeb1.Pers_ID, Pers_Nachname, Pers_Vorname, Pers_Geburtsdatum, Adr_PLZ, Adr_Ort
	
	FROM	(	SELECT	P.Pers_ID, P.Pers_Nachname, P.Pers_Vorname, P.Pers_Geburtsdatum
				FROM	dbo.Personen P 
						
						INNER JOIN
						(	SELECT		Pers_Nachname AS Anzahl_Nachname, Pers_Geburtsdatum
							FROM		dbo.Personen P
							GROUP BY	Pers_Nachname, Pers_Geburtsdatum
							HAVING		(COUNT(Pers_Nachname) > 1) AND (COUNT(Pers_Geburtsdatum) > 1)) AS NN 
							ON P.Pers_Nachname = NN.Anzahl_Nachname AND P.Pers_Geburtsdatum = NN.Pers_Geburtsdatum
				
				WHERE		P.Pers_Zwilling = 0
						AND P.Pers_Status <> 300

			)	AS AnzGeb1

				LEFT OUTER JOIN
				dbo.Akt_Adresse(0, NULL) AS PA ON PA.Pers_ID = AnzGeb1.Pers_ID 
	
	UNION
	
	
	SELECT		AnzGeb2.Pers_ID, Pers_Nachname, Pers_Vorname, Pers_Geburtsdatum, Adr_PLZ, Adr_Ort
	
	FROM	(	SELECT	P.Pers_ID, P.Pers_Nachname, P.Pers_Vorname, P.Pers_Geburtsdatum
				FROM	dbo.Personen P 
				
						INNER JOIN
                        (	SELECT		Pers_Vorname AS Anzahl_Vorname, Pers_Geburtsdatum
							FROM		dbo.Personen P
							WHERE		Pers_Status <> 300
							GROUP BY	Pers_Vorname, Pers_Geburtsdatum
							HAVING		(COUNT(Pers_Vorname) > 1) AND (COUNT(Pers_Geburtsdatum) > 1)) AS VN
							ON P.Pers_Geburtsdatum = VN.Pers_Geburtsdatum AND P.Pers_Vorname = VN.Anzahl_Vorname
						
			)	AS AnzGeb2

				LEFT OUTER JOIN
				dbo.Akt_Adresse(0, NULL) AS PA ON PA.Pers_ID = AnzGeb2.Pers_ID 


	END



RETURN





GO
