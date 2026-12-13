USE [Munus]
GO
/****** Objekt:  Table [dbo].[PersKto]    Skriptdatum: 14.11.2026 23:19:07 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[PersKto](
	[PersKto_ID] [int] IDENTITY(1,1) NOT NULL,
	[Pers_ID] [int] NULL,
	[Gmd_ID] [int] NULL,
	[JUR_ID] [int] NULL,
	[VER_ID] [int] NULL,
	[FZ_ID] [int] NULL,
	[Org_ID] [int] NULL,
	[DE_ID] [int] NULL,
	[Kto_ID] [int] NULL,
	[PersKto_inaktuell] [bit] NOT NULL,
	[PersKto_inaktuell_seit] [datetime] NULL,
	[PersKto_Hinweistext] [nvarchar](255) NULL,
	[PersKto_Anlagedatum] [datetime] NULL,
	[PersKto_angelegt_durch] [int] NULL,
	[PersKto_Letzte_Änderung] [datetime] NULL,
	[PersKto_geändert_durch] [int] NULL,
	[PersKto_TS] [datetime2](7) NULL,
	[PersKto_Timestamp] [timestamp] NOT NULL,
	[PersKto_Änderungshinweis] [nvarchar](200) NULL,
 CONSTRAINT [PersKto_PK] PRIMARY KEY CLUSTERED 
(
	[PersKto_ID] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
) ON [PRIMARY]
GO
/****** Objekt:  Index [IX_Gmd_ID]    Skriptdatum: 14.11.2026 23:19:07 ******/
CREATE NONCLUSTERED INDEX [IX_Gmd_ID] ON [dbo].[PersKto]
(
	[Gmd_ID] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
GO
/****** Objekt:  Index [IX_Kto_ID]    Skriptdatum: 14.11.2026 23:19:07 ******/
CREATE NONCLUSTERED INDEX [IX_Kto_ID] ON [dbo].[PersKto]
(
	[Kto_ID] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
GO
/****** Objekt:  Index [IX_Pers_ID]    Skriptdatum: 14.11.2026 23:19:07 ******/
CREATE NONCLUSTERED INDEX [IX_Pers_ID] ON [dbo].[PersKto]
(
	[Pers_ID] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
GO
/****** Objekt:  Index [IX_PersKto_inaktuell]    Skriptdatum: 14.11.2026 23:19:07 ******/
CREATE NONCLUSTERED INDEX [IX_PersKto_inaktuell] ON [dbo].[PersKto]
(
	[PersKto_inaktuell] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
GO
ALTER TABLE [dbo].[PersKto] ADD  CONSTRAINT [DF_PersKto_PersKto_inaktuell]  DEFAULT ((0)) FOR [PersKto_inaktuell]
GO
ALTER TABLE [dbo].[PersKto] ADD  CONSTRAINT [DF_PersKto_PersKto_TS]  DEFAULT (sysdatetime()) FOR [PersKto_TS]
GO
ALTER TABLE [dbo].[PersKto]  WITH CHECK ADD  CONSTRAINT [FK_PersKto_JUR] FOREIGN KEY([JUR_ID])
REFERENCES [dbo].[Jugendringe] ([JUR_ID])
GO
ALTER TABLE [dbo].[PersKto] CHECK CONSTRAINT [FK_PersKto_JUR]
GO
ALTER TABLE [dbo].[PersKto]  WITH CHECK ADD  CONSTRAINT [FK_PersKto_Datenbankeinstellungen] FOREIGN KEY([DE_ID])
REFERENCES [dbo].[Datenbankeinstellungen] ([DE_ID])
GO
ALTER TABLE [dbo].[PersKto] CHECK CONSTRAINT [FK_PersKto_Datenbankeinstellungen]
GO
ALTER TABLE [dbo].[PersKto]  WITH CHECK ADD  CONSTRAINT [FK_PersKto_Freizeiten] FOREIGN KEY([FZ_ID])
REFERENCES [dbo].[Freizeiten] ([FZ_ID])
GO
ALTER TABLE [dbo].[PersKto] CHECK CONSTRAINT [FK_PersKto_Freizeiten]
GO
ALTER TABLE [dbo].[PersKto]  WITH CHECK ADD  CONSTRAINT [FK_PersKto_Gemeinden] FOREIGN KEY([Gmd_ID])
REFERENCES [dbo].[Gemeinden] ([Gmd_ID])
GO
ALTER TABLE [dbo].[PersKto] CHECK CONSTRAINT [FK_PersKto_Gemeinden]
GO
ALTER TABLE [dbo].[PersKto]  WITH CHECK ADD  CONSTRAINT [FK_PersKto_VER] FOREIGN KEY([VER_ID])
REFERENCES [dbo].[Verbände] ([VER_ID])
GO
ALTER TABLE [dbo].[PersKto] CHECK CONSTRAINT [FK_PersKto_VER]
GO
ALTER TABLE [dbo].[PersKto]  WITH CHECK ADD  CONSTRAINT [FK_PersKto_Konten] FOREIGN KEY([Kto_ID])
REFERENCES [dbo].[Konten] ([Kto_ID])
GO
ALTER TABLE [dbo].[PersKto] CHECK CONSTRAINT [FK_PersKto_Konten]
GO
ALTER TABLE [dbo].[PersKto]  WITH CHECK ADD  CONSTRAINT [FK_PersKto_Organisationen] FOREIGN KEY([Org_ID])
REFERENCES [dbo].[Organisationen] ([Org_ID])
GO
ALTER TABLE [dbo].[PersKto] CHECK CONSTRAINT [FK_PersKto_Organisationen]
GO
ALTER TABLE [dbo].[PersKto]  WITH CHECK ADD  CONSTRAINT [FK_PersKto_Personen] FOREIGN KEY([Pers_ID])
REFERENCES [dbo].[Personen] ([Pers_ID])
GO
ALTER TABLE [dbo].[PersKto] CHECK CONSTRAINT [FK_PersKto_Personen]
GO
