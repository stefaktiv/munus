USE [Munus]
GO
/****** Objekt:  Table [dbo].[PersGmd_XML]    Skriptdatum: 14.11.2026 23:19:07 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[PersGmd_XML](
	[PersGmd_XML_ID] [int] IDENTITY(1,1) NOT NULL,
	[GM_ID] [int] NULL,
	[Pers_ID] [int] NULL,
	[Pers_Nachname] [nvarchar](50) NULL,
	[Pers_Geburtsname] [nvarchar](50) NULL,
	[Pers_Vorname] [nvarchar](50) NULL,
	[Pers_Vorname_Weitere] [nvarchar](50) NULL,
	[Pers_Geburtsdatum] [datetime] NULL,
	[Pers_Geburtsort] [nvarchar](50) NULL,
	[Pers_Geschlecht] [int] NULL,
	[Pers_Religion] [int] NULL,
	[Pers_geändert] [int] NULL,
	[Adr_ID] [int] NULL,
	[Adr_Straße] [nvarchar](100) NULL,
	[Adr_Nr_von] [int] NULL,
	[Adr_Buchstabe] [nvarchar](5) NULL,
	[Adr_PLZ] [nvarchar](10) NULL,
	[Adr_Ort] [nvarchar](100) NULL,
	[Adr_Zusatz] [nvarchar](150) NULL,
	[Adr_geändert] [int] NULL,
	[Email_ID] [int] NULL,
	[Email_Adresse] [nvarchar](150) NULL,
	[Email_geändert] [int] NULL,
	[Tel_ID] [int] NULL,
	[Tel_Landesvorwahl] [nvarchar](6) NULL,
	[Tel_Vorwahl] [nvarchar](8) NULL,
	[Tel_Rufnummer] [nvarchar](10) NULL,
	[Tel_geändert] [int] NULL,
	[Handy_ID] [int] NULL,
	[Handy_Landesvorwahl] [nvarchar](6) NULL,
	[Handy_Vorwahl] [nvarchar](8) NULL,
	[Handy_Rufnummer] [nvarchar](10) NULL,
	[Handy_geändert] [int] NULL,
	[Fax_ID] [int] NULL,
	[Fax_Landesvorwahl] [nvarchar](6) NULL,
	[Fax_Vorwahl] [nvarchar](8) NULL,
	[Fax_Rufnummer] [nvarchar](10) NULL,
	[Fax_geändert] [int] NULL,
	[Gmd_ID] [int] NULL,
	[Gmd_Name] [nvarchar](150) NULL,
	[Gmd_Ort] [nvarchar](100) NULL,
	[Gmd_Konfession] [nvarchar](150) NULL,
	[PersGmd_ID] [int] NULL,
	[PersGmd_Hauptamtlicher] [bit] NOT NULL,
	[PersGmd_Pastor] [bit] NOT NULL,
	[PersGmd_Diakon] [bit] NOT NULL,
	[PersGmd_Hausmeister] [bit] NOT NULL,
	[PersGmd_KJE] [bit] NOT NULL,
	[PersGmd_Jugendarbeit] [bit] NOT NULL,
	[PersGmd_Teenagerarbeit] [bit] NOT NULL,
	[PersGmd_Jungschararbeit] [bit] NOT NULL,
	[PersGmd_Gemeindeunterricht] [bit] NOT NULL,
	[PersGmd_Kinderarbeit] [bit] NOT NULL,
	[PersGmd_Pfadfinderarbeit] [bit] NOT NULL,
	[PersGmd_Frauenarbeit] [bit] NOT NULL,
	[PersGmd_Männerarbeit] [bit] NOT NULL,
	[PersGmd_Seniorenarbeit] [bit] NOT NULL,
	[PersGmd_Gemeindebrief] [bit] NOT NULL,
	[PersGmd_Sonntagsbrief] [bit] NOT NULL,
	[PersGmd_Musik] [bit] NOT NULL,
	[PersGmd_Technik] [bit] NOT NULL,
	[PersGmd_Seelsorge] [bit] NOT NULL,
	[PersGmd_Mitarbeiterpflege] [bit] NOT NULL,
	[PersGmd_Vorstandsmitglied] [bit] NOT NULL,
	[PersGmd_Ältester] [bit] NOT NULL,
	[PersGmd_Gemeindeleiter] [bit] NOT NULL,
	[PersGmd_Webmaster] [bit] NOT NULL,
	[PersGmd_Sonstige_Aufgabe] [nvarchar](150) NULL,
	[PersGmd_geändert] [int] NULL,
	[GM_Link_ZC] [nvarchar](40) NULL,
	[GM_Link_letzte_Abfrage] [datetime] NULL,
	[GM_Link_letzte_Abfrage_durch] [nvarchar](100) NULL,
	[GM_Link_letzte_Abfrage_IP] [nvarchar](20) NULL,
	[GM_Link_bestätigt_am] [datetime] NULL,
	[GM_Link_bestätigt_IP] [nvarchar](20) NULL,
	[GM_Link_inaktuell_am] [datetime] NULL,
	[GM_Link_inaktuell_IP] [nvarchar](20) NULL,
	[GM_Status] [int] NOT NULL,
	[GM_importiert] [bit] NOT NULL,
	[GM_importiert_am] [datetime] NULL,
	[GM_importiert_durch] [nvarchar](100) NULL,
	[GM_bearbeitet] [bit] NOT NULL,
	[GM_Timestamp] [timestamp] NOT NULL,
 CONSTRAINT [PersGmd_XML_PK] PRIMARY KEY CLUSTERED 
(
	[PersGmd_XML_ID] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
) ON [PRIMARY]
GO
ALTER TABLE [dbo].[PersGmd_XML] ADD  CONSTRAINT [DF_PersGmd_XML_PersGmd_Hauptamtlicher]  DEFAULT ((0)) FOR [PersGmd_Hauptamtlicher]
GO
ALTER TABLE [dbo].[PersGmd_XML] ADD  CONSTRAINT [DF_PersGmd_XML_PersGmd_Pastor]  DEFAULT ((0)) FOR [PersGmd_Pastor]
GO
ALTER TABLE [dbo].[PersGmd_XML] ADD  CONSTRAINT [DF_PersGmd_XML_PersGmd_Diakon]  DEFAULT ((0)) FOR [PersGmd_Diakon]
GO
ALTER TABLE [dbo].[PersGmd_XML] ADD  CONSTRAINT [DF_PersGmd_XML_PersGmd_Hausmeister]  DEFAULT ((0)) FOR [PersGmd_Hausmeister]
GO
ALTER TABLE [dbo].[PersGmd_XML] ADD  CONSTRAINT [DF_PersGmd_XML_PersGmd_KJE]  DEFAULT ((0)) FOR [PersGmd_KJE]
GO
ALTER TABLE [dbo].[PersGmd_XML] ADD  CONSTRAINT [DF_PersGmd_XML_PersGmd_Jugendarbeit]  DEFAULT ((0)) FOR [PersGmd_Jugendarbeit]
GO
ALTER TABLE [dbo].[PersGmd_XML] ADD  CONSTRAINT [DF_PersGmd_XML_PersGmd_Teenagerarbeit]  DEFAULT ((0)) FOR [PersGmd_Teenagerarbeit]
GO
ALTER TABLE [dbo].[PersGmd_XML] ADD  CONSTRAINT [DF_PersGmd_XML_PersGmd_Jungschararbeit]  DEFAULT ((0)) FOR [PersGmd_Jungschararbeit]
GO
ALTER TABLE [dbo].[PersGmd_XML] ADD  CONSTRAINT [DF_PersGmd_XML_PersGmd_Gemeindeunterricht]  DEFAULT ((0)) FOR [PersGmd_Gemeindeunterricht]
GO
ALTER TABLE [dbo].[PersGmd_XML] ADD  CONSTRAINT [DF_PersGmd_XML_PersGmd_Kinderarbeit]  DEFAULT ((0)) FOR [PersGmd_Kinderarbeit]
GO
ALTER TABLE [dbo].[PersGmd_XML] ADD  CONSTRAINT [DF_PersGmd_XML_PersGmd_Pfadfinderarbeit]  DEFAULT ((0)) FOR [PersGmd_Pfadfinderarbeit]
GO
ALTER TABLE [dbo].[PersGmd_XML] ADD  CONSTRAINT [DF_PersGmd_XML_PersGmd_Frauenarbeit]  DEFAULT ((0)) FOR [PersGmd_Frauenarbeit]
GO
ALTER TABLE [dbo].[PersGmd_XML] ADD  CONSTRAINT [DF_PersGmd_XML_PersGmd_Männerarbeit]  DEFAULT ((0)) FOR [PersGmd_Männerarbeit]
GO
ALTER TABLE [dbo].[PersGmd_XML] ADD  CONSTRAINT [DF_PersGmd_XML_PersGmd_Seniorenarbeit]  DEFAULT ((0)) FOR [PersGmd_Seniorenarbeit]
GO
ALTER TABLE [dbo].[PersGmd_XML] ADD  CONSTRAINT [DF_PersGmd_XML_PersGmd_Gemeindebrief]  DEFAULT ((0)) FOR [PersGmd_Gemeindebrief]
GO
ALTER TABLE [dbo].[PersGmd_XML] ADD  CONSTRAINT [DF_PersGmd_XML_PersGmd_Sonntagsbrief]  DEFAULT ((0)) FOR [PersGmd_Sonntagsbrief]
GO
ALTER TABLE [dbo].[PersGmd_XML] ADD  CONSTRAINT [DF_PersGmd_XML_PersGmd_Musik]  DEFAULT ((0)) FOR [PersGmd_Musik]
GO
ALTER TABLE [dbo].[PersGmd_XML] ADD  CONSTRAINT [DF_PersGmd_XML_PersGmd_Technik]  DEFAULT ((0)) FOR [PersGmd_Technik]
GO
ALTER TABLE [dbo].[PersGmd_XML] ADD  CONSTRAINT [DF_PersGmd_XML_PersGmd_Seelsorge]  DEFAULT ((0)) FOR [PersGmd_Seelsorge]
GO
ALTER TABLE [dbo].[PersGmd_XML] ADD  CONSTRAINT [DF_PersGmd_XML_PersGmd_Mitarbeiterpflege]  DEFAULT ((0)) FOR [PersGmd_Mitarbeiterpflege]
GO
ALTER TABLE [dbo].[PersGmd_XML] ADD  CONSTRAINT [DF_PersGmd_XML_PersGmd_Vorstandsmitglied]  DEFAULT ((0)) FOR [PersGmd_Vorstandsmitglied]
GO
ALTER TABLE [dbo].[PersGmd_XML] ADD  CONSTRAINT [DF_PersGmd_XML_PersGmd_Ältester]  DEFAULT ((0)) FOR [PersGmd_Ältester]
GO
ALTER TABLE [dbo].[PersGmd_XML] ADD  CONSTRAINT [DF_PersGmd_XML_PersGmd_Gemeindeleiter]  DEFAULT ((0)) FOR [PersGmd_Gemeindeleiter]
GO
ALTER TABLE [dbo].[PersGmd_XML] ADD  CONSTRAINT [DF_PersGmd_XML_PersGmd_Webmaster]  DEFAULT ((0)) FOR [PersGmd_Webmaster]
GO
ALTER TABLE [dbo].[PersGmd_XML] ADD  CONSTRAINT [DF_PersGmd_XML_GM_Status]  DEFAULT ((0)) FOR [GM_Status]
GO
ALTER TABLE [dbo].[PersGmd_XML] ADD  CONSTRAINT [DF_PersGmd_XML_GM_importiert]  DEFAULT ((0)) FOR [GM_importiert]
GO
ALTER TABLE [dbo].[PersGmd_XML] ADD  CONSTRAINT [DF_PersGmd_XML_GM_bearbeitet]  DEFAULT ((0)) FOR [GM_bearbeitet]
GO
