USE [Zentraldateien]
GO
/****** Objekt:  Table [dbo].[QR_Versionen]    Skriptdatum: 15.11.2026 16:09:00 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[QR_Versionen](
	[VersionID] [int] IDENTITY(1,1) NOT NULL,
	[Version] [nvarchar](255) NULL,
	[VersionWidth] [int] NULL,
	[Matrix] [float] NULL,
	[VersionInfoModules] [float] NULL,
	[FormatInfoModules] [float] NULL,
	[CompulsaryBit] [float] NULL,
	[TotalAlignmentPatterns] [float] NULL,
	[AlignPatternsTopRow] [float] NULL,
	[AlignmentModules] [float] NULL,
	[TimingModules] [float] NULL,
	[FindingModules] [float] NULL,
	[TotalAssignedModules] [float] NULL,
	[ModulesToPack] [float] NULL,
	[ToBeUsedByValidData] [float] NULL,
	[RemainderToAppendZeros] [float] NULL,
	[Full8BitDataWordsInclECCWords] [float] NULL,
	[L] [float] NULL,
	[M] [float] NULL,
	[Q] [float] NULL,
	[H] [float] NULL,
	[MaxDataInputStringBitLength_L] [float] NULL,
	[MaxDataInputStringBitLength_M] [float] NULL,
	[MaxDataInputStringBitLength_Q] [float] NULL,
	[MaxDataInputStringBitLength_H] [float] NULL,
	[No of Align patterns] [float] NULL,
	[Coord1] [float] NULL,
	[Coord2] [float] NULL,
	[Coord3] [float] NULL,
	[Coord4] [float] NULL,
	[Coord5] [float] NULL,
	[Coord6] [float] NULL,
	[Coord7] [float] NULL,
	[VersionInfo] [nvarchar](255) NULL,
 CONSTRAINT [PK_QR_Versionen] PRIMARY KEY CLUSTERED 
(
	[VersionID] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
) ON [PRIMARY]
GO
