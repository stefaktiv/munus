USE [Munus]
GO
/****** Objekt:  StoredProcedure [dbo].[Prod_Aufruf_QR_Code]    Skriptdatum: 14.11.2026 23:19:07 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO




CREATE PROCEDURE [dbo].[Prod_Aufruf_QR_Code] 


@strEingabetext				NVARCHAR(MAX)	= '',
@intVersion_ID				INT				= 0,
@intMaske					INT				= 7,
@intMode_ID					INT				= 3,
@intErrorCorrectionLevelID	INT				= 1


AS


	DECLARE @intWert									INT

	DECLARE @strTemp_Ausgabe							NVARCHAR(MAX) = ''
	DECLARE @strTemp_Ausgabe_interleaved				NVARCHAR(MAX) = ''
	DECLARE	@strTemp_Ausgabe_Fehlerkorrektur			NVARCHAR(MAX) = ''
	DECLARE @strTemp_1									NVARCHAR(MAX) = ''
	DECLARE	@strFehlerkorrektur_Teilstring				NVARCHAR(MAX) = ''
	DECLARE	@strGetAlle									NVARCHAR(20)  = ''

	DECLARE @intAnzahl_Zeichen							INT
	DECLARE @intFehlende_Nullen							INT
	DECLARE @intZähler_Zeichen							INT
	DECLARE	@intZähler_Block							INT
	DECLARE	@intZähler_Wort								INT
	DECLARE	@intZähler_fortlaufend						INT
	DECLARE	@intZähler_Temp								INT
	DECLARE	@intFehlerkorrektur_Start					INT
	DECLARE	@intFehlerkorrektur_Ende					INT
	DECLARE @intAnzahlKoeffizientenMessage				INT
	DECLARE	@intKoeffizient								INT
	DECLARE	@intAlphaKoeffizient						INT
	DECLARE @intAntilog									INT
	DECLARE @intLogX									INT
	DECLARE @intLogY									INT
	DECLARE	@intPrüfwert								INT
	DECLARE @intGetAlle									INT
	DECLARE @intXOR										INT
	DECLARE	@intModulesToPack							INT

	DECLARE @intBlock									INT = 0

	DECLARe	@intTotalNumberOfDataCodewords				INT
	DECLARE	@intECCodewordsPerBlock						INT
	DECLARE	@intNumberOfBlocksInGroup1					INT
	DECLARE	@intNumberOfDataCodewordsInGroup1Blocks		INT
	DECLARE	@intNumberOfBlocksInGroup2					INT
	DECLARE	@intNumberOfDataCodewordsInGroup2Blocks		INT
	DECLARE @intCharacterCountIndicator					INT


	-- Variablen für die Erstellung der Grafik
	DECLARE	@intVersionWidth							INT
	DECLARE	@intZähler_X								INT
	DECLARE	@intZähler_Y								INT
	DECLARE @intInhalt									INT
	DECLARE	@intTemp_ID									INT
	DECLARE	@intTemp_X									INT
	DECLARE	@intTemp_Y									INT
	DECLARE	@intZeile									INT
	DECLARE	@intSpalteRechts							INT
	DECLARE	@intSpalteLinks								INT
	DECLARE	@bRechteSpalte								BIT
	DECLARE	@bNachOben									BIT
	DECLARE @bFertig									BIT
	DECLARE @bFertig2									BIT
	DECLARE	@strBitMaske								NVARCHAR(1)
	DECLARE @strVersionInfo								NVARCHAR(18)
	DECLARE	@strFormatInformation						NVARCHAR(15)






SET NOCOUNT ON



-- **********************************************************
-- **********************************************************
-- ******* Temporäre Tabellen vorbereiten           *********
-- **********************************************************
-- **********************************************************

IF	OBJECT_ID('tempdb..##tQR_Versionsinfo') IS NULL
	BEGIN

	CREATE TABLE ##tQR_Versionsinfo		(
										tQR_ID									INT PRIMARY KEY NOT NULL IDENTITY(1,1),  
										VersionID								INT,
										ModeID									INT,
										ErrorCorrectionLevelID					INT,
										ModulesToPack							INT,		
										Coord1									INT,		
										Coord2									INT,		
										Coord3									INT,		
										Coord4									INT,		
										Coord5									INT,		
										Coord6									INT,
										Coord7									INT,
										TotalNumberOfDataCodewords				INT,
										ECCodewordsPerBlock						INT,
										NumberOfBlocksInGroup1					INT,
										NumberOfDataCodewordsInGroup1Blocks 	INT,
										NumberOfBlocksInGroup2					INT,
										NumberOfDataCodewordsInGroup2Blocks		INT,
										Maximale_Zeichenzahl					INT,
										CharacterCountIndicator					INT,
										VersionWidth							INT,
										VersionInfo								NVARCHAR(20),
										FormatInformation						NVARCHAR(20)
										)


	INSERT INTO	##tQR_Versionsinfo

	SELECT		VersionID,
				ModeID,
				ErrorCorrectionLevelID,
				ModulesToPack,							
				Coord1,									
				Coord2,									
				Coord3,									
				Coord4,									
				Coord5,									
				Coord6,									
				Coord7,									
				TotalNumberOfDataCodewords,				
				ECCodewordsPerBlock,					
				NumberOfBlocksInGroup1,					
				NumberOfDataCodewordsInGroup1Blocks,	
				NumberOfBlocksInGroup2,					
				NumberOfDataCodewordsInGroup2Blocks,	
				Maximale_Zeichenzahl,					
				CharacterCountIndicator,
				VersionWidth,
				VersionInfo,
				FormatInformation
	FROM		[Zentraldateien].[dbo].[QR_Versionsinformationen]
	WHERE		ModeID					=	@intMode_ID
			AND	ErrorCorrectionLevelID	=	@intErrorCorrectionLevelID	

	END




IF	(OBJECT_ID('tempdb..##tLogs') IS NULL) OR (OBJECT_ID('tempdb..##tAntilog') IS NULL)
	BEGIN

	CREATE TABLE ##tLogs		(LogID		INT PRIMARY KEY NOT NULL, [Log] INT NOT NULL)
	CREATE TABLE ##tAntilog		(AntilogID	INT PRIMARY KEY NOT NULL, [Antilog] INT NOT NULL)

	SET @intAntilog				= 1
	SET @intZähler_fortlaufend	= 1

	INSERT INTO ##tLogs VALUES (0, @intZähler_fortlaufend)
	INSERT INTO ##tAntilog VALUES (0, @intAntilog)


	WHILE	@intZähler_fortlaufend <= 255
			BEGIN

			SET @intAntilog = @intAntilog * 2

			IF	@intAntilog >= 256
				SET @intAntilog = @intAntilog ^ 285

			INSERT INTO ##tLogs		VALUES	(@intAntilog, @intZähler_fortlaufend)
			INSERT INTO ##tAntilog	VALUES	(@intZähler_fortlaufend, @intAntilog)
			INSERT INTO ##tAntilog	VALUES	(@intZähler_fortlaufend + 255, @intAntilog)

			SET @intZähler_fortlaufend = @intZähler_fortlaufend + 1
			END 

	SET @intAntilog				= 0
	SET @intZähler_fortlaufend	= 0

	END





-- **********************************************************
-- **********************************************************
-- ******* Teil reiner QR-Code ohne Fehlerkorrektur *********
-- **********************************************************
-- **********************************************************



-- 1. Bestimmt die kleine Version des QR-Codes, die für den übergebenen Text mit der Fehlerkorrektur Q = 25 % und dem Modus Byte = Unicode-Text möglich ist
SET		@intAnzahl_Zeichen	=	LEN(@strEingabetext)

SELECT	@intVersion_ID	=	(	SELECT	MIN(VersionID) 
									FROM	##tQR_Versionsinfo	
									WHERE	Maximale_Zeichenzahl	>=	@intAnzahl_Zeichen
								)



-- 2. Anhand der festgestellten Version des QR-Codes werden die zugehörigen Parameter geladen
SELECT	@intTotalNumberOfDataCodewords			=	ISNULL(TotalNumberOfDataCodewords, 0), 
		@intECCodewordsPerBlock					=	ISNULL(ECCodewordsPerBlock, 0),
		@intNumberOfBlocksInGroup1				=	ISNULL(NumberOfBlocksInGroup1, 0), 
		@intNumberOfDataCodewordsInGroup1Blocks	=	ISNULL(NumberOfDataCodewordsInGroup1Blocks, 0), 
		@intNumberOfBlocksInGroup2				=	ISNULL(NumberOfBlocksInGroup2, 0), 
		@intNumberOfDataCodewordsInGroup2Blocks	=	ISNULL(NumberOfDataCodewordsInGroup2Blocks, 0), 
		@intCharacterCountIndicator				=	ISNULL(CharacterCountIndicator, 0),
		@intModulesToPack						=	ISNULL(ModulesToPack, 0),
		@intVersionWidth						=	ISNULL(VersionWidth, 0),
		@strVersionInfo							=	ISNULL(VersionInfo, ''),
		@strFormatInformation					=	ISNULL(FormatInformation, 0)
FROM	##tQR_Versionsinfo
WHERE	VersionID = @intVersion_ID




-- 3. Es wird die Kodierung gesetzt - hier kommt der sog. "ModeIndicator" ins Spiel

-- 0001 = Nummerisch / nur Zahlen
IF	@intMode_ID = 1
	SET @strTemp_Ausgabe = @strTemp_Ausgabe + '0001'

-- 0010 = Alphanumerisch / Zahlen und Großbuchstaben
IF	@intMode_ID = 2
	SET @strTemp_Ausgabe = @strTemp_Ausgabe + '0010'

-- 0100 = Byte / Unicode - alle Zeichen (wird als Standard verwendet)
IF	@intMode_ID = 3
	SET @strTemp_Ausgabe = @strTemp_Ausgabe + '0100'



-- 4. Die Anzahl der Zeichen wird als Binärwert benötigt
SET @strTemp_1 = dbo.Dezimal_zu_Binär(@intAnzahl_Zeichen)

-- Feststellen, ob und wie viele vorangestellte Nullen fehlen
SET @intFehlende_Nullen = @intCharacterCountIndicator - LEN(@strTemp_1)

-- Jetzt müssen die vorangestellten Nullen ergänzt werden und die Anzahl der Zeichen wird übergeben
SET @strTemp_Ausgabe = @strTemp_Ausgabe + REPLICATE('0', @intFehlende_Nullen) + @strTemp_1


-- 5. Der eigentliche Text wird in Binärwerte umgewandelt. Jeder Buchstabe wird dabei 8-stellig ausgegeben
SET @strTemp_Ausgabe = @strTemp_Ausgabe + dbo.Text_zu_Binär(@strEingabetext)


-- 6. Feststellen, wie viele Nullen des zwischenzeitlich zusammengestellten Gesamtstrings zu einem 8er-Block fehlen
--    sog. Terminator anhängen = um ein bis vier Nullen ergänzen
SET @intFehlende_Nullen = 0 
SET @intFehlende_Nullen = LEN(@strTemp_Ausgabe) % 8

IF	@intFehlende_Nullen <= 4
	BEGIN
	SELECT @strTemp_Ausgabe = @strTemp_Ausgabe + REPLICATE('0', @intFehlende_Nullen)
	END

	ELSE

	BEGIN
	SELECT @strTemp_Ausgabe = @strTemp_Ausgabe + '0000'
	END


-- 7. Jetzt nochmal auf ein Vielfaches von 8 auffüllen
-- TODO: Prüfen, ob Ziffer 6 und 7 nicht zusammengefasst werden können
SET @intFehlende_Nullen = 0 
SET @intFehlende_Nullen = LEN(@strTemp_Ausgabe) % 8
SELECT @strTemp_Ausgabe = @strTemp_Ausgabe + REPLICATE('0', @intFehlende_Nullen)



-- 8. Jetzt kommt der Wert lngTotalNumberOfDataCodewords ins Spiel, der anhand der Größe des Feldes sowie des Levels
--    der Fehlerkorrektur festgestellt wird
--    Die verfügbare Zeichenzahl wird jetzt abwechselnd mit 236 und 17 aufgefüllt
WHILE	LEN(@strTemp_Ausgabe) < @intTotalNumberOfDataCodewords * 8

		BEGIN
		SELECT @strTemp_Ausgabe = @strTemp_Ausgabe + '11101100'

		IF	LEN(@strTemp_Ausgabe) >= @intTotalNumberOfDataCodewords * 8
			BREAK

		SELECT @strTemp_Ausgabe = @strTemp_Ausgabe + '00010001'

		END


-- 9. Der fertige Ausgabecode wird noch zur Sicherheit um Leerzeichen rechts und links beschnitten
--    Dieser Schritt ist im Vorlagecode vorhanden - eigentlich aber unnötig
SELECT @strTemp_Ausgabe = LTRIM(RTRIM(@strTemp_Ausgabe))


-- **********************************************************
-- *****************  Verschachtelter Text  *****************
-- **********************************************************

-- 10. Codewoertermatrix erstellen
DECLARE @intCodewoerterMatrix TABLE ([Block] INT, [Wort] INT, [Wert] INT)


-- Zählschleifen zurücksetzen
SET @intZähler_Block = 1
SET @intZähler_Wort = 1
SET @intZähler_fortlaufend = 1


IF	@intNumberOfDataCodewordsInGroup2Blocks = 0
	SET @intZähler_fortlaufend = @intNumberOfDataCodewordsInGroup1Blocks

IF	@intNumberOfDataCodewordsInGroup2Blocks <> 0
	SET @intZähler_fortlaufend = @intNumberOfDataCodewordsInGroup2Blocks



--Die erforderlichen Werte der Matrix erstellen
WHILE	@intZähler_Block <= @intNumberOfBlocksInGroup1 + @intNumberOfBlocksInGroup2
		BEGIN
		
		SET @intZähler_Wort = 1

		WHILE	@intZähler_Wort <= @intZähler_fortlaufend
				BEGIN
				INSERT INTO @intCodewoerterMatrix VALUES(@intZähler_Block, @intZähler_Wort, NULL)
				SET @intZähler_Wort = @intZähler_Wort + 1
				END

		SET @intZähler_Block = @intZähler_Block + 1
		END



-- Zählschleifen zurücksetzen
SET @intZähler_Block = 1
SET @intZähler_Wort = 1
SET @intZähler_fortlaufend = 1



-- Jetzt die Matrix befüllen
IF	@intNumberOfDataCodewordsInGroup2Blocks <> 0
	BEGIN


	WHILE	@intZähler_Wort <= @intNumberOfDataCodewordsInGroup2Blocks
			BEGIN
			
			SET @intZähler_Block = 1

			WHILE	@intZähler_Block <= @intNumberOfBlocksInGroup1 + @intNumberOfBlocksInGroup2
					BEGIN

					UPDATE		@intCodewoerterMatrix
					SET			Wert = 0
					WHERE		[Block] =	@intZähler_Block
							AND	[Wort]	=	@intZähler_Wort

					SET @intZähler_Block = @intZähler_Block + 1
					END

			SET @intZähler_Wort = @intZähler_Wort + 1
			END


	-- Zählschleifen zurücksetzen
	SET @intZähler_Block = 1
	SET @intZähler_Wort = 1
	SET @intZähler_fortlaufend = 1


	WHILE	@intZähler_Block <= @intNumberOfBlocksInGroup1
			BEGIN

			SET @intZähler_Wort = 1

			WHILE	@intZähler_Wort <= @intNumberOfDataCodewordsInGroup1Blocks
					BEGIN

					UPDATE		@intCodewoerterMatrix
					SET			Wert = @intZähler_fortlaufend
					WHERE		[Block] =	@intZähler_Block
							AND	[Wort]	=	@intZähler_Wort

					SET @intZähler_fortlaufend = @intZähler_fortlaufend + 1
					SET @intZähler_Wort = @intZähler_Wort + 1
					END

			SET @intZähler_Block = @intZähler_Block + 1
			END


	-- Zählschleifen zurücksetzen
	SET @intZähler_Block = @intNumberOfBlocksInGroup1 + 1
	SET @intZähler_Wort = 1

	WHILE	@intZähler_Block <= @intNumberOfBlocksInGroup1 + @intNumberOfBlocksInGroup2
			BEGIN

			SET @intZähler_Wort = 1

			WHILE	@intZähler_Wort <= @intNumberOfDataCodewordsInGroup2Blocks
					BEGIN

					UPDATE		@intCodewoerterMatrix
					SET			Wert = @intZähler_fortlaufend
					WHERE		[Block] =	@intZähler_Block
							AND	[Wort]	=	@intZähler_Wort

					SET @intZähler_fortlaufend = @intZähler_fortlaufend + 1
					SET @intZähler_Wort = @intZähler_Wort + 1
					END

			SET @intZähler_Block = @intZähler_Block + 1
			END


	END


IF	@intNumberOfDataCodewordsInGroup2Blocks = 0
	BEGIN


	WHILE	@intZähler_Wort <= @intNumberOfDataCodewordsInGroup1Blocks
			BEGIN
			
			SET @intZähler_Block = 1

			WHILE	@intZähler_Block <= @intNumberOfBlocksInGroup1
					BEGIN

					UPDATE		@intCodewoerterMatrix
					SET			Wert = 0
					WHERE		[Block] =	@intZähler_Block
							AND	[Wort]	=	@intZähler_Wort

					SET @intZähler_Block = @intZähler_Block + 1
					END

			SET @intZähler_Wort = @intZähler_Wort + 1
			END


	-- Zählschleifen zurücksetzen
	SET @intZähler_Block = 1
	SET @intZähler_Wort = 1

	WHILE	@intZähler_Block <= @intNumberOfBlocksInGroup1
			BEGIN

			SET @intZähler_Wort = 1

			WHILE	@intZähler_Wort <= @intNumberOfDataCodewordsInGroup1Blocks
					BEGIN

					UPDATE		@intCodewoerterMatrix
					SET			Wert = @intZähler_fortlaufend
					WHERE		[Block] =	@intZähler_Block
							AND	[Wort]	=	@intZähler_Wort

					SET @intZähler_fortlaufend = @intZähler_fortlaufend + 1
					SET @intZähler_Wort = @intZähler_Wort + 1
					END

			SET @intZähler_Block = @intZähler_Block + 1
			END



	END



-- 11. Verschachtelten Code erstellen
If	@intNumberOfDataCodewordsInGroup2Blocks = 0
	SET @intZähler_Temp = @intNumberOfDataCodewordsInGroup1Blocks

If	@intNumberOfDataCodewordsInGroup2Blocks <> 0
	SET @intZähler_Temp = @intNumberOfDataCodewordsInGroup2Blocks



-- Variablen zurücksetzen
SET @intZähler_Wort = 1
SET @strTemp_1 = ''


WHILE	@intZähler_Wort <= @intZähler_Temp

		BEGIN

		SET @intZähler_Block = 1

		WHILE	@intZähler_Block <=  @intNumberOfBlocksInGroup1 + @intNumberOfBlocksInGroup2
				BEGIN
				SET @intWert = 0
				SET @intWert =	(	SELECT		ISNULL(Wert, 0) AS Wert 
									FROM 		@intCodewoerterMatrix
									WHERE		[Block] =	@intZähler_Block
											AND	[Wort]	=	@intZähler_Wort
								)


				IF	@intWert <> 0
					BEGIN
					SET @strTemp_1 =  @strTemp_1 + SUBSTRING(@strTemp_Ausgabe, (@intWert * 8) - 7, 8)
					END
				
				SET @intZähler_Block = @intZähler_Block + 1
				END

		SET @intZähler_Wort = @intZähler_Wort + 1
		END

	

SET @strTemp_Ausgabe_interleaved = @strTemp_1




-- **************************************************************
-- *****************  Code für Fehlerkorrektur  *****************
-- **************************************************************


-- 12. Fehlerkorrekturmatrix erstellen
DECLARE @intFehlerkorrekturMatrix TABLE ([Block] INT, [Wort] INT, [Wert] INT)

-- Zählschleifen zurücksetzen
SET @intZähler_Block = 1
SET @intZähler_Wort = 1
SET @intZähler_fortlaufend = 1



--Die erforderlichen Werte der Matrix erstellen
WHILE	@intZähler_Block <= @intNumberOfBlocksInGroup1 + @intNumberOfBlocksInGroup2
		BEGIN
		
		SET @intZähler_Wort = 1

		WHILE	@intZähler_Wort <= @intECCodewordsPerBlock
				BEGIN
				INSERT INTO @intFehlerkorrekturMatrix VALUES(@intZähler_Block, @intZähler_Wort, @intZähler_fortlaufend)
				SET @intZähler_fortlaufend = @intZähler_fortlaufend + 1
				SET @intZähler_Wort = @intZähler_Wort + 1
				END

		SET @intZähler_Block = @intZähler_Block + 1
		END



-- 13. Variablen und Datenfelder definieren und zurücksetzen
SET @intFehlerkorrektur_Start = 1
SET @intFehlerkorrektur_Ende = @intNumberOfDataCodewordsInGroup1Blocks * 8
SET @intBlock = 0





-- Die Variable leeren, die anschließend Schritt für Schritt befüllt wird
SET @strFehlerkorrektur_Teilstring = ''



-- 14. Wiederholungsschleife, bis alle Blöcke beider Gruppen abgearbeitet sind
WHILE	@intBlock < @intNumberOfBlocksInGroup1 + @intNumberOfBlocksInGroup2

		BEGIN

		SET @intAnzahlKoeffizientenMessage = 1

		
		-- 15. Blöcke der ersten Gruppe bearbeiten
		IF	@intBlock < @intNumberOfBlocksInGroup1
			BEGIN

			
			-- Temporäre Tabelle für die Blöcke erstellen
			IF	OBJECT_ID('tempdb..#tMessagePolynomial') IS NULL
				BEGIN
				CREATE TABLE #tMessagePolynomial		([KoeffizientenMessage] INT PRIMARY KEY, [Zahlenwert] INT)
				END



			-- 16. Durchlaufschleife in 8er-Schritten
			WHILE	@intFehlerkorrektur_Start <= @intFehlerkorrektur_Ende
					BEGIN

					-- Variablen zurücksetzen
					SET @intWert = 0
					SET @strTemp_1 = ''

					-- Jetzt einen Teilstring in der Länge von 8 Zeichen holen
					SET @strTemp_1 = SUBSTRING(@strTemp_Ausgabe, @intFehlerkorrektur_Start, 8)

					-- Der Teilstring wird in einen Dezimalwert umgerechnet
					SELECT @intWert = dbo.Binär_zu_Dezimal(@strTemp_1)
					
					-- Jetzt den ermittelten Wert in die temporäre Tabelle eintragen
					INSERT INTO #tMessagePolynomial VALUES(@intAnzahlKoeffizientenMessage, @intWert)
					
					SET	@intAnzahlKoeffizientenMessage = @intAnzahlKoeffizientenMessage + 1
					SET @intFehlerkorrektur_Start = @intFehlerkorrektur_Start + 8
					END

			
			-- 17: Anhand der Anzahl der Blöcke die Stringlänge berechnen, die durchlaufen werden muss
			IF	@intBlock	= @intNumberOfBlocksInGroup1 - 1
				SET @intFehlerkorrektur_Ende = @intFehlerkorrektur_Ende + ( @intNumberOfDataCodewordsInGroup2Blocks * 8 )

			IF	@intBlock	<> @intNumberOfBlocksInGroup1 - 1
				SET @intFehlerkorrektur_Ende = @intFehlerkorrektur_Ende + ( @intNumberOfDataCodewordsInGroup1Blocks * 8 )


			END


		-- 18: Blöcke der weiteren Gruppen bearbeiten
		IF	@intBlock >= @intNumberOfBlocksInGroup1
			BEGIN

			-- 19. Durchlaufschleife in 8er-Schritten
			WHILE	@intFehlerkorrektur_Start <= @intFehlerkorrektur_Ende
					BEGIN

					-- Variablen zurücksetzen
					SET @intWert = 0
					SET @strTemp_1 = ''

					-- Jetzt einen Teilstring in der Länge von 8 Zeichen holen
					SET @strTemp_1 = SUBSTRING(@strTemp_Ausgabe, @intFehlerkorrektur_Start, 8)

					-- Der Teilstring wird in einen Dezimalwert umgerechnet
					SELECT @intWert = dbo.Binär_zu_Dezimal(@strTemp_1)
					
					-- Jetzt den ermittelten Wert in die temporäre Tabelle eintragen
					INSERT INTO #tMessagePolynomial VALUES(@intAnzahlKoeffizientenMessage, @intWert)
					
					SET	@intAnzahlKoeffizientenMessage = @intAnzahlKoeffizientenMessage + 1
					SET @intFehlerkorrektur_Start = @intFehlerkorrektur_Start + 8
					END

			
			SET @intFehlerkorrektur_Ende = @intFehlerkorrektur_Ende + ( @intNumberOfDataCodewordsInGroup2Blocks * 8 )

			END


		-- 19. Auf den Wert der tatsächlich vorhandenen Werte anpassen	
		SET @intAnzahlKoeffizientenMessage = @intAnzahlKoeffizientenMessage - 1



		-- In der Vorlage werden alle zuvor ermittelten Werte in die Variable msg_out übertragen
		DECLARE @tmsg_out TABLE ([ID] INT PRIMARY KEY, [Zahlenwert] INT)


		-- Die leere Variable @tmsg_out mit 3000 Werten erstellen
		SET @intZähler_fortlaufend = 0

		WHILE	@intZähler_fortlaufend <= 3000
				BEGIN

				INSERT INTO @tmsg_out VALUES (@intZähler_fortlaufend, 0)

				SET @intZähler_fortlaufend = @intZähler_fortlaufend + 1
				END



		-- 21: Überträgt in die Ausgabevariable die Zahlenwerte der einzelnen Koeffizientennachrichten
		SET @intZähler_fortlaufend = 0

		WHILE	@intZähler_fortlaufend <= (@intAnzahlKoeffizientenMessage - 1)
				BEGIN

				UPDATE	@tmsg_out
				SET		Zahlenwert	=	(	SELECT	Zahlenwert 
											FROM	#tMessagePolynomial 
											WHERE	KoeffizientenMessage = (@intZähler_fortlaufend + 1)
										)
				WHERE	ID = @intZähler_fortlaufend

				SET @intZähler_fortlaufend = @intZähler_fortlaufend + 1
				END
		

		-- 22. In der Vorlage werden die gerade geschriebenen Werte jetzt wieder einzeln geholt
		-- TODO: prüfen, ob die Schritte nicht zusammengefasst werden können
		SET @intZähler_fortlaufend = 0

		WHILE	@intZähler_fortlaufend <= (@intAnzahlKoeffizientenMessage - 1)
				BEGIN

				SELECT	@intKoeffizient =	(	SELECT	Zahlenwert
												FROM	@tmsg_out
												WHERE	ID = @intZähler_fortlaufend
											)


				-- 23. Weitere Berechnung nur, falls der Wert des Koeffizienten nicht 0 ist
				IF	@intKoeffizient <> 0
					BEGIN
					
					SET @intZähler_Temp = 0
					

					-- 24. Durchlaufschleife bis die Anzahl der benötigten Codewörter durchlaufen ist
					WHILE	@intZähler_Temp <= @intECCodewordsPerBlock
							BEGIN

							SELECT	@intAlphaKoeffizient	=  (	SELECT		Alphakoeffizient
																	FROM		[Zentraldateien].[dbo].[QR_Generator_Polynomial] 
																	WHERE		ECCodewordsPerBlock = @intECCodewordsPerBlock
																			AND	Koeffizientnummer = (@intZähler_Temp + 1)
																)

							IF	@intAlphaKoeffizient = 0
								BEGIN
								SET @intAntilog = 0 
								END
								ELSE
								BEGIN

								-- 25. Die Log- und Antilog-Werte bestimmen
								SELECT	@intLogX		=	(	SELECT [Log]		FROM ##tLogs		WHERE LogID		= @intAlphaKoeffizient )
								SELECT	@intLogY		=	(	SELECT [Log]		FROM ##tLogs		WHERE LogID		= @intKoeffizient )
								SELECT	@intAntilog		=	(	SELECT [Antilog]	FROM ##tAntilog		WHERE AntilogID = @intLogX + @intLogY)


--								SELECT	@intLogX		=	(	SELECT [Log] FROM [Zentraldateien].[dbo].[QR_Logs] WHERE LogID = @intAlphaKoeffizient )
--								SELECT	@intLogY		=	(	SELECT [Log] FROM [Zentraldateien].[dbo].[QR_Logs] WHERE LogID = @intKoeffizient )
--								SELECT	@intAntilog		=	(	SELECT [Antilog] FROM [Zentraldateien].[dbo].[QR_Antilogs] WHERE AntilogID = @intLogX + @intLogY)

								END
							
							
							-- 26. XOR-Abgleich
							SET @intPrüfwert = 0
							SET @intPrüfwert = ( SELECT Zahlenwert FROM @tmsg_out WHERE ID = (@intZähler_fortlaufend + @intZähler_Temp))
							SET @intXOR = 0
							SET @intXOR =	@intPrüfwert ^ @intAntilog

							UPDATE	@tmsg_out
							SET		Zahlenwert	=	@intXOR
							WHERE	ID = (@intZähler_fortlaufend + @intZähler_Temp)

							SET @intZähler_Temp = @intZähler_Temp + 1
							END

					END




				SET @intZähler_fortlaufend = @intZähler_fortlaufend + 1
				END

		

		-- 27. Jetzt eine neue Schleife aufmachen und Werte in @tmsg_out übernehmen
		SET @intZähler_fortlaufend = 0

		WHILE	@intZähler_fortlaufend <= (@intAnzahlKoeffizientenMessage - 1)
				BEGIN

				SET @intPrüfwert = 0
				SET @intPrüfwert = ( SELECT Zahlenwert FROM #tMessagePolynomial WHERE KoeffizientenMessage = (@intZähler_fortlaufend + 1))

				UPDATE	@tmsg_out
				SET		Zahlenwert	=	@intPrüfwert
				WHERE	ID = @intZähler_fortlaufend

				SET @intZähler_fortlaufend = @intZähler_fortlaufend + 1
				END



		--28. Jetzt die abschließende Schleife der Vorlageroutine "Fehlerkorrekturcode" aufmachen
		SET @intZähler_fortlaufend = 1

		WHILE	@intZähler_fortlaufend <= @intECCodewordsPerBlock
				BEGIN

				SET @intGetAlle = 0
				SET @strGetAlle = ''


				-- 29. Den zu konvertierenden Wert aus der Rückgabe holen und zu binär umrechnen
				SET @intGetAlle = (	SELECT Zahlenwert FROM @tmsg_out WHERE ID = (@intAnzahlKoeffizientenMessage - 1) + @intZähler_fortlaufend )
				SET @strGetAlle = dbo.Dezimal_zu_Binär(@intGetAlle)


				-- 30. Feststellen, ob und wie viele vorangestellte Nullen für einen 8er-Block fehlen
				SET @intFehlende_Nullen = 8 - LEN(@strGetAlle)
					
				-- Jetzt müssen die vorangestellten Nullen ergänzt werden
				SET @strGetAlle = REPLICATE('0', @intFehlende_Nullen) + @strGetAlle

				-- 31. Der zusammengesetzte berechnete Wert wird in die Rückgabevariable geschrieben
				SET @strFehlerkorrektur_Teilstring = @strFehlerkorrektur_Teilstring + @strGetAlle

				SET @intZähler_fortlaufend = @intZähler_fortlaufend + 1
				END

		

		DELETE FROM @tmsg_out
		DELETE FROM #tMessagePolynomial

		SET @intBlock = @intBlock + 1
		END






--32. Aus diesem Wert wird der Rückgabewert ermittelt
SET @intZähler_Wort	= 1


WHILE	@intZähler_Wort <= @intECCodewordsPerBlock
		BEGIN

		SET @intZähler_Block = 1

		WHILE	@intZähler_Block <= (@intNumberOfBlocksInGroup1 + @intNumberOfBlocksInGroup2)
				BEGIN

				SET @intWert = (	SELECT		Wert 
									FROM		@intFehlerkorrekturMatrix 
									WHERE		[Block] = @intZähler_Block
											AND	[Wort] = @intZähler_Wort
								)

				IF	@intWert <> 0
					BEGIN
					SET @strTemp_Ausgabe_Fehlerkorrektur = @strTemp_Ausgabe_Fehlerkorrektur + SUBSTRING(@strFehlerkorrektur_Teilstring, (@intWert * 8) -7, 8)
					END


				SET @intZähler_Block = @intZähler_Block + 1
				END


		SET @intZähler_Wort = @intZähler_Wort + 1
		END




--SELECT @strTemp_Ausgabe AS QR_ohne_Fehlerkorrektur


--Rückgabe des fertig berechneten und zusammengesetzten QR-Codes
SET @strTemp_Ausgabe = @strTemp_Ausgabe_interleaved + @strTemp_Ausgabe_Fehlerkorrektur 


-- Feststellen, ob und wie viele Zeichen für die Länge der zu befüllenden Module fehlen
SET @intFehlende_Nullen = @intModulesToPack - LEN(@strTemp_Ausgabe)

-- Jetzt müssen die fehlende Werte mit 1 aufgefüllt werden
SET @strTemp_Ausgabe = @strTemp_Ausgabe + REPLICATE('1', @intFehlende_Nullen)

-- Letzter Schritt: Ausgabe des Ergebnisses
--SELECT	@strTemp_Ausgabe AS Fertiger_QR_Code




-- ******* Hier kommt der Teil der Vorlage, in dem die Grafik zusammengestellt wird ********
-- *****************************************************************************************
-- *****************************************************************************************
-- *****************************************************************************************
-- *****************************************************************************************
-- *****************************************************************************************
-- *****************************************************************************************
-- *****************************************************************************************







DECLARE @tMaske TABLE ([Spalte] INT, [Zeile] INT, [bolQRBild] BIT, [strMaske] NVARCHAR(10), [Bildpunkt] INT)

SET @intZähler_Y = 1
SET @intZähler_fortlaufend = 0


--2. füllt die Datenfelder mit Standardwerten
WHILE	@intZähler_Y <= @intVersionWidth
		BEGIN

		SET @intZähler_X = 1

		WHILE	@intZähler_X <= @intVersionWidth
				BEGIN
				SET @intZähler_fortlaufend = @intZähler_fortlaufend + 1

				INSERT INTO @tMaske VALUES(@intZähler_X, @intZähler_Y, -1, CONVERT(NVARCHAR, ((@intZähler_fortlaufend % 2) * -1)), 0)

				SET @intZähler_X = @intZähler_X + 1
				END


		SET @intZähler_Y = @intZähler_Y + 1
		END

	
--3. Lädt die Maske 7 in die gesamte Matrix
SET @intZähler_Y = 1

WHILE	@intZähler_Y <= @intVersionWidth
		BEGIN

		SET @intZähler_X = 1

		WHILE	@intZähler_X <= @intVersionWidth
				BEGIN

				UPDATE	@tMaske
				SET		strMaske = ((((@intZähler_Y - 1) + (@intZähler_X - 1)) % 2) + (((@intZähler_Y - 1) * (@intZähler_X - 1)) % 3)) % 2
				WHERE		Spalte = @intZähler_X
						AND Zeile = @intZähler_Y

				SET @intZähler_X = @intZähler_X + 1
				END


		SET @intZähler_Y = @intZähler_Y + 1
		END


--4. Erzeugt eine temporäre Tabelle und fügt die Werte des Positionsmusters in die Tabelle ein
--   Das Positionsmuster hat eine Fläche von 7x7 = 49 Punkten
DECLARE @tPositionsmuster TABLE ([ID] INT IDENTITY(1, 1) PRIMARY KEY, [Wert] INT)

INSERT INTO @tPositionsmuster VALUES	(1), (1), (1), (1), (1), (1), (1), 
										(1), (0), (0), (0), (0), (0), (1), 
										(1), (0), (1), (1), (1), (0), (1), 
										(1), (0), (1), (1), (1), (0), (1), 
										(1), (0), (1), (1), (1), (0), (1), 
										(1), (0), (0), (0), (0), (0), (1), 
										(1), (1), (1), (1), (1), (1), (1)


	
--5. Jetzt werden die drei Positionsmuster in der Maske eingefügt
SET @intZähler_X = 1
SET @intZähler_fortlaufend = 1

WHILE	@intZähler_X <= 7
		BEGIN

		SET @intZähler_Y = 1
			
		WHILE	@intZähler_Y <= 7
				BEGIN

				SET @intInhalt = (	SELECT Wert FROM @tPositionsmuster WHERE [ID] = @intZähler_fortlaufend )

				-- Das Positionsmuster sieht einen Wert vor
				IF	@intInhalt = 1
					BEGIN
						
					-- Positionsmuster links oben
					UPDATE	@tMaske 
					SET		bolQRBild = 0,
							strMaske = ''
					WHERE		[Spalte] = @intZähler_X
							AND [Zeile] = @intZähler_Y

					-- Positionsmuster rechts oben
					UPDATE	@tMaske 
					SET		bolQRBild = 0,
							strMaske = ''
					WHERE		[Spalte] = (@intVersionWidth - 7 + @intZähler_X)
							AND [Zeile] = (@intZähler_Y)

					-- Positionsmuster links unten
					UPDATE	@tMaske 
					SET		bolQRBild = 0,
							strMaske = ''
					WHERE		[Spalte] = @intZähler_X
							AND [Zeile] = (@intVersionWidth - 7 + @intZähler_Y)


					END

					-- Das Positonsmuster sieht keinen Wert vor
					ELSE

					BEGIN
												
					-- Positionsmuster links oben
					UPDATE	@tMaske 
					SET		bolQRBild = -1,
							strMaske = ''
					WHERE		[Spalte] = @intZähler_X
							AND [Zeile] = @intZähler_Y

					-- Positionsmuster rechts oben
					UPDATE	@tMaske 
					SET		bolQRBild = -1,
							strMaske = ''
					WHERE		[Spalte] = (@intVersionWidth - 7 + @intZähler_X)
							AND [Zeile] = (@intZähler_Y)

					-- Positionsmuster links unten
					UPDATE	@tMaske 
					SET		bolQRBild = -1,
							strMaske = ''
					WHERE		[Spalte] = @intZähler_X
							AND [Zeile] = (@intVersionWidth - 7 + @intZähler_Y)
					END


				SET @intZähler_fortlaufend = @intZähler_fortlaufend + 1
				SET @intZähler_Y = @intZähler_Y + 1
				END


		SET @intZähler_X = @intZähler_X + 1
		END


--6. Jetzt wird das horizontale und vertikale Timing Pattern eingefügt
SET @intZähler_fortlaufend = 10

WHILE	@intZähler_fortlaufend <= (@intVersionWidth - 7)
		BEGIN

		IF	@intZähler_fortlaufend % 2 = 0
			BEGIN

			UPDATE		@tMaske 
			SET			bolQRBild = 0,
						strMaske = ''
			WHERE		[Spalte] = @intZähler_fortlaufend - 1
					AND [Zeile] = 7

			UPDATE		@tMaske 
			SET			bolQRBild = 0,
						strMaske = ''
			WHERE		[Spalte] = 7
					AND [Zeile] = @intZähler_fortlaufend - 1

			END

			ELSE
				
			BEGIN

			UPDATE		@tMaske 
			SET			bolQRBild = -1,
						strMaske = ''
			WHERE		[Spalte] = @intZähler_fortlaufend - 1
					AND [Zeile] = 7

			UPDATE		@tMaske 
			SET			bolQRBild = -1,
						strMaske = ''
			WHERE		[Spalte] = 7
					AND [Zeile] = @intZähler_fortlaufend - 1

			END

		SET @intZähler_fortlaufend = @intZähler_fortlaufend + 1
		END


--7. Neben dem linken unteren Positionsmuster wird rechts und oben ein reserviertes BIT platziert
UPDATE		@tMaske 
SET			bolQRBild = 0
WHERE		[Spalte] = 9
		AND [Zeile] = @intVersionWidth -7

UPDATE		@tMaske 
SET			strMaske = ''
WHERE		[Spalte] = @intVersionWidth -7
		AND [Zeile] = 9


--8. Wenn die Version 7 oder größer ist, dann muss die Versionsinformation in die Maske eingearbeitet werden
--   Die Versionsinfo wurde zu Beginn aus der Tabelle QR_Versionen geholt und hat immer 18 Zeichen Länge
IF	@intVersion_ID >= 7
	BEGIN

	SET @intZähler_fortlaufend = 1
	SET @intZähler_Y = 1

	WHILE	@intZähler_Y <= 6
			BEGIN
				
			SET @intZähler_X = 1

			WHILE	@intZähler_X <= 3
					BEGIN
					IF	SUBSTRING(@strVersionInfo, @intZähler_fortlaufend, 1) = '1'
						BEGIN
						UPDATE		@tMaske 
						SET			bolQRBild = 0,
									strMaske = ''
						WHERE		[Spalte] = @intVersionWidth - 11 + @intZähler_X
								AND [Zeile] = @intZähler_Y

						UPDATE		@tMaske 
						SET			bolQRBild = 0,
									strMaske = ''
						WHERE		[Spalte] = @intZähler_Y
								AND [Zeile] = @intVersionWidth - 11 + @intZähler_X
                
						SET @intZähler_fortlaufend = @intZähler_fortlaufend + 1
						END

						ELSE

						BEGIN


						UPDATE		@tMaske 
						SET			bolQRBild = -1,
									strMaske = ''
						WHERE		[Spalte] = @intVersionWidth - 11 + @intZähler_X
								AND [Zeile] = @intZähler_Y

						UPDATE		@tMaske 
						SET			bolQRBild = -1,
									strMaske = ''
						WHERE		[Spalte] = @intZähler_Y
								AND [Zeile] = @intVersionWidth - 11 + @intZähler_X

						SET @intZähler_fortlaufend = @intZähler_fortlaufend + 1
						END


					SET @intZähler_X =  @intZähler_X + 1
					END

			
			SET @intZähler_Y = @intZähler_Y + 1
			END


	END


--9. Jetzt müssen noch Bereiche in der Maske geleert werden
SET @intZähler_fortlaufend = 1
	

--Horizontale Linie über bzw. unter den Alignment Patterns leeren und als belegt markieren
--Vertikale Linie neben den Alignment Patterns leeren und als belegt markieren
--Vertikale Linie für Formatinformationen als belegt markieren
WHILE	@intZähler_fortlaufend <= 8
		BEGIN

		UPDATE		@tMaske 
		SET			bolQRBild = -1,
					strMaske = ''
		WHERE		[Spalte] = @intZähler_fortlaufend
				AND [Zeile] = 8

		UPDATE		@tMaske 
		SET			bolQRBild = -1,
					strMaske = ''
		WHERE		[Spalte] = 8
				AND [Zeile] = @intZähler_fortlaufend


		UPDATE		@tMaske 
		SET			bolQRBild = -1,
					strMaske = ''
		WHERE		[Spalte] = @intZähler_fortlaufend
				AND [Zeile] = @intVersionWidth - 7			


		UPDATE		@tMaske 
		SET			bolQRBild = -1,
					strMaske = ''
		WHERE		[Spalte] = @intVersionWidth - 7
				AND [Zeile] = @intZähler_fortlaufend


		UPDATE		@tMaske 
		SET			bolQRBild = -1,
					strMaske = ''
		WHERE		[Spalte] = @intVersionWidth - 8 + @intZähler_fortlaufend
				AND [Zeile] = 8


		UPDATE		@tMaske 
		SET			bolQRBild = -1,
					strMaske = ''
		WHERE		[Spalte] = 8
				AND [Zeile] = @intVersionWidth - 8 + @intZähler_fortlaufend


		UPDATE		@tMaske 
		SET			strMaske = ''
		WHERE		[Spalte] = 9
				AND [Zeile] = @intZähler_fortlaufend


		UPDATE		@tMaske 
		SET			strMaske = ''
		WHERE		[Spalte] = 9
				AND [Zeile] = @intVersionWidth - 8 + @intZähler_fortlaufend


		SET @intZähler_fortlaufend = @intZähler_fortlaufend + 1
		END

--Horizontale Linie für Formatinformationen als belegt markieren
SET @intZähler_fortlaufend = 1

WHILE	@intZähler_fortlaufend <= 9
		BEGIN

		UPDATE		@tMaske 
		SET			strMaske = ''
		WHERE		[Spalte] = @intZähler_fortlaufend
				AND [Zeile] = 9
			
		IF	@intZähler_fortlaufend < 9
			BEGIN
			UPDATE		@tMaske 
			SET			strMaske = ''
			WHERE		[Spalte] = @intVersionWidth - 8 + @intZähler_fortlaufend
					AND [Zeile] = 9

			END

		SET @intZähler_fortlaufend = @intZähler_fortlaufend + 1
		END




--10. Jetzt werden die Formationformationen in die Maske geschrieben
	
--Zuerst das zugehörige Muster anhand der ausgewählten Maske holen
--SELECT	@strFormatInformation = FormatInformation
--FROM	[Zentraldateien].[dbo].[QR_FormatInformation] 
--WHERE	Maske = @intMaske


--Horizontale Formatinformation
SET @intZähler_fortlaufend = 1
SET	@intZähler_X = 1

WHILE	@intZähler_X <= 15
		BEGIN
		IF	SUBSTRING(@strFormatInformation, @intZähler_X, 1) = '1'
			BEGIN
			UPDATE		@tMaske 
			SET			bolQRBild = 0
			WHERE		[Spalte] = @intZähler_fortlaufend
					AND [Zeile] = 9

			END

			ELSE

			BEGIN

			UPDATE		@tMaske 
			SET			bolQRBild = -1
			WHERE		[Spalte] = @intZähler_fortlaufend
					AND [Zeile] = 9

			END
			
		SET @intZähler_X = @intZähler_X + 1
		SET @intZähler_fortlaufend = @intZähler_fortlaufend +1

		IF	@intZähler_fortlaufend = 7
			SET @intZähler_fortlaufend = 8
			
		IF	@intZähler_fortlaufend = 9
			SET @intZähler_fortlaufend = @intVersionWidth + 1 - 8

		END

--Vertikale Formatinformation
SET @intZähler_fortlaufend = @intVersionWidth
SET	@intZähler_X = 1

WHILE	@intZähler_X <= 15
		BEGIN
		IF	SUBSTRING(@strFormatInformation, @intZähler_X, 1) = '1'
			BEGIN
			UPDATE		@tMaske 
			SET			bolQRBild = 0
			WHERE		[Spalte] = 9
					AND [Zeile] = @intZähler_fortlaufend

			END

			ELSE

			BEGIN

			UPDATE		@tMaske 
			SET			bolQRBild = -1
			WHERE		[Spalte] = 9
					AND [Zeile] = @intZähler_fortlaufend

			END
			
		SET @intZähler_X = @intZähler_X + 1
		SET @intZähler_fortlaufend = @intZähler_fortlaufend - 1

		IF	@intZähler_fortlaufend = @intVersionWidth + 1 - 8
			SET @intZähler_fortlaufend = 9
			
		IF	@intZähler_fortlaufend = 7
			SET @intZähler_fortlaufend = 6

		END


--11. Bei größeren QR-Codes (außer Version 1) werden ein oder mehrere kleine Positionskästchen platziert
IF	@intVersion_ID > 1

	BEGIN

	DECLARE @tKoordinaten			TABLE ([ID] INT IDENTITY(1, 1) PRIMARY KEY, [Wert] INT)
	DECLARE @t49_Muster				TABLE ([ID] INT IDENTITY(1, 1) PRIMARY KEY, [Spalte] INT, [Zeile] INT)
	DECLARE @tPositionsmuster_klein	TABLE ([ID] INT IDENTITY(1, 1) PRIMARY KEY, [Wert] INT)


	-- Das kleine Positionsmuster einfügen
	INSERT INTO @tPositionsmuster_klein VALUES	(1), (1), (1), (1), (1),  
												(1), (0), (0), (0), (1), 
												(1), (0), (1), (0), (1), 
												(1), (0), (0), (0), (1), 
												(1), (1), (1), (1), (1)

		
	INSERT INTO @tKoordinaten (Wert) ( SELECT Coord1 FROM ##tQR_Versionsinfo WHERE VersionID = @intVersion_ID )		
	INSERT INTO @tKoordinaten (Wert) ( SELECT Coord2 FROM ##tQR_Versionsinfo WHERE VersionID = @intVersion_ID )		
	INSERT INTO @tKoordinaten (Wert) ( SELECT Coord3 FROM ##tQR_Versionsinfo WHERE VersionID = @intVersion_ID )		
	INSERT INTO @tKoordinaten (Wert) ( SELECT Coord4 FROM ##tQR_Versionsinfo WHERE VersionID = @intVersion_ID )		
	INSERT INTO @tKoordinaten (Wert) ( SELECT Coord5 FROM ##tQR_Versionsinfo WHERE VersionID = @intVersion_ID )		
	INSERT INTO @tKoordinaten (Wert) ( SELECT Coord6 FROM ##tQR_Versionsinfo WHERE VersionID = @intVersion_ID )		
	INSERT INTO @tKoordinaten (Wert) ( SELECT Coord7 FROM ##tQR_Versionsinfo WHERE VersionID = @intVersion_ID )		

		
	SET @intZähler_X = 1
	SET @intZähler_fortlaufend = 1
		
	--Befüllen der 49er Matrix
	WHILE	@intZähler_X <= 7
			BEGIN

			SET @intZähler_Y = 1

			WHILE	@intZähler_Y <= 7
					BEGIN

					SET	@intTemp_X = (	SELECT Wert FROM @tKoordinaten WHERE ID = @intZähler_X	)
					SET	@intTemp_Y = (	SELECT Wert FROM @tKoordinaten WHERE ID = @intZähler_Y	)

					INSERT INTO @t49_Muster VALUES (@intTemp_X, @intTemp_Y)

					SET @intZähler_fortlaufend = @intZähler_fortlaufend + 1
					SET @intZähler_Y = @intZähler_Y + 1
					END


			SET @intZähler_X = @intZähler_X + 1
			END

		
	SET @intInhalt = ( SELECT MAX(Wert) FROM @tKoordinaten)


	-- Die Abarbeitung der möglichen Orte für die kleinen Positionsrahmen erfolgt mit einem Cursor
	DECLARE c49_Muster CURSOR FOR 

	SELECT		ID, Spalte, Zeile
	FROM		@t49_Muster
	WHERE		[Spalte] <> 0
			AND	[Zeile] <> 0
			AND NOT ( [Spalte] = 6 AND	[Zeile] = 6	)
			AND NOT ( [Spalte] = 6 AND	[Zeile] = @intInhalt )
			AND NOT ( [Spalte] = @intInhalt AND	[Zeile] = 6 )
		

	OPEN c49_Muster

	FETCH NEXT FROM c49_Muster INTO @intTemp_ID, @intTemp_X, @intTemp_Y

	WHILE	@@FETCH_STATUS = 0  

			BEGIN  


			-- Für jeden gefundenen Punkt, an dem ein Positionsrahmen möglich ist, wird das 5er-Feld durchlaufen
			SET @intZähler_X = @intTemp_X
			SET @intZähler_fortlaufend = 1

			WHILE	@intZähler_X <= @intTemp_X + 4
					BEGIN


					SET @intZähler_Y = @intTemp_Y

					WHILE	@intZähler_Y <= @intTemp_Y + 4
							BEGIN

							SET @intInhalt = (	SELECT Wert FROM	@tPositionsmuster_klein WHERE ID = @intZähler_fortlaufend)
								
							-- Bild zeichnen
							IF	@intInhalt = 1
								BEGIN
								UPDATE		@tMaske 
								SET			bolQRBild = 0,
											strMaske = ''
								WHERE		[Spalte] = @intZähler_Y - 1
										AND [Zeile] = @intZähler_X - 1			
								END
									
								ELSE
									
								BEGIN
								UPDATE		@tMaske 
								SET			bolQRBild = -1,
											strMaske = ''
								WHERE		[Spalte] = @intZähler_Y - 1
										AND [Zeile] = @intZähler_X - 1	

								END


							SET @intZähler_fortlaufend = @intZähler_fortlaufend + 1
							SET @intZähler_Y = @intZähler_Y + 1
							END


					SET @intZähler_X = @intZähler_X + 1
					END


			FETCH NEXT FROM c49_Muster INTO @intZähler_fortlaufend, @intTemp_X, @intTemp_Y 
			END 

	CLOSE c49_Muster  

	DEALLOCATE c49_Muster 

		
	END
	
	

--TSQL 12: Ermittelt die freien Koordinaten für den eigentlichen QR-Code

DECLARE @tKoordinaten_Belegung TABLE ([ID] INT, [X_Spalte] INT, [Y_Zeile] INT)

SET @intZeile = @intVersionWidth
SET @intSpalteRechts = @intVersionWidth
SET @intSpalteLinks = @intSpalteRechts - 1
SET @bRechteSpalte = 1
SET @bNachOben = 1



SET @intZähler_fortlaufend = 1

WHILE	@intZähler_fortlaufend <= @intModulesToPack

		BEGIN

		SET @bFertig = 0
		SET @bFertig2 = 0						


		IF	@bRechteSpalte = 1 And @bNachOben = 1 AND @bFertig = 0
			BEGIN
				
			SET @strBitMaske = (	SELECT strMaske FROM @tMaske WHERE Spalte = @intSpalteRechts AND Zeile = @intZeile)

			IF	@strBitMaske <> '' AND @intZeile > 0
				BEGIN
				INSERT INTO @tKoordinaten_Belegung VALUES (@intZähler_fortlaufend, @intSpalteRechts, @intZeile)

				SET @bRechteSpalte = 0
				SET @intZähler_fortlaufend = @intZähler_fortlaufend + 1
				END
				ELSE
				BEGIN
				SET @bRechteSpalte = 0
				END
				
			SET @bFertig = 1


			END



		IF	@bRechteSpalte = 0 And @bNachOben = 1 AND @bFertig = 0
			BEGIN

			SET @strBitMaske = (	SELECT strMaske FROM @tMaske WHERE Spalte = @intSpalteLinks AND Zeile = @intZeile)

			IF	@strBitMaske <> '' AND @intZeile > 0
				BEGIN
				INSERT INTO @tKoordinaten_Belegung VALUES (@intZähler_fortlaufend, @intSpalteLinks, @intZeile)

				SET @bRechteSpalte = 1
				SET @intZeile = @intZeile - 1
				SET @intZähler_fortlaufend = @intZähler_fortlaufend + 1
				END
				ELSE
				BEGIN
				SET @bRechteSpalte = 1
				SET @intZeile = @intZeile - 1 
				END
				
			SET @bFertig = 1

			END


		IF	@bRechteSpalte = 1 And @bNachOben = 0 AND @bFertig = 0
			BEGIN

			SET @strBitMaske = (	SELECT strMaske FROM @tMaske WHERE Spalte = @intSpalteRechts AND Zeile = @intZeile)

			IF	@strBitMaske <> '' AND @intZeile < @intVersionWidth + 1
				BEGIN
				INSERT INTO @tKoordinaten_Belegung VALUES (@intZähler_fortlaufend, @intSpalteRechts, @intZeile)

				SET @bRechteSpalte = 0
				SET @intZähler_fortlaufend = @intZähler_fortlaufend + 1
				END
				ELSE
				BEGIN
				SET @bRechteSpalte = 0
				END
				
			SET @bFertig = 1

			END


		IF	@bRechteSpalte = 0 And @bNachOben = 0 AND @bFertig = 0
			BEGIN

			SET @strBitMaske = (	SELECT strMaske FROM @tMaske WHERE Spalte = @intSpalteLinks AND Zeile = @intZeile)

			IF	@strBitMaske <> '' AND @intZeile < @intVersionWidth + 1
				BEGIN
				INSERT INTO @tKoordinaten_Belegung VALUES (@intZähler_fortlaufend, @intSpalteLinks, @intZeile)

				SET @bRechteSpalte = 1
				SET @intZähler_fortlaufend = @intZähler_fortlaufend + 1
				SET @intZeile = @intZeile + 1
				END
				ELSE
				BEGIN
				SET @bRechteSpalte = 1
				SET @intZeile = @intZeile + 1
				END
				
			SET @bFertig = 1

			END


			
		IF	@intZeile = 0 AND @intSpalteRechts > 1 AND @bNachOben = 1 AND @bRechteSpalte = 1 and @bFertig2 = 0
			BEGIN
			SET @intZeile = 1
			SET @bRechteSpalte = 1
			SET @bNachOben = 0
			SET @intSpalteRechts = @intSpalteRechts - 2
				
			IF	@intSpalteRechts = 7 -- Das vertikale Timing Pattern hat keine Bits - daher wird diese Spalte ausgelassen
				SET @intSpalteRechts = 6
				
			SET @intSpalteLinks = @intSpalteRechts -1
			SET @bFertig2 = 1
			END

			
		IF	@intZeile = @intVersionWidth + 1 AND @intSpalteRechts > 1 AND @bNachOben = 0 AND @bRechteSpalte = 1 AND @bFertig2 = 0
			BEGIN
			SET @intZeile = @intVersionWidth
			SET @bRechteSpalte = 1
			SET @bNachOben = 1
			SET @intSpalteRechts = @intSpalteRechts - 2

			IF	@intSpalteRechts = 7 -- Das vertikale Timing Pattern hat keine Bits - daher wird diese Spalte ausgelassen
				SET @intSpalteRechts = 6
					
			SET @intSpalteLinks = @intSpalteRechts - 1

			SET @bFertig2 = 0
			END
				

		END



-- 13. Jetzt werden anhand der festgestellten Koordinatenbelegung die Werte verteilt
SET @intZähler_fortlaufend = 1

WHILE	@intZähler_fortlaufend <= @intModulesToPack

		BEGIN
		SET @intInhalt		= CONVERT(INT, SUBSTRING(@strTemp_Ausgabe, @intZähler_fortlaufend, 1))

		SELECT	@intTemp_X = X_Spalte,
				@intTemp_Y = Y_Zeile
		FROM	@tKoordinaten_Belegung
		WHERE	ID = @intZähler_fortlaufend

		SET @intPrüfwert	= CONVERT	(	INT, (
												SELECT		strMaske 
												FROM		@tMaske 
												WHERE		[Spalte] = @intTemp_Y 
														AND	[Zeile] = @intTemp_X
												)
										)


		IF	@intPrüfwert = @intInhalt 
			BEGIN
			UPDATE	@tMaske
			SET		bolQRBild = 0
			WHERE		[Spalte] = @intTemp_X
					AND [Zeile] = @intTemp_Y
			END


		IF	@intPrüfwert <> @intInhalt 
			BEGIN
			UPDATE	@tMaske
			SET		bolQRBild = 1
			WHERE		[Spalte] = @intTemp_X
					AND [Zeile] = @intTemp_Y
			END



		SET @intZähler_fortlaufend = @intZähler_fortlaufend + 1

		END




--SELECT * FROM @tKoordinaten_Belegung




/*



--12. Jetzt wird schrittweise ermittelt, welcher Wert auf welche Koordinate gesetzt wird
SET @intZähler_fortlaufend = 1
	
DECLARE cBildpunkte_setzen CURSOR FOR 

-- Bearbeiten der Werte bis zur Spalte 7
SELECT			Spalte, Zeile, Spalte - ( Spalte % 2 ) AS Sortierung_Spalte,  CASE WHEN ((Spalte - ( Spalte % 2 )) % 4 ) = 0 THEN Zeile ELSE Zeile * -1 END AS Sortierung_auf_ab
FROM			@tMaske 
WHERE			strMaske <> ''
			AND Spalte > 7
ORDER BY		Sortierung_Spalte DESC, Sortierung_auf_ab DESC, Spalte DESC


OPEN cBildpunkte_setzen

	
FETCH NEXT FROM cBildpunkte_setzen INTO @intTemp_X, @intTemp_Y, @intZähler_X, @intZähler_Y

WHILE	@@FETCH_STATUS = 0  

		BEGIN  

		SET @intInhalt		= CONVERT(INT, SUBSTRING(@strTemp_Ausgabe, @intZähler_fortlaufend, 1))
		SET @intPrüfwert	= CONVERT(INT, (SELECT strMaske FROM @tMaske WHERE [Spalte] = @intTemp_Y AND [Zeile] = @intTemp_X))
--			SET @intPrüfwert	= CONVERT(INT, (SELECT strMaske FROM @tMaske WHERE [Spalte] = @intTemp_X AND [Zeile] = @intTemp_Y))



		IF	@intPrüfwert = @intInhalt
			BEGIN
			SET @strTemp_1 = CONVERT(NVARCHAR, @intInhalt) + '-' + CONVERT(NVARCHAR, @intPrüfwert) + '-0'
			SET @intInhalt = 0
			END

		IF	@intPrüfwert <> @intInhalt
			BEGIN
			SET @strTemp_1 = CONVERT(NVARCHAR, @intInhalt) + '-' + CONVERT(NVARCHAR, @intPrüfwert) + '-1'
			SET @intInhalt = -1 
			END



		UPDATE		@tMaske 
		SET			Bildpunkt = @intZähler_fortlaufend,
					bolQRBild = @intInhalt
--			WHERE		[Spalte] =	@intTemp_Y
--					AND [Zeile] = 	@intTemp_X
		WHERE		[Spalte] = @intTemp_X
				AND [Zeile] = @intTemp_Y	
			
		SET @intZähler_fortlaufend = @intZähler_fortlaufend + 1

		FETCH NEXT FROM cBildpunkte_setzen INTO @intTemp_X, @intTemp_Y, @intZähler_X, @intZähler_Y
		END 

CLOSE cBildpunkte_setzen  

DEALLOCATE cBildpunkte_setzen 




DECLARE cBildpunkte_setzen CURSOR FOR 

-- Bearbeiten der Werte bis zu den Spalten 1 bis 6
SELECT			Spalte, Zeile, (Spalte + 1) - ( (Spalte + 1) % 2 ) AS Sortierung_Spalte,  CASE WHEN (((Spalte + 1) - ( (Spalte + 1) % 2 )) % 4 ) = 0 THEN Zeile ELSE Zeile * -1 END AS Sortierung_auf_ab
FROM			@tMaske 
WHERE			strMaske <> ''
			AND Spalte < 7
ORDER BY		Sortierung_Spalte DESC, Sortierung_auf_ab DESC, Spalte DESC


OPEN cBildpunkte_setzen

	
FETCH NEXT FROM cBildpunkte_setzen INTO @intTemp_X, @intTemp_Y, @intZähler_X, @intZähler_Y

WHILE	@@FETCH_STATUS = 0  

		BEGIN  

		SET @intInhalt		= CONVERT(INT, SUBSTRING(@strTemp_Ausgabe, @intZähler_fortlaufend, 1))
		--SET @intPrüfwert	= CONVERT(INT, (SELECT strMaske FROM @tMaske WHERE [Spalte] = @intTemp_X AND [Zeile] = @intTemp_Y))
		SET @intPrüfwert	= CONVERT(INT, (SELECT strMaske FROM @tMaske WHERE [Spalte] = @intTemp_Y AND [Zeile] = @intTemp_X))


		IF	@intPrüfwert = @intInhalt
			BEGIN
			SET @strTemp_1 = CONVERT(NVARCHAR, @intInhalt) + '-' + CONVERT(NVARCHAR, @intPrüfwert) + '-0'
			SET @intInhalt = 0
			END

		IF	@intPrüfwert <> @intInhalt
			BEGIN
			SET @strTemp_1 = CONVERT(NVARCHAR, @intInhalt) + '-' + CONVERT(NVARCHAR, @intPrüfwert) + '-1'
			SET @intInhalt = -1 
			END


		UPDATE		@tMaske 
		SET			Bildpunkt = @intZähler_fortlaufend,
					bolQRBild = @intInhalt
		WHERE		[Spalte] = @intTemp_X
				AND [Zeile] = @intTemp_Y	

--			WHERE		[Spalte] =	@intTemp_Y
--					AND [Zeile] = 	@intTemp_X

			
		SET @intZähler_fortlaufend = @intZähler_fortlaufend + 1

		FETCH NEXT FROM cBildpunkte_setzen INTO @intTemp_X, @intTemp_Y, @intZähler_X, @intZähler_Y
		END 

CLOSE cBildpunkte_setzen  

DEALLOCATE cBildpunkte_setzen 
	

*/



SELECT Spalte, Zeile, bolQRBild FROM @tMaske ORDER BY Spalte, Zeile



RETURN
GO
