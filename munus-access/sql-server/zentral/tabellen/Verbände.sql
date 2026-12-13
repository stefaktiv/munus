USE [Zentraldateien]
GO
/****** Objekt:  Table [dbo].[Verband]    Skriptdatum: 15.11.2026 16:09:00 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[Verbände](
	[VER_ID] [int] IDENTITY(1,1) NOT NULL,
	[VER_Name] [nvarchar](50) NULL,
	[VER_Kürzel] [nvarchar](5) NULL,
	[VER_Homepage] [nvarchar](100) NULL,
	[VER_Zusatz] [nvarchar](max) NULL,
	[VER_Anlagedatum] [datetime] NULL,
	[VER_Datenbankabrechnung] [bit] NOT NULL,
	[VER_Datenbank] [nvarchar](25) NULL,
	[VER_Ansprechpartner_Datenbank] [nvarchar](100) NULL,
	[VER_angelegt_durch] [nvarchar](100) NULL,
	[VER_Letzte_Änderung] [datetime] NULL,
	[VER_geändert_durch] [nvarchar](100) NULL,
	[VER_Online_URL] [nvarchar](255) NULL,
	[VER_App_anzeigen] [bit] NOT NULL,
	[VER_Timestamp] [timestamp] NULL,
 CONSTRAINT [PK_VER] PRIMARY KEY CLUSTERED 
(
	[VER_ID] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
) ON [PRIMARY] TEXTIMAGE_ON [PRIMARY]
GO
ALTER TABLE [dbo].[Verbände] ADD  CONSTRAINT [DF_VER_VER_Datenbankabrechnung]  DEFAULT ((0)) FOR [VER_Datenbankabrechnung]
GO
ALTER TABLE [dbo].[Verbände] ADD  CONSTRAINT [DF_VER_VER_App_anzeigen]  DEFAULT ((0)) FOR [VER_App_anzeigen]
GO
