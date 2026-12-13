USE [Munus]
GO
/****** Objekt:  Table [dbo].[Newsletter_PersGmd]    Skriptdatum: 14.11.2026 23:19:07 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[Newsletter_PersGmd](
	[NPG_ID] [int] IDENTITY(1,1) NOT NULL,
	[Benutzer_ID] [int] NULL,
	[PGMA_Funktion] [int] NULL,
	[PGMA_Funktion_Klartext] [nvarchar](100) NULL,
	[NPG_ausgewählt] [bit] NOT NULL,
 CONSTRAINT [PK_Newsletter_PersGmd] PRIMARY KEY CLUSTERED 
(
	[NPG_ID] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
) ON [PRIMARY]
GO
/****** Objekt:  Index [IX_Newsletter_PersGmd_Benutzer]    Skriptdatum: 14.11.2026 23:19:07 ******/
CREATE NONCLUSTERED INDEX [IX_Newsletter_PersGmd_Benutzer] ON [dbo].[Newsletter_PersGmd]
(
	[Benutzer_ID] ASC,
	[PGMA_Funktion] ASC
)
INCLUDE([NPG_ausgewählt]) WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
GO
ALTER TABLE [dbo].[Newsletter_PersGmd] ADD  CONSTRAINT [DF_Newsletter_PersGmd_NPG_ausgewählt]  DEFAULT ((0)) FOR [NPG_ausgewählt]
GO
ALTER TABLE [dbo].[Newsletter_PersGmd]  WITH CHECK ADD  CONSTRAINT [FK_Newsletter_PersGmd_Benutzer] FOREIGN KEY([Benutzer_ID])
REFERENCES [dbo].[Benutzer] ([Benutzer_ID])
GO
ALTER TABLE [dbo].[Newsletter_PersGmd] CHECK CONSTRAINT [FK_Newsletter_PersGmd_Benutzer]
GO
