USE [Zentraldateien]
GO
/****** Objekt:  Table [dbo].[QR_Versionsinformationen]    Skriptdatum: 15.11.2026 16:09:00 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[QR_Versionsinformationen](
	[ID] [int] IDENTITY(1,1) NOT NULL,
	[VersionID] [int] NOT NULL,
	[ErrorCorrectionLevelID] [int] NOT NULL,
	[ModeID] [int] NULL,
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
	[Anzahl_von_Align_patterns] [float] NULL,
	[Coord1] [float] NULL,
	[Coord2] [float] NULL,
	[Coord3] [float] NULL,
	[Coord4] [float] NULL,
	[Coord5] [float] NULL,
	[Coord6] [float] NULL,
	[Coord7] [float] NULL,
	[VersionInfo] [nvarchar](255) NULL,
	[TotalNumberOfDataCodewords] [int] NULL,
	[ECCodewordsPerBlock] [int] NULL,
	[NumberOfBlocksInGroup1] [int] NULL,
	[NumberOfDataCodewordsInGroup1Blocks] [int] NULL,
	[NumberOfBlocksInGroup2] [int] NULL,
	[NumberOfDataCodewordsInGroup2Blocks] [int] NULL,
	[TotalDataCodewordsText] [nvarchar](255) NULL,
	[TotalDataCodewords] [nvarchar](255) NULL,
	[Maximale_Zeichenzahl] [int] NULL,
	[CharacterCountIndicator] [int] NULL,
	[FormatInformation] [nvarchar](20) NULL,
 CONSTRAINT [PK_QR_Versionsinformationen] PRIMARY KEY CLUSTERED 
(
	[ID] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
) ON [PRIMARY]
GO
EXEC sys.sp_addextendedproperty @name=N'MS_Description', @value=N'Level 1 = L - 7% || Level 2 = M - 15 % || Level 3 = Q - 25 % || Level 4 = H - 30 %' , @level0type=N'SCHEMA',@level0name=N'dbo', @level1type=N'TABLE',@level1name=N'QR_Versionsinformationen', @level2type=N'COLUMN',@level2name=N'ErrorCorrectionLevelID'
GO
EXEC sys.sp_addextendedproperty @name=N'MS_Description', @value=N'ModeIndicator: 
1 = 0001 = Nummerisch / nur Zahlen
2 = 0010 = Alphanumerisch / Zahlen und Großbuchstaben
3 = 0100 = Byte / Unicode - alle Zeichen' , @level0type=N'SCHEMA',@level0name=N'dbo', @level1type=N'TABLE',@level1name=N'QR_Versionsinformationen', @level2type=N'COLUMN',@level2name=N'ModeID'
GO
