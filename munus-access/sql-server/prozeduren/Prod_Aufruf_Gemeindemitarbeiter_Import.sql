USE [Munus]
GO
/****** Objekt:  StoredProcedure [dbo].[Prod_Aufruf_Gemeindemitarbeiter_Import]    Skriptdatum: 14.11.2026 23:19:07 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO



CREATE PROCEDURE [dbo].[Prod_Aufruf_Gemeindemitarbeiter_Import] 
           

AS

SELECT		PersGmd_XML_ID, GM_ID, 
			Pers_ID, Pers_Nachname, Pers_Geburtsname,  Pers_Vorname, Pers_Vorname_Weitere, Pers_Geburtsdatum,
			Pers_Geburtsort, Pers_Geschlecht, Pers_Religion,
			Adr_ID, Email_ID, Handy_ID, Fax_ID, Tel_ID,
			-- 28.11.2026: Rufnummern ergänzt (Telefon_geändert, Handy_geändert und Fax_geändert vergleichen sie)
			Tel_Landesvorwahl, Tel_Vorwahl, Tel_Rufnummer, Handy_Landesvorwahl, Handy_Vorwahl, Handy_Rufnummer,
			Fax_Landesvorwahl, Fax_Vorwahl, Fax_Rufnummer,
			Gmd_ID, Gmd_Name, Gmd_Ort, PersGmd_ID, GM_importiert, GM_bearbeitet

FROM		PersGmd_XML PGX

WHERE		GM_Status = 2


RETURN





GO
