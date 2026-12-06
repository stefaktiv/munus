USE [Zentraldateien]
GO
/****** Objekt:  Table [dbo].[QR_Versionen_Eckdaten]    Skriptdatum: 15.11.2026 16:09:00 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[QR_Versionen_Eckdaten](
	[QR_Version_ID] [int] NOT NULL,
	[TotalNumberOfDataCodewords] [int] NULL,
	[ECCodewordsPerBlock] [int] NULL,
	[NumberOfBlocksInGroup1] [int] NULL,
	[NumberOfDataCodewordsInGroup1Blocks] [int] NULL,
	[NumberOfBlocksInGroup2] [int] NULL,
	[NumberOfDataCodewordsInGroup2Blocks] [int] NULL,
	[Maximale_Zeichenzahl] [int] NULL,
	[CharacterCountIndicator] [int] NULL,
 CONSTRAINT [PK_QR_Zahl_der_Datencodewörter] PRIMARY KEY CLUSTERED 
(
	[QR_Version_ID] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
) ON [PRIMARY]
GO
