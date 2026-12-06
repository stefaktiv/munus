USE [Munus]
GO
/****** Objekt:  Table [dbo].[Adressen]    Skriptdatum: 14.11.2026 23:19:07 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[Adressen](
	[Adr_ID] [int] IDENTITY(1,1) NOT NULL,
	[Adr_Straße] [nvarchar](100) NULL,
	[Adr_Nr_von] [int] NULL,
	[Adr_Nr_bis] [int] NULL,
	[Adr_Buchstabe] [nvarchar](10) NULL,
	[Adr_PLZ] [nvarchar](12) NULL,
	[Adr_Ort] [nvarchar](50) NULL,
	[Adr_Land] [nvarchar](50) NULL,
	[Adr_Zusatz] [nvarchar](150) NULL,
	[Adr_aktuell] [bit] NOT NULL,
	[Adr_Newslettersperre] [bit] NOT NULL,
	[Adr_Bundesland_Schlüssel] [nvarchar](2) NULL,
	[Adr_Bundesland_Klartext] [nvarchar](25) NULL,
	[Adr_Bezirk_Schlüssel] [nvarchar](3) NULL,
	[Adr_Bezirk_Klartext] [nvarchar](50) NULL,
	[Adr_Kreis_Schlüssel] [nvarchar](5) NULL,
	[Adr_Kreis_Klartext] [nvarchar](50) NULL,
	[Adr_Gemeinde_Schlüssel] [nvarchar](15) NULL,
	[Adr_Gemeinde_Klartext] [nvarchar](50) NULL,
	[Adr_Quelle] [nvarchar](100) NULL,
	[Adr_Anlagedatum] [datetime] NULL,
	[Adr_angelegt_durch] [int] NULL,
	[Adr_Letzte_Änderung] [datetime] NULL,
	[Adr_geändert_durch] [int] NULL,
	[Adr_Timestamp] [timestamp] NOT NULL,
	[Adr_Änderungshinweis] [nvarchar](200) NULL,
 CONSTRAINT [PK_Adressen] PRIMARY KEY CLUSTERED 
(
	[Adr_ID] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
) ON [PRIMARY]
GO
ALTER TABLE [dbo].[Adressen] ADD  CONSTRAINT [DF_Adressen_Adr_aktuell]  DEFAULT ((1)) FOR [Adr_aktuell]
GO
ALTER TABLE [dbo].[Adressen] ADD  CONSTRAINT [DF_Adressen_Adr_Newslettersperre]  DEFAULT ((0)) FOR [Adr_Newslettersperre]
GO
