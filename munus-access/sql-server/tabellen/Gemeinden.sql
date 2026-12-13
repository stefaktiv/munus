USE [Munus]
GO
/****** Objekt:  Table [dbo].[Gemeinden]    Skriptdatum: 14.11.2026 23:19:07 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[Gemeinden](
	[Gmd_ID] [int] IDENTITY(1,1) NOT NULL,
	[Gmd_Name] [nvarchar](50) NULL,
	[Gmd_Ort] [nvarchar](50) NULL,
	[Gmd_Konfession] [nvarchar](50) NULL,
	[Gmd_Erwachsenenverband] [nvarchar](50) NULL,
	[Gmd_Bezirk] [nvarchar](50) NULL,
	[Gmd_Brüdergemeinde] [bit] NOT NULL,
	[Gmd_internationale_Gemeinde] [bit] NOT NULL,
	[Gmd_Homepage] [nvarchar](255) NULL,
	[Gmd_Zusatz] [nvarchar](255) NULL,
	[Gmd_aktuell] [bit] NOT NULL,
	[Gmd_Anlagedatum] [datetime] NULL,
	[Gmd_angelegt_durch] [int] NULL,
	[Gmd_Letzte_Änderung] [datetime] NULL,
	[Gmd_geändert_durch] [int] NULL,
	[Gmd_Timestamp] [timestamp] NOT NULL,
 CONSTRAINT [Gemeinden_PK] PRIMARY KEY CLUSTERED 
(
	[Gmd_ID] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
) ON [PRIMARY]
GO
SET ANSI_PADDING ON
GO
/****** Objekt:  Index [IX_Konfession]    Skriptdatum: 14.11.2026 23:19:07 ******/
CREATE NONCLUSTERED INDEX [IX_Konfession] ON [dbo].[Gemeinden]
(
	[Gmd_Konfession] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
GO
SET ANSI_PADDING ON
GO
/****** Objekt:  Index [IX_Name]    Skriptdatum: 14.11.2026 23:19:07 ******/
CREATE NONCLUSTERED INDEX [IX_Name] ON [dbo].[Gemeinden]
(
	[Gmd_Name] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
GO
SET ANSI_PADDING ON
GO
/****** Objekt:  Index [IX_Ort]    Skriptdatum: 14.11.2026 23:19:07 ******/
CREATE NONCLUSTERED INDEX [IX_Ort] ON [dbo].[Gemeinden]
(
	[Gmd_Ort] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
GO
ALTER TABLE [dbo].[Gemeinden] ADD  CONSTRAINT [DF_Gemeinden_Gmd_Brüdergemeinde]  DEFAULT ((0)) FOR [Gmd_Brüdergemeinde]
GO
ALTER TABLE [dbo].[Gemeinden] ADD  CONSTRAINT [DF_Gemeinden_Gmd_internationale_Gemeinde]  DEFAULT ((0)) FOR [Gmd_internationale_Gemeinde]
GO
ALTER TABLE [dbo].[Gemeinden] ADD  CONSTRAINT [DF_Gemeinden_Gmd_aktuell]  DEFAULT ((1)) FOR [Gmd_aktuell]
GO
