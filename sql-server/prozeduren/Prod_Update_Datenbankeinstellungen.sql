USE [Munus]
GO
/****** Objekt:  StoredProcedure [dbo].[Prod_Update_Datenbankeinstellungen]    Skriptdatum: 14.11.2026 23:19:07 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE PROCEDURE [dbo].[Prod_Update_Datenbankeinstellungen]

	@intDE_ID										int				= 0,		--  1
	@intDE_VER_ID									int				= NULL,		--  2
	@strDE_VER_URL									nvarchar(100)	= NULL,		--  3
	@strDE_VER_Email								nvarchar(100)	= NULL,		--  4
	@bDE_Emailversand_DB							bit				= NULL,		--  5
	@strDE_Emailversand_smtpserver					nvarchar(50)	= NULL,		--  6
	@intDE_Emailversand_smtpserverport				int				= NULL,		--  7
	@intDE_Emailversand_smtpauthenticate			int				= NULL,		--  8
	@intDE_Emailversand_sendusing					int				= NULL,		--  9
	@bDE_Emailversand_smtpusessl					bit				= NULL,		-- 10
	@intDE_Emailversand_smtpconnectiontimeout		int				= NULL,		-- 11
	@strDE_Emailversand_smtpaccountname				nvarchar(100)	= NULL,		-- 12
	@strDE_Emailversand_sendemailaddress			nvarchar(100)	= NULL,		-- 13
	@strDE_Emailversand_smtpuserreplyemailaddress	nvarchar(100)	= NULL,		-- 14
	@strDE_Emailversand_sendusername				nvarchar(100)	= NULL,		-- 15
	@strDE_Emailversand_sendpassword				nvarchar(50)	= NULL,		-- 16
	@strDE_Emailversand_Kopie_BCC_an				nvarchar(100)	= NULL,		-- 17
	@intDE_Geschlecht_Anrede						int				= NULL,		-- 18
	@strDE_VER_Bezeichnung							nvarchar(150)	= NULL,		-- 19
	@strDE_VER_Bezeichnung_mittel					nvarchar(100)	= NULL,		-- 20
	@strDE_VER_Bezeichnung_kurz						nvarchar(50)	= NULL,		-- 21
	@strDE_VER_Bezeichnung_Zusatz					nvarchar(250)	= NULL,		-- 22
	@intDE_DB_Nutzungsart							int				= NULL,		-- 23
	@strDE_VER_Straße								nvarchar(150)	= NULL,		-- 24
	@strDE_VER_Ort									nvarchar(150)	= NULL,		-- 25
	@strDE_VER_Telefon								nvarchar(100)	= NULL,		-- 26
	@strDE_VER_Fax									nvarchar(100)	= NULL,		-- 27
	@strDE_VER_Datenschutzerklaerung				nvarchar(100)	= NULL,		-- 28 NEU
	@strDE_HMAC_Schluessel							nvarchar(128)	= NULL,		-- 29   Schluessel fuer die signierten Aufrufe der Onlinekomponente
	@strDE_Online_URL								nvarchar(150)	= NULL,		-- 30
	@strDE_Internetforum							nvarchar(255)	= NULL,		-- 31
	@strDE_Superuser_Kennwort						nvarchar(200)	= NULL,		-- 32
	@bDE_Anmeldung									bit				= NULL,		-- 33
	@strDE_Anmeldung_URL							nvarchar(50)	= NULL,		-- 34
	@strDE_Anmeldung_URL_online						nvarchar(255)	= NULL,		-- 35  	-- DE_Anmeldung_ZC - 20.07.2021 - kann mit dem Feld mittelfristig wegfallen
	@strDE_Anmeldung_importiert						nvarchar(50)	= NULL,		-- 36
	@strDE_Freizeit_URL								nvarchar(50)	= NULL,		-- 37
	@strDE_Freizeiten_delete						nvarchar(50)	= NULL,		-- 38 NEU
	@strDE_Freizeitoption_URL						nvarchar(50)	= NULL,		-- 39
	@strDE_Freizeitoptionen_delete					nvarchar(50)	= NULL,		-- 40 NEU
	@strDE_Ressource_URL							nvarchar(50)	= NULL,		-- 41
	@strDE_Ressourcen_delete						nvarchar(50)	= NULL,		-- 42 NEU
	@strDE_Ressource_einlesen_URL					nvarchar(50)	= NULL,		-- 43
	@strDE_Ressource_importiert_URL					nvarchar(50)	= NULL,		-- 44
	@strDE_Freizeit_Gruppe_einlesen_URL				nvarchar(50)	= NULL,		-- 45
	@strDE_Freizeit_Gruppe_importiert_URL			nvarchar(50)	= NULL,		-- 46
	@strDE_Dokumentenspeicher_insert				nvarchar(50)	= NULL,		-- 47 NEU
	@strDE_Dokumentenspeicher_delete				nvarchar(50)	= NULL,		-- 48 NEU
	@bDE_PersFZ										bit				= NULL,		-- 49
	@strDE_PersFZ_Link_URL							nvarchar(50)	= NULL,		-- 50
	@strDE_PersFZ_Link_bestätigen_URL				nvarchar(50)	= NULL,		-- 51
	@strDE_PersFZ_Link_einlesen_URL					nvarchar(50)	= NULL,		-- 52
	@strDE_PersFZ_Link_importiert_URL				nvarchar(50)	= NULL,		-- 53	-- DE_Freizeit_ZC - 20.07.2021 - kann mit dem Feld mittelfristig wegfallen
	@bDE_PersGmd									bit				= NULL,		-- 54
	@strDE_PersGmd_URL								nvarchar(50)	= NULL,		-- 55
	@strDE_PersGmd_bestätigen_URL					nvarchar(50)	= NULL,		-- 56
	@strDE_PersGmd_einlesen_URL						nvarchar(50)	= NULL,		-- 57
	@strDE_PersGmd_importiert_URL					nvarchar(50)	= NULL,		-- 58
	@bDE_TLA										bit				= NULL,		-- 59
	@strDE_TLA_URL									nvarchar(50)	= NULL,		-- 60
	@strDE_TLA_bestätigen_URL						nvarchar(50)	= NULL,		-- 61
	@strDE_TLA_einlesen_URL							nvarchar(50)	= NULL,		-- 62
	@strDE_TLA_importiert_URL						nvarchar(50)	= NULL,		-- 63
	@bDE_NLS										bit				= NULL,		-- 64
	@strDE_NLS_URL									nvarchar(50)	= NULL,		-- 65
	@strDE_NLS_bestätigen_URL						nvarchar(50)	= NULL,		-- 66
	@strDE_NLS_einlesen_URL							nvarchar(50)	= NULL,		-- 67
	@strDE_NLS_importiert_URL						nvarchar(50)	= NULL,		-- 68
	@strDE_NLS_Fehler_URL							nvarchar(50)	= NULL,		-- 69
	@strDE_Newsletter_URL							nvarchar(50)	= NULL,		-- 70
	@strDE_Newsletter_Aufruf						nvarchar(50)	= NULL,		-- 71 NEU
	@bDE_Newsletterabos								bit				= NULL,		-- 72
	@strDE_Newsletterabos_einlesen_URL				nvarchar(50)	= NULL,		-- 73
	@strDE_Newsletterabos_importiert_URL			nvarchar(50)	= NULL,		-- 74
	@strDE_Katalogwerte_insert						nvarchar(50)	= NULL,		-- 75 NEU
	@strDE_Katalogwerte_delete						nvarchar(50)	= NULL,		-- 76 NEU
	@bDE_JUR_anzeigen								bit				= NULL,		-- 77
	@bDE_Pers_Religion_Anzeige						bit				= NULL,		-- 78
	@bDE_Pers_Krankheiten_Anzeige					bit				= NULL,		-- 79
	@intBenutzer_ID									int				= 0,		-- 80
	@intAufrufart									int				= 1			-- 81




AS  






--Fehler abfangen
IF 	@intDE_ID = 0 OR @intBenutzer_ID=0
	RETURN





-- Es sollen nur die übergebenen Werte geändert werden - Nullwerte werden ignoriert
IF	@intAufrufart = 1

	BEGIN

	UPDATE dbo.Datenbankeinstellungen

	SET		DE_VER_ID									= COALESCE(@intDE_VER_ID, DE_VER_ID), 
			DE_VER_URL									= COALESCE(@strDE_VER_URL, DE_VER_URL), 
			DE_VER_Email								= COALESCE(@strDE_VER_Email, DE_VER_Email), 
			DE_Emailversand_DB							= COALESCE(@bDE_Emailversand_DB, DE_Emailversand_DB), 
			DE_Emailversand_smtpserver					= COALESCE(@strDE_Emailversand_smtpserver, DE_Emailversand_smtpserver), 
			DE_Emailversand_smtpserverport				= COALESCE(@intDE_Emailversand_smtpserverport, DE_Emailversand_smtpserverport), 
			DE_Emailversand_smtpauthenticate			= COALESCE(@intDE_Emailversand_smtpauthenticate, DE_Emailversand_smtpauthenticate), 
			DE_Emailversand_sendusing					= COALESCE(@intDE_Emailversand_sendusing, DE_Emailversand_sendusing), 
			DE_Emailversand_smtpusessl					= COALESCE(@bDE_Emailversand_smtpusessl, DE_Emailversand_smtpusessl), 
			DE_Emailversand_smtpconnectiontimeout		= COALESCE(@intDE_Emailversand_smtpconnectiontimeout, DE_Emailversand_smtpconnectiontimeout), 
			DE_Emailversand_smtpaccountname				= COALESCE(@strDE_Emailversand_smtpaccountname, DE_Emailversand_smtpaccountname), 
			DE_Emailversand_sendemailaddress			= COALESCE(@strDE_Emailversand_sendemailaddress, DE_Emailversand_sendemailaddress), 
			DE_Emailversand_smtpuserreplyemailaddress	= COALESCE(@strDE_Emailversand_smtpuserreplyemailaddress, DE_Emailversand_smtpuserreplyemailaddress), 
			DE_Emailversand_sendusername				= COALESCE(@strDE_Emailversand_sendusername, DE_Emailversand_sendusername), 
			DE_Emailversand_sendpassword				= COALESCE(@strDE_Emailversand_sendpassword, DE_Emailversand_sendpassword), 
			DE_Emailversand_Kopie_BCC_an				= COALESCE(@strDE_Emailversand_Kopie_BCC_an, DE_Emailversand_Kopie_BCC_an), 
			DE_Geschlecht_Anrede						= COALESCE(@intDE_Geschlecht_Anrede, DE_Geschlecht_Anrede),
			DE_VER_Bezeichnung							= COALESCE(@strDE_VER_Bezeichnung, DE_VER_Bezeichnung), 
			DE_VER_Bezeichnung_mittel					= COALESCE(@strDE_VER_Bezeichnung_mittel, DE_VER_Bezeichnung_mittel), 
			DE_VER_Bezeichnung_kurz						= COALESCE(@strDE_VER_Bezeichnung_kurz, DE_VER_Bezeichnung_kurz), 
			DE_VER_Bezeichnung_Zusatz					= COALESCE(@strDE_VER_Bezeichnung_Zusatz, DE_VER_Bezeichnung_Zusatz), 
			DE_DB_Nutzungsart							= COALESCE(@intDE_DB_Nutzungsart, DE_DB_Nutzungsart), 
			DE_VER_Straße								= COALESCE(@strDE_VER_Straße, DE_VER_Straße), 
			DE_VER_Ort									= COALESCE(@strDE_VER_Ort, DE_VER_Ort), 
			DE_VER_Telefon								= COALESCE(@strDE_VER_Telefon, DE_VER_Telefon), 
			DE_VER_Fax									= COALESCE(@strDE_VER_Fax, DE_VER_Fax), 
			DE_VER_Datenschutzerklaerung				= COALESCE(@strDE_VER_Datenschutzerklaerung, DE_VER_Datenschutzerklaerung), 
			DE_HMAC_Schluessel							= COALESCE(@strDE_HMAC_Schluessel, DE_HMAC_Schluessel),
			DE_Online_URL								= COALESCE(@strDE_Online_URL, DE_Online_URL), 
			DE_Internetforum							= COALESCE(@strDE_Internetforum, DE_Internetforum), 
			DE_Superuser_Kennwort						= COALESCE(@strDE_Superuser_Kennwort, DE_Superuser_Kennwort), 
			DE_Anmeldung								= COALESCE(@bDE_Anmeldung, DE_Anmeldung), 
			DE_Anmeldung_URL							= COALESCE(@strDE_Anmeldung_URL, DE_Anmeldung_URL), 
			DE_Anmeldung_URL_online						= COALESCE(@strDE_Anmeldung_URL_online, DE_Anmeldung_URL_online), 
			DE_Anmeldung_importiert						= COALESCE(@strDE_Anmeldung_importiert, DE_Anmeldung_importiert), 
			DE_Freizeit_URL								= COALESCE(@strDE_Freizeit_URL, DE_Freizeit_URL), 
			DE_Freizeiten_delete						= COALESCE(@strDE_Freizeiten_delete, DE_Freizeiten_delete), 
			DE_Freizeitoption_URL						= COALESCE(@strDE_Freizeitoption_URL, DE_Freizeitoption_URL),
			DE_Freizeitoptionen_delete					= COALESCE(@strDE_Freizeitoptionen_delete, DE_Freizeitoptionen_delete), 
			DE_Ressource_URL							= COALESCE(@strDE_Ressource_URL, DE_Ressource_URL), 
			DE_Ressourcen_delete						= COALESCE(@strDE_Ressourcen_delete, DE_Ressourcen_delete), 
			DE_Ressource_einlesen_URL					= COALESCE(@strDE_Ressource_einlesen_URL, DE_Ressource_einlesen_URL), 
			DE_Ressource_importiert_URL					= COALESCE(@strDE_Ressource_importiert_URL, DE_Ressource_importiert_URL), 
			DE_Freizeit_Gruppe_einlesen_URL				= COALESCE(@strDE_Freizeit_Gruppe_einlesen_URL, DE_Freizeit_Gruppe_einlesen_URL), 
			DE_Freizeit_Gruppe_importiert_URL			= COALESCE(@strDE_Freizeit_Gruppe_importiert_URL, DE_Freizeit_Gruppe_importiert_URL), 
			DE_Dokumentenspeicher_insert				= COALESCE(@strDE_Dokumentenspeicher_insert, DE_Dokumentenspeicher_insert), 
			DE_Dokumentenspeicher_delete				= COALESCE(@strDE_Dokumentenspeicher_delete, DE_Dokumentenspeicher_delete), 
			DE_PersFZ									= COALESCE(@bDE_PersFZ, DE_PersFZ), 
			DE_PersFZ_Link_URL							= COALESCE(@strDE_PersFZ_Link_URL, DE_PersFZ_Link_URL), 
			DE_PersFZ_Link_bestätigen_URL				= COALESCE(@strDE_PersFZ_Link_bestätigen_URL, DE_PersFZ_Link_bestätigen_URL), 
			DE_PersFZ_Link_einlesen_URL					= COALESCE(@strDE_PersFZ_Link_einlesen_URL, DE_PersFZ_Link_einlesen_URL), 
			DE_PersFZ_Link_importiert_URL				= COALESCE(@strDE_PersFZ_Link_importiert_URL, DE_PersFZ_Link_importiert_URL), 
			DE_PersGmd									= COALESCE(@bDE_PersGmd, DE_PersGmd), 
			DE_PersGmd_URL								= COALESCE(@strDE_PersGmd_URL, DE_PersGmd_URL), 
			DE_PersGmd_bestätigen_URL					= COALESCE(@strDE_PersGmd_bestätigen_URL, DE_PersGmd_bestätigen_URL), 
			DE_PersGmd_einlesen_URL						= COALESCE(@strDE_PersGmd_einlesen_URL, DE_PersGmd_einlesen_URL), 
			DE_PersGmd_importiert_URL					= COALESCE(@strDE_PersGmd_importiert_URL, DE_PersGmd_importiert_URL), 
			DE_TLA										= COALESCE(@bDE_TLA, DE_TLA), 
			DE_TLA_URL									= COALESCE(@strDE_TLA_URL, DE_TLA_URL), 
			DE_TLA_bestätigen_URL						= COALESCE(@strDE_TLA_bestätigen_URL, DE_TLA_bestätigen_URL), 
			DE_TLA_einlesen_URL							= COALESCE(@strDE_TLA_einlesen_URL, DE_TLA_einlesen_URL), 
			DE_TLA_importiert_URL						= COALESCE(@strDE_TLA_importiert_URL, DE_TLA_importiert_URL), 
			DE_NLS										= COALESCE(@bDE_NLS, DE_NLS), 
			DE_NLS_URL									= COALESCE(@strDE_NLS_URL, DE_NLS_URL), 
			DE_NLS_bestätigen_URL						= COALESCE(@strDE_NLS_bestätigen_URL, DE_NLS_bestätigen_URL), 
			DE_NLS_einlesen_URL							= COALESCE(@strDE_NLS_einlesen_URL, DE_NLS_einlesen_URL), 
			DE_NLS_importiert_URL						= COALESCE(@strDE_NLS_importiert_URL, DE_NLS_importiert_URL), 
			DE_NLS_Fehler_URL							= COALESCE(@strDE_NLS_Fehler_URL, DE_NLS_Fehler_URL), 
			DE_Newsletter_URL							= COALESCE(@strDE_Newsletter_URL, DE_Newsletter_URL), 
			DE_Newsletter_Aufruf						= COALESCE(@strDE_Newsletter_Aufruf, DE_Newsletter_Aufruf), 
			DE_Newsletterabos							= COALESCE(@bDE_Newsletterabos, DE_Newsletterabos), 
			DE_Newsletterabos_einlesen_URL				= COALESCE(@strDE_Newsletterabos_einlesen_URL, DE_Newsletterabos_einlesen_URL), 
			DE_Newsletterabos_importiert_URL			= COALESCE(@strDE_Newsletterabos_importiert_URL, DE_Newsletterabos_importiert_URL), 
			DE_Katalogwerte_insert						= COALESCE(@strDE_Katalogwerte_insert, DE_Katalogwerte_insert), 
			DE_Katalogwerte_delete						= COALESCE(@strDE_Katalogwerte_delete, DE_Katalogwerte_delete), 
			DE_JUR_anzeigen								= COALESCE(@bDE_JUR_anzeigen, DE_JUR_anzeigen), 
			DE_Pers_Religion_Anzeige					= COALESCE(@bDE_Pers_Religion_Anzeige, DE_Pers_Religion_Anzeige), 
			DE_Pers_Krankheiten_Anzeige					= COALESCE(@bDE_Pers_Krankheiten_Anzeige, DE_Pers_Krankheiten_Anzeige), 
			DE_Letzte_Änderung							= CONVERT(DATE, GETDATE()), 
			DE_geändert_durch							= @intBenutzer_ID 

	WHERE DE_ID= @intDE_ID
	
	SELECT @@ROWCOUNT AS Treffer

	RETURN

	END


-- Es sollen alle Werte geändert werden - Nullwerte werden auch geschrieben
IF	@intAufrufart = 2

	BEGIN

	UPDATE dbo.Datenbankeinstellungen

	SET		DE_VER_ID									= @intDE_VER_ID,  
			DE_VER_URL									= @strDE_VER_URL,  
			DE_VER_Email								= @strDE_VER_Email,  
			DE_Emailversand_DB							= @bDE_Emailversand_DB,  
			DE_Emailversand_smtpserver					= @strDE_Emailversand_smtpserver,  
			DE_Emailversand_smtpserverport				= @intDE_Emailversand_smtpserverport,  
			DE_Emailversand_smtpauthenticate			= @intDE_Emailversand_smtpauthenticate,  
			DE_Emailversand_sendusing					= @intDE_Emailversand_sendusing,  
			DE_Emailversand_smtpusessl					= @bDE_Emailversand_smtpusessl,  
			DE_Emailversand_smtpconnectiontimeout		= @intDE_Emailversand_smtpconnectiontimeout,  
			DE_Emailversand_smtpaccountname				= @strDE_Emailversand_smtpaccountname,  
			DE_Emailversand_sendemailaddress			= @strDE_Emailversand_sendemailaddress,  
			DE_Emailversand_smtpuserreplyemailaddress	= @strDE_Emailversand_smtpuserreplyemailaddress,  
			DE_Emailversand_sendusername				= @strDE_Emailversand_sendusername,  
			DE_Emailversand_sendpassword				= @strDE_Emailversand_sendpassword,  
			DE_Emailversand_Kopie_BCC_an				= @strDE_Emailversand_Kopie_BCC_an,  
			DE_Geschlecht_Anrede						= @intDE_Geschlecht_Anrede,
			DE_VER_Bezeichnung							= @strDE_VER_Bezeichnung,  
			DE_VER_Bezeichnung_mittel					= @strDE_VER_Bezeichnung_mittel,  
			DE_VER_Bezeichnung_kurz						= @strDE_VER_Bezeichnung_kurz,  
			DE_VER_Bezeichnung_Zusatz					= @strDE_VER_Bezeichnung_Zusatz,  
			DE_DB_Nutzungsart							= COALESCE(@intDE_DB_Nutzungsart, DE_DB_Nutzungsart),  
			DE_VER_Straße								= @strDE_VER_Straße,  
			DE_VER_Ort									= @strDE_VER_Ort,  
			DE_VER_Telefon								= @strDE_VER_Telefon,  
			DE_VER_Fax									= @strDE_VER_Fax,  
			DE_VER_Datenschutzerklaerung				= @strDE_VER_Datenschutzerklaerung,
			DE_HMAC_Schluessel							= @strDE_HMAC_Schluessel,
			DE_Online_URL								= @strDE_Online_URL,  
			DE_Internetforum							= @strDE_Internetforum,  
			DE_Superuser_Kennwort						= @strDE_Superuser_Kennwort,  
			DE_Anmeldung								= @bDE_Anmeldung,  
			DE_Anmeldung_URL							= @strDE_Anmeldung_URL,  
			DE_Anmeldung_URL_online						= @strDE_Anmeldung_URL_online,  
			DE_Anmeldung_importiert						= @strDE_Anmeldung_importiert,  
			DE_Freizeit_URL								= @strDE_Freizeit_URL,  
			DE_Freizeiten_delete						= @strDE_Freizeiten_delete,
			DE_Freizeitoption_URL						= @strDE_Freizeitoption_URL,  
			DE_Freizeitoptionen_delete					= @strDE_Freizeitoptionen_delete,
			DE_Ressource_URL							= @strDE_Ressource_URL,  
			DE_Ressourcen_delete						= @strDE_Ressourcen_delete,
			DE_Ressource_einlesen_URL					= @strDE_Ressource_einlesen_URL,  
			DE_Ressource_importiert_URL					= @strDE_Ressource_importiert_URL,  
			DE_Freizeit_Gruppe_einlesen_URL				= @strDE_Freizeit_Gruppe_einlesen_URL,  
			DE_Freizeit_Gruppe_importiert_URL			= @strDE_Freizeit_Gruppe_importiert_URL,  
			DE_Dokumentenspeicher_insert				= @strDE_Dokumentenspeicher_insert,
			DE_Dokumentenspeicher_delete				= @strDE_Dokumentenspeicher_delete,
			DE_PersFZ									= @bDE_PersFZ,  
			DE_PersFZ_Link_URL							= @strDE_PersFZ_Link_URL,  
			DE_PersFZ_Link_bestätigen_URL				= @strDE_PersFZ_Link_bestätigen_URL,  
			DE_PersFZ_Link_einlesen_URL					= @strDE_PersFZ_Link_einlesen_URL,  
			DE_PersFZ_Link_importiert_URL				= @strDE_PersFZ_Link_importiert_URL,  
			DE_PersGmd									= @bDE_PersGmd,  
			DE_PersGmd_URL								= @strDE_PersGmd_URL,  
			DE_PersGmd_bestätigen_URL					= @strDE_PersGmd_bestätigen_URL,  
			DE_PersGmd_einlesen_URL						= @strDE_PersGmd_einlesen_URL,  
			DE_PersGmd_importiert_URL					= @strDE_PersGmd_importiert_URL,  
			DE_TLA										= @bDE_TLA,  
			DE_TLA_URL									= @strDE_TLA_URL,  
			DE_TLA_bestätigen_URL						= @strDE_TLA_bestätigen_URL,  
			DE_TLA_einlesen_URL							= @strDE_TLA_einlesen_URL,  
			DE_TLA_importiert_URL						= @strDE_TLA_importiert_URL,  
			DE_NLS										= @bDE_NLS,  
			DE_NLS_URL									= @strDE_NLS_URL,  
			DE_NLS_bestätigen_URL						= @strDE_NLS_bestätigen_URL,  
			DE_NLS_einlesen_URL							= @strDE_NLS_einlesen_URL,  
			DE_NLS_importiert_URL						= @strDE_NLS_importiert_URL,  
			DE_NLS_Fehler_URL							= @strDE_NLS_Fehler_URL,  
			DE_Newsletter_URL							= @strDE_Newsletter_URL,  
			DE_Newsletter_Aufruf						= @strDE_Newsletter_Aufruf,
			DE_Newsletterabos							= @bDE_Newsletterabos,  
			DE_Newsletterabos_einlesen_URL				= @strDE_Newsletterabos_einlesen_URL,  
			DE_Newsletterabos_importiert_URL			= @strDE_Newsletterabos_importiert_URL,
			DE_Katalogwerte_insert						= @strDE_Katalogwerte_insert,
			DE_Katalogwerte_delete						= @strDE_Katalogwerte_delete,
			DE_JUR_anzeigen								= @bDE_JUR_anzeigen,  
			DE_Pers_Religion_Anzeige					= @bDE_Pers_Religion_Anzeige, 
			DE_Pers_Krankheiten_Anzeige					= @bDE_Pers_Krankheiten_Anzeige, 
			DE_Letzte_Änderung							= CONVERT(DATE, GETDATE()), 
			DE_geändert_durch							= @intBenutzer_ID 

	WHERE DE_ID= @intDE_ID
	
	SELECT @@ROWCOUNT AS Treffer

	RETURN

	END




GO
