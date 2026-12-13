USE [Munus]
GO
/****** Objekt:  Table [dbo].[Buchungen]    Skriptdatum: 14.11.2026 23:19:07 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[Buchungen](
	[BU_ID] [int] IDENTITY(1,1) NOT NULL,
	[BK_ID] [int] NULL,
	[BUA_ID] [int] NULL,
	[Ums_ID] [int] NULL,
	[BUS_ID] [int] NULL,
	[PersFZ_ID] [int] NULL,
	[Pers_ID] [int] NULL,
	[Gmd_ID] [int] NULL,
	[JUR_ID] [int] NULL,
	[VER_ID] [int] NULL,
	[FZ_ID] [int] NULL,
	[Org_ID] [int] NULL,
	[Res_ID] [int] NULL,
	[BU_Datum] [datetime] NULL,
	[BU_Betrag] [money] NULL,
	[BU_Text] [nvarchar](250) NULL,
	[BU_Belegnummer] [nvarchar](50) NULL,
	[BU_Beleg_fehlt] [bit] NOT NULL,
	[BU_Zusatztext] [nvarchar](255) NULL,
	[BU_gesperrt] [bit] NOT NULL,
	[BU_Anlagedatum] [datetime] NULL,
	[BU_angelegt_durch] [int] NULL,
	[BU_Letzte_Änderung] [datetime] NULL,
	[BU_geändert_durch] [int] NULL,
	[BU_Timestamp] [timestamp] NOT NULL,
 CONSTRAINT [Buchungen_PK] PRIMARY KEY CLUSTERED 
(
	[BU_ID] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
) ON [PRIMARY]
GO
/****** Objekt:  Index [IX_Buchungen_BUA_ID]    Skriptdatum: 14.11.2026 23:19:07 ******/
CREATE NONCLUSTERED INDEX [IX_Buchungen_BUA_ID] ON [dbo].[Buchungen]
(
	[BUA_ID] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
GO
/****** Objekt:  Index [IX_Buchungen_FZ_ID_BUA_ID]    Skriptdatum: 14.11.2026 23:19:07 ******/
CREATE NONCLUSTERED INDEX [IX_Buchungen_FZ_ID_BUA_ID] ON [dbo].[Buchungen]
(
	[FZ_ID] ASC,
	[BUA_ID] ASC
)
INCLUDE([BU_Betrag]) WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
GO
/****** Objekt:  Index [IX_Buchungen_Kombi_1]    Skriptdatum: 14.11.2026 23:19:07 ******/
CREATE NONCLUSTERED INDEX [IX_Buchungen_Kombi_1] ON [dbo].[Buchungen]
(
	[BUA_ID] ASC,
	[BU_Datum] ASC
)
INCLUDE([BK_ID],[Ums_ID],[BUS_ID],[FZ_ID],[BU_Betrag],[BU_Text]) WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
GO
/****** Objekt:  Index [IX_Buchungen_Pers_ID]    Skriptdatum: 14.11.2026 23:19:07 ******/
CREATE NONCLUSTERED INDEX [IX_Buchungen_Pers_ID] ON [dbo].[Buchungen]
(
	[Pers_ID] ASC
)
WHERE ([Pers_ID] IS NOT NULL)
WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
GO
/****** Objekt:  Index [IX_Buchungen_PersFZ_ID]    Skriptdatum: 14.11.2026 23:19:07 ******/
CREATE NONCLUSTERED INDEX [IX_Buchungen_PersFZ_ID] ON [dbo].[Buchungen]
(
	[PersFZ_ID] ASC
)
WHERE ([PersFZ_ID] IS NOT NULL)
WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
GO
/****** Objekt:  Index [IX_Buchungen_Ums_ID]    Skriptdatum: 14.11.2026 23:19:07 ******/
CREATE NONCLUSTERED INDEX [IX_Buchungen_Ums_ID] ON [dbo].[Buchungen]
(
	[Ums_ID] ASC
)
WHERE ([UMS_ID] IS NOT NULL)
WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
GO
ALTER TABLE [dbo].[Buchungen] ADD  CONSTRAINT [DF_Buchungen_BU_Beleg_fehlt]  DEFAULT ((0)) FOR [BU_Beleg_fehlt]
GO
ALTER TABLE [dbo].[Buchungen] ADD  CONSTRAINT [DF_Buchungen_BU_gesperrt]  DEFAULT ((0)) FOR [BU_gesperrt]
GO
ALTER TABLE [dbo].[Buchungen]  WITH CHECK ADD  CONSTRAINT [FK_Buchungen_JUR] FOREIGN KEY([JUR_ID])
REFERENCES [dbo].[Jugendringe] ([JUR_ID])
GO
ALTER TABLE [dbo].[Buchungen] CHECK CONSTRAINT [FK_Buchungen_JUR]
GO
ALTER TABLE [dbo].[Buchungen]  WITH CHECK ADD  CONSTRAINT [FK_Buchungen_Buchungen] FOREIGN KEY([BU_ID])
REFERENCES [dbo].[Buchungen] ([BU_ID])
GO
ALTER TABLE [dbo].[Buchungen] CHECK CONSTRAINT [FK_Buchungen_Buchungen]
GO
ALTER TABLE [dbo].[Buchungen]  WITH CHECK ADD  CONSTRAINT [FK_Buchungen_Buchungsart] FOREIGN KEY([BUA_ID])
REFERENCES [dbo].[Buchungsart] ([BUA_ID])
GO
ALTER TABLE [dbo].[Buchungen] CHECK CONSTRAINT [FK_Buchungen_Buchungsart]
GO
ALTER TABLE [dbo].[Buchungen]  WITH CHECK ADD  CONSTRAINT [FK_Buchungen_Buchungskonten] FOREIGN KEY([BK_ID])
REFERENCES [dbo].[Buchungskonten] ([BK_ID])
GO
ALTER TABLE [dbo].[Buchungen] CHECK CONSTRAINT [FK_Buchungen_Buchungskonten]
GO
ALTER TABLE [dbo].[Buchungen]  WITH CHECK ADD  CONSTRAINT [FK_Buchungen_Buchungsschlagworte] FOREIGN KEY([BUS_ID])
REFERENCES [dbo].[Buchungsschlagworte] ([BUS_ID])
GO
ALTER TABLE [dbo].[Buchungen] CHECK CONSTRAINT [FK_Buchungen_Buchungsschlagworte]
GO
ALTER TABLE [dbo].[Buchungen]  WITH CHECK ADD  CONSTRAINT [FK_Buchungen_Freizeiten] FOREIGN KEY([FZ_ID])
REFERENCES [dbo].[Freizeiten] ([FZ_ID])
GO
ALTER TABLE [dbo].[Buchungen] CHECK CONSTRAINT [FK_Buchungen_Freizeiten]
GO
ALTER TABLE [dbo].[Buchungen]  WITH CHECK ADD  CONSTRAINT [FK_Buchungen_Gemeinden] FOREIGN KEY([Gmd_ID])
REFERENCES [dbo].[Gemeinden] ([Gmd_ID])
GO
ALTER TABLE [dbo].[Buchungen] CHECK CONSTRAINT [FK_Buchungen_Gemeinden]
GO
ALTER TABLE [dbo].[Buchungen]  WITH CHECK ADD  CONSTRAINT [FK_Buchungen_VER] FOREIGN KEY([VER_ID])
REFERENCES [dbo].[Verbände] ([VER_ID])
GO
ALTER TABLE [dbo].[Buchungen] CHECK CONSTRAINT [FK_Buchungen_VER]
GO
ALTER TABLE [dbo].[Buchungen]  WITH CHECK ADD  CONSTRAINT [FK_Buchungen_Organisationen] FOREIGN KEY([Org_ID])
REFERENCES [dbo].[Organisationen] ([Org_ID])
GO
ALTER TABLE [dbo].[Buchungen] CHECK CONSTRAINT [FK_Buchungen_Organisationen]
GO
ALTER TABLE [dbo].[Buchungen]  WITH CHECK ADD  CONSTRAINT [FK_Buchungen_PersFZ] FOREIGN KEY([PersFZ_ID])
REFERENCES [dbo].[PersFZ] ([PersFZ_ID])
GO
ALTER TABLE [dbo].[Buchungen] CHECK CONSTRAINT [FK_Buchungen_PersFZ]
GO
ALTER TABLE [dbo].[Buchungen]  WITH CHECK ADD  CONSTRAINT [FK_Buchungen_Personen] FOREIGN KEY([Pers_ID])
REFERENCES [dbo].[Personen] ([Pers_ID])
GO
ALTER TABLE [dbo].[Buchungen] CHECK CONSTRAINT [FK_Buchungen_Personen]
GO
ALTER TABLE [dbo].[Buchungen]  WITH CHECK ADD  CONSTRAINT [FK_Buchungen_Ressourcen] FOREIGN KEY([Res_ID])
REFERENCES [dbo].[Ressourcen] ([Res_ID])
GO
ALTER TABLE [dbo].[Buchungen] CHECK CONSTRAINT [FK_Buchungen_Ressourcen]
GO
ALTER TABLE [dbo].[Buchungen]  WITH CHECK ADD  CONSTRAINT [FK_Buchungen_Umsätze] FOREIGN KEY([Ums_ID])
REFERENCES [dbo].[Umsätze] ([Ums_ID])
GO
ALTER TABLE [dbo].[Buchungen] CHECK CONSTRAINT [FK_Buchungen_Umsätze]
GO
