USE [Munus]
GO
/****** Objekt:  Table [dbo].[Konten]    Skriptdatum: 14.11.2026 23:19:07 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[Konten](
	[Kto_ID] [int] IDENTITY(1,1) NOT NULL,
	[FZ_ID] [int] NOT NULL,
	[Kto_Nr] [nvarchar](50) NULL,
	[Kto_IBAN] [nvarchar](50) NULL,
	[Kto_BIC] [nvarchar](20) NULL,
	[Kto_Bank] [nvarchar](100) NULL,
	[Kto_Bank_Ort] [nvarchar](100) NULL,
	[Kto_Bank_Region] [nvarchar](50) NULL,
	[Kto_BLZ] [nvarchar](10) NULL,
	[Kto_Barkonto] [bit] NOT NULL,
	[Kto_Onlinebanking] [bit] NOT NULL,
	[Kto_aktuell] [bit] NOT NULL,
	[Kto_Zusatz] [nvarchar](255) NULL,
	[Kto_Anlagedatum] [datetime] NULL,
	[Kto_angelegt_durch] [int] NULL,
	[Kto_Letzte_Änderung] [datetime] NULL,
	[Kto_geändert_durch] [int] NULL,
	[Kto_Inhaber] [nvarchar](100) NULL,
	[Kto_Timestamp] [timestamp] NOT NULL,
	[Kto_Änderungshinweis] [nvarchar](200) NULL,
 CONSTRAINT [Konten_PK] PRIMARY KEY CLUSTERED 
(
	[Kto_ID] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
) ON [PRIMARY]
GO
SET ANSI_PADDING ON
GO
/****** Objekt:  Index [IX_Bank]    Skriptdatum: 14.11.2026 23:19:07 ******/
CREATE NONCLUSTERED INDEX [IX_Bank] ON [dbo].[Konten]
(
	[Kto_Bank] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
GO
SET ANSI_PADDING ON
GO
/****** Objekt:  Index [IX_Bank_Ort]    Skriptdatum: 14.11.2026 23:19:07 ******/
CREATE NONCLUSTERED INDEX [IX_Bank_Ort] ON [dbo].[Konten]
(
	[Kto_Bank_Ort] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
GO
SET ANSI_PADDING ON
GO
/****** Objekt:  Index [IX_Bank_Region]    Skriptdatum: 14.11.2026 23:19:07 ******/
CREATE NONCLUSTERED INDEX [IX_Bank_Region] ON [dbo].[Konten]
(
	[Kto_Bank_Region] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
GO
/****** Objekt:  Index [IX_Barkonto]    Skriptdatum: 14.11.2026 23:19:07 ******/
CREATE NONCLUSTERED INDEX [IX_Barkonto] ON [dbo].[Konten]
(
	[Kto_Barkonto] ASC
)
INCLUDE([Kto_Nr],[Kto_aktuell]) WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
GO
SET ANSI_PADDING ON
GO
/****** Objekt:  Index [IX_BLZ]    Skriptdatum: 14.11.2026 23:19:07 ******/
CREATE NONCLUSTERED INDEX [IX_BLZ] ON [dbo].[Konten]
(
	[Kto_BLZ] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
GO
SET ANSI_PADDING ON
GO
/****** Objekt:  Index [IX_Nr]    Skriptdatum: 14.11.2026 23:19:07 ******/
CREATE NONCLUSTERED INDEX [IX_Nr] ON [dbo].[Konten]
(
	[Kto_Nr] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
GO
ALTER TABLE [dbo].[Konten] ADD  CONSTRAINT [DF_Konten_FZ_ID]  DEFAULT ((0)) FOR [FZ_ID]
GO
ALTER TABLE [dbo].[Konten] ADD  CONSTRAINT [DF_Konten_Kto_Barkonto]  DEFAULT ((0)) FOR [Kto_Barkonto]
GO
ALTER TABLE [dbo].[Konten] ADD  CONSTRAINT [DF_Konten_Kto_Onlinebanking]  DEFAULT ((0)) FOR [Kto_Onlinebanking]
GO
ALTER TABLE [dbo].[Konten] ADD  CONSTRAINT [DF_Konten_Kto_aktuell]  DEFAULT ((1)) FOR [Kto_aktuell]
GO
