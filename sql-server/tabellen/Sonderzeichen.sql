USE [Munus]
GO
/****** Objekt:  Table [dbo].[Sonderzeichen]    Skriptdatum: 14.11.2026 23:19:07 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[Sonderzeichen](
	[SZ_ID] [int] NOT NULL,
	[Z9] [nvarchar](1) NULL,
	[Z10] [nvarchar](1) NULL,
	[Z13] [nvarchar](1) NULL,
	[Z34] [nvarchar](1) NULL,
	[Z39] [nvarchar](1) NULL,
 CONSTRAINT [Sonderzeichen_PK] PRIMARY KEY CLUSTERED 
(
	[SZ_ID] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
) ON [PRIMARY]
GO
