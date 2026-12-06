USE [Munus]
GO
/****** Objekt:  StoredProcedure [dbo].[Prod_Update_XML]    Skriptdatum: 14.11.2026 23:19:07 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO


CREATE PROCEDURE [dbo].[Prod_Update_XML] 

		@intID							int					= NULL, -- 00
		@intPers_ID						int					= NULL, -- 01
		@intAdr_ID						int					= NULL, -- 02 
		@intEmail_ID					int					= NULL, -- 03
		@intTel_ID						int					= NULL, -- 04
		@intHandy_ID					int					= NULL, -- 05
		@intFax_ID						int					= NULL, -- 06
		@intXML_ID						int					= NULL, -- 07
		@intXML_FZ_ID					int					= NULL,
		@strXML_Status_Person			nvarchar(100)		= NULL,
		@strXML_Nachname				nvarchar(200)		= NULL,
		@strXML_Vorname					nvarchar(200)		= NULL,
		@dXML_Geburtstag				datetime			= NULL,
		@intXML_Geschlecht				int					= NULL,
		@strXML_Straße					nvarchar(300)		= NULL,
		@intXML_Nr_von					int					= NULL,
		@intXML_Nr_bis					int					= NULL,
		@strXML_Buchstabe				nvarchar(6)			= NULL, -- 20
		@strXML_Zusatz					nvarchar(200)		= NULL,
		@strXML_PLZ						nvarchar(20)		= NULL,
		@strXML_Ort						nvarchar(300)		= NULL,
		@strXML_Emailadresse			nvarchar(300)		= NULL,
		@strXML_Tel_Landesvorwahl		nvarchar(10)		= NULL,
		@strXML_Tel_Vorwahl				nvarchar(20)		= NULL,
		@strXML_Telefon					nvarchar(80)		= NULL,
		@strXML_Handy_Landesvorwahl		nvarchar(10)		= NULL,
		@strXML_Handy_Vorwahl			nvarchar(20)		= NULL,
		@strXML_Handy					nvarchar(80)		= NULL, -- 30
		@strXML_Fax_Landesvorwahl		nvarchar(10)		= NULL,
		@strXML_Fax_Vorwahl				nvarchar(20)		= NULL,
		@strXML_Fax						nvarchar(80)		= NULL,
		@intXML_Anzahl_FZO				int					= NULL,
		@intXML_Gruppe_ID				int					= NULL,
		@strXML_Gruppe					nvarchar(200)		= NULL,
		@bXML_Gruppenleiter				bit					= NULL,
		@strXML_Gruppenleiter_Code		nvarchar(40)		= NULL,
		@intXML_Gruppenleiter_ID		bigint				= NULL,
		@bXML_Geschwisterrabatt			bit					= NULL,
		@bXML_Optionsfeld_1				nvarchar(255)		= NULL,
		@strXML_Optionsfeld_1_Beschr	nvarchar(200)		= NULL,
		@bXML_Optionsfeld_2				nvarchar(255)		= NULL,
		@strXML_Optionsfeld_2_Beschr	nvarchar(100)		= NULL,
		@strXML_Optionsfeld_3			nvarchar(255)		= NULL,
		@strXML_Optionsfeld_3_Beschr	nvarchar(100)		= NULL,
		@dXML_Anmeldedatum				datetime			= NULL,
		@strXML_Anmeldezeit				nvarchar(20)		= NULL, -- 50
		@strXML_IP						nvarchar(40)		= NULL,
		@strXML_Browser					nvarchar(300)		= NULL,
		@strXML_Beruf					nvarchar(200)		= NULL,
		@strXML_Konfession				nvarchar(200)		= NULL,
		@strXML_Hinweis					nvarchar(510)		= NULL,
		@intXML_Aufmerksam			int					= NULL,	-- Katalog 44 "Aufmerksam geworden durch"
		@strXML_Quellinfo				nvarchar(510)		= NULL,
		@intXML_Pers_ID					int					= NULL,
		@bXML_Importiert				bit					= NULL, -- 59
		@intBenutzer_ID				int		= NULL, -- 60
		@bRückgabeWert					bit					= 1     -- 61



AS


SET NOCOUNT ON


DECLARE	@intGeänderte_Zeilen	int


UPDATE	[XML]

SET		Pers_ID						= COALESCE(@intPers_ID,Pers_ID),
		Adr_ID						= COALESCE(@intAdr_ID,Adr_ID),
		Email_ID					= COALESCE(@intEmail_ID,Email_ID),
		Tel_ID						= COALESCE(@intTel_ID,Tel_ID),
		Handy_ID					= COALESCE(@intHandy_ID,Handy_ID),
		Fax_ID						= COALESCE(@intFax_ID,Fax_ID),
		XML_ID						= COALESCE(@intXML_ID,XML_ID),
		XML_FZ_ID					= COALESCE(@intXML_FZ_ID,XML_FZ_ID),
		XML_Status_Person			= COALESCE(@strXML_Status_Person,XML_Status_Person),
		XML_Nachname				= COALESCE(@strXML_Nachname,XML_Nachname),
		XML_Vorname					= COALESCE(@strXML_Vorname,XML_Vorname),
		XML_Geburtstag				= COALESCE(@dXML_Geburtstag,XML_Geburtstag),
		XML_Geschlecht				= COALESCE(@intXML_Geschlecht, XML_Geschlecht),
		XML_Straße					= COALESCE(@strXML_Straße,XML_Straße),
		XML_Nr_von					= COALESCE(@intXML_Nr_von,XML_Nr_von),
		XML_Nr_bis					= COALESCE(@intXML_Nr_bis,XML_Nr_bis),
		XML_Buchstabe				= COALESCE(@strXML_Buchstabe,XML_Buchstabe),
		XML_Zusatz					= COALESCE(@strXML_Zusatz,XML_Zusatz),
		XML_PLZ						= COALESCE(@strXML_PLZ,XML_PLZ),
		XML_Ort						= COALESCE(@strXML_Ort,XML_Ort),
		XML_Emailadresse			= COALESCE(@strXML_Emailadresse,XML_Emailadresse),
		XML_Tel_Landesvorwahl		= COALESCE(@strXML_Tel_Landesvorwahl,XML_Tel_Landesvorwahl),
		XML_Tel_Vorwahl				= COALESCE(@strXML_Tel_Vorwahl,XML_Tel_Vorwahl),
		XML_Telefon					= COALESCE(@strXML_Telefon,XML_Telefon),
		XML_Handy_Landesvorwahl		= COALESCE(@strXML_Handy_Landesvorwahl,XML_Handy_Landesvorwahl),
		XML_Handy_Vorwahl			= COALESCE(@strXML_Handy_Vorwahl,XML_Handy_Vorwahl),
		XML_Handy					= COALESCE(@strXML_Handy,XML_Handy),
		XML_Fax_Landesvorwahl		= COALESCE(@strXML_Fax_Landesvorwahl,XML_Fax_Landesvorwahl),
		XML_Fax_Vorwahl				= COALESCE(@strXML_Fax_Vorwahl,XML_Fax_Vorwahl),
		XML_Fax						= COALESCE(@strXML_Fax,XML_Fax),
		XML_Anzahl_FZO				= COALESCE(@intXML_Anzahl_FZO, XML_Anzahl_FZO),
		XML_Gruppe_ID				= COALESCE(@intXML_Gruppe_ID,XML_Gruppe_ID),
		XML_Gruppe					= COALESCE(@strXML_Gruppe,XML_Gruppe),
		XML_Gruppenleiter			= COALESCE(@bXML_Gruppenleiter,XML_Gruppenleiter),
		XML_Gruppenleiter_Code		= COALESCE(@strXML_Gruppenleiter_Code,XML_Gruppenleiter_Code),
		XML_Gruppenleiter_ID		= COALESCE(@intXML_Gruppenleiter_ID,XML_Gruppenleiter_ID),
		XML_Geschwisterrabatt		= COALESCE(@bXML_Geschwisterrabatt,XML_Geschwisterrabatt),
		XML_Optionsfeld_1			= COALESCE(@bXML_Optionsfeld_1,XML_Optionsfeld_1),
		XML_Optionsfeld_1_Beschr	= COALESCE(@strXML_Optionsfeld_1_Beschr,XML_Optionsfeld_1_Beschr),
		XML_Optionsfeld_2			= COALESCE(@bXML_Optionsfeld_2,XML_Optionsfeld_2),
		XML_Optionsfeld_2_Beschr	= COALESCE(@strXML_Optionsfeld_2_Beschr,XML_Optionsfeld_2_Beschr),
		XML_Optionsfeld_3			= COALESCE(@strXML_Optionsfeld_3,XML_Optionsfeld_3),
		XML_Optionsfeld_3_Beschr	= COALESCE(@strXML_Optionsfeld_3_Beschr,XML_Optionsfeld_3_Beschr),
		XML_Anmeldedatum			= COALESCE(@dXML_Anmeldedatum,XML_Anmeldedatum),
		XML_Anmeldezeit				= COALESCE(@strXML_Anmeldezeit,XML_Anmeldezeit),
		XML_IP						= COALESCE(@strXML_IP,XML_IP),
		XML_Browser					= COALESCE(@strXML_Browser,XML_Browser),
		XML_Beruf					= COALESCE(@strXML_Beruf,XML_Beruf),
		XML_Konfession				= COALESCE(@strXML_Konfession,XML_Konfession),
		XML_Hinweis					= COALESCE(@strXML_Hinweis,XML_Hinweis),
		XML_Aufmerksam				= COALESCE(@intXML_Aufmerksam, XML_Aufmerksam),
		XML_Quellinfo				= COALESCE(@strXML_Quellinfo,XML_Quellinfo),
		XML_Pers_ID					= COALESCE(@intXML_Pers_ID,XML_Pers_ID),
		XML_Importiert				= COALESCE(@bXML_Importiert,XML_Importiert),
		XML_Letzte_Änderung			= CONVERT(DATE, GETDATE()),
		XML_geändert_durch			= @intBenutzer_ID


WHERE ID = @intID


SET @intGeänderte_Zeilen = @@ROWCOUNT


IF	@bRückgabeWert = 1
	BEGIN
	SELECT @intGeänderte_Zeilen AS Geänderte_Zeilen
	RETURN
	END




RETURN @intGeänderte_Zeilen





GO
