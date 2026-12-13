USE [Munus]
GO
/****** Objekt:  Table [dbo].[GmdJUR]    Skriptdatum: 14.11.2026 23:19:07 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[GmdJUR](
	[GmdJUR_ID] [int] IDENTITY(1,1) NOT NULL,
	[JUR_ID] [int] NULL,
	[Gmd_ID] [int] NULL,
	[GmdJUR_ist_Mitglied] [bit] NOT NULL,
	[GmdJUR_ist_Mitglied_seit] [datetime] NULL,
	[GmdJUR_Mitgliedschaft_beantragt] [bit] NOT NULL,
	[GmdJUR_Mitgliedschaft_beendet] [bit] NOT NULL,
	[GmdJUR_Mitgliedschaft_beendet_seit] [datetime] NULL,
	[GmdJUR_alleiniger_Vertreter] [bit] NOT NULL,
	[GmdJUR_weiterere_Vertreter] [nvarchar](255) NULL,
	[GmdJUR_Hinweistext] [nvarchar](255) NULL,
	[GmdJUR_Anlagedatum] [datetime] NULL,
	[GmdJUR_angelegt_durch] [int] NULL,
	[GmdJUR_Letzte_Änderung] [datetime] NULL,
	[GmdJUR_geändert_durch] [int] NULL,
	[GmdJUR_Timestamp] [timestamp] NOT NULL,
 CONSTRAINT [GmdJUR_PK] PRIMARY KEY CLUSTERED 
(
	[GmdJUR_ID] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
) ON [PRIMARY]
GO
/****** Objekt:  Index [IX_JUR_ID]    Skriptdatum: 14.11.2026 23:19:07 ******/
CREATE NONCLUSTERED INDEX [IX_JUR_ID] ON [dbo].[GmdJUR]
(
	[JUR_ID] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
GO
/****** Objekt:  Index [IX_Gmd_ID]    Skriptdatum: 14.11.2026 23:19:07 ******/
CREATE NONCLUSTERED INDEX [IX_Gmd_ID] ON [dbo].[GmdJUR]
(
	[Gmd_ID] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
GO
/****** Objekt:  Index [IX_ist_Mitglied]    Skriptdatum: 14.11.2026 23:19:07 ******/
CREATE NONCLUSTERED INDEX [IX_ist_Mitglied] ON [dbo].[GmdJUR]
(
	[GmdJUR_ist_Mitglied] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
GO
ALTER TABLE [dbo].[GmdJUR] ADD  CONSTRAINT [DF_GmdJUR_GmdJUR_ist_Mitglied]  DEFAULT ((0)) FOR [GmdJUR_ist_Mitglied]
GO
ALTER TABLE [dbo].[GmdJUR] ADD  CONSTRAINT [DF_GmdJUR_GmdJUR_Mitgliedschaft_beantragt]  DEFAULT ((0)) FOR [GmdJUR_Mitgliedschaft_beantragt]
GO
ALTER TABLE [dbo].[GmdJUR] ADD  CONSTRAINT [DF_GmdJUR_GmdJUR_Mitgliedschaft_beendet]  DEFAULT ((0)) FOR [GmdJUR_Mitgliedschaft_beendet]
GO
ALTER TABLE [dbo].[GmdJUR] ADD  CONSTRAINT [DF_GmdJUR_GmdJUR_alleiniger_Vertreter]  DEFAULT ((0)) FOR [GmdJUR_alleiniger_Vertreter]
GO
