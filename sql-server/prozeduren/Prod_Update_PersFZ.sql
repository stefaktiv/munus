USE [Munus]
GO
/****** Objekt:  StoredProcedure [dbo].[Prod_Update_PersFZ]    Skriptdatum: 14.11.2026 23:19:07 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE PROCEDURE [dbo].[Prod_Update_PersFZ]

	@intPersFZ_ID										int					= 0,
	@intPers_ID											int					= NULL,
	@intFZ_ID											int					= NULL,
	@strPersFZ_Status_Person							nvarchar(50)		= NULL,
	@bPersFZ_Freizeitleiter								bit					= NULL,
	@bPersFZ_Kassierer									bit					= NULL,
	@bPersFZ_Materialwart								bit					= NULL,
	@bPersFZ_Küche										bit					= NULL,
	@bPersFZ_Teilnahmebestätigung						bit					= NULL,
	@dPersFZ_Teilnahmebestätigung_Datum					datetime			= NULL,
	@bPersFZ_Teilnahmebestätigung_per_Post				bit					= NULL,
	@bPersFZ_Teilnahmebestätigung_Emailrückmeldung		bit					= NULL,
	@strPersFZ_Link_ZC									nvarchar(50)		= NULL,
	@dPersFZ_Link_bestätigt_am							datetime			= NULL,
	@strPersFZ_Link_bestätigt_IP						nvarchar(20)		= NULL,
	@bPersFZ_Freizeitbrief_verschickt					bit					= NULL,
	@dPersFZ_Freizeitbrief_verschickt_am				datetime			= NULL,
	@bPersFZ_Warteliste									bit					= NULL,
	@bPersFZ_Elternbestätigung							bit					= NULL,
	@dPersFZ_Elternbestätigung_angefordert_am			datetime			= NULL,
	@dPersFZ_Anmeldedatum								datetime			= NULL,
	@strPersFZ_Anmeldezeit								nvarchar(8)			= NULL,
	@strPersFZ_Anmelde_IP								nvarchar(15)		= NULL,
	@dPersFZ_spätere_Anreise							datetime			= NULL,
	@dPersFZ_frühere_Abreise							datetime			= NULL,
	@bPersFZ_Zahlung_angemahnt							bit					= NULL,
	@dPersFZ_Datum_Mahnung								datetime			= NULL,
	@bPersFZ_Absage										bit					= NULL,
	@dPersFZ_Absage_Datum								datetime			= NULL,
	@strPersFZ_Absage_Grund								nvarchar(255)		= NULL,
	@bPersFZ_Stornierung								bit					= NULL,
	@dPersFZ_Stornierung_am								datetime			= NULL,
	@dPersFZ_Stornierung_bestätigt_am					datetime			= NULL,
	@strPersFZ_Quelle									nvarchar(255)		= NULL,
	@bPersFZ_Gruppenanmeldung							bit					= NULL,
	@strPersFZ_Gruppenanmeldung_durch					nvarchar(255)		= NULL,
	@strPersFZ_Hinweistext								nvarchar(255)		= NULL,
	@intPersFZ_Aufmerksam								int					= NULL,	-- Katalog 44 "Aufmerksam geworden durch"
	@bPersFZ_TN_anwesend								bit					= NULL,
	@intBenutzer_ID									int		= NULL,
	@intAufrufart										int					= 1



AS  



IF 	@intPersFZ_ID = 0
	RETURN



-- Es sollen nur die übergebenen Werte geändert werden - Nullwerte werden ignoriert
IF	@intAufrufart = 1

	BEGIN

	UPDATE dbo.PersFZ

	SET		Pers_ID											= COALESCE(@intPers_ID, Pers_ID), 
			FZ_ID											= COALESCE(@intFZ_ID, FZ_ID), 
			PersFZ_Status_Person							= COALESCE(@strPersFZ_Status_Person, PersFZ_Status_Person), 
			PersFZ_Freizeitleiter							= COALESCE(@bPersFZ_Freizeitleiter, PersFZ_Freizeitleiter), 
			PersFZ_Kassierer								= COALESCE(@bPersFZ_Kassierer, PersFZ_Kassierer), 
			PersFZ_Materialwart								= COALESCE(@bPersFZ_Materialwart, PersFZ_Materialwart), 
			PersFZ_Küche									= COALESCE(@bPersFZ_Küche, PersFZ_Küche), 
			PersFZ_Teilnahmebestätigung						= COALESCE(@bPersFZ_Teilnahmebestätigung, PersFZ_Teilnahmebestätigung), 
			PersFZ_Teilnahmebestätigung_Datum				= COALESCE(@dPersFZ_Teilnahmebestätigung_Datum, PersFZ_Teilnahmebestätigung_Datum), 
			PersFZ_Teilnahmebestätigung_per_Post			= COALESCE(@bPersFZ_Teilnahmebestätigung_per_Post, PersFZ_Teilnahmebestätigung_per_Post), 
			PersFZ_Teilnahmebestätigung_Emailrückmeldung	= COALESCE(@bPersFZ_Teilnahmebestätigung_Emailrückmeldung, PersFZ_Teilnahmebestätigung_Emailrückmeldung), 
			PersFZ_Link_ZC									= COALESCE(@strPersFZ_Link_ZC, PersFZ_Link_ZC), 
			PersFZ_Link_bestätigt_am						= COALESCE(@dPersFZ_Link_bestätigt_am, PersFZ_Link_bestätigt_am), 
			PersFZ_Link_bestätigt_IP						= COALESCE(@strPersFZ_Link_bestätigt_IP, PersFZ_Link_bestätigt_IP), 
			PersFZ_Freizeitbrief_verschickt					= COALESCE(@bPersFZ_Freizeitbrief_verschickt, PersFZ_Freizeitbrief_verschickt), 
			PersFZ_Freizeitbrief_verschickt_am				= COALESCE(@dPersFZ_Freizeitbrief_verschickt_am, PersFZ_Freizeitbrief_verschickt_am), 
			PersFZ_Warteliste								= COALESCE(@bPersFZ_Warteliste, PersFZ_Warteliste), 
			PersFZ_Elternbestätigung						= COALESCE(@bPersFZ_Elternbestätigung, PersFZ_Elternbestätigung), 
			PersFZ_Elternbestätigung_angefordert_am			= COALESCE(@dPersFZ_Elternbestätigung_angefordert_am, PersFZ_Elternbestätigung_angefordert_am), 
			PersFZ_Anmeldedatum								= COALESCE(@dPersFZ_Anmeldedatum, PersFZ_Anmeldedatum), 
			PersFZ_Anmeldezeit								= COALESCE(@strPersFZ_Anmeldezeit, PersFZ_Anmeldezeit), 
			PersFZ_Anmelde_IP								= COALESCE(@strPersFZ_Anmelde_IP, PersFZ_Anmelde_IP), 
			PersFZ_spätere_Anreise							= COALESCE(@dPersFZ_spätere_Anreise, PersFZ_spätere_Anreise), 
			PersFZ_frühere_Abreise							= COALESCE(@dPersFZ_frühere_Abreise, PersFZ_frühere_Abreise), 
			PersFZ_Zahlung_angemahnt						= COALESCE(@bPersFZ_Zahlung_angemahnt, PersFZ_Zahlung_angemahnt), 
			PersFZ_Datum_Mahnung							= COALESCE(@dPersFZ_Datum_Mahnung, PersFZ_Datum_Mahnung), 
			PersFZ_Absage									= COALESCE(@bPersFZ_Absage, PersFZ_Absage), 
			PersFZ_Absage_Datum								= COALESCE(@dPersFZ_Absage_Datum, PersFZ_Absage_Datum), 
			PersFZ_Absage_Grund								= COALESCE(@strPersFZ_Absage_Grund, PersFZ_Absage_Grund), 
			PersFZ_Stornierung								= COALESCE(@bPersFZ_Stornierung, PersFZ_Stornierung), 
			PersFZ_Stornierung_am							= COALESCE(@dPersFZ_Stornierung_am, PersFZ_Stornierung_am), 
			PersFZ_Stornierung_bestätigt_am					= COALESCE(@dPersFZ_Stornierung_bestätigt_am, PersFZ_Stornierung_bestätigt_am), 
			PersFZ_Quelle									= COALESCE(@strPersFZ_Quelle, PersFZ_Quelle), 
			PersFZ_Gruppenanmeldung							= COALESCE(@bPersFZ_Gruppenanmeldung, PersFZ_Gruppenanmeldung), 
			PersFZ_Gruppenanmeldung_durch					= COALESCE(@strPersFZ_Gruppenanmeldung_durch, PersFZ_Gruppenanmeldung_durch), 
			PersFZ_Hinweistext								= COALESCE(@strPersFZ_Hinweistext, PersFZ_Hinweistext), 
			PersFZ_Aufmerksam								= COALESCE(@intPersFZ_Aufmerksam, PersFZ_Aufmerksam), 
			PersFZ_TN_anwesend								= COALESCE(@bPersFZ_TN_anwesend, PersFZ_TN_anwesend), 
			PersFZ_Letzte_Änderung							= CONVERT(DATE, GETDATE()), 
			PersFZ_geändert_durch							= @intBenutzer_ID,
			PersFZ_Änderungshinweis = NULL 

	WHERE PersFZ_ID= @intPersFZ_ID

	SELECT @@ROWCOUNT AS Treffer

	RETURN

	END


-- Es sollen alle Werte geändert werden - Nullwerte werden auch geschrieben
IF	@intAufrufart = 2

	BEGIN

	UPDATE dbo.PersFZ

	SET		Pers_ID											= @intPers_ID,
			FZ_ID											= @intFZ_ID, 
			PersFZ_Status_Person							= @strPersFZ_Status_Person,
			PersFZ_Freizeitleiter							= @bPersFZ_Freizeitleiter, 
			PersFZ_Kassierer								= @bPersFZ_Kassierer, 
			PersFZ_Materialwart								= @bPersFZ_Materialwart, 
			PersFZ_Küche									= @bPersFZ_Küche, 
			PersFZ_Teilnahmebestätigung						= @bPersFZ_Teilnahmebestätigung, 
			PersFZ_Teilnahmebestätigung_Datum				= @dPersFZ_Teilnahmebestätigung_Datum, 
			PersFZ_Teilnahmebestätigung_per_Post			= @bPersFZ_Teilnahmebestätigung_per_Post, 
			PersFZ_Teilnahmebestätigung_Emailrückmeldung	= @bPersFZ_Teilnahmebestätigung_Emailrückmeldung, 
			--PersFZ_Link_ZC									= @strPersFZ_Link_ZC, 
			--PersFZ_Link_bestätigt_am						= @dPersFZ_Link_bestätigt_am, 
			--PersFZ_Link_bestätigt_IP						= @strPersFZ_Link_bestätigt_IP, PersFZ_Link_bestätigt_IP), 
			PersFZ_Freizeitbrief_verschickt					= @bPersFZ_Freizeitbrief_verschickt, 
			PersFZ_Freizeitbrief_verschickt_am				= @dPersFZ_Freizeitbrief_verschickt_am, 
			PersFZ_Warteliste								= @bPersFZ_Warteliste, 
			PersFZ_Elternbestätigung						= @bPersFZ_Elternbestätigung, 
			PersFZ_Elternbestätigung_angefordert_am			= @dPersFZ_Elternbestätigung_angefordert_am, 
			PersFZ_Anmeldedatum								= @dPersFZ_Anmeldedatum, 
			PersFZ_Anmeldezeit								= @strPersFZ_Anmeldezeit, 
			--PersFZ_Anmelde_IP								= @strPersFZ_Anmelde_IP, 
			PersFZ_spätere_Anreise							= @dPersFZ_spätere_Anreise, 
			PersFZ_frühere_Abreise							= @dPersFZ_frühere_Abreise, 
			--PersFZ_Zahlung_angemahnt						= @bPersFZ_Zahlung_angemahnt, 
			--PersFZ_Datum_Mahnung							= @dPersFZ_Datum_Mahnung, 
			PersFZ_Absage									= @bPersFZ_Absage, 
			PersFZ_Absage_Datum								= @dPersFZ_Absage_Datum, 
			PersFZ_Absage_Grund								= @strPersFZ_Absage_Grund, 
			PersFZ_Stornierung								= @bPersFZ_Stornierung, 
			PersFZ_Stornierung_am							= @dPersFZ_Stornierung_am, 
			PersFZ_Stornierung_bestätigt_am					= @dPersFZ_Stornierung_bestätigt_am, 
			PersFZ_Quelle									= @strPersFZ_Quelle, 
			PersFZ_Gruppenanmeldung							= @bPersFZ_Gruppenanmeldung, 
			--PersFZ_Gruppenanmeldung_durch					= @strPersFZ_Gruppenanmeldung_durch,
			PersFZ_Hinweistext								= @strPersFZ_Hinweistext, 
			--PersFZ_Aufmerksam								= @intPersFZ_Aufmerksam, 
			--PersFZ_TN_anwesend								= @bPersFZ_TN_anwesend, 
			PersFZ_Letzte_Änderung							= CONVERT(DATE, GETDATE()), 
			PersFZ_geändert_durch							= @intBenutzer_ID,
			PersFZ_Änderungshinweis = NULL 

	WHERE PersFZ_ID= @intPersFZ_ID

	SELECT @@ROWCOUNT AS Treffer

	RETURN

	END



-- Datenänderung ausschließlich im Feld Hinweistext - es werden auch Nullwerte geschrieben
IF	@intAufrufart = 3

	BEGIN

	UPDATE	dbo.PersFZ

	SET		PersFZ_Hinweistext	= @strPersFZ_Hinweistext

	WHERE	PersFZ_ID= @intPersFZ_ID

	SELECT	@@ROWCOUNT AS Treffer

	RETURN

	END




RETURN

GO
