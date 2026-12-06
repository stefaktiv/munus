USE [Zentraldateien]
GO
/****** Objekt:  Table [dbo].[Banken]    Skriptdatum: 15.11.2026 16:09:00 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[Banken](
	[Bank_ID] [int] IDENTITY(1,1) NOT NULL,
	[Bank_Name] [nvarchar](100) NULL,
	[Bank_Ort] [nvarchar](50) NULL,
	[Bank_Ort_Zusatz] [nvarchar](50) NULL,
	[Bank_PLZ] [nvarchar](10) NULL,
	[Bank_BLZ] [nvarchar](15) NULL,
	[Bank_BIC] [nvarchar](20) NULL,
 CONSTRAINT [PK_Banken] PRIMARY KEY CLUSTERED 
(
	[Bank_ID] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
) ON [PRIMARY]
GO
