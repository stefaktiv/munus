USE [Munus]
GO
/****** Objekt:  StoredProcedure [dbo].[Prod_Insert_PersGmd_XML_Update]    Skriptdatum: 14.11.2026 23:19:07 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO



CREATE PROCEDURE [dbo].[Prod_Insert_PersGmd_XML_Update]

@intBenutzer_ID	int


AS

INSERT INTO PersGmd_XML  (	GM_ID, 
							Pers_ID, 
							Pers_Nachname, 
							Pers_Geburtsname, 
							Pers_Vorname, 
							Pers_Vorname_Weitere, 
							Pers_Geburtsdatum, 
							Pers_Geburtsort, 
							Pers_Geschlecht, 
							Pers_Religion, 
							Adr_ID, 
							Adr_Straße, 
							Adr_Nr_von, 
							Adr_Buchstabe, 
							Adr_PLZ, 
							Adr_Ort, 
							Adr_Zusatz, 
							Email_ID, 
							Email_Adresse, 
							Tel_ID, 
							Tel_Landesvorwahl, 
							Tel_Vorwahl, 
							Tel_Rufnummer, 
							Handy_ID, 
							Handy_Landesvorwahl, 
							Handy_Vorwahl, 
							Handy_Rufnummer, 
							Fax_ID, 
							Fax_Landesvorwahl, 
							Fax_Vorwahl, 
							Fax_Rufnummer, 
							Gmd_ID, 
							Gmd_Name, 
							Gmd_Ort, 
							Gmd_Konfession, 
							PersGmd_ID, 
							GM_Link_ZC, 
							GM_Link_letzte_Abfrage, 
							GM_Link_letzte_Abfrage_durch, 
							GM_Link_letzte_Abfrage_IP, 
							GM_Link_bestätigt_am, 
							GM_Link_bestätigt_IP, 
							GM_Link_inaktuell_am, 
							GM_Link_inaktuell_IP, 
							GM_Status, 
							GM_importiert, 
							GM_importiert_am, 
							GM_importiert_durch, 
							GM_bearbeitet) 

		(	SELECT			GM_ID, 
							Pers_ID, 
							Pers_Nachname, 
							Pers_Geburtsname, 
							Pers_Vorname, 
							Pers_Vorname_Weitere, 
							Pers_Geburtsdatum, 
							Pers_Geburtsort, 
							Pers_Geschlecht, 
							Pers_Religion, 
							Adr_ID, 
							Adr_Straße, 
							Adr_Nr_von, 
							Adr_Buchstabe, 
							Adr_PLZ, 
							Adr_Ort, 
							Adr_Zusatz, 
							Email_ID, 
							Email_Adresse, 
							Tel_ID, 
							Tel_Landesvorwahl, 
							Tel_Vorwahl, 
							Tel_Rufnummer, 
							Handy_ID, 
							Handy_Landesvorwahl, 
							Handy_Vorwahl, 
							Handy_Rufnummer, 
							Fax_ID, 
							Fax_Landesvorwahl, 
							Fax_Vorwahl, 
							Fax_Rufnummer, 
							Gmd_ID, 
							Gmd_Name, 
							Gmd_Ort, 
							Gmd_Konfession, 
							PersGmd_ID, 
							GM_Link_ZC, 
							GM_Link_letzte_Abfrage, 
							GM_Link_letzte_Abfrage_durch, 
							GM_Link_letzte_Abfrage_IP, 
							GM_Link_bestätigt_am, 
							GM_Link_bestätigt_IP, 
							GM_Link_inaktuell_am, 
							GM_Link_inaktuell_IP, 
							GM_Status, 
							GM_importiert, 
							GM_importiert_am, 
							GM_importiert_durch, 
							dbo.Null2Bit(GM_bearbeitet)

			FROM ##PersGmd_XML_temp)



RETURN



GO
