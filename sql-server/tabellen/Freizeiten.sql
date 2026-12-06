USE [Munus]
GO
/****** Objekt:  Table [dbo].[Freizeiten]    Skriptdatum: 14.11.2026 23:19:07 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[Freizeiten](
	[FZ_ID] [int] IDENTITY(1,1) NOT NULL,
	[VER_ID] [int] NULL,
	[BUK_ID_Einnahmen] [int] NOT NULL,
	[BUK_ID_Ausgaben] [int] NOT NULL,
	[FZ_Art] [int] NOT NULL,
	[FZ_Ort] [nvarchar](50) NULL,
	[FZ_Land] [nvarchar](50) NULL,
	[FZ_Abfahrtsort] [nvarchar](100) NULL,
	[FZ_Altersgruppe] [nvarchar](50) NULL,
	[FZ_Alter_min] [int] NOT NULL,
	[FZ_Alter_max] [int] NOT NULL,
	[FZ_Beginn] [datetime] NULL,
	[FZ_Ende] [datetime] NULL,
	[FZ_Preis] [money] NOT NULL,
	[FZ_Anzahlung] [money] NOT NULL,
	[FZ_Mitarbeiterpreis] [money] NOT NULL,
	[FZ_Frühbucherrabatt] [bit] NOT NULL,
	[FZ_Frühbucherrabatt_Datum] [datetime] NULL,
	[FZ_Frühbucherrabatt_Preis] [money] NOT NULL,
	[FZ_Gruppenrabatt] [bit] NOT NULL,
	[FZ_Gruppenrabatt_Preis] [money] NULL,
	[FZ_TN_max] [int] NULL,
	[FZ_TN_min] [int] NULL,
	[FZ_TN_Geschlecht_egal] [bit] NOT NULL,
	[FZ_TN_max_männlich] [int] NULL,
	[FZ_TN_max_weiblich] [int] NULL,
	[FZ_Titel] [nvarchar](255) NULL,
	[FZ_Titel_Geschlecht] [nvarchar](50) NULL,
	[FZ_Leitung] [nvarchar](50) NULL,
	[FZ_Beschreibung] [nvarchar](max) NULL,
	[FZ_Bestätigungsart] [int] NOT NULL,
	[FZ_Gruppen] [bit] NOT NULL,
	[FZ_Schwimmbadbesuch] [bit] NOT NULL,
	[FZ_Führungszeugnis_erforderlich] [bit] NULL,
	[FZ_online] [bit] NOT NULL,
	[FZ_online_am] [datetime] NULL,
	[FZ_online_durch] [int] NULL,
	[FZ_online_URL] [nvarchar](255) NULL,
	[FZ_online_Mail_VER] [bit] NOT NULL,
	[FZ_online_Mail_TN] [bit] NOT NULL,
	[FZ_online_Status_Person] [bit] NOT NULL,
	[FZ_online_Gruppe] [bit] NOT NULL,
	[FZ_online_Geschwisterrabatt] [bit] NOT NULL,
	[FZ_online_Optionsfeld_1] [bit] NOT NULL,
	[FZ_online_Optionsfeld_1_Beschr] [nvarchar](100) NOT NULL,
	[FZ_online_Optionsfeld_2] [bit] NOT NULL,
	[FZ_online_Optionsfeld_2_Beschr] [nvarchar](100) NOT NULL,
	[FZ_online_Optionsfeld_3] [bit] NOT NULL,
	[FZ_online_Optionsfeld_3_Beschr] [nvarchar](100) NOT NULL,
	[FZ_online_Einzelanmeldung] [bit] NOT NULL,
	[FZ_online_Gruppenanmeldung] [bit] NOT NULL,
	[FZ_online_Fahrgemeinschaften] [bit] NOT NULL,
	[FZ_online_MA_ZC] [nvarchar](20) NULL,
	[FZ_online_MA_Code] [nvarchar](16) NULL,
	[FZ_online_Zusatztext_1] [nvarchar](255) NOT NULL,
	[FZ_online_Zusatztext_2] [nvarchar](255) NOT NULL,
	[FZ_online_Zusatztext_3] [nvarchar](255) NOT NULL,
	[FZ_online_Zusatztext_4] [nvarchar](255) NOT NULL,
	[FZ_online_Zusatztext_5] [nvarchar](255) NOT NULL,
	[FZ_online_Zusatztext_6] [nvarchar](255) NOT NULL,
	[QF_Art] [int] NOT NULL,
	[FZ_online_Pflichtfeldreduzierung] [bit] NOT NULL,
	[FZ_Status] [int] NOT NULL,
	[FZ_Titel_Zusatz] [nvarchar](255) NULL,
	[FZ_Anreise] [nvarchar](100) NULL,
	[FZ_Leistungen] [nvarchar](255) NULL,
	[FZ_Leistungen_extern] [nvarchar](255) NULL,
	[FZ_Logo] [int] NOT NULL,
	[FZ_Anmeldeschluss] [datetime] NULL,
	[FZ_online_URL_extern] [nvarchar](255) NULL,
	[FZ_weitere_Veranstalter] [bit] NOT NULL,
	[FZ_Profil] [int] NOT NULL,
	[FZ_Preis_Info] [nvarchar](255) NULL,
	[FZ_separates_Konto] [bit] NOT NULL,
	[FZ_Anlagedatum] [datetime] NULL,
	[FZ_angelegt_durch] [int] NULL,
	[FZ_Letzte_Änderung] [datetime] NULL,
	[FZ_geändert_durch] [int] NULL,
	[FZ_Timestamp] [timestamp] NOT NULL,
 CONSTRAINT [Freizeiten_PK] PRIMARY KEY CLUSTERED 
(
	[FZ_ID] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
) ON [PRIMARY] TEXTIMAGE_ON [PRIMARY]
GO
SET ANSI_PADDING ON
GO
/****** Objekt:  Index [IX_Altersgruppe]    Skriptdatum: 14.11.2026 23:19:07 ******/
CREATE NONCLUSTERED INDEX [IX_Altersgruppe] ON [dbo].[Freizeiten]
(
	[FZ_Altersgruppe] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
GO
/****** Objekt:  Index [IX_Beginn]    Skriptdatum: 14.11.2026 23:19:07 ******/
CREATE NONCLUSTERED INDEX [IX_Beginn] ON [dbo].[Freizeiten]
(
	[FZ_Beginn] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
GO
/****** Objekt:  Index [IX_FZ_Art]    Skriptdatum: 14.11.2026 23:19:07 ******/
CREATE NONCLUSTERED INDEX [IX_FZ_Art] ON [dbo].[Freizeiten]
(
	[FZ_Art] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
GO
SET ANSI_PADDING ON
GO
/****** Objekt:  Index [IX_Land]    Skriptdatum: 14.11.2026 23:19:07 ******/
CREATE NONCLUSTERED INDEX [IX_Land] ON [dbo].[Freizeiten]
(
	[FZ_Land] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
GO
SET ANSI_PADDING ON
GO
/****** Objekt:  Index [IX_Ort]    Skriptdatum: 14.11.2026 23:19:07 ******/
CREATE NONCLUSTERED INDEX [IX_Ort] ON [dbo].[Freizeiten]
(
	[FZ_Ort] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
GO
SET ANSI_PADDING ON
GO
/****** Objekt:  Index [IX_Titel]    Skriptdatum: 14.11.2026 23:19:07 ******/
CREATE NONCLUSTERED INDEX [IX_Titel] ON [dbo].[Freizeiten]
(
	[FZ_Titel] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
GO
ALTER TABLE [dbo].[Freizeiten] ADD  CONSTRAINT [DF_Freizeiten_VER_ID]  DEFAULT ((1)) FOR [VER_ID]
GO
ALTER TABLE [dbo].[Freizeiten] ADD  CONSTRAINT [DF_Freizeiten_BUK_ID_Einnahmen]  DEFAULT ((0)) FOR [BUK_ID_Einnahmen]
GO
ALTER TABLE [dbo].[Freizeiten] ADD  CONSTRAINT [DF_Freizeiten_BUK_ID_Ausgaben]  DEFAULT ((0)) FOR [BUK_ID_Ausgaben]
GO
ALTER TABLE [dbo].[Freizeiten] ADD  CONSTRAINT [DF_Freizeiten_FZ_Alter_min]  DEFAULT ((0)) FOR [FZ_Alter_min]
GO
ALTER TABLE [dbo].[Freizeiten] ADD  CONSTRAINT [DF_Freizeiten_FZ_Alter_max]  DEFAULT ((99)) FOR [FZ_Alter_max]
GO
ALTER TABLE [dbo].[Freizeiten] ADD  CONSTRAINT [DF_Freizeiten_FZ_Preis]  DEFAULT ((0)) FOR [FZ_Preis]
GO
ALTER TABLE [dbo].[Freizeiten] ADD  CONSTRAINT [DF_Freizeiten_FZ_Anzahlung]  DEFAULT ((0)) FOR [FZ_Anzahlung]
GO
ALTER TABLE [dbo].[Freizeiten] ADD  CONSTRAINT [DF_Freizeiten_FZ_Mitarbeiterpreis]  DEFAULT ((0)) FOR [FZ_Mitarbeiterpreis]
GO
ALTER TABLE [dbo].[Freizeiten] ADD  CONSTRAINT [DF_Freizeiten_FZ_Frühbucherrabatt]  DEFAULT ((0)) FOR [FZ_Frühbucherrabatt]
GO
ALTER TABLE [dbo].[Freizeiten] ADD  CONSTRAINT [DF_Freizeiten_FZ_Frühbucherrabatt_Preis]  DEFAULT ((0)) FOR [FZ_Frühbucherrabatt_Preis]
GO
ALTER TABLE [dbo].[Freizeiten] ADD  CONSTRAINT [DF_Freizeiten_FZ_Gruppenrabatt]  DEFAULT ((0)) FOR [FZ_Gruppenrabatt]
GO
ALTER TABLE [dbo].[Freizeiten] ADD  CONSTRAINT [DF_Freizeiten_FZ_TN_Geschlecht_egal]  DEFAULT ((-1)) FOR [FZ_TN_Geschlecht_egal]
GO
ALTER TABLE [dbo].[Freizeiten] ADD  CONSTRAINT [DF_Freizeiten_FZ_Bestätigungsart]  DEFAULT ((203)) FOR [FZ_Bestätigungsart]
GO
ALTER TABLE [dbo].[Freizeiten] ADD  CONSTRAINT [DF_Freizeiten_FZ_Gruppen]  DEFAULT ((0)) FOR [FZ_Gruppen]
GO
ALTER TABLE [dbo].[Freizeiten] ADD  CONSTRAINT [DF_Freizeiten_FZ_Schwimmbadbesuch]  DEFAULT ((-1)) FOR [FZ_Schwimmbadbesuch]
GO
ALTER TABLE [dbo].[Freizeiten] ADD  CONSTRAINT [DF_Freizeiten_FZ_online]  DEFAULT ((0)) FOR [FZ_online]
GO
ALTER TABLE [dbo].[Freizeiten] ADD  CONSTRAINT [DF_Freizeiten_FZ_online_Mail_VER]  DEFAULT ((1)) FOR [FZ_online_Mail_VER]
GO
ALTER TABLE [dbo].[Freizeiten] ADD  CONSTRAINT [DF_Freizeiten_FZ_online_Mail_TN]  DEFAULT ((1)) FOR [FZ_online_Mail_TN]
GO
ALTER TABLE [dbo].[Freizeiten] ADD  CONSTRAINT [DF_Freizeiten_FZ_online_Status_Person]  DEFAULT ((0)) FOR [FZ_online_Status_Person]
GO
ALTER TABLE [dbo].[Freizeiten] ADD  CONSTRAINT [DF_Freizeiten_FZ_online_Gruppe]  DEFAULT ((0)) FOR [FZ_online_Gruppe]
GO
ALTER TABLE [dbo].[Freizeiten] ADD  CONSTRAINT [DF_Freizeiten_FZ_online_Geschwisterrabatt]  DEFAULT ((0)) FOR [FZ_online_Geschwisterrabatt]
GO
ALTER TABLE [dbo].[Freizeiten] ADD  CONSTRAINT [DF_Freizeiten_FZ_online_Optionsfeld_1]  DEFAULT ((0)) FOR [FZ_online_Optionsfeld_1]
GO
ALTER TABLE [dbo].[Freizeiten] ADD  CONSTRAINT [DF_Freizeiten_FZ_online_Optionsfeld_1_Beschr]  DEFAULT ('') FOR [FZ_online_Optionsfeld_1_Beschr]
GO
ALTER TABLE [dbo].[Freizeiten] ADD  CONSTRAINT [DF_Freizeiten_FZ_online_Optionsfeld_2]  DEFAULT ((0)) FOR [FZ_online_Optionsfeld_2]
GO
ALTER TABLE [dbo].[Freizeiten] ADD  CONSTRAINT [DF_Freizeiten_FZ_online_Optionsfeld_2_Beschr]  DEFAULT ('') FOR [FZ_online_Optionsfeld_2_Beschr]
GO
ALTER TABLE [dbo].[Freizeiten] ADD  CONSTRAINT [DF_Freizeiten_FZ_online_Optionsfeld_3]  DEFAULT ((0)) FOR [FZ_online_Optionsfeld_3]
GO
ALTER TABLE [dbo].[Freizeiten] ADD  CONSTRAINT [DF_Freizeiten_FZ_online_Optionsfeld_3_Beschr]  DEFAULT ('') FOR [FZ_online_Optionsfeld_3_Beschr]
GO
ALTER TABLE [dbo].[Freizeiten] ADD  CONSTRAINT [DF_Freizeiten_FZ_online_Einzelanmeldung]  DEFAULT ((1)) FOR [FZ_online_Einzelanmeldung]
GO
ALTER TABLE [dbo].[Freizeiten] ADD  CONSTRAINT [DF_Freizeiten_FZ_online_Gruppenanmeldung]  DEFAULT ((0)) FOR [FZ_online_Gruppenanmeldung]
GO
ALTER TABLE [dbo].[Freizeiten] ADD  CONSTRAINT [DF_Freizeiten_FZ_online_Fahrgemeinschaften]  DEFAULT ((0)) FOR [FZ_online_Fahrgemeinschaften]
GO
ALTER TABLE [dbo].[Freizeiten] ADD  CONSTRAINT [DF_Freizeiten_FZ_online_Zusatztext_1]  DEFAULT ('') FOR [FZ_online_Zusatztext_1]
GO
ALTER TABLE [dbo].[Freizeiten] ADD  CONSTRAINT [DF_Freizeiten_FZ_online_Zusatztext_2]  DEFAULT ('') FOR [FZ_online_Zusatztext_2]
GO
ALTER TABLE [dbo].[Freizeiten] ADD  CONSTRAINT [DF_Freizeiten_FZ_online_Zusatztext_3]  DEFAULT ('') FOR [FZ_online_Zusatztext_3]
GO
ALTER TABLE [dbo].[Freizeiten] ADD  CONSTRAINT [DF_Freizeiten_FZ_online_Zusatztext_4]  DEFAULT ('') FOR [FZ_online_Zusatztext_4]
GO
ALTER TABLE [dbo].[Freizeiten] ADD  CONSTRAINT [DF_Freizeiten_FZ_online_Zusatztext_5]  DEFAULT ('') FOR [FZ_online_Zusatztext_5]
GO
ALTER TABLE [dbo].[Freizeiten] ADD  CONSTRAINT [DF_Freizeiten_FZ_online_Zusatztext_6]  DEFAULT ('') FOR [FZ_online_Zusatztext_6]
GO
ALTER TABLE [dbo].[Freizeiten] ADD  CONSTRAINT [DF_QF_Art]  DEFAULT ((0)) FOR [QF_Art]
GO
ALTER TABLE [dbo].[Freizeiten] ADD  CONSTRAINT [DF_Freizeiten_FZ_online_Pflichtfeldreduzierung]  DEFAULT ((0)) FOR [FZ_online_Pflichtfeldreduzierung]
GO
ALTER TABLE [dbo].[Freizeiten] ADD  CONSTRAINT [DF_FZ_Status]  DEFAULT ((1)) FOR [FZ_Status]
GO
ALTER TABLE [dbo].[Freizeiten] ADD  CONSTRAINT [DF_FZ_Logo]  DEFAULT ((100)) FOR [FZ_Logo]
GO
ALTER TABLE [dbo].[Freizeiten] ADD  CONSTRAINT [DF_FZ_weitere_Veranstalter]  DEFAULT ((0)) FOR [FZ_weitere_Veranstalter]
GO
ALTER TABLE [dbo].[Freizeiten] ADD  CONSTRAINT [DF_FZ_Profil]  DEFAULT ((20)) FOR [FZ_Profil]
GO
ALTER TABLE [dbo].[Freizeiten] ADD  CONSTRAINT [DF_FZ_separates_Konto]  DEFAULT ((0)) FOR [FZ_separates_Konto]
GO
