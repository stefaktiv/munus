USE [Munus]
GO
/****** Objekt:  Table [dbo].[OrgVerknüpfung]    Skriptdatum: 14.11.2026 23:19:07 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[OrgVerknüpfung](
	[OrgVer_ID] [int] IDENTITY(1,1) NOT NULL,
	[Org_ID] [int] NULL,
	[Pers_ID] [int] NULL,
	[OrgVer_Art] [int] NOT NULL,
	[OrgVer_aktuell] [bit] NOT NULL,
	[OrgVer_Zusatz] [nvarchar](255) NULL,
	[OrgVer_Anlagedatum] [datetime] NULL,
	[OrgVer_angelegt_durch] [int] NULL,
	[OrgVer_Letzte_Änderung] [datetime] NULL,
	[OrgVer_geändert_durch] [int] NULL,
	[OrgVer_Timestamp] [timestamp] NOT NULL,
 CONSTRAINT [OrgVerknüpfung_PK] PRIMARY KEY CLUSTERED 
(
	[OrgVer_ID] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
) ON [PRIMARY]
GO
/****** Objekt:  Index [IX_Org_ID]    Skriptdatum: 14.11.2026 23:19:07 ******/
CREATE NONCLUSTERED INDEX [IX_Org_ID] ON [dbo].[OrgVerknüpfung]
(
	[Org_ID] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
GO
/****** Objekt:  Index [IX_Pers_ID]    Skriptdatum: 14.11.2026 23:19:07 ******/
CREATE NONCLUSTERED INDEX [IX_Pers_ID] ON [dbo].[OrgVerknüpfung]
(
	[Pers_ID] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
GO
ALTER TABLE [dbo].[OrgVerknüpfung] ADD  CONSTRAINT [DF_OrgVer_Art]  DEFAULT ((1)) FOR [OrgVer_Art]
GO
ALTER TABLE [dbo].[OrgVerknüpfung] ADD  CONSTRAINT [DF_OrgVer_aktuell]  DEFAULT ((1)) FOR [OrgVer_aktuell]
GO
ALTER TABLE [dbo].[OrgVerknüpfung]  WITH CHECK ADD  CONSTRAINT [FK_OrgVerknüpfung_Organisationen] FOREIGN KEY([Org_ID])
REFERENCES [dbo].[Organisationen] ([Org_ID])
GO
ALTER TABLE [dbo].[OrgVerknüpfung] CHECK CONSTRAINT [FK_OrgVerknüpfung_Organisationen]
GO
ALTER TABLE [dbo].[OrgVerknüpfung]  WITH CHECK ADD  CONSTRAINT [FK_OrgVerknüpfung_Personen] FOREIGN KEY([Pers_ID])
REFERENCES [dbo].[Personen] ([Pers_ID])
GO
ALTER TABLE [dbo].[OrgVerknüpfung] CHECK CONSTRAINT [FK_OrgVerknüpfung_Personen]
GO
