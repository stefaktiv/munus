USE [Munus]
GO
/****** Objekt:  Table [dbo].[PersAdr]    Skriptdatum: 14.11.2026 23:19:07 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[PersAdr](
	[PersAdr_ID] [int] IDENTITY(1,1) NOT NULL,
	[Pers_ID] [int] NULL,
	[Gmd_ID] [int] NULL,
	[JUR_ID] [int] NULL,
	[VER_ID] [int] NULL,
	[FZ_ID] [int] NULL,
	[Org_ID] [int] NULL,
	[DE_ID] [int] NULL,
	[Adr_ID] [int] NULL,
	[PersAdr_Quelle] [nvarchar](50) NULL,
	[PersAdr_Hinweistext] [nvarchar](255) NULL,
	[PersAdr_inaktuell] [bit] NOT NULL,
	[PersAdr_inaktuell_seit] [datetime] NULL,
	[PersAdr_Anlagedatum] [datetime] NULL,
	[PersAdr_angelegt_durch] [int] NULL,
	[PersAdr_Letzte_Änderung] [datetime] NULL,
	[PersAdr_geändert_durch] [int] NULL,
	[PersAdr_TS] [datetime2](7) NULL,
	[PersAdr_Timestamp] [timestamp] NOT NULL,
	[PersAdr_Änderungshinweis] [nvarchar](200) NULL,
 CONSTRAINT [PersAdr_PK] PRIMARY KEY CLUSTERED 
(
	[PersAdr_ID] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
) ON [PRIMARY]
GO
/****** Objekt:  Index [IX_Adr_ID]    Skriptdatum: 14.11.2026 23:19:07 ******/
CREATE NONCLUSTERED INDEX [IX_Adr_ID] ON [dbo].[PersAdr]
(
	[Adr_ID] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
GO
/****** Objekt:  Index [IX_JUR_ID]    Skriptdatum: 14.11.2026 23:19:07 ******/
CREATE NONCLUSTERED INDEX [IX_JUR_ID] ON [dbo].[PersAdr]
(
	[JUR_ID] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
GO
/****** Objekt:  Index [IX_Gmd_ID]    Skriptdatum: 14.11.2026 23:19:07 ******/
CREATE NONCLUSTERED INDEX [IX_Gmd_ID] ON [dbo].[PersAdr]
(
	[Gmd_ID] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
GO
/****** Objekt:  Index [IX_Pers_ID]    Skriptdatum: 14.11.2026 23:19:07 ******/
CREATE NONCLUSTERED INDEX [IX_Pers_ID] ON [dbo].[PersAdr]
(
	[Pers_ID] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
GO
ALTER TABLE [dbo].[PersAdr] ADD  CONSTRAINT [DF_PersAdr_PersAdr_inaktuell]  DEFAULT ((0)) FOR [PersAdr_inaktuell]
GO
ALTER TABLE [dbo].[PersAdr] ADD  CONSTRAINT [DF_PersAdr_PersAdr_TS]  DEFAULT (sysdatetime()) FOR [PersAdr_TS]
GO
ALTER TABLE [dbo].[PersAdr]  WITH CHECK ADD  CONSTRAINT [FK_PersAdr_Adressen] FOREIGN KEY([Adr_ID])
REFERENCES [dbo].[Adressen] ([Adr_ID])
GO
ALTER TABLE [dbo].[PersAdr] CHECK CONSTRAINT [FK_PersAdr_Adressen]
GO
ALTER TABLE [dbo].[PersAdr]  WITH CHECK ADD  CONSTRAINT [FK_PersAdr_JUR] FOREIGN KEY([JUR_ID])
REFERENCES [dbo].[Jugendringe] ([JUR_ID])
GO
ALTER TABLE [dbo].[PersAdr] CHECK CONSTRAINT [FK_PersAdr_JUR]
GO
ALTER TABLE [dbo].[PersAdr]  WITH CHECK ADD  CONSTRAINT [FK_PersAdr_Datenbankeinstellungen] FOREIGN KEY([DE_ID])
REFERENCES [dbo].[Datenbankeinstellungen] ([DE_ID])
GO
ALTER TABLE [dbo].[PersAdr] CHECK CONSTRAINT [FK_PersAdr_Datenbankeinstellungen]
GO
ALTER TABLE [dbo].[PersAdr]  WITH CHECK ADD  CONSTRAINT [FK_PersAdr_Freizeiten] FOREIGN KEY([FZ_ID])
REFERENCES [dbo].[Freizeiten] ([FZ_ID])
GO
ALTER TABLE [dbo].[PersAdr] CHECK CONSTRAINT [FK_PersAdr_Freizeiten]
GO
ALTER TABLE [dbo].[PersAdr]  WITH CHECK ADD  CONSTRAINT [FK_PersAdr_Gemeinden] FOREIGN KEY([Gmd_ID])
REFERENCES [dbo].[Gemeinden] ([Gmd_ID])
GO
ALTER TABLE [dbo].[PersAdr] CHECK CONSTRAINT [FK_PersAdr_Gemeinden]
GO
ALTER TABLE [dbo].[PersAdr]  WITH CHECK ADD  CONSTRAINT [FK_PersAdr_VER] FOREIGN KEY([VER_ID])
REFERENCES [dbo].[Verbände] ([VER_ID])
GO
ALTER TABLE [dbo].[PersAdr] CHECK CONSTRAINT [FK_PersAdr_VER]
GO
ALTER TABLE [dbo].[PersAdr]  WITH CHECK ADD  CONSTRAINT [FK_PersAdr_Organisationen] FOREIGN KEY([Org_ID])
REFERENCES [dbo].[Organisationen] ([Org_ID])
GO
ALTER TABLE [dbo].[PersAdr] CHECK CONSTRAINT [FK_PersAdr_Organisationen]
GO
ALTER TABLE [dbo].[PersAdr]  WITH CHECK ADD  CONSTRAINT [FK_PersAdr_Personen] FOREIGN KEY([Pers_ID])
REFERENCES [dbo].[Personen] ([Pers_ID])
GO
ALTER TABLE [dbo].[PersAdr] CHECK CONSTRAINT [FK_PersAdr_Personen]
GO
