USE [Munus]
GO
/****** Objekt:  UserDefinedFunction [dbo].[Buchungsrelevanz]    Skriptdatum: 14.11.2026 23:19:06 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO


CREATE FUNCTION [dbo].[Buchungsrelevanz] (@intBU_ID	int)


RETURNS NVARCHAR(255)


AS

BEGIN


DECLARE @strAusgabetext			nvarchar(255)
DECLARE @intBK_ID				int
DECLARE @intFZ_ID				int
DECLARE @intBUA_ID				int


-- Variablen befüllen
SELECT	@intBK_ID	= BK_ID,
		@intFZ_ID	= FZ_ID,
		@intBUA_ID	= BUA_ID
FROM	Buchungen 
WHERE	BU_ID = @intBU_ID	



-- Es ist noch keine Buchungsart ausgewählt
IF	@intBUA_ID IS NULL OR @intBUA_ID = 0
	BEGIN
	SET @strAusgabetext = 'Die Buchung hat keine Auswirkung auf die EÜR - keine Buchungsart ausgewählt'
	RETURN @strAusgabetext
	END


-- Es handelt sich um eine reguläre Buchung / KEINE Freizeitbuchung
IF	@intBK_ID > 0
	BEGIN
	SET	@strAusgabetext	=	(	SELECT	CASE WHEN	BUA_EÜR=1 
										THEN		CASE WHEN	BK_Nummer = 99 OR BUK_Nummer = 99

													THEN		'Die Buchung hat keine Auswirkung auf die EÜR aufgrund der Buchungsnummer oder -kategorie 99'
													
													ELSE		'Auswirkung auf EÜR: ' + CONVERT(nvarchar, BU_Betrag) + ' Euro - Buchungskonto: ' +
																CONVERT(nvarchar, BUK_Nummer) + ' ' + CONVERT(nvarchar, BK_Nummer) + ' ' +
																BK_Titel
																END
														 
										ELSE		'Die Buchung hat keine Auswirkung auf die EÜR aufgrund der gewählten Buchungsart' 
										END
							
									FROM	Buchungen BU
			
											LEFT OUTER JOIN
											Buchungsart BUA ON BU.BUA_ID = BUA.BUA_ID

											LEFT OUTER JOIN
											Buchungskonten BK ON BU.BK_ID = BK.BK_ID

											LEFT OUTER JOIN
											Buchungskategorien BUK ON BUK.BUK_ID = BK.BUK_ID

									WHERE	Bu_ID = @intBU_ID
							)

	END


-- Es handelt sich um eine Freizeitbuchung // KEINE reguläre Buchung
IF	@intFZ_ID > 0
	BEGIN
	SET	@strAusgabetext	=	(	SELECT	CASE WHEN	BUA_EÜR=1 
										
										THEN		CASE WHEN	BU_Betrag > 0
													
													THEN		CASE WHEN	BUKE.BUK_Nummer = 99 OR BUKE.BUK_ID IS NULL
																THEN		'Die Buchung hat keine Auswirkung auf die EÜR aufgrund der Buchungskategorie 99  oder leerer Buchungskategorie bei FZ_Einnahmen'
																ELSE		'Auswirkung auf EÜR: ' + CONVERT(nvarchar, BU_Betrag) + ' Euro - Buchungskonto: ' +
																			CONVERT(nvarchar, BUKE.BUK_Nummer) + ' 00 ' + CONVERT(nvarchar, BU.FZ_ID) + ' ' +
																			BUKE.BUK_Titel
																END						
													
													ELSE		CASE WHEN	BUKA.BUK_Nummer = 99 OR BUKA.BUK_ID IS NULL
																THEN		'Die Buchung hat keine Auswirkung auf die EÜR aufgrund Buchungskategorie 99 oder leerer Buchungskategorie bei FZ_Ausgaben'
																ELSE		'Auswirkung auf EÜR: ' + CONVERT(nvarchar, BU_Betrag) + ' Euro - Buchungskonto: ' +
																			CONVERT(nvarchar, BUKA.BUK_Nummer) + ' 00 ' + CONVERT(nvarchar, BU.FZ_ID) + ' ' +
																			BUKA.BUK_Titel
																END			
													
													END	 
										
										
										ELSE		'Die Buchung hat keine Auswirkung auf die EÜR aufgrund der gewählten Buchungsart' 
										END
							
									FROM	Buchungen BU
			
											LEFT OUTER JOIN
											Buchungsart BUA ON BU.BUA_ID = BUA.BUA_ID

											LEFT OUTER JOIN
											Freizeiten F ON BU.FZ_ID = F.FZ_ID

											LEFT OUTER JOIN
											Buchungskategorien BUKE ON BUKE.BUK_ID = F.BUK_ID_Einnahmen

											LEFT OUTER JOIN
											Buchungskategorien BUKA ON BUKA.BUK_ID = F.BUK_ID_Ausgaben



									WHERE	Bu_ID = @intBU_ID
							)

	END




RETURN @strAusgabetext


END

GO
