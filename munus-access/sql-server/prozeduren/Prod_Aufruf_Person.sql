USE [Munus]
GO
/****** Objekt:  StoredProcedure [dbo].[Prod_Aufruf_Person]    Skriptdatum: 14.11.2026 23:19:07 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE PROCEDURE [dbo].[Prod_Aufruf_Person] 
           
	@intID				int,
	@intAufrufart		int = 1
		


AS  


-- Ruft alle Daten zu einer Person auf
IF	@intAufrufart = 1
	BEGIN
	SELECT		Pers_ID, Pers_Nachname, Pers_Geburtsname, Pers_Vorname, Pers_Vorname_Weitere, Pers_Geburtsdatum, Pers_Geburtsort, Pers_Geburtsland, 
				Pers_Geschlecht, Pers_Religion, Pers_Nickname, Pers_Profil, Pers_Freizeitsperre, Pers_Zwilling, Pers_Geburtstag_Kalender, Pers_Krankheiten, 
				Pers_Hinweistext, Pers_Anlagedatum, Pers_angelegt_durch, Pers_Letzte_Änderung, Pers_geändert_durch, Pers_Änderungshinweis
	FROM		dbo.Personen
	WHERE		Pers_ID = @intID
			AND Pers_Status = 1
	RETURN
	END



-- Ruft alle IDs auf, die größer als eine bestimmte ID einer Person sind (Liste der importierten Personen)
IF	@intAufrufart = 2
	BEGIN
	SELECT		Pers_ID
	FROM		dbo.Personen
	WHERE		Pers_ID > @intID
			AND	Pers_Status = 1
	RETURN
	END



-- Ruft den vollständigen Namen der Person auf
IF	@intAufrufart = 3
	BEGIN
	SELECT		Pers_Vorname + ' ' + Pers_Nachname AS Vollständiger_Name
	FROM		dbo.Personen
	WHERE		Pers_ID = @intID
			AND Pers_Status = 1
	RETURN
	END




GO
