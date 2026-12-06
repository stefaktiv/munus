USE [Munus]
GO
/****** Objekt:  Table [dbo].[PersFZRes]    Skriptdatum: 14.11.2026 23:19:07 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[PersFZRes](
	[PersFZRes_ID] [int] IDENTITY(1,1) NOT NULL,
	[Res_ID] [int] NULL,
	[PersFZ_ID] [int] NULL,
	[PersFZRes_Hinweistext] [nvarchar](255) NULL,
	[PersFZRes_inaktuell] [bit] NOT NULL,
	[PersFZRes_inaktuell_seit] [datetime] NULL,
	[PersFZRes_Anlagedatum] [datetime] NULL,
	[PersFZRes_angelegt_durch] [int] NULL,
	[PersFZRes_Letzte_Änderung] [datetime] NULL,
	[PersFZRes_geändert_durch] [int] NULL,
	[PersFZRes_Timestamp] [timestamp] NOT NULL,
 CONSTRAINT [PersFZRes_PK] PRIMARY KEY CLUSTERED 
(
	[PersFZRes_ID] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
) ON [PRIMARY]
GO
/****** Objekt:  Index [IX_PersFZ_ID]    Skriptdatum: 14.11.2026 23:19:07 ******/
CREATE NONCLUSTERED INDEX [IX_PersFZ_ID] ON [dbo].[PersFZRes]
(
	[PersFZ_ID] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
GO
/****** Objekt:  Index [IX_Res_ID]    Skriptdatum: 14.11.2026 23:19:07 ******/
CREATE NONCLUSTERED INDEX [IX_Res_ID] ON [dbo].[PersFZRes]
(
	[Res_ID] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
GO
ALTER TABLE [dbo].[PersFZRes] ADD  CONSTRAINT [DF_PersFZRes_PersFZRes_inaktuell]  DEFAULT ((0)) FOR [PersFZRes_inaktuell]
GO
ALTER TABLE [dbo].[PersFZRes]  WITH CHECK ADD  CONSTRAINT [FK_PersFZRes_PersFZ] FOREIGN KEY([PersFZ_ID])
REFERENCES [dbo].[PersFZ] ([PersFZ_ID])
GO
ALTER TABLE [dbo].[PersFZRes] CHECK CONSTRAINT [FK_PersFZRes_PersFZ]
GO
ALTER TABLE [dbo].[PersFZRes]  WITH CHECK ADD  CONSTRAINT [FK_PersFZRes_Ressourcen] FOREIGN KEY([Res_ID])
REFERENCES [dbo].[Ressourcen] ([Res_ID])
GO
ALTER TABLE [dbo].[PersFZRes] CHECK CONSTRAINT [FK_PersFZRes_Ressourcen]
GO
