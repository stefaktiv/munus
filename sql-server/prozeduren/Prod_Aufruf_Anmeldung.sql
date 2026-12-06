USE [Munus]
GO
/****** Objekt:  StoredProcedure [dbo].[Prod_Aufruf_Anmeldung]    Skriptdatum: 14.11.2026 23:19:07 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO




CREATE PROCEDURE [dbo].[Prod_Aufruf_Anmeldung] 
           
@intPersFZ_ID		int
		


AS  



SELECT	PersFZ_ID, Pers_ID, FZ_ID, PersFZ_Status_Person, PersFZ_Freizeitleiter, PersFZ_Kassierer, 
		PersFZ_Materialwart, PersFZ_Küche, PersFZ_Teilnahmebestätigung, PersFZ_Teilnahmebestätigung_Datum, 
		PersFZ_Teilnahmebestätigung_per_Post, PersFZ_Teilnahmebestätigung_Emailrückmeldung, PersFZ_Link_ZC, 
		PersFZ_Link_bestätigt_am, PersFZ_Link_bestätigt_IP, PersFZ_Freizeitbrief_verschickt, 
		PersFZ_Freizeitbrief_verschickt_am, PersFZ_Warteliste, PersFZ_Elternbestätigung, 
		PersFZ_Elternbestätigung_angefordert_am, PersFZ_Anmeldedatum, PersFZ_Anmeldezeit, PersFZ_Anmelde_IP, 
		PersFZ_spätere_Anreise, PersFZ_frühere_Abreise, PersFZ_Zahlung_angemahnt, PersFZ_Datum_Mahnung, 
		PersFZ_Absage, PersFZ_Absage_Datum, PersFZ_Absage_Grund, PersFZ_Stornierung, PersFZ_Stornierung_am, 
		PersFZ_Stornierung_bestätigt_am, PersFZ_Quelle, PersFZ_Gruppenanmeldung, PersFZ_Gruppenanmeldung_durch, 
		PersFZ_Hinweistext, PersFZ_Optionsfeld_1_Titel, PersFZ_Optionsfeld_1_Inhalt, 
		PersFZ_Optionsfeld_2_Titel, PersFZ_Optionsfeld_2_Inhalt, PersFZ_Optionsfeld_3_Titel, 
		PersFZ_Optionsfeld_3_Inhalt, PersFZ_Aufmerksam, PersFZ_TN_anwesend, PersFZ_Anlagedatum, 
		PersFZ_angelegt_durch, PersFZ_Letzte_Änderung, PersFZ_geändert_durch, PersFZ_Änderungshinweis
FROM	dbo.PersFZ
WHERE	PersFZ_ID = @intPersFZ_ID


RETURN




GO
