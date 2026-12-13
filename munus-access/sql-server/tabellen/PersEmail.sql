USE [Munus]
GO
/****** Objekt:  Table [dbo].[PersEmail]    Skriptdatum: 14.11.2026 23:19:07 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[PersEmail](
	[PersEmail_ID] [int] IDENTITY(1,1) NOT NULL,
	[Pers_ID] [int] NULL,
	[Gmd_ID] [int] NULL,
	[JUR_ID] [int] NULL,
	[VER_ID] [int] NULL,
	[FZ_ID] [int] NULL,
	[Org_ID] [int] NULL,
	[DE_ID] [int] NULL,
	[Email_ID] [int] NULL,
	[PersEmail_Quelle] [nvarchar](50) NULL,
	[PersEmail_Hinweistext] [nvarchar](255) NULL,
	[PersEmail_inaktuell] [bit] NOT NULL,
	[PersEmail_inaktuell_seit] [datetime] NULL,
	[PersEmail_Anlagedatum] [datetime] NULL,
	[PersEmail_angelegt_durch] [int] NULL,
	[PersEmail_Letzte_Änderung] [datetime] NULL,
	[PersEmail_geändert_durch] [int] NULL,
	[PersEmail_TS] [datetime2](7) NULL,
	[PersEmail_Timestamp] [timestamp] NOT NULL,
	[PersEmail_Änderungshinweis] [nvarchar](200) NULL,
 CONSTRAINT [PersEmail_PK] PRIMARY KEY CLUSTERED 
(
	[PersEmail_ID] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
) ON [PRIMARY]
GO
/****** Objekt:  Index [IX_JUR_ID]    Skriptdatum: 14.11.2026 23:19:07 ******/
CREATE NONCLUSTERED INDEX [IX_JUR_ID] ON [dbo].[PersEmail]
(
	[JUR_ID] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
GO
/****** Objekt:  Index [IX_Email_ID]    Skriptdatum: 14.11.2026 23:19:07 ******/
CREATE NONCLUSTERED INDEX [IX_Email_ID] ON [dbo].[PersEmail]
(
	[Email_ID] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
GO
/****** Objekt:  Index [IX_Gmd_ID]    Skriptdatum: 14.11.2026 23:19:07 ******/
CREATE NONCLUSTERED INDEX [IX_Gmd_ID] ON [dbo].[PersEmail]
(
	[Gmd_ID] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
GO
/****** Objekt:  Index [IX_Pers_ID]    Skriptdatum: 14.11.2026 23:19:07 ******/
CREATE NONCLUSTERED INDEX [IX_Pers_ID] ON [dbo].[PersEmail]
(
	[Pers_ID] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
GO
ALTER TABLE [dbo].[PersEmail] ADD  CONSTRAINT [DF_PersEmail_PersEmail_inaktuell]  DEFAULT ((0)) FOR [PersEmail_inaktuell]
GO
ALTER TABLE [dbo].[PersEmail] ADD  CONSTRAINT [DF_PersEmail_PersEmail_TS]  DEFAULT (sysdatetime()) FOR [PersEmail_TS]
GO
ALTER TABLE [dbo].[PersEmail]  WITH CHECK ADD  CONSTRAINT [FK_PersEmail_JUR] FOREIGN KEY([JUR_ID])
REFERENCES [dbo].[Jugendringe] ([JUR_ID])
GO
ALTER TABLE [dbo].[PersEmail] CHECK CONSTRAINT [FK_PersEmail_JUR]
GO
ALTER TABLE [dbo].[PersEmail]  WITH CHECK ADD  CONSTRAINT [FK_PersEmail_Datenbankeinstellungen] FOREIGN KEY([DE_ID])
REFERENCES [dbo].[Datenbankeinstellungen] ([DE_ID])
GO
ALTER TABLE [dbo].[PersEmail] CHECK CONSTRAINT [FK_PersEmail_Datenbankeinstellungen]
GO
ALTER TABLE [dbo].[PersEmail]  WITH CHECK ADD  CONSTRAINT [FK_PersEmail_Emailadressen] FOREIGN KEY([Email_ID])
REFERENCES [dbo].[Emailadressen] ([Email_ID])
GO
ALTER TABLE [dbo].[PersEmail] CHECK CONSTRAINT [FK_PersEmail_Emailadressen]
GO
ALTER TABLE [dbo].[PersEmail]  WITH CHECK ADD  CONSTRAINT [FK_PersEmail_Freizeiten] FOREIGN KEY([FZ_ID])
REFERENCES [dbo].[Freizeiten] ([FZ_ID])
GO
ALTER TABLE [dbo].[PersEmail] CHECK CONSTRAINT [FK_PersEmail_Freizeiten]
GO
ALTER TABLE [dbo].[PersEmail]  WITH CHECK ADD  CONSTRAINT [FK_PersEmail_Gemeinden] FOREIGN KEY([Gmd_ID])
REFERENCES [dbo].[Gemeinden] ([Gmd_ID])
GO
ALTER TABLE [dbo].[PersEmail] CHECK CONSTRAINT [FK_PersEmail_Gemeinden]
GO
ALTER TABLE [dbo].[PersEmail]  WITH CHECK ADD  CONSTRAINT [FK_PersEmail_VER] FOREIGN KEY([VER_ID])
REFERENCES [dbo].[Verbände] ([VER_ID])
GO
ALTER TABLE [dbo].[PersEmail] CHECK CONSTRAINT [FK_PersEmail_VER]
GO
ALTER TABLE [dbo].[PersEmail]  WITH CHECK ADD  CONSTRAINT [FK_PersEmail_Organisationen] FOREIGN KEY([Org_ID])
REFERENCES [dbo].[Organisationen] ([Org_ID])
GO
ALTER TABLE [dbo].[PersEmail] CHECK CONSTRAINT [FK_PersEmail_Organisationen]
GO
ALTER TABLE [dbo].[PersEmail]  WITH CHECK ADD  CONSTRAINT [FK_PersEmail_Personen] FOREIGN KEY([Pers_ID])
REFERENCES [dbo].[Personen] ([Pers_ID])
GO
ALTER TABLE [dbo].[PersEmail] CHECK CONSTRAINT [FK_PersEmail_Personen]
GO
