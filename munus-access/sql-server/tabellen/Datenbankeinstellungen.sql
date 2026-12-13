USE [Munus]
GO
/****** Objekt:  Table [dbo].[Datenbankeinstellungen]    Skriptdatum: 14.11.2026 23:19:07 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[Datenbankeinstellungen](
	[DE_ID] [int] IDENTITY(1,1) NOT NULL,
	[DE_VER_ID] [int] NULL,
	[DE_VER_URL] [nvarchar](100) NULL,
	[DE_VER_Email] [nvarchar](100) NULL,
	[DE_DB_Nutzungsart] [int] NOT NULL,
	[DE_Emailversand_DB] [bit] NOT NULL,
	[DE_Emailversand_smtpserver] [nvarchar](50) NULL,
	[DE_Emailversand_smtpserverport] [int] NULL,
	[DE_Emailversand_smtpauthenticate] [int] NULL,
	[DE_Emailversand_sendusing] [int] NULL,
	[DE_Emailversand_smtpusessl] [bit] NOT NULL,
	[DE_Emailversand_smtpconnectiontimeout] [int] NULL,
	[DE_Emailversand_smtpaccountname] [nvarchar](100) NULL,
	[DE_Emailversand_sendemailaddress] [nvarchar](100) NULL,
	[DE_Emailversand_smtpuserreplyemailaddress] [nvarchar](100) NULL,
	[DE_Emailversand_sendusername] [nvarchar](100) NULL,
	[DE_Emailversand_sendpassword] [nvarchar](50) NULL,
	[DE_Emailversand_Kopie_BCC_an] [nvarchar](100) NULL,
	[DE_Geschlecht_Anrede] [int] NOT NULL,
	[DE_VER_Bezeichnung] [nvarchar](150) NULL,
	[DE_VER_Bezeichnung_mittel] [nvarchar](100) NULL,
	[DE_VER_Bezeichnung_kurz] [nvarchar](50) NULL,
	[DE_VER_Bezeichnung_Zusatz] [nvarchar](250) NULL,
	[DE_VER_Straße] [nvarchar](150) NULL,
	[DE_VER_Ort] [nvarchar](150) NULL,
	[DE_VER_Telefon] [nvarchar](100) NULL,
	[DE_VER_Fax] [nvarchar](100) NULL,
	[DE_VER_Datenschutzerklaerung] [nvarchar](100) NULL,
	[DE_HMAC_Schluessel] [nvarchar](128) NULL,
	[DE_Online_URL] [nvarchar](150) NULL,
	[DE_Internetforum] [nvarchar](255) NULL,
	[DE_Superuser_Kennwort] [nvarchar](200) NULL,
	[DE_Anmeldung] [bit] NOT NULL,
	[DE_Anmeldung_URL] [nvarchar](50) NULL,
	[DE_Anmeldung_URL_online] [nvarchar](255) NULL,
	[DE_Anmeldung_importiert] [nvarchar](50) NULL,
	[DE_Freizeit_URL] [nvarchar](50) NULL,
	[DE_Freizeiten_delete] [nvarchar](50) NULL,
	[DE_Freizeitoption_URL] [nvarchar](50) NULL,
	[DE_Freizeitoptionen_delete] [nvarchar](50) NULL,
	[DE_Ressource_URL] [nvarchar](50) NULL,
	[DE_Ressourcen_delete] [nvarchar](50) NULL,
	[DE_Ressource_einlesen_URL] [nvarchar](50) NULL,
	[DE_Ressource_importiert_URL] [nvarchar](50) NULL,
	[DE_Freizeit_Gruppe_einlesen_URL] [nvarchar](50) NULL,
	[DE_Freizeit_Gruppe_importiert_URL] [nvarchar](50) NULL,
	[DE_Dokumentenspeicher_insert] [nvarchar](50) NULL,
	[DE_Dokumentenspeicher_delete] [nvarchar](50) NULL,
	[DE_PersFZ] [bit] NOT NULL,
	[DE_PersFZ_Link_URL] [nvarchar](50) NULL,
	[DE_PersFZ_Link_bestätigen_URL] [nvarchar](50) NULL,
	[DE_PersFZ_Link_einlesen_URL] [nvarchar](50) NULL,
	[DE_PersFZ_Link_importiert_URL] [nvarchar](50) NULL,
	[DE_PersGmd] [bit] NOT NULL,
	[DE_PersGmd_URL] [nvarchar](50) NULL,
	[DE_PersGmd_bestätigen_URL] [nvarchar](50) NULL,
	[DE_PersGmd_einlesen_URL] [nvarchar](50) NULL,
	[DE_PersGmd_importiert_URL] [nvarchar](50) NULL,
	[DE_TLA] [bit] NOT NULL,
	[DE_TLA_URL] [nvarchar](50) NULL,
	[DE_TLA_bestätigen_URL] [nvarchar](50) NULL,
	[DE_TLA_einlesen_URL] [nvarchar](50) NULL,
	[DE_TLA_importiert_URL] [nvarchar](50) NULL,
	[DE_NLS] [bit] NOT NULL,
	[DE_NLS_URL] [nvarchar](50) NULL,
	[DE_NLS_bestätigen_URL] [nvarchar](50) NULL,
	[DE_NLS_einlesen_URL] [nvarchar](50) NULL,
	[DE_NLS_importiert_URL] [nvarchar](50) NULL,
	[DE_NLS_Fehler_URL] [nvarchar](50) NULL,
	[DE_Newsletter_URL] [nvarchar](50) NULL,
	[DE_Newsletter_Aufruf] [nvarchar](50) NULL,
	[DE_Newsletterabos] [bit] NOT NULL,
	[DE_Newsletterabos_einlesen_URL] [nvarchar](50) NULL,
	[DE_Newsletterabos_importiert_URL] [nvarchar](50) NULL,
	[DE_Katalogwerte_insert] [nvarchar](50) NULL,
	[DE_Katalogwerte_delete] [nvarchar](50) NULL,
	[DE_JUR_anzeigen] [bit] NOT NULL,
	[DE_Pers_Religion_Anzeige] [bit] NOT NULL,
	[DE_Pers_Krankheiten_Anzeige] [bit] NOT NULL,
	[DE_Anlagedatum] [datetime] NULL,
	[DE_angelegt_durch] [int] NULL,
	[DE_Letzte_Änderung] [datetime] NULL,
	[DE_geändert_durch] [int] NULL,
	[DE_Timestamp] [timestamp] NOT NULL,
 CONSTRAINT [Datenbankeinstellungen_PK] PRIMARY KEY CLUSTERED 
(
	[DE_ID] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
) ON [PRIMARY]
GO
ALTER TABLE [dbo].[Datenbankeinstellungen] ADD  CONSTRAINT [DF_Datenbankeinstellungen_DE_DB_Nutzungsart]  DEFAULT ((1)) FOR [DE_DB_Nutzungsart]
GO
ALTER TABLE [dbo].[Datenbankeinstellungen] ADD  CONSTRAINT [DF_Datenbankeinstellungen_DE_Emailversand_DB]  DEFAULT ((0)) FOR [DE_Emailversand_DB]
GO
ALTER TABLE [dbo].[Datenbankeinstellungen] ADD  CONSTRAINT [DF_Datenbankeinstellungen_DE_Emailversand_smtpusessl]  DEFAULT ((0)) FOR [DE_Emailversand_smtpusessl]
GO
ALTER TABLE [dbo].[Datenbankeinstellungen] ADD  CONSTRAINT [DF_DE_Geschlecht_Anrede]  DEFAULT ((30)) FOR [DE_Geschlecht_Anrede]
GO
ALTER TABLE [dbo].[Datenbankeinstellungen] ADD  CONSTRAINT [DF_Datenbankeinstellungen_DE_Anmeldung]  DEFAULT ((0)) FOR [DE_Anmeldung]
GO
ALTER TABLE [dbo].[Datenbankeinstellungen] ADD  CONSTRAINT [DF_Datenbankeinstellungen_DE_PersFZ]  DEFAULT ((0)) FOR [DE_PersFZ]
GO
ALTER TABLE [dbo].[Datenbankeinstellungen] ADD  CONSTRAINT [DF_Datenbankeinstellungen_DE_PersGmd]  DEFAULT ((0)) FOR [DE_PersGmd]
GO
ALTER TABLE [dbo].[Datenbankeinstellungen] ADD  CONSTRAINT [DF_Datenbankeinstellungen_DE_TLA]  DEFAULT ((0)) FOR [DE_TLA]
GO
ALTER TABLE [dbo].[Datenbankeinstellungen] ADD  CONSTRAINT [DF_Datenbankeinstellungen_DE_NLS]  DEFAULT ((0)) FOR [DE_NLS]
GO
ALTER TABLE [dbo].[Datenbankeinstellungen] ADD  CONSTRAINT [DF_Datenbankeinstellungen_DE_Newsletterabos]  DEFAULT ((0)) FOR [DE_Newsletterabos]
GO
ALTER TABLE [dbo].[Datenbankeinstellungen] ADD  CONSTRAINT [DF_Datenbankeinstellungen_DE_JUR_anzeigen]  DEFAULT ((-1)) FOR [DE_JUR_anzeigen]
GO
ALTER TABLE [dbo].[Datenbankeinstellungen] ADD  CONSTRAINT [DF_DE_Pers_Religion_Anzeige]  DEFAULT ((-1)) FOR [DE_Pers_Religion_Anzeige]
GO
ALTER TABLE [dbo].[Datenbankeinstellungen] ADD  CONSTRAINT [DF_DE_Pers_Krankheiten_Anzeige]  DEFAULT ((-1)) FOR [DE_Pers_Krankheiten_Anzeige]
GO
