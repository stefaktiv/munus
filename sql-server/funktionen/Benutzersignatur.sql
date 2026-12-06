USE [Munus]
GO
/****** Objekt:  UserDefinedFunction [dbo].[Benutzersignatur]    Skriptdatum: 14.11.2026 23:19:06 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

CREATE FUNCTION [dbo].[Benutzersignatur] (@intID int, @intID_Art int)

RETURNS NVARCHAR(MAX)

AS

BEGIN

DECLARE @strSignatur	nvarchar(MAX)


-- Eine E-Mailsignatur erstellen
-- Fehlende Angaben (NULL) werden als leerer Text behandelt; Zeilen ohne Inhalt
-- entfallen. So ist die Signatur nie NULL und macht den Mailtext nicht leer.
IF	@intID_Art = 1

	BEGIN

	SELECT		@strSignatur =	ISNULL(B.Benutzer_Vorname, '') + ' ' + ISNULL(B.Benutzer_Nachname, '') + '<br>' + 
								ISNULL(B.Benutzer_Funktion + '<br>', '') + '<br>' + 
								'--------------------------------------------------------------------------------------------------------------------------------------' + 
								'<br><B><FONT COLOR="#7FBA00">' +
								ISNULL(DE.DE_VER_Bezeichnung, '') + '</FONT></B><br>' +
								ISNULL(DE.DE_VER_Bezeichnung_Zusatz + '<br>', '') +
								ISNULL(AA.Adr_Straße + ' ' + ISNULL(CONVERT(NVARCHAR, AA.Adr_Nr_von), '') + ISNULL(AA.Adr_Buchstabe, '') + '<br>', '') +
								ISNULL(AA.Adr_PLZ + ' ' + AA.Adr_Ort + '<br>', '') + 
								'<br>' +
								ISNULL('Telefon: ' + ISNULL('(' + AR.Tel_Vorwahl + ') ', '') + AR.Tel_Rufnummer + '<br>', '') +
								ISNULL('Telefax: <tab to=t1>' + ISNULL('(' + AF.Tel_Vorwahl + ') ', '') + AF.Tel_Rufnummer + '<br>', '') +
								'<br>'+
								ISNULL('E-Mail: <tab to=t1><A HREF="mailto:' + AE.Email_Adresse + '">' + AE.Email_Adresse + '</a><br>', '') +
								ISNULL('Internet: <tab to=t1><A HREF="' + DE.DE_VER_URL + '">' + DE.DE_VER_URL + '</a><br>', '') + 
								'--------------------------------------------------------------------------------------------------------------------------------------' + 
								'<br>'

	FROM		Benutzer B

				LEFT OUTER JOIN
				Datenbankeinstellungen	DE			ON B.VER_ID = DE.DE_VER_ID

				LEFT OUTER JOIN
				dbo.Akt_Adresse_DE(0) AA			ON AA.DE_ID = DE.DE_ID

				LEFT OUTER JOIN
				dbo.Akt_Emailadresse_DE(0) AE		ON AE.DE_ID = DE.DE_ID

				LEFT OUTER JOIN
				dbo.Akt_Rufnummer_DE(0, 0, 0) AR	ON AR.DE_ID = DE.DE_ID

				LEFT OUTER JOIN
				dbo.Akt_Rufnummer_DE(0, 0, 1) AF	ON AF.DE_ID = DE.DE_ID

	WHERE		B.Benutzer_ID = @intID

	END


RETURN ISNULL(@strSignatur, '')

END

GO
