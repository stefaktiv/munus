USE [Munus]
GO
/****** Objekt:  Table [dbo].[Rufnummern]    Skriptdatum: 14.11.2026 23:19:07 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[Rufnummern](
	[Tel_ID] [int] IDENTITY(1,1) NOT NULL,
	[Tel_Landesvorwahl] [nvarchar](10) NULL,
	[Tel_Vorwahl] [nvarchar](10) NULL,
	[Tel_Rufnummer] [nvarchar](10) NULL,
	[Tel_Durchwahl] [nvarchar](10) NULL,
	[Tel_Dienstlich] [bit] NOT NULL,
	[Tel_Privat] [bit] NOT NULL,
	[Tel_Handy] [bit] NOT NULL,
	[Tel_Fax] [bit] NOT NULL,
	[Tel_Aktuell] [bit] NOT NULL,
	[Tel_Hinweistext] [nvarchar](255) NULL,
	[Tel_Anlagedatum] [datetime] NULL,
	[Tel_angelegt_durch] [int] NULL,
	[Tel_Letzte_Änderung] [datetime] NULL,
	[Tel_geändert_durch] [int] NULL,
	[Tel_Timestamp] [timestamp] NOT NULL,
	[Tel_Änderungshinweis] [nvarchar](200) NULL,
 CONSTRAINT [Rufnummern_PK] PRIMARY KEY CLUSTERED 
(
	[Tel_ID] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
) ON [PRIMARY]
GO
/****** Objekt:  Index [IX_Aktuell]    Skriptdatum: 14.11.2026 23:19:07 ******/
CREATE NONCLUSTERED INDEX [IX_Aktuell] ON [dbo].[Rufnummern]
(
	[Tel_Aktuell] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
GO
SET ANSI_PADDING ON
GO
/****** Objekt:  Index [IX_Rufnummer]    Skriptdatum: 14.11.2026 23:19:07 ******/
CREATE NONCLUSTERED INDEX [IX_Rufnummer] ON [dbo].[Rufnummern]
(
	[Tel_Rufnummer] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
GO
SET ANSI_PADDING ON
GO
/****** Objekt:  Index [IX_Vorwahl]    Skriptdatum: 14.11.2026 23:19:07 ******/
CREATE NONCLUSTERED INDEX [IX_Vorwahl] ON [dbo].[Rufnummern]
(
	[Tel_Vorwahl] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
GO
ALTER TABLE [dbo].[Rufnummern] ADD  CONSTRAINT [DF_Rufnummern_Tel_Dienstlich]  DEFAULT ((0)) FOR [Tel_Dienstlich]
GO
ALTER TABLE [dbo].[Rufnummern] ADD  CONSTRAINT [DF_Rufnummern_Tel_Privat]  DEFAULT ((1)) FOR [Tel_Privat]
GO
ALTER TABLE [dbo].[Rufnummern] ADD  CONSTRAINT [DF_Rufnummern_Tel_Handy]  DEFAULT ((0)) FOR [Tel_Handy]
GO
ALTER TABLE [dbo].[Rufnummern] ADD  CONSTRAINT [DF_Rufnummern_Tel_Fax]  DEFAULT ((0)) FOR [Tel_Fax]
GO
ALTER TABLE [dbo].[Rufnummern] ADD  CONSTRAINT [DF_Rufnummern_Tel_Aktuell]  DEFAULT ((1)) FOR [Tel_Aktuell]
GO
