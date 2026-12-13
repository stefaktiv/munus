USE [Munus]
GO
/****** Objekt:  Table [dbo].[Personen]    Skriptdatum: 14.11.2026 23:19:06 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[Personen](
	[Pers_ID] [int] IDENTITY(1,1) NOT NULL,
	[Pers_Nachname] [nvarchar](100) NULL,
	[Pers_Geburtsname] [nvarchar](50) NULL,
	[Pers_Vorname] [nvarchar](50) NULL,
	[Pers_Vorname_Weitere] [nvarchar](50) NULL,
	[Pers_Geburtsdatum] [datetime] NULL,
	[Pers_Geburtsort] [nvarchar](50) NULL,
	[Pers_Geburtsland] [int] NULL,
	[Pers_Geschlecht] [int] NULL,
	[Pers_Religion] [int] NULL,
	[Pers_Nickname] [nvarchar](50) NULL,
	[Pers_Profil] [int] NULL,
	[Pers_Freizeitsperre] [bit] NOT NULL,
	[Pers_Zwilling] [bit] NOT NULL,
	[Pers_Geburtstag_Kalender] [bit] NOT NULL,
	[Pers_Krankheiten] [nvarchar](100) NULL,
	[Pers_Hinweistext] [nvarchar](500) NULL,
	[Pers_Anlagedatum] [datetime] NULL,
	[Pers_angelegt_durch] [int] NULL,
	[Pers_Letzte_Änderung] [datetime] NULL,
	[Pers_geändert_durch] [int] NULL,
	[Pers_Status] [int] NOT NULL,
	[Pers_Timestamp] [timestamp] NOT NULL,
	[Pers_Änderungshinweis] [nvarchar](200) NULL,
 CONSTRAINT [Personen_PK] PRIMARY KEY CLUSTERED 
(
	[Pers_ID] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
) ON [PRIMARY]
GO
/****** Objekt:  Index [IX_Geburtsdatum]    Skriptdatum: 14.11.2026 23:19:07 ******/
CREATE NONCLUSTERED INDEX [IX_Geburtsdatum] ON [dbo].[Personen]
(
	[Pers_Geburtsdatum] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
GO
SET ANSI_PADDING ON
GO
/****** Objekt:  Index [IX_Nachname]    Skriptdatum: 14.11.2026 23:19:07 ******/
CREATE NONCLUSTERED INDEX [IX_Nachname] ON [dbo].[Personen]
(
	[Pers_Nachname] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
GO
SET ANSI_PADDING ON
GO
/****** Objekt:  Index [IX_Vorname]    Skriptdatum: 14.11.2026 23:19:07 ******/
CREATE NONCLUSTERED INDEX [IX_Vorname] ON [dbo].[Personen]
(
	[Pers_Vorname] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
GO
ALTER TABLE [dbo].[Personen] ADD  CONSTRAINT [DF_Personen_Pers_Geburtstag_Kalender]  DEFAULT ((0)) FOR [Pers_Geburtstag_Kalender]
GO
ALTER TABLE [dbo].[Personen] ADD  CONSTRAINT [DF_Personen_Pers_Freizeitsperre]  DEFAULT ((0)) FOR [Pers_Freizeitsperre]
GO
ALTER TABLE [dbo].[Personen] ADD  CONSTRAINT [DF_Personen_Pers_Zwilling]  DEFAULT ((0)) FOR [Pers_Zwilling]
GO
ALTER TABLE [dbo].[Personen] ADD  CONSTRAINT [DF_Pers_Status]  DEFAULT ((1)) FOR [Pers_Status]
GO
