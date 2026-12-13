USE [Munus]
GO
/****** Objekt:  StoredProcedure [dbo].[Prod_Update_Umsatz]    Skriptdatum: 14.11.2026 23:19:07 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO



CREATE PROCEDURE [dbo].[Prod_Update_Umsatz]

		@intUms_ID							int				= 0,
		@intBU_ID							int				= NULL,
		@strUms_Kundennummer				nvarchar(10)	= NULL,
		@strUms_Kontonummer					nvarchar(10)	= NULL,
		@strUms_BLZ							nvarchar(10)	= NULL,
		@intUms_Betrag						money			= NULL,
		@strUms_Währung						nvarchar(10)	= NULL,
		@dUms_Buchungsdatum					datetime		= NULL,
		@strUms_Auftraggeber				nvarchar(100)	= NULL,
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
		@bUms_bearbeitet					bit				= NULL,
		@intBenutzer_ID					int	= NULL,
		@intAufrufart						int				= 1



AS  

IF  @intUms_ID = 0
    RETURN


-- Es sollen nur die übergebenen Werte geändert werden - Nullwerte werden ignoriert
IF	@intAufrufart = 1

	BEGIN

	UPDATE dbo.Umsätze

	SET		BU_ID							= COALESCE(@intBU_ID, BU_ID), 
			Ums_Kundennummer				= COALESCE(@strUms_Kundennummer, Ums_Kundennummer), 
			Ums_Kontonummer					= COALESCE(@strUms_Kontonummer, Ums_Kontonummer), 
			Ums_BLZ							= COALESCE(@strUms_BLZ, Ums_BLZ), 
			Ums_Betrag						= COALESCE(@intUms_Betrag, Ums_Betrag), 
			Ums_Währung						= COALESCE(@strUms_Währung, Ums_Währung), 
			Ums_Buchungsdatum				= COALESCE(@dUms_Buchungsdatum, Ums_Buchungsdatum), 
			Ums_Auftraggeber				= COALESCE(@strUms_Auftraggeber, Ums_Auftraggeber), 
			Ums_Kontonummer_Partner			= COALESCE(@strUms_Kontonummer_Partner, Ums_Kontonummer_Partner), 
			Ums_BLZ_Partner					= COALESCE(@strUms_BLZ_Partner, Ums_BLZ_Partner), 
			Ums_IBAN_Partner				= COALESCE(@strUms_IBAN_Partner, Ums_IBAN_Partner), 
			Ums_BIC_Partner					= COALESCE(@strUms_BIC_Partner, Ums_BIC_Partner), 
			Ums_Verwendungszweck			= COALESCE(@strUms_Verwendungszweck, Ums_Verwendungszweck), 
			Ums_Verwendungszweck_Sepa		= COALESCE(@strUms_Verwendungszweck_Sepa, Ums_Verwendungszweck_Sepa), 
			Ums_Kontostand_Vorher_Betrag	= COALESCE(@intUms_Kontostand_Vorher_Betrag, Ums_Kontostand_Vorher_Betrag), 
			Ums_Kontostand_Vorher_Datum		= COALESCE(@dUms_Kontostand_Vorher_Datum, Ums_Kontostand_Vorher_Datum), 
			Ums_Kontostand_Nachher_Betrag	= COALESCE(@intUms_Kontostand_Nachher_Betrag, Ums_Kontostand_Nachher_Betrag), 
			Ums_Kontostand_Nachher_Datum	= COALESCE(@dUms_Kontostand_Nachher_Datum, Ums_Kontostand_Nachher_Datum), 
			Ums_Kontostand_laufend			= COALESCE(@intUms_Kontostand_laufend, Ums_Kontostand_laufend), 
			Ums_Kontostand_Datum			= COALESCE(@dUms_Kontostand_Datum, Ums_Kontostand_Datum), 
			Ums_bearbeitet					= COALESCE(@bUms_bearbeitet, Ums_bearbeitet), 
			Ums_letzte_Änderung				= CONVERT(DATE, GETDATE()), 
			Ums_geändert_durch				= @intBenutzer_ID 

	WHERE Ums_ID= @intUms_ID

	SELECT @@ROWCOUNT AS Treffer

	RETURN

	END


-- Es sollen alle Werte geändert werden - Nullwerte werden auch geschrieben
IF	@intAufrufart = 2

	BEGIN

	UPDATE dbo.Umsätze

	SET		BU_ID							= @intBU_ID,  
			Ums_Kundennummer				= @strUms_Kundennummer,  
			Ums_Kontonummer					= @strUms_Kontonummer,  
			Ums_BLZ							= @strUms_BLZ,  
			Ums_Betrag						= @intUms_Betrag,  
			Ums_Währung						= @strUms_Währung,  
			Ums_Buchungsdatum				= @dUms_Buchungsdatum,  
			Ums_Auftraggeber				= @strUms_Auftraggeber,  
			Ums_Kontonummer_Partner			= @strUms_Kontonummer_Partner,  
			Ums_BLZ_Partner					= @strUms_BLZ_Partner,  
			Ums_IBAN_Partner				= @strUms_IBAN_Partner,  
			Ums_BIC_Partner					= @strUms_BIC_Partner,  
			Ums_Verwendungszweck			= @strUms_Verwendungszweck,  
			Ums_Verwendungszweck_Sepa		= @strUms_Verwendungszweck_Sepa,  
			Ums_Kontostand_Vorher_Betrag	= @intUms_Kontostand_Vorher_Betrag,  
			Ums_Kontostand_Vorher_Datum		= @dUms_Kontostand_Vorher_Datum,  
			Ums_Kontostand_Nachher_Betrag	= @intUms_Kontostand_Nachher_Betrag,  
			Ums_Kontostand_Nachher_Datum	= @dUms_Kontostand_Nachher_Datum,  
			Ums_Kontostand_laufend			= @intUms_Kontostand_laufend,  
			Ums_Kontostand_Datum			= @dUms_Kontostand_Datum,  
			Ums_bearbeitet					= @bUms_bearbeitet,  
			Ums_letzte_Änderung				= CONVERT(DATE, GETDATE()), 
			Ums_geändert_durch				= @intBenutzer_ID 

	WHERE Ums_ID= @intUms_ID

	SELECT @@ROWCOUNT AS Treffer

	RETURN

	END



GO
