USE [Munus]
GO
/****** Objekt:  Table [dbo].[Jugendringe]    Skriptdatum: 14.11.2026 23:19:07 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[Jugendringe](
	[JUR_ID] [int] IDENTITY(1,1) NOT NULL,
	[JUR_Art] [nvarchar](50) NULL,
	[JUR_Ort] [nvarchar](100) NULL,
	[JUR_Bezirk] [nvarchar](50) NULL,
	[JUR_Homepage] [nvarchar](100) NULL,
	[JUR_Zusatz] [nvarchar](255) NULL,
	[JUR_aktuell] [bit] NULL,
	[JUR_Anlagedatum] [datetime] NULL,
	[JUR_angelegt_durch] [int] NULL,
	[JUR_Letzte_Änderung] [datetime] NULL,
	[JUR_geändert_durch] [int] NULL,
	[JUR_Timestamp] [timestamp] NOT NULL,
 CONSTRAINT [PK_JUR] PRIMARY KEY CLUSTERED 
(
	[JUR_ID] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
) ON [PRIMARY]
GO
