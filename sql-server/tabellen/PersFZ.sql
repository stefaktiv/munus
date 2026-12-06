USE [Munus]
GO
/****** Objekt:  Table [dbo].[PersFZ]    Skriptdatum: 14.11.2026 23:19:06 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[PersFZ](
	[PersFZ_ID] [int] IDENTITY(1,1) NOT NULL,
	[Pers_ID] [int] NULL,
	[FZ_ID] [int] NULL,
	[PersFZ_Status_Person] [int] NOT NULL,
	[PersFZ_Freizeitleiter] [bit] NOT NULL,
	[PersFZ_Kassierer] [bit] NOT NULL,
	[PersFZ_Materialwart] [bit] NOT NULL,
	[PersFZ_Küche] [bit] NOT NULL,
	[PersFZ_Teilnahmebestätigung] [bit] NOT NULL,
	[PersFZ_Teilnahmebestätigung_Datum] [datetime] NULL,
	[PersFZ_Teilnahmebestätigung_per_Post] [bit] NOT NULL,
	[PersFZ_Teilnahmebestätigung_Emailrückmeldung] [bit] NOT NULL,
	[PersFZ_Link_ZC] [nvarchar](50) NULL,
	[PersFZ_Link_bestätigt_am] [datetime] NULL,
	[PersFZ_Link_bestätigt_IP] [nvarchar](20) NULL,
	[PersFZ_Freizeitbrief_verschickt] [bit] NOT NULL,
	[PersFZ_Freizeitbrief_verschickt_am] [datetime] NULL,
	[PersFZ_Warteliste] [bit] NOT NULL,
	[PersFZ_Elternbestätigung] [bit] NOT NULL,
	[PersFZ_Elternbestätigung_angefordert_am] [datetime] NULL,
	[PersFZ_Anmeldedatum] [datetime] NULL,
	[PersFZ_Anmeldezeit] [time](0) NULL,
	[PersFZ_Anmelde_IP] [nvarchar](15) NULL,
	[PersFZ_spätere_Anreise] [datetime] NULL,
	[PersFZ_frühere_Abreise] [datetime] NULL,
	[PersFZ_Zahlung_angemahnt] [bit] NULL,
	[PersFZ_Datum_Mahnung] [datetime] NULL,
	[PersFZ_Absage] [bit] NOT NULL,
	[PersFZ_Absage_Datum] [datetime] NULL,
	[PersFZ_Absage_Grund] [nvarchar](255) NULL,
	[PersFZ_Stornierung] [bit] NOT NULL,
	[PersFZ_Stornierung_am] [datetime] NULL,
	[PersFZ_Stornierung_bestätigt_am] [datetime] NULL,
	[PersFZ_Quelle] [nvarchar](255) NULL,
	[PersFZ_Gruppenanmeldung] [bit] NOT NULL,
	[PersFZ_Gruppenanmeldung_durch] [nvarchar](255) NULL,
	[PersFZ_Hinweistext] [nvarchar](255) NULL,
	[PersFZ_Optionsfeld_1_Titel] [nvarchar](100) NULL,
	[PersFZ_Optionsfeld_1_Inhalt] [nvarchar](255) NULL,
	[PersFZ_Optionsfeld_2_Titel] [nvarchar](100) NULL,
	[PersFZ_Optionsfeld_2_Inhalt] [nvarchar](255) NULL,
	[PersFZ_Optionsfeld_3_Titel] [nvarchar](100) NULL,
	[PersFZ_Optionsfeld_3_Inhalt] [nvarchar](255) NULL,
	[PersFZ_Aufmerksam] [int] NULL,
	[PersFZ_TN_anwesend] [bit] NOT NULL,
	[PersFZ_Anlagedatum] [datetime] NULL,
	[PersFZ_angelegt_durch] [int] NULL,
	[PersFZ_Letzte_Änderung] [datetime] NULL,
	[PersFZ_geändert_durch] [int] NULL,
	[PersFZ_Timestamp] [timestamp] NOT NULL,
	[PersFZ_Änderungshinweis] [nvarchar](200) NULL,
 CONSTRAINT [PersFZ_PK] PRIMARY KEY CLUSTERED 
(
	[PersFZ_ID] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
) ON [PRIMARY]
GO
/****** Objekt:  Index [IX_Absage]    Skriptdatum: 14.11.2026 23:19:07 ******/
CREATE NONCLUSTERED INDEX [IX_Absage] ON [dbo].[PersFZ]
(
	[PersFZ_Absage] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
GO
/****** Objekt:  Index [IX_Anmeldedatum]    Skriptdatum: 14.11.2026 23:19:07 ******/
CREATE NONCLUSTERED INDEX [IX_Anmeldedatum] ON [dbo].[PersFZ]
(
	[PersFZ_Anmeldedatum] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
GO
/****** Objekt:  Index [IX_Elternbestätigung]    Skriptdatum: 14.11.2026 23:19:07 ******/
CREATE NONCLUSTERED INDEX [IX_Elternbestätigung] ON [dbo].[PersFZ]
(
	[PersFZ_Elternbestätigung] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
GO
/****** Objekt:  Index [IX_FZ_ID]    Skriptdatum: 14.11.2026 23:19:07 ******/
CREATE NONCLUSTERED INDEX [IX_FZ_ID] ON [dbo].[PersFZ]
(
	[FZ_ID] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
GO
/****** Objekt:  Index [IX_Pers_ID]    Skriptdatum: 14.11.2026 23:19:07 ******/
CREATE NONCLUSTERED INDEX [IX_Pers_ID] ON [dbo].[PersFZ]
(
	[Pers_ID] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
GO
/****** Objekt:  Index [IX_Stornierung]    Skriptdatum: 14.11.2026 23:19:07 ******/
CREATE NONCLUSTERED INDEX [IX_Stornierung] ON [dbo].[PersFZ]
(
	[PersFZ_Stornierung] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
GO
/****** Objekt:  Index [IX_Teilnahmebestätigung]    Skriptdatum: 14.11.2026 23:19:07 ******/
CREATE NONCLUSTERED INDEX [IX_Teilnahmebestätigung] ON [dbo].[PersFZ]
(
	[PersFZ_Teilnahmebestätigung] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
GO
/****** Objekt:  Index [IX_Warteliste]    Skriptdatum: 14.11.2026 23:19:07 ******/
CREATE NONCLUSTERED INDEX [IX_Warteliste] ON [dbo].[PersFZ]
(
	[PersFZ_Warteliste] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
GO
/****** Objekt:  Index [IX_WL_Absage_Stornierung]    Skriptdatum: 14.11.2026 23:19:07 ******/
CREATE NONCLUSTERED INDEX [IX_WL_Absage_Stornierung] ON [dbo].[PersFZ]
(
	[PersFZ_Warteliste] ASC,
	[PersFZ_Absage] ASC,
	[PersFZ_Stornierung] ASC
)
INCLUDE([Pers_ID]) WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
GO
ALTER TABLE [dbo].[PersFZ] ADD  CONSTRAINT [DF_PersFZ_PersFZ_Freizeitleiter]  DEFAULT ((0)) FOR [PersFZ_Freizeitleiter]
GO
ALTER TABLE [dbo].[PersFZ] ADD  CONSTRAINT [DF_PersFZ_PersFZ_Kassierer]  DEFAULT ((0)) FOR [PersFZ_Kassierer]
GO
ALTER TABLE [dbo].[PersFZ] ADD  CONSTRAINT [DF_PersFZ_PersFZ_Materialwart]  DEFAULT ((0)) FOR [PersFZ_Materialwart]
GO
ALTER TABLE [dbo].[PersFZ] ADD  CONSTRAINT [DF_PersFZ_PersFZ_Küche]  DEFAULT ((0)) FOR [PersFZ_Küche]
GO
ALTER TABLE [dbo].[PersFZ] ADD  CONSTRAINT [DF_PersFZ_PersFZ_Teilnahmebestätigung]  DEFAULT ((0)) FOR [PersFZ_Teilnahmebestätigung]
GO
ALTER TABLE [dbo].[PersFZ] ADD  CONSTRAINT [DF_PersFZ_PersFZ_Teilnahmebestätigung_per_Post]  DEFAULT ((0)) FOR [PersFZ_Teilnahmebestätigung_per_Post]
GO
ALTER TABLE [dbo].[PersFZ] ADD  CONSTRAINT [DF_PersFZ_PersFZ_Teilnahmebestätigung_Emailrückmeldung]  DEFAULT ((0)) FOR [PersFZ_Teilnahmebestätigung_Emailrückmeldung]
GO
ALTER TABLE [dbo].[PersFZ] ADD  CONSTRAINT [DF_PersFZ_PersFZ_Freizeitbrief_verschickt]  DEFAULT ((0)) FOR [PersFZ_Freizeitbrief_verschickt]
GO
ALTER TABLE [dbo].[PersFZ] ADD  CONSTRAINT [DF_PersFZ_PersFZ_Warteliste]  DEFAULT ((0)) FOR [PersFZ_Warteliste]
GO
ALTER TABLE [dbo].[PersFZ] ADD  CONSTRAINT [DF_PersFZ_PersFZ_Elternbestätigung]  DEFAULT ((0)) FOR [PersFZ_Elternbestätigung]
GO
ALTER TABLE [dbo].[PersFZ] ADD  CONSTRAINT [DF_PersFZ_PersFZ_Absage]  DEFAULT ((0)) FOR [PersFZ_Absage]
GO
ALTER TABLE [dbo].[PersFZ] ADD  CONSTRAINT [DF_PersFZ_PersFZ_Stornierung]  DEFAULT ((0)) FOR [PersFZ_Stornierung]
GO
ALTER TABLE [dbo].[PersFZ] ADD  CONSTRAINT [DF_PersFZ_PersFZ_Gruppenanmeldung]  DEFAULT ((0)) FOR [PersFZ_Gruppenanmeldung]
GO
ALTER TABLE [dbo].[PersFZ] ADD  CONSTRAINT [DF_PersFZ_PersFZ_TN_anwesend]  DEFAULT ((0)) FOR [PersFZ_TN_anwesend]
GO
ALTER TABLE [dbo].[PersFZ]  WITH CHECK ADD  CONSTRAINT [FK_PersFZ_Freizeiten] FOREIGN KEY([FZ_ID])
REFERENCES [dbo].[Freizeiten] ([FZ_ID])
GO
ALTER TABLE [dbo].[PersFZ] CHECK CONSTRAINT [FK_PersFZ_Freizeiten]
GO
ALTER TABLE [dbo].[PersFZ]  WITH CHECK ADD  CONSTRAINT [FK_PersFZ_Personen] FOREIGN KEY([Pers_ID])
REFERENCES [dbo].[Personen] ([Pers_ID])
GO
ALTER TABLE [dbo].[PersFZ] CHECK CONSTRAINT [FK_PersFZ_Personen]
GO
