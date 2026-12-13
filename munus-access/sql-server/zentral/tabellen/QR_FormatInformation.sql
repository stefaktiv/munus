USE [Zentraldateien]
GO
/****** Objekt:  Table [dbo].[QR_FormatInformation]    Skriptdatum: 15.11.2026 16:09:00 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[QR_FormatInformation](
	[FormatInformationID] [int] IDENTITY(1,1) NOT NULL,
	[Maske] [int] NULL,
	[FormatInformation] [nvarchar](255) NULL,
 CONSTRAINT [PK_QR_FormatInformation] PRIMARY KEY CLUSTERED 
(
	[FormatInformationID] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
) ON [PRIMARY]
GO
