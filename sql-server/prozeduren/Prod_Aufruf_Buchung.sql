USE [Munus]
GO
/****** Objekt:  StoredProcedure [dbo].[Prod_Aufruf_Buchung]    Skriptdatum: 14.11.2026 23:19:07 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

CREATE PROCEDURE [dbo].[Prod_Aufruf_Buchung] 
           
	@intBU_ID			int,
	@intAufrufart		int = 1
		

AS  



-- Ruft eine bestimmte Buchung auf
IF	@intAufrufart = 1
	BEGIN
	SELECT	BU_ID, BK_ID, FZ_ID, PersFZ_ID, Pers_ID, Gmd_ID, JUR_ID, VER_ID, Org_ID, Res_ID, BUA_ID, Ums_ID, BUS_ID, BU_Datum, BU_Betrag, 
			BU_Text, BU_Belegnummer, BU_Beleg_fehlt, BU_Zusatztext, BU_gesperrt, BU_Anlagedatum, BU_angelegt_durch, BU_Letzte_Änderung, BU_geändert_durch
	FROM	dbo.Buchungen
	WHERE	BU_ID = @intBU_ID
	RETURN
	END


-- Erzeugt die Eckdaten zu einer Buchung anhand der bereits eingetragenen IDs
IF	@intAufrufart = 2
	BEGIN

	SELECT	BU_ID, (CONVERT(NVARCHAR, BUK_Nummer)  + ' ' + CONVERT(NVARCHAR, BK_Nummer) + ' ' + BK_Titel) AS BK_Titel,
			(CASE WHEN (BK.BK_ID > 0) OR (BU.BK_ID IS NULL AND BU.FZ_ID IS NULL AND BU.PersFZ_ID IS NULL) THEN 1 ELSE 0 END) AS BK_anzeigen, (Pers_Vorname + ' ' + Pers_Nachname) As Person, BUA_Titel, BUS_Titel,
			(FZ_Titel + ' in ' + FZ_Ort) as Freizeit, (CASE WHEN F.FZ_ID > 0 THEN 1 ELSE 0 END) AS FZ_anzeigen,
			(CASE WHEN BU_gesperrt = 0 THEN 1 ELSE 0 END) AS Aufrufart, BU_gesperrt, Org_Name, Gmd_Name

	FROM	dbo.Buchungen BU
			
			LEFT OUTER JOIN
			dbo.Buchungskonten BK ON BU.BK_ID = BK.BK_ID
			
			LEFT OUTER JOIN
			dbo.Buchungskategorien BUK ON BK.BUK_ID = BUK.BUK_ID

			LEFT OUTER JOIN
			dbo.Personen P ON BU.Pers_ID = P.Pers_ID

			LEFT OUTER JOIN
			dbo.Gemeinden G ON BU.Gmd_ID = G.Gmd_ID

			LEFT OUTER JOIN
			dbo.Organisationen O ON BU.Org_ID = O.Org_ID

			LEFT OUTER JOIN
			dbo.Buchungsart BUA ON BU.BUA_ID = BUA.BUA_ID

			LEFT OUTER JOIN
			dbo.Freizeiten F ON BU.FZ_ID = F.FZ_ID

			LEFT OUTER JOIN
			dbo.Buchungsschlagworte BUS ON BUS.BUS_ID = BU.BUS_ID


	WHERE	BU_ID = @intBU_ID

	RETURN

	END


-- Erzeugt die Eckdaten zu einer Buchung für das Etikett / den Aufkleber
IF	@intAufrufart = 3
	BEGIN

	SELECT	BU.BU_ID, BU_Datum, Ums_Kontonummer,
			(	CASE	WHEN BU.FZ_ID IS NULL
						THEN RIGHT('0' + CONVERT(NVARCHAR, BUK.BUK_Nummer), 2)  + ' ' + RIGHT('0' + CONVERT(NVARCHAR, BK_Nummer), 2) + ' ' + BK_Titel
						ELSE	(CASE	WHEN BU_Betrag > 0 
										THEN CONVERT(NVARCHAR, ISNULL(BUFE.BUK_Nummer, 0))  + ' 00 - ' + CONVERT(NVARCHAR, BU.FZ_ID) + ' ' + FZ_Titel
										ELSE CONVERT(NVARCHAR, ISNULL(BUFA.BUK_Nummer, 0))  + ' 00 - ' + CONVERT(NVARCHAR, BU.FZ_ID) + ' ' + FZ_Titel
										END)
						END) AS BK_Titel

	FROM	dbo.Buchungen BU
			
			LEFT OUTER JOIN
			dbo.Buchungskonten BK ON BU.BK_ID = BK.BK_ID
			
			LEFT OUTER JOIN
			dbo.Buchungskategorien BUK ON BK.BUK_ID = BUK.BUK_ID

			LEFT OUTER JOIN
			dbo.Freizeiten F ON F.FZ_ID = BU.FZ_ID

			LEFT OUTER JOIN
			dbo.Buchungskategorien BUFA ON F.BUK_ID_Ausgaben = BUFA.BUK_ID

			LEFT OUTER JOIN
			dbo.Buchungskategorien BUFE ON F.BUK_ID_Einnahmen = BUFE.BUK_ID

			LEFT OUTER JOIN
			dbo.Umsätze Ums ON Ums.Ums_ID = BU.Ums_ID

	WHERE	BU.BU_ID = @intBU_ID

	RETURN

	END





RETURN





GO
