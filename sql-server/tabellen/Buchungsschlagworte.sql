USE [Munus]
GO
/****** Objekt:  Table [dbo].[Buchungsschlagworte]    Skriptdatum: 14.11.2026 23:19:07 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[Buchungsschlagworte](
	[BUS_ID] [int] IDENTITY(1,1) NOT NULL,
	[BUS_Titel] [nvarchar](250) NULL,
	[BUS_Beschreibung] [nvarchar](255) NULL,
	[BUS_inaktuell] [bit] NOT NULL,
	[BUS_Anlagedatum] [datetime] NULL,
	[BUS_angelegt_durch] [int] NULL,
	[BUS_Letzte_Änderung] [datetime] NULL,
	[BUS_geändert_durch] [int] NULL,
	[BUS_Timestamp] [timestamp] NOT NULL,
 CONSTRAINT [Buchungsschlagworte_PK] PRIMARY KEY CLUSTERED 
(
	[BUS_ID] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
) ON [PRIMARY]
GO
ALTER TABLE [dbo].[Buchungsschlagworte] ADD  CONSTRAINT [DF_Buchungsschlagworte_BUS_inaktuell]  DEFAULT ((0)) FOR [BUS_inaktuell]
GO
