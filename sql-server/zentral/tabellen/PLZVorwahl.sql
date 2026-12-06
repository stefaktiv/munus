USE [Zentraldateien]
GO
/****** Objekt:  Table [dbo].[PLZVorwahl]    Skriptdatum: 15.11.2026 16:09:00 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[PLZVorwahl](
	[PLZ_ID] [int] IDENTITY(1,1) NOT NULL,
	[VER_ID] [int] NULL,
	[PLZ_PLZ] [nvarchar](10) NULL,
	[PLZ_Ort] [nvarchar](50) NULL,
	[PLZ_Bundesland_Schlüssel] [nvarchar](2) NULL,
	[PLZ_Bundesland_Klartext] [nvarchar](25) NULL,
	[PLZ_Bezirk_Schlüssel] [nvarchar](3) NULL,
	[PLZ_Bezirk_Klartext] [nvarchar](50) NULL,
	[PLZ_Kreis_Schlüssel] [nvarchar](5) NULL,
	[PLZ_Kreis_Klartext] [nvarchar](50) NULL,
	[PLZ_Gemeinde_Schlüssel] [nvarchar](15) NULL,
	[PLZ_Gemeinde_Klartext] [nvarchar](50) NULL,
	[PLZ_Gemeindeteil_Schlüssel] [nvarchar](15) NULL,
	[PLZ_Tel_Vorwahl] [nvarchar](10) NULL,
	[PLZ_Straße] [nvarchar](50) NULL,
	[PLZ_Timestamp] [timestamp] NOT NULL,
 CONSTRAINT [PK_PLZVorwahl] PRIMARY KEY CLUSTERED 
(
	[PLZ_ID] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
) ON [PRIMARY]
GO
