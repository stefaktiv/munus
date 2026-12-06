USE [Munus]
GO
/****** Objekt:  Table [dbo].[PersGmd]    Skriptdatum: 14.11.2026 23:19:07 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[PersGmd](
	[PersGmd_ID] [int] IDENTITY(1,1) NOT NULL,
	[Pers_ID] [int] NULL,
	[Gmd_ID] [int] NULL,
	[PersGmd_Mitglied] [bit] NOT NULL,
	[PersGmd_Mitglied_seit] [datetime] NULL,
	[PersGmd_Freundesliste] [bit] NOT NULL,
	[PersGmd_Freundesliste_seit] [datetime] NULL,
	[PersGmd_Dauerbesuch] [bit] NOT NULL,
	[PersGmd_Hauptamtlicher] [bit] NOT NULL,
	[PersGmd_Pastor] [bit] NOT NULL,
	[PersGmd_Diakon] [bit] NOT NULL,
	[PersGmd_Hausmeister] [bit] NOT NULL,
	[PersGmd_Mitarbeiter] [bit] NOT NULL,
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
	[PersGmd_Kassierer] [bit] NOT NULL,
	[PersGmd_Sonstige_Aufgabe] [nvarchar](255) NULL,
	[PersGmd_Link_ZC] [nvarchar](50) NULL,
	[PersGmd_Link_letzte_Abfrage] [datetime] NULL,
	[PersGmd_Link_letzte_Abfrage_durch] [int] NULL,
	[PersGmd_Link_bestätigt_am] [datetime] NULL,
	[PersGmd_Link_bestätigt_IP] [nvarchar](20) NULL,
	[PersGmd_Link_inaktuell_am] [datetime] NULL,
	[PersGmd_Link_inaktuell_IP] [nvarchar](20) NULL,
	[PersGmd_Quelle] [nvarchar](255) NULL,
	[PersGmd_Hinweistext] [nvarchar](255) NULL,
	[PersGmd_inaktuell] [bit] NOT NULL,
	[PersGmd_inaktuell_seit] [datetime] NULL,
	[PersGmd_Anlagedatum] [datetime] NULL,
	[PersGmd_angelegt_durch] [int] NULL,
	[PersGmd_Letzte_Änderung] [datetime] NULL,
	[PersGmd_geändert_durch] [int] NULL,
	[PersGmd_TS] [datetime2](7) NULL,
	[PersGmd_Timestamp] [timestamp] NOT NULL,
	[PersGmd_Änderungshinweis] [nvarchar](200) NULL,
 CONSTRAINT [PersGmd_PK] PRIMARY KEY CLUSTERED 
(
	[PersGmd_ID] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
) ON [PRIMARY]
GO
/****** Objekt:  Index [IX_Gmd_ID]    Skriptdatum: 14.11.2026 23:19:07 ******/
CREATE NONCLUSTERED INDEX [IX_Gmd_ID] ON [dbo].[PersGmd]
(
	[Gmd_ID] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
GO
/****** Objekt:  Index [IX_Pers_ID]    Skriptdatum: 14.11.2026 23:19:07 ******/
CREATE NONCLUSTERED INDEX [IX_Pers_ID] ON [dbo].[PersGmd]
(
	[Pers_ID] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
GO
ALTER TABLE [dbo].[PersGmd] ADD  CONSTRAINT [DF_PersGmd_Gmd_Mitglied]  DEFAULT ((0)) FOR [PersGmd_Mitglied]
GO
ALTER TABLE [dbo].[PersGmd] ADD  CONSTRAINT [DF_PersGmd_PersGmd_Freundesliste]  DEFAULT ((0)) FOR [PersGmd_Freundesliste]
GO
ALTER TABLE [dbo].[PersGmd] ADD  CONSTRAINT [DF_PersGmd_Gmd_Dauerbesuch]  DEFAULT ((0)) FOR [PersGmd_Dauerbesuch]
GO
ALTER TABLE [dbo].[PersGmd] ADD  CONSTRAINT [DF_PersGmd_Gmd_Hauptamtlicher]  DEFAULT ((0)) FOR [PersGmd_Hauptamtlicher]
GO
ALTER TABLE [dbo].[PersGmd] ADD  CONSTRAINT [DF_PersGmd_Gmd_Pastor]  DEFAULT ((0)) FOR [PersGmd_Pastor]
GO
ALTER TABLE [dbo].[PersGmd] ADD  CONSTRAINT [DF_PersGmd_Gmd_Diakon]  DEFAULT ((0)) FOR [PersGmd_Diakon]
GO
ALTER TABLE [dbo].[PersGmd] ADD  CONSTRAINT [DF_PersGmd_Gmd_Hausmeister]  DEFAULT ((0)) FOR [PersGmd_Hausmeister]
GO
ALTER TABLE [dbo].[PersGmd] ADD  CONSTRAINT [DF_PersGmd_Gmd_Mitarbeiter]  DEFAULT ((0)) FOR [PersGmd_Mitarbeiter]
GO
ALTER TABLE [dbo].[PersGmd] ADD  CONSTRAINT [DF_PersGmd_Gmd_KJE]  DEFAULT ((0)) FOR [PersGmd_KJE]
GO
ALTER TABLE [dbo].[PersGmd] ADD  CONSTRAINT [DF_PersGmd_Gmd_Jugendarbeit]  DEFAULT ((0)) FOR [PersGmd_Jugendarbeit]
GO
ALTER TABLE [dbo].[PersGmd] ADD  CONSTRAINT [DF_PersGmd_Gmd_Teenagerarbeit]  DEFAULT ((0)) FOR [PersGmd_Teenagerarbeit]
GO
ALTER TABLE [dbo].[PersGmd] ADD  CONSTRAINT [DF_PersGmd_Gmd_Jungschararbeit]  DEFAULT ((0)) FOR [PersGmd_Jungschararbeit]
GO
ALTER TABLE [dbo].[PersGmd] ADD  CONSTRAINT [DF_PersGmd_PersGmd_Gemeindeunterricht]  DEFAULT ((0)) FOR [PersGmd_Gemeindeunterricht]
GO
ALTER TABLE [dbo].[PersGmd] ADD  CONSTRAINT [DF_PersGmd_Gmd_Kinderarbeit]  DEFAULT ((0)) FOR [PersGmd_Kinderarbeit]
GO
ALTER TABLE [dbo].[PersGmd] ADD  CONSTRAINT [DF_PersGmd_Gmd_Pfadfinderarbeit]  DEFAULT ((0)) FOR [PersGmd_Pfadfinderarbeit]
GO
ALTER TABLE [dbo].[PersGmd] ADD  CONSTRAINT [DF_PersGmd_Gmd_Frauenarbeit]  DEFAULT ((0)) FOR [PersGmd_Frauenarbeit]
GO
ALTER TABLE [dbo].[PersGmd] ADD  CONSTRAINT [DF_PersGmd_Gmd_Männerarbeit]  DEFAULT ((0)) FOR [PersGmd_Männerarbeit]
GO
ALTER TABLE [dbo].[PersGmd] ADD  CONSTRAINT [DF_PersGmd_Gmd_Seniorenarbeit]  DEFAULT ((0)) FOR [PersGmd_Seniorenarbeit]
GO
ALTER TABLE [dbo].[PersGmd] ADD  CONSTRAINT [DF_PersGmd_Gmd_Gemeindebrief]  DEFAULT ((0)) FOR [PersGmd_Gemeindebrief]
GO
ALTER TABLE [dbo].[PersGmd] ADD  CONSTRAINT [DF_PersGmd_Gmd_Sonntagsbrief]  DEFAULT ((0)) FOR [PersGmd_Sonntagsbrief]
GO
ALTER TABLE [dbo].[PersGmd] ADD  CONSTRAINT [DF_PersGmd_Gmd_Musik]  DEFAULT ((0)) FOR [PersGmd_Musik]
GO
ALTER TABLE [dbo].[PersGmd] ADD  CONSTRAINT [DF_PersGmd_Gmd_Technik]  DEFAULT ((0)) FOR [PersGmd_Technik]
GO
ALTER TABLE [dbo].[PersGmd] ADD  CONSTRAINT [DF_PersGmd_Gmd_Seelsorge]  DEFAULT ((0)) FOR [PersGmd_Seelsorge]
GO
ALTER TABLE [dbo].[PersGmd] ADD  CONSTRAINT [DF_PersGmd_Gmd_Mitarbeiterpflege]  DEFAULT ((0)) FOR [PersGmd_Mitarbeiterpflege]
GO
ALTER TABLE [dbo].[PersGmd] ADD  CONSTRAINT [DF_PersGmd_Gmd_Vorstandsmitglied]  DEFAULT ((0)) FOR [PersGmd_Vorstandsmitglied]
GO
ALTER TABLE [dbo].[PersGmd] ADD  CONSTRAINT [DF_PersGmd_Gmd_Ältester]  DEFAULT ((0)) FOR [PersGmd_Ältester]
GO
ALTER TABLE [dbo].[PersGmd] ADD  CONSTRAINT [DF_PersGmd_PersGmd_Gemeindeleiter]  DEFAULT ((0)) FOR [PersGmd_Gemeindeleiter]
GO
ALTER TABLE [dbo].[PersGmd] ADD  CONSTRAINT [DF_PersGmd_PersGmd_Webmaster]  DEFAULT ((0)) FOR [PersGmd_Webmaster]
GO
ALTER TABLE [dbo].[PersGmd] ADD  CONSTRAINT [DF_PersGmd_PersGmd_Kassierer]  DEFAULT ((0)) FOR [PersGmd_Kassierer]
GO
ALTER TABLE [dbo].[PersGmd] ADD  CONSTRAINT [DF_PersGmd_PersGmd_inaktuell]  DEFAULT ((0)) FOR [PersGmd_inaktuell]
GO
ALTER TABLE [dbo].[PersGmd]  WITH CHECK ADD  CONSTRAINT [FK_PersGmd_Gemeinden] FOREIGN KEY([Gmd_ID])
REFERENCES [dbo].[Gemeinden] ([Gmd_ID])
GO
ALTER TABLE [dbo].[PersGmd] CHECK CONSTRAINT [FK_PersGmd_Gemeinden]
GO
ALTER TABLE [dbo].[PersGmd]  WITH CHECK ADD  CONSTRAINT [FK_PersGmd_Personen] FOREIGN KEY([Pers_ID])
REFERENCES [dbo].[Personen] ([Pers_ID])
GO
ALTER TABLE [dbo].[PersGmd] CHECK CONSTRAINT [FK_PersGmd_Personen]
GO
