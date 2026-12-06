USE [Munus]
GO
/****** Objekt:  Table [dbo].[Newsletter]    Skriptdatum: 14.11.2026 23:19:07 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[Newsletter](
	[NL_ID] [int] IDENTITY(1,1) NOT NULL,
	[VER_ID] [int] NOT NULL,
	[NL_Titel] [nvarchar](250) NOT NULL,
	[NL_Beschreibung] [nvarchar](255) NULL,
	[NL_aktuell] [bit] NOT NULL,
	[NL_Anlagedatum] [datetime] NULL,
	[NL_angelegt_durch] [int] NULL,
	[NL_Letzte_Änderung] [datetime] NULL,
	[NL_geändert_durch] [int] NULL,
	[NL_Timestamp] [timestamp] NOT NULL,
 CONSTRAINT [Newsletter_PK] PRIMARY KEY CLUSTERED 
(
	[NL_ID] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
) ON [PRIMARY]
GO
/****** Objekt:  Index [IX_VER_ID]    Skriptdatum: 14.11.2026 23:19:07 ******/
CREATE NONCLUSTERED INDEX [IX_VER_ID] ON [dbo].[Newsletter]
(
	[VER_ID] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
GO
SET ANSI_PADDING ON
GO
/****** Objekt:  Index [IX_NL_Titel]    Skriptdatum: 14.11.2026 23:19:07 ******/
CREATE NONCLUSTERED INDEX [IX_NL_Titel] ON [dbo].[Newsletter]
(
	[NL_Titel] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
GO
ALTER TABLE [dbo].[Newsletter] ADD  CONSTRAINT [DF_Newsletter_VER_ID]  DEFAULT ((1)) FOR [VER_ID]
GO
ALTER TABLE [dbo].[Newsletter] ADD  CONSTRAINT [DF_Newsletter_NL_Titel]  DEFAULT ('') FOR [NL_Titel]
GO
ALTER TABLE [dbo].[Newsletter] ADD  CONSTRAINT [DF_Newsletter_NL_Beschreibung]  DEFAULT ('') FOR [NL_Beschreibung]
GO
ALTER TABLE [dbo].[Newsletter] ADD  CONSTRAINT [DF_Newsletter_NL_aktuell]  DEFAULT ((1)) FOR [NL_aktuell]
GO
