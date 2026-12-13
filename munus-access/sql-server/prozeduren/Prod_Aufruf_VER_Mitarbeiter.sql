USE [Munus]
GO
/****** Objekt:  StoredProcedure [dbo].[Prod_Aufruf_VER_Mitarbeiter]    Skriptdatum: 14.11.2026 23:19:07 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
-- Mitarbeiter eines Verbands für die Reiter im Verband Menü
--   1 = Vorstand, 2 = Hauptamtliche Mitarbeiter, 3 = Ehrenamtliche Mitarbeiter
--   (weder Vorstand noch hauptamtlich)
CREATE PROCEDURE [dbo].[Prod_Aufruf_VER_Mitarbeiter] 

@intVER_ID			int,
@intAufrufart		int

AS

SET NOCOUNT ON


-- Vorstand
IF	@intAufrufart = 1

	BEGIN

	SELECT	VER_ID, P.Pers_ID, Pers_Nachname, Pers_Vorname, PersVER_ID, PersVER_Arbeitsbereich, 
			PersVER_Funktion, PersVER_Hauptamtlich, PersVER_Vorstand, PersVER_inaktuell

	FROM	Personen P 

			INNER JOIN
			PersVER PV	ON P.Pers_ID = PV.Pers_ID 

	WHERE			VER_ID = @intVER_ID
			AND		PersVER_Vorstand = 1

	ORDER BY P.Pers_Nachname, P.Pers_Vorname

	END


-- Hauptamtliche Mitarbeiter
IF	@intAufrufart = 2

	BEGIN

	SELECT	VER_ID, P.Pers_ID, Pers_Nachname, Pers_Vorname, PersVER_ID, PersVER_Arbeitsbereich, 
			PersVER_Funktion, PersVER_Hauptamtlich, PersVER_Vorstand, PersVER_inaktuell

	FROM	Personen P 

			INNER JOIN
			PersVER PV	ON P.Pers_ID = PV.Pers_ID 

	WHERE			VER_ID = @intVER_ID
			AND		PersVER_Hauptamtlich = 1

	ORDER BY P.Pers_Nachname, P.Pers_Vorname

	END


-- Ehrenamtliche Mitarbeiter
IF	@intAufrufart = 3

	BEGIN

	SELECT	VER_ID, P.Pers_ID, Pers_Nachname, Pers_Vorname, PersVER_ID, PersVER_Arbeitsbereich, 
			PersVER_Funktion, PersVER_Hauptamtlich, PersVER_Vorstand, PersVER_inaktuell

	FROM	Personen P 

			INNER JOIN
			PersVER PV	ON P.Pers_ID = PV.Pers_ID 

	WHERE			VER_ID = @intVER_ID
			AND		PersVER_Vorstand = 0
			AND		PersVER_Hauptamtlich = 0

	ORDER BY P.Pers_Nachname, P.Pers_Vorname

	END



RETURN

GO
