USE [Munus]
GO
/****** Objekt:  StoredProcedure [dbo].[Prod_Bericht_Qualifikation_Listen]    Skriptdatum: 14.11.2026 23:19:07 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO




CREATE PROCEDURE [dbo].[Prod_Bericht_Qualifikation_Listen] 
           
@intID						int,
@intBericht					int,
@intAusgabeart				int,
@intBerichtskopf_drucken	int,
@intBenutzer_ID				int		= 0
		

AS  



DECLARE	@strBenutzer				nvarchar(250)
DECLARE	@strBenutzer_Ort			nvarchar(100)
DECLARE @strText1					nvarchar(MAX)
DECLARE @strText2					nvarchar(MAX)
DECLARE @strText3					nvarchar(MAX)
DECLARE @intDE_ID					int
DECLARE @intVER_ID					int
DECLARE	@intFZ_ID					int
DECLARE	@strVER_Bezeichnung_mittel	nvarchar(100)

DECLARE	@strPers_Vorname			nvarchar(100)
DECLARE	@strPers_Nachname			nvarchar(100)
DECLARE	@strPers_Geburtsdatum		nvarchar(100)
DECLARE	@strFZ_Ort					nvarchar(100)
DECLARE	@strErstellungsort			nvarchar(100)
DECLARE	@strFZ_Titel				nvarchar(100)
DECLARE	@dFZ_Beginn					date
DECLARE	@strFZ_Beginn				nvarchar(100)
DECLARE	@strErstellungsdatum		nvarchar(100)
DECLARE	@strReferent				nvarchar(100)



-- Zuerst einmal den Benutzer und seine Funktion bestimmen
SELECT	@strBenutzer		=	Benutzer_Vorname + ' ' + Benutzer_Nachname + '<br>' + Benutzer_Funktion,
		@strBenutzer_Ort	=	Benutzer_Ort
FROM	dbo.Benutzer 
WHERE Benutzer_ID = @intBenutzer_ID

-- Dann den Verband zum Benutzer bestimmen
SELECT		@intVER_ID =		(SELECT VER_ID FROM dbo.Benutzer WHERE Benutzer_ID = @intBenutzer_ID)

-- Dann das die Datenbankeinstellungen zum Verband bestimmen
SELECT		@intDE_ID =		(SELECT DE_ID FROM dbo.Datenbankeinstellungen WHERE DE_VER_ID = @intVER_ID)

-- Dann die Bezeichnung des Verbands bestimmen
SELECT		@strVER_Bezeichnung_mittel =	(SELECT DE_VER_Bezeichnung_mittel FROM dbo.Datenbankeinstellungen WHERE DE_VER_ID = @intVER_ID)

-- Die Freizeit-ID anhand der Anmelde-ID bestimmen
SELECT		@intFZ_ID	= (	SELECT FZ_ID FROM dbo.PersFZ WHERE PersFZ_ID = @intID)




-- Zertifikat für die Grundlagenschulung Kinderschutz
IF	@intBericht = 500

	BEGIN
	
	-- Zuerst die Basisdaten zur Person und zur Schulung holen
	SELECT		@strPers_Vorname		= Pers_Vorname,
				@strPers_Nachname		= Pers_Nachname,
				@strFZ_Ort				= FZ_Ort,
				@dFZ_Beginn				= FZ_Beginn,
				@strFZ_Beginn			= CONVERT(NVARCHAR, FZ_Beginn, 104),
				@strErstellungsdatum	= (CASE WHEN { fn NOW() } > FZ_Beginn THEN CONVERT(NVARCHAR, { fn NOW() }, 104) ELSE CONVERT(NVARCHAR, FZ_Beginn, 104) END),
				@strErstellungsort		= (CASE WHEN { fn NOW() } > FZ_Beginn THEN @strBenutzer_Ort ELSE @strFZ_Ort END)

	FROM		dbo.PersFZ PFZ

				INNER JOIN
				dbo.Personen P		ON	PFZ.Pers_ID = P.Pers_ID

				INNER JOIN
				dbo.Freizeiten F	ON PFZ.FZ_ID = F.FZ_ID

	WHERE		PFZ.PersFZ_ID = @intID


	--Jetzt noch die Daten zum Referenten der Schulung holen
	SELECT		@strReferent		=	(	CASE WHEN Pers_Geschlecht = 10 THEN 'Referent: ' + Pers_Vorname + ' ' + Pers_Nachname
											ELSE
											CASE WHEN Pers_Geschlecht = 20 THEN 'Referentin: ' + Pers_Vorname + ' ' + Pers_Nachname
											ELSE ''
											END
											END
										)

	FROM		dbo.PersFZ PFZ

				INNER JOIN
				dbo.Freizeiten F	ON	PFZ.FZ_ID = F.FZ_ID

				LEFT OUTER JOIN
				dbo.PersFZ PFZR		ON	PFZR.FZ_ID = F.FZ_ID
									AND	PFZR.PersFZ_Status_Person = 310

				LEFT OUTER JOIN
				dbo.Personen P		ON	PFZR.Pers_ID = P.Pers_ID

	WHERE		PFZ.PersFZ_ID = @intID


	--Falls kein Referent bestimmt werden konnte, dann jetzt nochmal holen (Freizeitleiter)
	IF	@strReferent IS NULL OR @strReferent = ''
		BEGIN

		SELECT		@strReferent		=	(	CASE WHEN Pers_Geschlecht = 10 THEN 'Referent: ' + Pers_Vorname + ' ' + Pers_Nachname
												ELSE
												CASE WHEN Pers_Geschlecht = 20 THEN 'Referentin: ' + Pers_Vorname + ' ' + Pers_Nachname
												ELSE ''
												END
												END
											)

		FROM		dbo.PersFZ PFZ

					INNER JOIN
					dbo.Freizeiten F	ON	PFZ.FZ_ID = F.FZ_ID

					LEFT OUTER JOIN
					dbo.PersFZ PFZR		ON	PFZR.FZ_ID = F.FZ_ID
										AND	PFZR.PersFZ_Status_Person = 300
										AND PFZR.PersFZ_Freizeitleiter = 1

					LEFT OUTER JOIN
					dbo.Personen P		ON	PFZR.Pers_ID = P.Pers_ID

		WHERE		PFZ.PersFZ_ID = @intID

		END

	

	SET	@strText1	= 'Zertifikat'
	SET	@strText2	= 'ÜBER DIE TEILNAHME AN EINER<br><b>GRUNDLAGENSCHULUNG KINDERSCHUTZ</b>'
	SET	@strText3	= '<br><br>'
	SET	@strText3	= @strText3 + 'Hiermit wird bescheinigt, dass ' + @strPers_Vorname + ' ' + @strPers_Nachname + ' am ' + @strFZ_Beginn + ' an einer Grundlagenschulung zum Kinderschutz teilgenommen hat.<br><br>'
	SET	@strText3	= @strText3 + @strReferent + '<br><br>'
	SET	@strText3	= @strText3 + 'Die Grundlagenschulung umfasste mindestens sechs Einheiten von jeweils 45 Minuten und hat folgende Inhalte behandelt:<br><br>'
	SET	@strText3	= @strText3 + '&emsp;<b>1. Vermittlung der Ziele des Kinderschutzes</b><br>'
	SET	@strText3	= @strText3 + '&emsp;&emsp;Schutz von Kindern und Jugendlichen vor Gewalt, Missbrauch und Vernachlässigung, Sensibilisierung<br>'
	SET	@strText3	= @strText3 + '&emsp;&emsp;von Mitarbeitern für das Thema Kinderschutz sowie Veränderung von Strukturen, die Missbrauch<br>' 
	SET	@strText3	= @strText3 + '&emsp;&emsp;begünstigen.<br><br>'
	SET	@strText3	= @strText3 + '&emsp;<b>2. Themenbereiche des Kinderschutzes</b><br>'
	SET	@strText3	= @strText3 + '&emsp;&emsp;- Formen der Gewalt<br>'
	SET	@strText3	= @strText3 + '&emsp;&emsp;- Sexualisierte Gewalt, Täterstrategien und unsere Strukturen<br>'
	SET	@strText3	= @strText3 + '&emsp;&emsp;- Grenzen<br><br>'
	SET	@strText3	= @strText3 + '<b>3. Umgang mit Verdachtsfällen und Kommunikationswege</b><br><br>'
	SET	@strText3	= @strText3 + '<b>4. Arbeiten mit dem „Verhaltenskodex für Mitarbeiter“ des Verbands</b><br><br>'
	SET	@strText3	= @strText3 + '<b>5. Reflexion der eigenen Arbeit</b><br><br>'
	SET	@strText3	= @strText3 + @strErstellungsort+ ', ' + @strErstellungsdatum 


	SELECT		1 AS ID, @strText1 AS Zertifikat, @strText2 AS Zertifikat_Untertitel, @strText3 AS Ausgabetext, @intAusgabeart AS Ausgabeart, @intBerichtskopf_drucken AS Berichtskopf_drucken
   
	RETURN

	END



-- Zertifikat für irgendeine andere Schulung
IF	@intBericht = 501

	BEGIN
	
	-- Zuerst die Basisdaten zur Person und zur Schulung holen
	SELECT		@strPers_Vorname		= Pers_Vorname,
				@strPers_Nachname		= Pers_Nachname,
				@strPers_Geburtsdatum	= CASE  WHEN Pers_Geburtsdatum IS NOT NULL THEN CONVERT(NVARCHAR, Pers_Geburtsdatum, 104) END,
				@strFZ_Ort				= FZ_Ort,
				@strFZ_Titel			= FZ_Titel,
				@dFZ_Beginn				= FZ_Beginn,
				@strFZ_Beginn			= CONVERT(NVARCHAR, FZ_Beginn, 104),
				@strErstellungsdatum	= (CASE WHEN { fn NOW() } > FZ_Beginn THEN CONVERT(NVARCHAR, { fn NOW() }, 104) ELSE CONVERT(NVARCHAR, FZ_Beginn, 104) END),
				@strErstellungsort		= (CASE WHEN { fn NOW() } > FZ_Beginn THEN @strBenutzer_Ort ELSE @strFZ_Ort END)

	FROM		dbo.PersFZ PFZ

				INNER JOIN
				dbo.Personen P		ON	PFZ.Pers_ID = P.Pers_ID

				INNER JOIN
				dbo.Freizeiten F	ON PFZ.FZ_ID = F.FZ_ID

	WHERE		PFZ.PersFZ_ID = @intID


	--Jetzt noch die Daten zum Referenten der Schulung holen
	SELECT		@strReferent		=	(	CASE WHEN Pers_Geschlecht = 10 THEN 'Referent: ' + Pers_Vorname + ' ' + Pers_Nachname
											ELSE
											CASE WHEN Pers_Geschlecht = 20 THEN 'Referentin: ' + Pers_Vorname + ' ' + Pers_Nachname
											ELSE ''
											END
											END
										)

	FROM		dbo.PersFZ PFZ

				INNER JOIN
				dbo.Freizeiten F	ON	PFZ.FZ_ID = F.FZ_ID

				LEFT OUTER JOIN
				dbo.PersFZ PFZR		ON	PFZR.FZ_ID = F.FZ_ID
									AND	PFZR.PersFZ_Status_Person = 310

				LEFT OUTER JOIN
				dbo.Personen P		ON	PFZR.Pers_ID = P.Pers_ID

	WHERE		PFZ.PersFZ_ID = @intID


	--Falls kein Referent bestimmt werden konnte, dann jetzt nochmal holen (Freizeitleiter)
	IF	@strReferent IS NULL OR @strReferent = ''
		BEGIN

		SELECT		@strReferent		=	(	CASE WHEN Pers_Geschlecht = 10 THEN 'Referent: ' + Pers_Vorname + ' ' + Pers_Nachname
												ELSE
												CASE WHEN Pers_Geschlecht = 20 THEN 'Referentin: ' + Pers_Vorname + ' ' + Pers_Nachname
												ELSE ''
												END
												END
											)

		FROM		dbo.PersFZ PFZ

					INNER JOIN
					dbo.Freizeiten F	ON	PFZ.FZ_ID = F.FZ_ID

					LEFT OUTER JOIN
					dbo.PersFZ PFZR		ON	PFZR.FZ_ID = F.FZ_ID
										AND	PFZR.PersFZ_Status_Person = 300
										AND PFZR.PersFZ_Freizeitleiter = 1

					LEFT OUTER JOIN
					dbo.Personen P		ON	PFZR.Pers_ID = P.Pers_ID

		WHERE		PFZ.PersFZ_ID = @intID

		END

	

	SET	@strText1	= 'Zertifikat'
	SET	@strText2	= 'ÜBER DIE TEILNAHME AN DER SCHULUNG<br><b>' + @strFZ_Titel + '</b>'
	SET	@strText3	= '<br><br><br><br>'
	SET	@strText3	= @strText3 + 'Hiermit wird bescheinigt, dass <br><br>' 
	SET	@strText3	= @strText3 + '&emsp;&emsp;&emsp;' + @strPers_Vorname + ' ' + @strPers_Nachname + CASE WHEN @strPers_Geburtsdatum IS NOT NULL THEN ', * ' + @strPers_Geburtsdatum + '<br><br>' ELSE '<br><br>' END
	SET	@strText3	= @strText3 + 'am ' + @strFZ_Beginn + ' in ' + @strFZ_Ort + ' an einer Schulung mit Titel "' + @strFZ_Titel + '" teilgenommen hat.<br><br>'
	SET	@strText3	= @strText3 + @strReferent + '<br><br>'
	SET	@strText3	= @strText3 + 'Die Inhalte der Schulung können dem beigefügten Anhang entnommen werden.<br><br><br><br><br><br>'
	SET	@strText3	= @strText3 + @strErstellungsort + ', ' + @strErstellungsdatum 


	SELECT		1 AS ID, @strText1 AS Zertifikat, @strText2 AS Zertifikat_Untertitel, @strText3 AS Ausgabetext, @intAusgabeart AS Ausgabeart, @intBerichtskopf_drucken AS Berichtskopf_drucken
   
	RETURN

	END








RETURN


GO
