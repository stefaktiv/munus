USE [Munus]
GO
/****** Objekt:  StoredProcedure [dbo].[Prod_Bericht_Rechnung_Listen]    Skriptdatum: 14.11.2026 23:19:07 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO


CREATE PROCEDURE [dbo].[Prod_Bericht_Rechnung_Listen] 
           
@intID					int,
@intBericht				int,
@strBetreff				nvarchar(Max) = NULL,
@strAusgabetext			nvarchar(Max) = NULL,
@intBenutzer_ID			int				= 0
		

AS


DECLARE	@strBenutzer				nvarchar(250)
DECLARE @intVER_ID					int
DECLARE	@strVER_Bezeichnung_mittel	nvarchar(100)


-- Zuerst einmal den Benutzer und seine Funktion bestimmen
SELECT		@strBenutzer =		CHAR(13) + CHAR(10) + CHAR(13) + CHAR(10) + 
								(SELECT Benutzer_Vorname + ' ' + Benutzer_Nachname + CHAR(13) + CHAR(10) + Benutzer_Funktion FROM Benutzer WHERE Benutzer_ID = @intBenutzer_ID)

-- Dann den Verband zum Benutzer bestimmen
SELECT		@intVER_ID =		(SELECT VER_ID FROM Benutzer WHERE Benutzer_ID = @intBenutzer_ID)

-- Dann die Bezeichnung des Verbands bestimmen
SELECT		@strVER_Bezeichnung_mittel =	(SELECT DE_VER_Bezeichnung_mittel FROM Datenbankeinstellungen WHERE DE_VER_ID = @intVER_ID)




-- Rechnungsübersicht
IF @intBericht = 900

	BEGIN

	SELECT		R.Re_ID, Abr_ID, R.VER_ID, Abr_Datum, Abr_Anzahl_Stunden, Abr_Anzahl_Minuten, Abr_Ehrenamtspauschale, Abr_Übungsleiterpauschale,
				((Sum(Abr_Anzahl_Stunden) * Abr_Stundensatz) + (Sum(Abr_Anzahl_Minuten) * Abr_Stundensatz) / 60) AS Einzelbetrag,
				Auf_Titel, Auf_erledigt
			   
	FROM		[Zentraldateien].[dbo].[Rechnungen] R

				INNER JOIN
				[Zentraldateien].[dbo].[Abrechnungen] A	ON R.Re_ID = A.Re_ID

				LEFT OUTER JOIN
				[Zentraldateien].[dbo].[Aufträge] Au	ON Au.Auf_ID = A.Auf_ID
		   
	WHERE		Abr_Kostenvoranschlag = 0
			AND	R.Re_ID = @intID

	GROUP BY	R.Re_ID, Abr_ID, R.VER_ID, Abr_Datum, Abr_Anzahl_Stunden, Abr_Anzahl_Minuten, Abr_Ehrenamtspauschale, 
				Abr_Übungsleiterpauschale, Abr_Stundensatz, Auf_Titel, Auf_erledigt
   
	RETURN

	END



-- Liste aller Aufträge zur Datenbankprogrammierung
IF	@intBericht = 902
	BEGIN

SELECT		Au.Auf_ID, Auf_Datum, Auf_Titel, Auf_Auftraggeber, Auf_erledigt, G.VER_ID, VER_Name, 
			(Sum(Abr_Anzahl_Stunden) + FLOOR(Sum(Abr_Anzahl_Minuten) / 60)) AS Geleistete_Stunden, 
			(Sum(Abr_Anzahl_Minuten) - (FLOOR(Sum(Abr_Anzahl_Minuten) / 60) * 60)) AS Geleistete_Minuten,
			((Sum(Abr_Anzahl_Stunden) * Abr_Stundensatz) + (Sum(Abr_Anzahl_Minuten) * Abr_Stundensatz) / 60) AS Gesamtbetrag
						
FROM		Zentraldateien.dbo.Aufträge Au
			
			LEFT OUTER JOIN
			Zentraldateien.dbo.Verbände G ON Au.VER_ID = G.VER_ID
			
			LEFT OUTER JOIN
			Zentraldateien.dbo.Abrechnungen A	ON	A.Auf_ID = Au.Auf_ID
												AND	Abr_Kostenvoranschlag = 0

GROUP BY	Au.Auf_ID, Auf_Datum, Auf_Titel, Auf_Auftraggeber, Auf_erledigt, G.VER_ID, VER_Name, Abr_Stundensatz


	RETURN
	END



-- Rechnung
IF @intBericht = 903

	BEGIN

	DECLARE	@intGesamtbetrag			money
	DECLARE	@intGesamtbetrag_oA			money
	DECLARE	@intEAP						money
	DECLARE	@intÜLP						money
	
	DECLARE	@intGeleistete_Stunden		int
	DECLARE	@intGeleistete_Minuten		int
	DECLARE	@intGeleistete_Stunden_oA	int
	DECLARE	@intGeleistete_Minuten_oA	int
	DECLARE	@intGeleistete_Stunden_EAP	int
	DECLARE	@intGeleistete_Minuten_EAP	int
	DECLARE	@intGeleistete_Stunden_ÜLP	int
	DECLARE	@intGeleistete_Minuten_ÜLP	int	


	SELECT		@intGesamtbetrag			=	Gesamtbetrag, 
				@intGeleistete_Stunden		=	Geleistete_Stunden, 
				@intGeleistete_Minuten		=	Geleistete_Minuten, 
				@intGesamtbetrag_oA			=	Gesamtbetrag_oA, 
				@intGeleistete_Stunden_oA	=	Geleistete_Stunden_oA, 
				@intGeleistete_Minuten_oA	=	Geleistete_Minuten_oA,
				@intEAP						=	EAP, 
				@intGeleistete_Stunden_EAP	=	Geleistete_Stunden_EAP, 
				@intGeleistete_Minuten_EAP	=	Geleistete_Minuten_EAP, 
				@intÜLP						=	ISNULL(ÜLP, 0), 
				@intGeleistete_Stunden_ÜLP	=	ISNULL(Geleistete_Stunden_ÜLP, 0), 
				@intGeleistete_Minuten_ÜLP	=	ISNULL(Geleistete_Minuten_ÜLP, 0) 

	FROM		Zentraldateien.dbo.Rechnungen R
			
				LEFT OUTER JOIN
				Zentraldateien.dbo.Verbände G ON R.VER_ID = G.VER_ID
			
				LEFT OUTER JOIN
			(	SELECT		Re_ID, ((Sum(A.Abr_Anzahl_Stunden) * A.Abr_Stundensatz) + (Sum(A.Abr_Anzahl_Minuten) * A.Abr_Stundensatz) / 60) AS Gesamtbetrag,
							(Sum(Abr_Anzahl_Stunden) + FLOOR(Sum(Abr_Anzahl_Minuten) / 60)) AS Geleistete_Stunden, 
							(Sum(Abr_Anzahl_Minuten) - (FLOOR(Sum(Abr_Anzahl_Minuten) / 60) * 60)) AS Geleistete_Minuten
				FROM		Zentraldateien.dbo.Abrechnungen A
				WHERE		Re_ID = @intID
				GROUP BY	Re_ID, Abr_Stundensatz	) Ges	ON Ges.Re_ID = R.Re_ID

				LEFT OUTER JOIN
			(	SELECT		Re_ID, ((Sum(A.Abr_Anzahl_Stunden) * A.Abr_Stundensatz) + (Sum(A.Abr_Anzahl_Minuten) * A.Abr_Stundensatz) / 60) AS Gesamtbetrag_oA,
							(Sum(Abr_Anzahl_Stunden) + FLOOR(Sum(Abr_Anzahl_Minuten) / 60)) AS Geleistete_Stunden_oA, 
							(Sum(Abr_Anzahl_Minuten) - (FLOOR(Sum(Abr_Anzahl_Minuten) / 60) * 60)) AS Geleistete_Minuten_oA
				FROM		Zentraldateien.dbo.Abrechnungen A
				WHERE		Re_ID = @intID
							AND Abr_Ehrenamtspauschale = 0
							AND Abr_Übungsleiterpauschale = 0
				GROUP BY	Re_ID, Abr_Stundensatz	) Ges_oA	ON Ges_oA.Re_ID = R.Re_ID

				LEFT OUTER JOIN
			(	SELECT		Re_ID, ((Sum(A.Abr_Anzahl_Stunden) * A.Abr_Stundensatz) + (Sum(A.Abr_Anzahl_Minuten) * A.Abr_Stundensatz) / 60) AS EAP,
							(Sum(Abr_Anzahl_Stunden) + FLOOR(Sum(Abr_Anzahl_Minuten) / 60)) AS Geleistete_Stunden_EAP, 
							(Sum(Abr_Anzahl_Minuten) - (FLOOR(Sum(Abr_Anzahl_Minuten) / 60) * 60)) AS Geleistete_Minuten_EAP
				FROM		Zentraldateien.dbo.Abrechnungen A
				WHERE		Abr_Übungsleiterpauschale <> 1 AND Re_ID = @intID
				GROUP BY	Re_ID, Abr_Stundensatz	) EA	ON Ges.Re_ID = R.Re_ID

				LEFT OUTER JOIN
			(	SELECT		Re_ID, ((Sum(A.Abr_Anzahl_Stunden) * A.Abr_Stundensatz) + (Sum(A.Abr_Anzahl_Minuten) * A.Abr_Stundensatz) / 60) AS ÜLP,
							(Sum(Abr_Anzahl_Stunden) + FLOOR(Sum(Abr_Anzahl_Minuten) / 60)) AS Geleistete_Stunden_ÜLP, 
							(Sum(Abr_Anzahl_Minuten) - (FLOOR(Sum(Abr_Anzahl_Minuten) / 60) * 60)) AS Geleistete_Minuten_ÜLP
				FROM		Zentraldateien.dbo.Abrechnungen A
				WHERE		Abr_Übungsleiterpauschale = 1 AND Re_ID = @intID
				GROUP BY	Re_ID, Abr_Stundensatz	) ÜL	ON Ges.Re_ID = R.Re_ID


	WHERE		R.Re_ID = @intID

	GROUP BY	R.Re_ID, Re_Datum, Re_Nummer, Re_abgeschickt, Re_bezahlt, G.VER_ID, VER_Name, Gesamtbetrag, 
				Geleistete_Stunden, Geleistete_Minuten, Gesamtbetrag_oA, Geleistete_Stunden_oA, Geleistete_Minuten_oA,
				Geleistete_Stunden_EAP, EAP, Geleistete_Minuten_EAP, ÜLP, Geleistete_Stunden_ÜLP, Geleistete_Minuten_ÜLP 



	SELECT		R.Re_ID, R.VER_ID, Re_Nummer, Re_Datum, G.VER_Name, @intGesamtbetrag AS Gesamtbetrag, VER_Zusatz,
				(SELECT MAX(Abr_Stundensatz) FROM [Zentraldateien].[dbo].[Abrechnungen] WHERE Re_ID = @intID AND Abr_Übungsleiterpauschale <> 1) AS Stundensatz_EAP,
				(SELECT MAX(Abr_Stundensatz) FROM [Zentraldateien].[dbo].[Abrechnungen] WHERE Re_ID = @intID AND Abr_Übungsleiterpauschale = 1) AS Stundensatz_ÜLP,
				@intGesamtbetrag_oA	AS Gesamtbetrag_oA, @intEAP AS EAP, @intÜLP AS ÜLP,
				@intGeleistete_Stunden AS Geleistete_Stunden, @intGeleistete_Minuten AS Geleistete_Minuten,
				@intGeleistete_Stunden_oA AS Geleistete_Stunden_oA, @intGeleistete_Minuten_oA AS Geleistete_Minuten_oA,
				@intGeleistete_Stunden_EAP	AS Geleistete_Stunden_EAP, @intGeleistete_Minuten_EAP AS Geleistete_Minuten_EAP,
				@intGeleistete_Stunden_ÜLP AS Geleistete_Stunden_ÜLP, @intGeleistete_Minuten_ÜLP AS Geleistete_Minuten_ÜLP
			   
	FROM		[Zentraldateien].[dbo].[Rechnungen] R

				INNER JOIN
				[Zentraldateien].[dbo].[Verbände] G	ON R.VER_ID = G.VER_ID
		   
	WHERE		R.Re_ID = @intID

	RETURN

	END


		

RETURN








GO
