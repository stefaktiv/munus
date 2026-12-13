USE [Munus]
GO
/****** Objekt:  Table [dbo].[Ressourcen]    Skriptdatum: 14.11.2026 23:19:07 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[Ressourcen](
	[Res_ID] [int] IDENTITY(1,1) NOT NULL,
	[FZO_ID] [int] NULL,
	[FZ_ID] [int] NULL,
	[Pers_ID] [int] NULL,
	[Gmd_ID] [int] NULL,
	[XML_ID] [int] NULL,
	[Res_Sortierung] [int] NOT NULL,
	[Res_Zielgruppe] [int] NOT NULL,
	[Res_Zugangscode] [nvarchar](50) NULL,
	[Res_max_gesamt] [int] NULL,
	[Res_max_männlich] [int] NULL,
	[Res_max_weiblich] [int] NULL,
	[Res_Geschlecht_egal] [bit] NOT NULL,
	[Res_nur_männlich] [bit] NOT NULL,
	[Res_nur_weiblich] [bit] NOT NULL,
	[Res_Kategorie] [int] NOT NULL,
	[Res_Titel] [nvarchar](250) NULL,
	[Res_Beschreibung] [nvarchar](255) NULL,
	[Res_Buchung] [bit] NOT NULL,
	[Res_Buchung_Betrag] [money] NOT NULL,
	[Res_Onlinekomponente_sperren] [bit] NOT NULL,
	[Res_aktuell] [bit] NOT NULL,
	[Res_Anlagedatum] [datetime] NULL,
	[Res_angelegt_durch] [int] NULL,
	[Res_Letzte_Änderung] [datetime] NULL,
	[Res_geändert_durch] [int] NULL,
	[Res_Timestamp] [timestamp] NOT NULL,
 CONSTRAINT [Ressourcen_PK] PRIMARY KEY CLUSTERED 
(
	[Res_ID] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
) ON [PRIMARY]
GO
/****** Objekt:  Index [IX_FZ_ID]    Skriptdatum: 14.11.2026 23:19:07 ******/
CREATE NONCLUSTERED INDEX [IX_FZ_ID] ON [dbo].[Ressourcen]
(
	[FZ_ID] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
GO
/****** Objekt:  Index [IX_FZO_ID]    Skriptdatum: 14.11.2026 23:19:07 ******/
CREATE NONCLUSTERED INDEX [IX_FZO_ID] ON [dbo].[Ressourcen]
(
	[FZO_ID] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
GO
/****** Objekt:  Index [IX_Res_Kategorie]    Skriptdatum: 14.11.2026 23:19:07 ******/
CREATE NONCLUSTERED INDEX [IX_Res_Kategorie] ON [dbo].[Ressourcen]
(
	[Res_Kategorie] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
GO
ALTER TABLE [dbo].[Ressourcen] ADD  CONSTRAINT [DF_Ressourcen_Res_Sortierung]  DEFAULT ((0)) FOR [Res_Sortierung]
GO
ALTER TABLE [dbo].[Ressourcen] ADD  CONSTRAINT [DF_Ressourcen_Res_Zielgruppe]  DEFAULT ((0)) FOR [Res_Zielgruppe]
GO
ALTER TABLE [dbo].[Ressourcen] ADD  CONSTRAINT [DF_Ressourcen_Res_Geschlecht_egal]  DEFAULT ((0)) FOR [Res_Geschlecht_egal]
GO
ALTER TABLE [dbo].[Ressourcen] ADD  CONSTRAINT [DF_Ressourcen_Res_nur_männlich]  DEFAULT ((0)) FOR [Res_nur_männlich]
GO
ALTER TABLE [dbo].[Ressourcen] ADD  CONSTRAINT [DF_Ressourcen_Res_nur_weiblich]  DEFAULT ((0)) FOR [Res_nur_weiblich]
GO
ALTER TABLE [dbo].[Ressourcen] ADD  CONSTRAINT [DF_Res_Kategorie]  DEFAULT ((200)) FOR [Res_Kategorie]
GO
ALTER TABLE [dbo].[Ressourcen] ADD  CONSTRAINT [DF_Ressourcen_Res_Buchung]  DEFAULT ((0)) FOR [Res_Buchung]
GO
ALTER TABLE [dbo].[Ressourcen] ADD  CONSTRAINT [DF_Ressourcen_Res_Buchung_Betrag]  DEFAULT ((0)) FOR [Res_Buchung_Betrag]
GO
ALTER TABLE [dbo].[Ressourcen] ADD  CONSTRAINT [DF_Ressourcen_Res_Onlinekomponente_sperren]  DEFAULT ((0)) FOR [Res_Onlinekomponente_sperren]
GO
ALTER TABLE [dbo].[Ressourcen] ADD  CONSTRAINT [DF_Ressourcen_Res_aktuell]  DEFAULT ((-1)) FOR [Res_aktuell]
GO
ALTER TABLE [dbo].[Ressourcen]  WITH CHECK ADD  CONSTRAINT [FK_Ressourcen_Freizeiten] FOREIGN KEY([FZ_ID])
REFERENCES [dbo].[Freizeiten] ([FZ_ID])
GO
ALTER TABLE [dbo].[Ressourcen] CHECK CONSTRAINT [FK_Ressourcen_Freizeiten]
GO
ALTER TABLE [dbo].[Ressourcen]  WITH CHECK ADD  CONSTRAINT [FK_Ressourcen_Freizeitoptionen] FOREIGN KEY([FZO_ID])
REFERENCES [dbo].[Freizeitoptionen] ([FZO_ID])
GO
ALTER TABLE [dbo].[Ressourcen] CHECK CONSTRAINT [FK_Ressourcen_Freizeitoptionen]
GO
ALTER TABLE [dbo].[Ressourcen]  WITH CHECK ADD  CONSTRAINT [FK_Ressourcen_Gemeinden] FOREIGN KEY([Gmd_ID])
REFERENCES [dbo].[Gemeinden] ([Gmd_ID])
GO
ALTER TABLE [dbo].[Ressourcen] CHECK CONSTRAINT [FK_Ressourcen_Gemeinden]
GO
ALTER TABLE [dbo].[Ressourcen]  WITH CHECK ADD  CONSTRAINT [FK_Ressourcen_Personen] FOREIGN KEY([Pers_ID])
REFERENCES [dbo].[Personen] ([Pers_ID])
GO
ALTER TABLE [dbo].[Ressourcen] CHECK CONSTRAINT [FK_Ressourcen_Personen]
GO
