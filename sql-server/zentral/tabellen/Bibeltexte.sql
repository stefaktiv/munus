USE [Zentraldateien]
GO
/****** Objekt:  Table [dbo].[Bibeltexte]    Skriptdatum: 22.11.2026 ******/
-- Bibeltexte für die Anzeige beim Start und im Geburtstagsmailtext. Je Datum ein Eintrag.
-- Bib_Vers/Bib_Text: Haupttext; Bib_Vers2/Bib_Text2: optionaler zweiter Text
-- (z. B. Lehrtext). Die Standardtexte stehen im Jahr 2000 (sql-server/daten/zentral_bibeltexte.sql).
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[Bibeltexte](
	[Bib_ID] [int] IDENTITY(1,1) NOT NULL,
	[Bib_Datum] [date] NOT NULL,
	[Bib_Wochentag] [nvarchar](15) NULL,
	[Bib_Sonntag] [nvarchar](100) NULL,
	[Bib_Vers] [nvarchar](30) NULL,
	[Bib_Text] [nvarchar](500) NULL,
	[Bib_Vers2] [nvarchar](30) NULL,
	[Bib_Text2] [nvarchar](500) NULL,
 CONSTRAINT [PK_Bibeltexte] PRIMARY KEY CLUSTERED 
(
	[Bib_ID] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY],
 CONSTRAINT [UQ_Bibeltexte_Datum] UNIQUE NONCLUSTERED 
(
	[Bib_Datum] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
) ON [PRIMARY]
GO
