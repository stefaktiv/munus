USE [Munus]
GO
/****** Objekt:  Table [dbo].[PersGmd_Mitarbeiter]    Skriptdatum: 14.11.2026 23:19:07 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[PersGmd_Mitarbeiter](
	[PGMA_ID] [int] IDENTITY(1,1) NOT NULL,
	[PersGmd_ID] [int] NOT NULL,
	[PGMA_Art] [int] NOT NULL,
	[PGMA_Funktion] [int] NOT NULL,
	[PGMA_Funktion_Freitext] [nvarchar](50) NULL,
	[PGMA_Beginn] [date] NULL,
	[PGMA_Ende] [date] NULL,
	[PGMA_inaktuell] [bit] NOT NULL,
	[PGMA_Anlagedatum] [datetime] NULL,
	[PGMA_angelegt_durch] [int] NULL,
	[PGMA_Letzte_Änderung] [datetime] NULL,
	[PGMA_geändert_durch] [int] NULL,
	[PGMA_TS] [datetime2](7) NULL,
	[PGMA_Timestamp] [timestamp] NOT NULL,
 CONSTRAINT [PK_PersGmd_Mitarbeiter] PRIMARY KEY CLUSTERED 
(
	[PGMA_ID] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
) ON [PRIMARY]
GO
/****** Objekt:  Index [IX_PersGmd_ID]    Skriptdatum: 14.11.2026 23:19:07 ******/
CREATE NONCLUSTERED INDEX [IX_PersGmd_ID] ON [dbo].[PersGmd_Mitarbeiter]
(
	[PersGmd_ID] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
GO
ALTER TABLE [dbo].[PersGmd_Mitarbeiter] ADD  CONSTRAINT [DF_Table_1_PGMA_aktiv]  DEFAULT ((0)) FOR [PGMA_inaktuell]
GO
ALTER TABLE [dbo].[PersGmd_Mitarbeiter]  WITH CHECK ADD  CONSTRAINT [FK_PersGmd_Mitarbeiter_PersGmd] FOREIGN KEY([PersGmd_ID])
REFERENCES [dbo].[PersGmd] ([PersGmd_ID])
GO
ALTER TABLE [dbo].[PersGmd_Mitarbeiter] CHECK CONSTRAINT [FK_PersGmd_Mitarbeiter_PersGmd]
GO
