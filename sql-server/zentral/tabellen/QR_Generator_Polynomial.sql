USE [Zentraldateien]
GO
/****** Objekt:  Table [dbo].[QR_Generator_Polynomial]    Skriptdatum: 15.11.2026 16:09:00 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[QR_Generator_Polynomial](
	[GeneratorPolynomialID] [int] IDENTITY(1,1) NOT NULL,
	[ECCodewordsPerBlock] [int] NULL,
	[Koeffizientnummer] [int] NULL,
	[Alphakoeffizient] [int] NULL,
	[XKoeffizient] [int] NULL,
 CONSTRAINT [PK_QR_Generator_Polynomial] PRIMARY KEY CLUSTERED 
(
	[GeneratorPolynomialID] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
) ON [PRIMARY]
GO
