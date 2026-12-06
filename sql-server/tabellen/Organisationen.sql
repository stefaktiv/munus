USE [Munus]
GO
/****** Objekt:  Table [dbo].[Organisationen]    Skriptdatum: 14.11.2026 23:19:07 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[Organisationen](
	[Org_ID] [int] IDENTITY(1,1) NOT NULL,
	[Org_Name] [nvarchar](100) NULL,
	[Org_Rechtsform] [int] NULL,
	[Org_Art] [int] NULL,
	[Org_Homepage] [nvarchar](255) NULL,
	[Org_Zusatz] [nvarchar](255) NULL,
	[Org_aktuell] [bit] NULL,
	[Org_Anlagedatum] [datetime] NULL,
	[Org_angelegt_durch] [int] NULL,
	[Org_Letzte_Änderung] [datetime] NULL,
	[Org_geändert_durch] [int] NULL,
	[Org_Timestamp] [timestamp] NOT NULL,
 CONSTRAINT [Organisationen_PK] PRIMARY KEY CLUSTERED 
(
	[Org_ID] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
) ON [PRIMARY]
GO
