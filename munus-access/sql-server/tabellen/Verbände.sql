USE [Munus]
GO
/****** Objekt:  Table [dbo].[Verband]    Skriptdatum: 14.11.2026 23:19:07 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[Verbände](
	[VER_ID] [int] IDENTITY(1,1) NOT NULL,
	[VER_Name] [nvarchar](50) NULL,
	[VER_Kürzel] [nvarchar](5) NULL,
	[VER_Homepage] [nvarchar](100) NULL,
	[VER_Zusatz] [nvarchar](255) NULL,
	[VER_Art] [int] NULL,
	[VER_Zentralaustausch] [bit] NOT NULL,
	[VER_Anlagedatum] [datetime] NULL,
	[VER_angelegt_durch] [int] NULL,
	[VER_Letzte_Änderung] [datetime] NULL,
	[VER_geändert_durch] [int] NULL,
	[VER_Timestamp] [timestamp] NOT NULL,
 CONSTRAINT [VER_PK] PRIMARY KEY CLUSTERED 
(
	[VER_ID] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
) ON [PRIMARY]
GO
ALTER TABLE [dbo].[Verbände] ADD  CONSTRAINT [DF_Verbände_VER_Zentralaustausch]  DEFAULT ((1)) FOR [VER_Zentralaustausch]
GO
