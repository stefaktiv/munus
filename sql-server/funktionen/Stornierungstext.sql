USE [Munus]
GO
/****** Objekt:  UserDefinedFunction [dbo].[Stornierungstext]    Skriptdatum: 14.11.2026 23:19:06 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO




CREATE FUNCTION [dbo].[Stornierungstext] (@intPersFZ_ID int)



RETURNS NVARCHAR(MAX)


AS

BEGIN

DECLARE @strAusgabetext						nvarchar(MAX)
DECLARE	@intPersFZ_Gesamtzahlung			money 
DECLARE	@intPersFZ_Storno_offener_Betrag	money





SELECT	@intPersFZ_Gesamtzahlung			= ISNULL(Bezahlter_Betrag, 0) + ISNULL(Stornozahlung, 0), 
		@intPersFZ_Storno_offener_Betrag	= ISNULL(Stornogebühren, 0) - ISNULL(Bezahlter_Betrag, 0) - ISNULL(Stornozahlung, 0)

FROM	PersFZ PFZ

		LEFT OUTER JOIN
		(	SELECT		PersFZ_ID, SUM(BU_Betrag) AS Bezahlter_Betrag
			FROM		Buchungen
			WHERE		BUA_ID IN (11, 111)
			GROUP BY	PersFZ_ID) AS BB ON BB.PersFZ_ID = PFZ.PersFZ_ID

		LEFT OUTER JOIN
		(	SELECT		PersFZ_ID, SUM(BU_Betrag) AS Stornozahlung
			FROM		Buchungen
			WHERE		BUA_ID IN (13, 113)
			GROUP BY	PersFZ_ID) AS SZ ON SZ.PersFZ_ID = PFZ.PersFZ_ID

		LEFT OUTER JOIN
		(	SELECT		PersFZ_ID, SUM(BU_Betrag) AS Stornogebühren
			FROM		Buchungen
			WHERE		BUA_ID = 53
			GROUP BY	PersFZ_ID) AS SG ON SG.PersFZ_ID = PFZ.PersFZ_ID
										
		WHERE	PFZ.PersFZ_ID = @intPersFZ_ID 


		


SET @strAusgabetext =	(	SELECT CASE 
							
							WHEN @intPersFZ_Storno_offener_Betrag < 0	THEN	'Da Du bereits ' + dbo.Geldbetrag(@intPersFZ_Gesamtzahlung) + ' € bezahlt hast, bekommst Du von uns ' +
																				dbo.Geldbetrag(Abs(@intPersFZ_Storno_offener_Betrag)) + ' € zurückerstattet. Den Betrag werden wir Dir in den nächsten Wochen überweisen.'
							
							WHEN @intPersFZ_Storno_offener_Betrag = 0	THEN	'Exakt diesen Betrag hast Du uns bereits überwiesen. Es müssen daher keine Kosten mehr bezahlt werden.'
							
							WHEN @intPersFZ_Storno_offener_Betrag > 0	AND 
								 @intPersFZ_Gesamtzahlung > 0			THEN	'Du hast zwar bereits ' + dbo.Geldbetrag(@intPersFZ_Gesamtzahlung) + ' € angezahlt, da die Stornokosten aber über diesem Betrag ' +
																				'liegen, bitten wir Dich die fehlenden ' + dbo.Geldbetrag(ABS(@intPersFZ_Storno_offener_Betrag)) + 
																				' € innerhalb der nächsten zwei Wochen noch zu überweisen!'
							
							WHEN @intPersFZ_Storno_offener_Betrag > 0	AND 
								 @intPersFZ_Gesamtzahlung = 0			THEN	'Bitte überweise diesen Betrag innerhalb der nächsten zwei Wochen auf das rechts unten genannte Konto.'
							
							END)



RETURN @strAusgabetext


END



GO
