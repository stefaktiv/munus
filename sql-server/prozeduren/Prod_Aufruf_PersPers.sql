USE [Munus]
GO
/****** Objekt:  StoredProcedure [dbo].[Prod_Aufruf_PersPers]    Skriptdatum: 24.11.2026 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE PROCEDURE [dbo].[Prod_Aufruf_PersPers]
		@intID					int,
		@bPersPers_inaktuell	bit		= NULL,
		@intAufrufart			int		= 1
AS
/*****************************************************************************
 * Aufrufart 1: alle Daten einer Beziehung (PersPers_ID), mit den Namen beider
 *              Personen (Pers_Name = Person, BP_Name = Bezugsperson)
 * Aufrufart 2: Liste der Beziehungen einer Person (Pers_ID) im Personenmenü;
 *              Kat_Klartext beschreibt die Bezugsperson aus Sicht der Person
 *              ("Bezugsperson ist <Kat_Klartext> von der Person")
 *****************************************************************************/
SET NOCOUNT ON

If	@intAufrufart = 1
	BEGIN
	SELECT		PP.PersPers_ID, PP.Pers_ID, PP.Pers_ID_Bezugsperson, PP.PersPers_Beziehung, PP.PersPers_Hinweistext,
				PP.PersPers_inaktuell, PP.PersPers_inaktuell_seit, PP.PersPers_Anlagedatum,
				B1.Benutzer_Vorname + ' ' + B1.Benutzer_Nachname AS PersPers_angelegt_durch_Klartext,
				PP.PersPers_Letzte_Änderung, B2.Benutzer_Vorname + ' ' + B2.Benutzer_Nachname AS PersPers_geändert_durch_Klartext,
				P1.Pers_Vorname, P1.Pers_Nachname, P2.Pers_Vorname AS BP_Pers_Vorname, P2.Pers_Nachname AS BP_Pers_Nachname,
				LTRIM(ISNULL(P1.Pers_Vorname, N'') + N' ' + ISNULL(P1.Pers_Nachname, N'')) AS Pers_Name,
				LTRIM(ISNULL(P2.Pers_Vorname, N'') + N' ' + ISNULL(P2.Pers_Nachname, N'')) AS BP_Name
	FROM		dbo.PersPers PP
				LEFT OUTER JOIN
				dbo.Personen P1	ON PP.Pers_ID = P1.Pers_ID
				LEFT OUTER JOIN
				dbo.Personen P2	ON PP.Pers_ID_Bezugsperson = P2.Pers_ID
				LEFT OUTER JOIN
				dbo.Benutzer B1 ON PP.PersPers_angelegt_durch = B1.Benutzer_ID
				LEFT OUTER JOIN
				dbo.Benutzer B2 ON PP.PersPers_geändert_durch = B2.Benutzer_ID
	WHERE		PP.PersPers_ID = @intID
	RETURN
	END

-- Liste Mehrfachtreffer im Personenmenü
If	@intAufrufart = 2
	BEGIN
	SELECT		PP.PersPers_ID, P.Pers_ID, P.Pers_Nachname, P.Pers_Vorname, P.Pers_Geburtsdatum,
				PP.PersPers_Beziehung, Kat.Kat_Klartext, PP.PersPers_inaktuell
	FROM		dbo.Personen P
				INNER JOIN
				dbo.PersPers PP ON P.Pers_ID = PP.Pers_ID_Bezugsperson
				LEFT OUTER JOIN
				dbo.Katalogwerte Kat	ON	Kat.Kat_Schlüssel = 41
										AND	Kat.Kat_Wert = PP.PersPers_Beziehung
	WHERE		PP.Pers_ID = @intID
			AND	(PP.PersPers_inaktuell = @bPersPers_inaktuell OR @bPersPers_inaktuell is null)
	ORDER BY	P.Pers_Nachname, P.Pers_Vorname
	RETURN
	END

RETURN
GO
