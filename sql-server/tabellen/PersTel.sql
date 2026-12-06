USE [Munus]
GO
/****** Objekt:  Table [dbo].[PersTel]    Skriptdatum: 14.11.2026 23:19:07 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[PersTel](
	[PersTel_ID] [int] IDENTITY(1,1) NOT NULL,
	[Pers_ID] [int] NULL,
	[Gmd_ID] [int] NULL,
	[JUR_ID] [int] NULL,
	[VER_ID] [int] NULL,
	[FZ_ID] [int] NULL,
	[Org_ID] [int] NULL,
	[DE_ID] [int] NULL,
	[Tel_ID] [int] NULL,
	[PersTel_Quelle] [nvarchar](50) NULL,
	[PersTel_Hinweistext] [nvarchar](255) NULL,
	[PersTel_inaktuell] [bit] NOT NULL,
	[PersTel_inaktuell_seit] [datetime] NULL,
	[PersTel_Anlagedatum] [datetime] NULL,
	[PersTel_angelegt_durch] [int] NULL,
	[PersTel_Letzte_Änderung] [datetime] NULL,
	[PersTel_geändert_durch] [int] NULL,
	[PersTel_TS] [datetime2](7) NULL,
	[PersTel_Timestamp] [timestamp] NOT NULL,
	[PersTel_Änderungshinweis] [nvarchar](200) NULL,
 CONSTRAINT [PersTel_PK] PRIMARY KEY CLUSTERED 
(
	[PersTel_ID] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
) ON [PRIMARY]
GO
/****** Objekt:  Index [IX_JUR_ID]    Skriptdatum: 14.11.2026 23:19:07 ******/
CREATE NONCLUSTERED INDEX [IX_JUR_ID] ON [dbo].[PersTel]
(
	[JUR_ID] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
GO
/****** Objekt:  Index [IX_Gmd_ID]    Skriptdatum: 14.11.2026 23:19:07 ******/
CREATE NONCLUSTERED INDEX [IX_Gmd_ID] ON [dbo].[PersTel]
(
	[Gmd_ID] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
GO
/****** Objekt:  Index [IX_Pers_ID]    Skriptdatum: 14.11.2026 23:19:07 ******/
CREATE NONCLUSTERED INDEX [IX_Pers_ID] ON [dbo].[PersTel]
(
	[Pers_ID] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
GO
/****** Objekt:  Index [IX_Tel_ID]    Skriptdatum: 14.11.2026 23:19:07 ******/
CREATE NONCLUSTERED INDEX [IX_Tel_ID] ON [dbo].[PersTel]
(
	[Tel_ID] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
GO
ALTER TABLE [dbo].[PersTel] ADD  CONSTRAINT [DF_PersTel_PersTel_inaktuell]  DEFAULT ((0)) FOR [PersTel_inaktuell]
GO
ALTER TABLE [dbo].[PersTel] ADD  CONSTRAINT [DF_PersTel_PersTel_TS]  DEFAULT (sysdatetime()) FOR [PersTel_TS]
GO
ALTER TABLE [dbo].[PersTel]  WITH CHECK ADD  CONSTRAINT [FK_PersTel_JUR] FOREIGN KEY([JUR_ID])
REFERENCES [dbo].[Jugendringe] ([JUR_ID])
GO
ALTER TABLE [dbo].[PersTel] CHECK CONSTRAINT [FK_PersTel_JUR]
GO
ALTER TABLE [dbo].[PersTel]  WITH CHECK ADD  CONSTRAINT [FK_PersTel_Datenbankeinstellungen] FOREIGN KEY([DE_ID])
REFERENCES [dbo].[Datenbankeinstellungen] ([DE_ID])
GO
ALTER TABLE [dbo].[PersTel] CHECK CONSTRAINT [FK_PersTel_Datenbankeinstellungen]
GO
ALTER TABLE [dbo].[PersTel]  WITH CHECK ADD  CONSTRAINT [FK_PersTel_Freizeiten] FOREIGN KEY([FZ_ID])
REFERENCES [dbo].[Freizeiten] ([FZ_ID])
GO
ALTER TABLE [dbo].[PersTel] CHECK CONSTRAINT [FK_PersTel_Freizeiten]
GO
ALTER TABLE [dbo].[PersTel]  WITH CHECK ADD  CONSTRAINT [FK_PersTel_Gemeinden] FOREIGN KEY([Gmd_ID])
REFERENCES [dbo].[Gemeinden] ([Gmd_ID])
GO
ALTER TABLE [dbo].[PersTel] CHECK CONSTRAINT [FK_PersTel_Gemeinden]
GO
ALTER TABLE [dbo].[PersTel]  WITH CHECK ADD  CONSTRAINT [FK_PersTel_VER] FOREIGN KEY([VER_ID])
REFERENCES [dbo].[Verbände] ([VER_ID])
GO
ALTER TABLE [dbo].[PersTel] CHECK CONSTRAINT [FK_PersTel_VER]
GO
ALTER TABLE [dbo].[PersTel]  WITH CHECK ADD  CONSTRAINT [FK_PersTel_Organisationen] FOREIGN KEY([Org_ID])
REFERENCES [dbo].[Organisationen] ([Org_ID])
GO
ALTER TABLE [dbo].[PersTel] CHECK CONSTRAINT [FK_PersTel_Organisationen]
GO
ALTER TABLE [dbo].[PersTel]  WITH CHECK ADD  CONSTRAINT [FK_PersTel_Personen] FOREIGN KEY([Pers_ID])
REFERENCES [dbo].[Personen] ([Pers_ID])
GO
ALTER TABLE [dbo].[PersTel] CHECK CONSTRAINT [FK_PersTel_Personen]
GO
ALTER TABLE [dbo].[PersTel]  WITH CHECK ADD  CONSTRAINT [FK_PersTel_Rufnummern] FOREIGN KEY([Tel_ID])
REFERENCES [dbo].[Rufnummern] ([Tel_ID])
GO
ALTER TABLE [dbo].[PersTel] CHECK CONSTRAINT [FK_PersTel_Rufnummern]
GO
