USE [Munus]
GO
/****** Objekt:  Table [dbo].[PersGmd_Mitarbeiter_XML]    Skriptdatum: 28.11.2026 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
-- Aufgabenänderungen aus Rückmeldungen von Gemeindemitarbeitern (Onlinekomponente), je Änderung
-- ein Datensatz. Sie werden im "Import Menü Gemeindemitarbeiter" einzeln übernommen oder verworfen.
--   PGMX_Änderung: 0 = unverändert bestätigt, 1 = neue Aufgabe, 2 = Aufgabe beendet
--   PGMX_Status:   0 = offen, 1 = übernommen, 2 = verworfen, 3 = unverändert (keine Entscheidung nötig)
CREATE TABLE [dbo].[PersGmd_Mitarbeiter_XML](
	[PGMX_ID] [int] IDENTITY(1,1) NOT NULL,
	[PersGmd_XML_ID] [int] NOT NULL,
	[PersGmd_ID] [int] NOT NULL,
	[PGMA_ID_online] [int] NULL,
	[PGMA_ID] [int] NULL,
	[PGMA_Art] [int] NULL,
	[PGMA_Funktion] [int] NULL,
	[PGMA_Funktion_Freitext] [nvarchar](100) NULL,
	[PGMA_Beginn] [date] NULL,
	[PGMA_Ende] [date] NULL,
	[PGMA_online_angelegt_durch] [nvarchar](100) NULL,
	[PGMX_Änderung] [tinyint] NOT NULL,
	[PGMX_Status] [tinyint] NOT NULL,
	[PGMX_bearbeitet_am] [datetime] NULL,
	[PGMX_bearbeitet_durch] [int] NULL,
 CONSTRAINT [PK_PersGmd_Mitarbeiter_XML] PRIMARY KEY CLUSTERED 
(
	[PGMX_ID] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_PersGmd_Mitarbeiter_XML_PersGmd_XML_ID] ON [dbo].[PersGmd_Mitarbeiter_XML]
(
	[PersGmd_XML_ID] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
GO
ALTER TABLE [dbo].[PersGmd_Mitarbeiter_XML] ADD  CONSTRAINT [DF_PersGmd_Mitarbeiter_XML_PGMX_Status]  DEFAULT ((0)) FOR [PGMX_Status]
GO
ALTER TABLE [dbo].[PersGmd_Mitarbeiter_XML]  WITH CHECK ADD  CONSTRAINT [FK_PersGmd_Mitarbeiter_XML_PersGmd_XML] FOREIGN KEY([PersGmd_XML_ID])
REFERENCES [dbo].[PersGmd_XML] ([PersGmd_XML_ID])
ON DELETE CASCADE
GO
ALTER TABLE [dbo].[PersGmd_Mitarbeiter_XML] CHECK CONSTRAINT [FK_PersGmd_Mitarbeiter_XML_PersGmd_XML]
GO
