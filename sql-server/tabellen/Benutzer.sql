USE [Munus]
GO
/****** Objekt:  Table [dbo].[Benutzer]    Skriptdatum: 14.11.2026 23:19:07 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[Benutzer](
	[Benutzer_ID] [int] IDENTITY(1,1) NOT NULL,
	[VER_ID] [int] NULL,
	[Benutzer_Vorname] [nvarchar](50) NULL,
	[Benutzer_Nachname] [nvarchar](50) NULL,
	[Benutzer_Funktion] [nvarchar](100) NULL,
	[Benutzer_Emailadresse] [nvarchar](100) NULL,
	[Benutzer_Vorwahl] [nvarchar](10) NULL,
	[Benutzer_Rufnummer] [nvarchar](10) NULL,
	[Benutzer_Durchwahl] [nvarchar](10) NULL,
	[Benutzer_Vorwahl_Fax] [nvarchar](10) NULL,
	[Benutzer_Rufnummer_Fax] [nvarchar](10) NULL,
	[Benutzer_Durchwahl_Fax] [nvarchar](10) NULL,
	[Benutzer_Ort] [nvarchar](50) NULL,
	[Benutzer_Systemname] [nvarchar](50) NULL,
	[Benutzer_Computername] [nvarchar](50) NULL,
	[Benutzer_Hinweiston] [int] NOT NULL,
	[Benutzer_Kennwort] [nvarchar](200) NULL,
	[Benutzer_Komplettliste] [bit] NOT NULL,
	[Benutzer_Newsletter] [bit] NOT NULL,
	[Benutzer_Geburtstagsmail] [bit] NOT NULL,
	[Benutzer_Berechtigungen_setzen] [bit] NOT NULL,
	[Benutzer_Katalogverwaltung] [bit] NOT NULL,
	[Benutzer_Entwickler] [bit] NOT NULL,
	[Benutzer_Datenimport] [bit] NOT NULL,
	[Benutzer_Onlinerecht] [bit] NOT NULL,
	[Benutzer_Freizeitdokumente] [bit] NOT NULL,
	[Benutzer_Freizeitfinanzen] [bit] NOT NULL,
	[Benutzer_Teilnehmergebühren] [bit] NOT NULL,
	[Benutzer_Kassierer] [bit] NOT NULL,
	[Benutzer_Buchhaltungsdaten_sehen] [bit] NOT NULL,
	[Benutzer_Buchhaltungsdaten_schreiben] [bit] NOT NULL,
	[Benutzer_Buchungskonten_schreiben] [bit] NOT NULL,
	[Benutzer_Vorortanmeldung] [bit] NOT NULL,
	[Benutzer_Datenänderung] [bit] NOT NULL,
	[Benutzer_Datenlöschung] [bit] NOT NULL,
	[Benutzer_Emailversand_über_DB] [bit] NOT NULL,
	[Benutzer_Log_anzeigen] [bit] NOT NULL,
	[Benutzer_Adressexport] [bit] NOT NULL,
	[Benutzer_Führungszeugnis_sehen] [bit] NOT NULL,
	[Benutzer_Führungszeugnis_schreiben] [bit] NOT NULL,
	[Benutzer_Führungszeugnis_email] [bit] NOT NULL,
	[Benutzer_Abrechnungsdaten_sehen] [bit] NOT NULL,
	[Benutzer_Abrechnungsdaten_schreiben] [bit] NOT NULL,
	[Benutzer_Programmpfad] [nvarchar](255) NOT NULL,
	[Benutzer_Speicherpfad] [nvarchar](255) NOT NULL,
	[Benutzer_inaktiv] [bit] NOT NULL,
	[Benutzer_Anlagedatum] [datetime] NULL,
	[Benutzer_angelegt_durch] [int] NULL,
	[Benutzer_Letzte_Änderung] [datetime] NULL,
	[Benutzer_geändert_durch] [int] NULL,
	[Benutzer_Datenschutz] [bit] NOT NULL,
	[Benutzer_Datenübernahme_Anmeldungen] [bit] NOT NULL,
	[Benutzer_Timestamp] [timestamp] NOT NULL,
 CONSTRAINT [PK_Benutzer] PRIMARY KEY CLUSTERED 
(
	[Benutzer_ID] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
) ON [PRIMARY]
GO
ALTER TABLE [dbo].[Benutzer] ADD  CONSTRAINT [DF_Benutzer_Hinweiston]  DEFAULT ((1)) FOR [Benutzer_Hinweiston]
GO
ALTER TABLE [dbo].[Benutzer] ADD  CONSTRAINT [DF_Benutzer_Komplettliste]  DEFAULT ((0)) FOR [Benutzer_Komplettliste]
GO
ALTER TABLE [dbo].[Benutzer] ADD  CONSTRAINT [DF_Benutzer_Newsletter]  DEFAULT ((0)) FOR [Benutzer_Newsletter]
GO
ALTER TABLE [dbo].[Benutzer] ADD  CONSTRAINT [DF_Benutzer_Geburtstagsmail]  DEFAULT ((0)) FOR [Benutzer_Geburtstagsmail]
GO
ALTER TABLE [dbo].[Benutzer] ADD  CONSTRAINT [DF_Benutzer_Berechtigungen_setzen]  DEFAULT ((0)) FOR [Benutzer_Berechtigungen_setzen]
GO
ALTER TABLE [dbo].[Benutzer] ADD  CONSTRAINT [DF_Benutzer_Katalogverwaltung]  DEFAULT ((0)) FOR [Benutzer_Katalogverwaltung]
GO
ALTER TABLE [dbo].[Benutzer] ADD  CONSTRAINT [DF_Benutzer_Entwickler]  DEFAULT ((0)) FOR [Benutzer_Entwickler]
GO
ALTER TABLE [dbo].[Benutzer] ADD  CONSTRAINT [DF_Benutzer_Datenimport]  DEFAULT ((0)) FOR [Benutzer_Datenimport]
GO
ALTER TABLE [dbo].[Benutzer] ADD  CONSTRAINT [DF_Benutzer_Onlinerecht]  DEFAULT ((0)) FOR [Benutzer_Onlinerecht]
GO
ALTER TABLE [dbo].[Benutzer] ADD  CONSTRAINT [DF_Benutzer_Freizeitdokumente]  DEFAULT ((0)) FOR [Benutzer_Freizeitdokumente]
GO
ALTER TABLE [dbo].[Benutzer] ADD  CONSTRAINT [DF_Benutzer_Freizeitfinanzen]  DEFAULT ((0)) FOR [Benutzer_Freizeitfinanzen]
GO
ALTER TABLE [dbo].[Benutzer] ADD  CONSTRAINT [DF_Benutzer_Teilnehmergebühren]  DEFAULT ((0)) FOR [Benutzer_Teilnehmergebühren]
GO
ALTER TABLE [dbo].[Benutzer] ADD  CONSTRAINT [DF_Benutzer_Kassierer]  DEFAULT ((0)) FOR [Benutzer_Kassierer]
GO
ALTER TABLE [dbo].[Benutzer] ADD  CONSTRAINT [DF_Benutzer_Buchhaltungsdaten_sehen]  DEFAULT ((0)) FOR [Benutzer_Buchhaltungsdaten_sehen]
GO
ALTER TABLE [dbo].[Benutzer] ADD  CONSTRAINT [DF_Benutzer_Buchhaltungsdaten_schreiben]  DEFAULT ((0)) FOR [Benutzer_Buchhaltungsdaten_schreiben]
GO
ALTER TABLE [dbo].[Benutzer] ADD  CONSTRAINT [DF_Benutzer_Buchungskonten_schreiben]  DEFAULT ((0)) FOR [Benutzer_Buchungskonten_schreiben]
GO
ALTER TABLE [dbo].[Benutzer] ADD  CONSTRAINT [DF_Benutzer_Vorortanmeldung]  DEFAULT ((0)) FOR [Benutzer_Vorortanmeldung]
GO
ALTER TABLE [dbo].[Benutzer] ADD  CONSTRAINT [DF_Benutzer_Datenänderung]  DEFAULT ((0)) FOR [Benutzer_Datenänderung]
GO
ALTER TABLE [dbo].[Benutzer] ADD  CONSTRAINT [DF_Benutzer_Datenlöschung]  DEFAULT ((0)) FOR [Benutzer_Datenlöschung]
GO
ALTER TABLE [dbo].[Benutzer] ADD  CONSTRAINT [DF_Benutzer_Emailversand_über_DB]  DEFAULT ((0)) FOR [Benutzer_Emailversand_über_DB]
GO
ALTER TABLE [dbo].[Benutzer] ADD  CONSTRAINT [DF_Benutzer_Log_anzeigen]  DEFAULT ((0)) FOR [Benutzer_Log_anzeigen]
GO
ALTER TABLE [dbo].[Benutzer] ADD  CONSTRAINT [DF_Benutzer_Adressexport]  DEFAULT ((0)) FOR [Benutzer_Adressexport]
GO
ALTER TABLE [dbo].[Benutzer] ADD  CONSTRAINT [DF_Benutzer_Führungszeugnis_sehen]  DEFAULT ((0)) FOR [Benutzer_Führungszeugnis_sehen]
GO
ALTER TABLE [dbo].[Benutzer] ADD  CONSTRAINT [DF_Benutzer_Führungszeugnis_schreiben]  DEFAULT ((0)) FOR [Benutzer_Führungszeugnis_schreiben]
GO
ALTER TABLE [dbo].[Benutzer] ADD  CONSTRAINT [DF_Benutzer_Führungszeugnis_email]  DEFAULT ((0)) FOR [Benutzer_Führungszeugnis_email]
GO
ALTER TABLE [dbo].[Benutzer] ADD  CONSTRAINT [DF_Benutzer_Abrechnungsdaten_sehen]  DEFAULT ((0)) FOR [Benutzer_Abrechnungsdaten_sehen]
GO
ALTER TABLE [dbo].[Benutzer] ADD  CONSTRAINT [DF_Benutzer_Abrechnungsdaten_schreiben]  DEFAULT ((0)) FOR [Benutzer_Abrechnungsdaten_schreiben]
GO
ALTER TABLE [dbo].[Benutzer] ADD  CONSTRAINT [DF_Benutzer_Programmpfad]  DEFAULT (N'C:\Munus\') FOR [Benutzer_Programmpfad]
GO
ALTER TABLE [dbo].[Benutzer] ADD  CONSTRAINT [DF_Benutzer_Speicherpfad]  DEFAULT (N'C:\Munus\Dokumente\') FOR [Benutzer_Speicherpfad]
GO
ALTER TABLE [dbo].[Benutzer] ADD  CONSTRAINT [DF_Benutzer_inaktiv]  DEFAULT ((0)) FOR [Benutzer_inaktiv]
GO
ALTER TABLE [dbo].[Benutzer] ADD  CONSTRAINT [DF_Benutzer_Datenschutz]  DEFAULT ((0)) FOR [Benutzer_Datenschutz]
GO
ALTER TABLE [dbo].[Benutzer] ADD  CONSTRAINT [DF_Benutzer_Datenübernahme_Anmeldungen]  DEFAULT ((0)) FOR [Benutzer_Datenübernahme_Anmeldungen]
GO
