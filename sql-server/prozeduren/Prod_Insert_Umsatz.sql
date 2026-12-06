USE [Munus]
GO
/****** Objekt:  StoredProcedure [dbo].[Prod_Insert_Umsatz]    Skriptdatum: 14.11.2026 23:19:07 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO



CREATE PROCEDURE [dbo].[Prod_Insert_Umsatz]

    @intUms_ID_extern					int				= 0,
	@intKto_ID							int				= 0,
	@strUms_Kundennummer				nvarchar(10)	= NULL,
    @strUms_Kontonummer					nvarchar(10)	= NULL,
    @strUms_BLZ							nvarchar(10)	= NULL,
    @intUms_Betrag						money			= NULL,
    @strUms_Währung						nvarchar(10)	= NULL,
    @dUms_Buchungsdatum					datetime		= NULL,
    @strUms_Auftraggeber				nvarchar(100)	= NULL,
	@intUms_Kto_ID_Partner				int				= 0,
    @strUms_Kontonummer_Partner			nvarchar(30)	= NULL,
    @strUms_BLZ_Partner					nvarchar(20)	= NULL,
	@strUms_IBAN_Partner				nvarchar(30)	= NULL,
    @strUms_BIC_Partner					nvarchar(10)	= NULL,
    @strUms_Verwendungszweck			nvarchar(255)	= NULL,
    @strUms_Verwendungszweck_Sepa		nvarchar(255)	= NULL,
    @intUms_Kontostand_Vorher_Betrag	money			= NULL,
    @dUms_Kontostand_Vorher_Datum		datetime		= NULL,
    @intUms_Kontostand_Nachher_Betrag	money			= NULL,
    @dUms_Kontostand_Nachher_Datum		datetime		= NULL,
	@intUms_Kontostand_laufend			money			= NULL,
    @dUms_Kontostand_Datum				datetime		= NULL,    
	@bUms_bearbeitet					bit				= 0,
    @intBenutzer_ID					int	= NULL


AS


SET NOCOUNT ON

DECLARE	@intAnzahl		int
DECLARE @intUms_ID      int



-- Erst prüfen, ob die Buchung schon vorhanden ist, damit keine doppelten Buchungen angelegt werden
IF	@intUms_ID_extern = 0	OR	@intUms_ID_extern IS NULL
	BEGIN
	SET @intAnzahl =	(	SELECT		COUNT(*)
							FROM		Umsätze
							WHERE		Ums_Kontonummer								=	@strUms_Kontonummer
									AND	Ums_BLZ										=	@strUms_BLZ
									AND Ums_Betrag									=	@intUms_Betrag
									AND Ums_Währung									=	@strUms_Währung
									AND Ums_Buchungsdatum							=	@dUms_Buchungsdatum
									AND	Ums_Auftraggeber							=	@strUms_Auftraggeber
									AND	Ums_Kontonummer_Partner						=	@strUms_Kontonummer_Partner
									AND	Ums_BLZ_Partner								=	@strUms_BLZ_Partner
									AND	Ums_IBAN_Partner							=	@strUms_IBAN_Partner
									AND	Ums_BIC_Partner								=	@strUms_BIC_Partner
									AND	Ums_Verwendungszweck						=	@strUms_Verwendungszweck
									AND	Ums_Verwendungszweck_Sepa					=	@strUms_Verwendungszweck_Sepa

						)
	END

	ELSE

	BEGIN
	SET @intAnzahl =	(	SELECT		COUNT(*)
							FROM		Umsätze
							WHERE		Ums_Kontonummer								=	@strUms_Kontonummer
									AND	Ums_BLZ										=	@strUms_BLZ
									AND Ums_Betrag									=	@intUms_Betrag
									AND Ums_Buchungsdatum							=	@dUms_Buchungsdatum
									AND Ums_ID_extern								=	@intUms_ID_extern
						)
	END






-- Die Buchung ist schon vorhanden - jetzt aussteigen
IF	@intAnzahl > 0
	BEGIN
	SELECT -1 AS Ums_ID
	RETURN
	END



-- Die Buchung ist noch nicht vorhanden - jetzt eintragen
INSERT INTO		Umsätze		(	Ums_ID_extern,
								Kto_ID,
								Ums_Kundennummer, 
								Ums_Kontonummer, 
								Ums_BLZ, 
								Ums_Betrag, 
								Ums_Währung, 
								Ums_Buchungsdatum, 
								Ums_Auftraggeber, 
								Ums_Kto_ID_Partner,
								Ums_Kontonummer_Partner, 
								Ums_BLZ_Partner, 
								Ums_IBAN_Partner,
								Ums_BIC_Partner,
								Ums_Verwendungszweck,
								Ums_Verwendungszweck_Sepa,
								Ums_Kontostand_Vorher_Betrag, 
								Ums_Kontostand_Vorher_Datum, 
								Ums_Kontostand_Nachher_Betrag, 
								Ums_Kontostand_Nachher_Datum, 
								Ums_Kontostand_laufend,
								Ums_Kontostand_Datum,
								Ums_bearbeitet,
								Ums_Anlagedatum, 
								Ums_angelegt_durch, 
								Ums_letzte_Änderung, 
								Ums_geändert_durch
							) 


 VALUES						(	@intUms_ID_extern,
								@intKto_ID,
								@strUms_Kundennummer, 
								@strUms_Kontonummer, 
								@strUms_BLZ, 
								@intUms_Betrag, 
								@strUms_Währung, 
								@dUms_Buchungsdatum, 
								@strUms_Auftraggeber, 
								@intUms_Kto_ID_Partner,
								@strUms_Kontonummer_Partner, 
								@strUms_BLZ_Partner, 
								@strUms_IBAN_Partner,
								@strUms_BIC_Partner,
								@strUms_Verwendungszweck, 
								@strUms_Verwendungszweck_Sepa,
								@intUms_Kontostand_Vorher_Betrag, 
								@dUms_Kontostand_Vorher_Datum, 
								@intUms_Kontostand_Nachher_Betrag, 
								@dUms_Kontostand_Nachher_Datum, 
								@intUms_Kontostand_laufend,
								@dUms_Kontostand_Datum,
								@bUms_bearbeitet, 
								CONVERT(DATE, GETDATE()), 
								@intBenutzer_ID, 
								CONVERT(DATE, GETDATE()), 
								@intBenutzer_ID)


SET @intUms_ID = SCOPE_IDENTITY()

SELECT @intUms_ID AS Ums_ID


RETURN




GO
