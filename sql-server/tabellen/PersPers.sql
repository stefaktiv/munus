USE [Munus]
GO
/****** Objekt:  Table [dbo].[PersPers]    Skriptdatum: 14.11.2026 23:19:07 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[PersPers](
	[PersPers_ID] [int] IDENTITY(1,1) NOT NULL,
	[Pers_ID] [int] NOT NULL,
	[Pers_ID_Bezugsperson] [int] NOT NULL,
	[PersPers_Beziehung] [int] NULL,
	[PersPers_Hinweistext] [nvarchar](255) NULL,
	[PersPers_inaktuell] [bit] NOT NULL,
	[PersPers_inaktuell_seit] [datetime] NULL,
	[PersPers_Anlagedatum] [datetime] NULL,
	[PersPers_angelegt_durch] [int] NULL,
	[PersPers_Letzte_Änderung] [datetime] NULL,
	[PersPers_geändert_durch] [int] NULL,
	[PersPers_TS] [datetime] NULL,
	[PersPers_Timestamp] [timestamp] NOT NULL,
 CONSTRAINT [PK_PersPers] PRIMARY KEY CLUSTERED 
(
	[PersPers_ID] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
) ON [PRIMARY]
GO
/****** Objekt:  Index [UX_PersPers_Paar] ******/
-- Je Personenpaar nur eine Beziehung (je Richtung ein Datensatz)
CREATE UNIQUE NONCLUSTERED INDEX [UX_PersPers_Paar] ON [dbo].[PersPers]
(
	[Pers_ID] ASC,
	[Pers_ID_Bezugsperson] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, IGNORE_DUP_KEY = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_PersPers_Bezugsperson] ON [dbo].[PersPers]
(
	[Pers_ID_Bezugsperson] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
GO
ALTER TABLE [dbo].[PersPers] ADD  CONSTRAINT [DF_PersPers_PersPers_inaktuell]  DEFAULT ((0)) FOR [PersPers_inaktuell]
GO
ALTER TABLE [dbo].[PersPers]  WITH CHECK ADD  CONSTRAINT [FK_PersPers_Personen] FOREIGN KEY([Pers_ID])
REFERENCES [dbo].[Personen] ([Pers_ID])
GO
ALTER TABLE [dbo].[PersPers] CHECK CONSTRAINT [FK_PersPers_Personen]
GO
ALTER TABLE [dbo].[PersPers]  WITH CHECK ADD  CONSTRAINT [FK_PersPers_Bezugsperson] FOREIGN KEY([Pers_ID_Bezugsperson])
REFERENCES [dbo].[Personen] ([Pers_ID])
GO
ALTER TABLE [dbo].[PersPers] CHECK CONSTRAINT [FK_PersPers_Bezugsperson]
GO
-- Keine Beziehung einer Person zu sich selbst
ALTER TABLE [dbo].[PersPers]  WITH CHECK ADD  CONSTRAINT [CK_PersPers_nicht_selbst] CHECK  (([Pers_ID]<>[Pers_ID_Bezugsperson]))
GO
ALTER TABLE [dbo].[PersPers] CHECK CONSTRAINT [CK_PersPers_nicht_selbst]
GO
