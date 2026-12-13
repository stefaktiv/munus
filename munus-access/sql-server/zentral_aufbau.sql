/*****************************************************************************
 * Munus - kompletter Aufbau der Zentraldatei
 *
 * Automatisch erzeugt aus den Einzelskripten in diesem Ordner. Reihenfolge:
 * Datenbank, Typen, Tabellen, Sichten und Funktionen (nach Abhängigkeiten),
 * gespeicherte Prozeduren. Nur für eine NEUE, leere Datenbank gedacht.
 *
 * Ausführen in SSMS (Datei öffnen, F5) oder mit:
 *   sqlcmd -S SERVER -E -i zentral_aufbau.sql
 *****************************************************************************/
GO

/*****************************************************************************
 * Munus - Zentraldatei auf dem Microsoft SQL Server anlegen
 *
 * Legt die leere Datenbank [Zentraldateien] an. Über sie tauschen die an Munus
 * angeschlossenen Verbände Daten aus (z.B. Abgleich von Führungszeugnissen),
 * und sie enthält gemeinsame Nachschlagetabellen (Banken, PLZ, QR-Code).
 * Auch ein einzelner Verband braucht sie: Die Munus-Datenbank greift fest auf
 * [Zentraldateien] zu. Der Name darf deshalb nicht geändert werden.
 *****************************************************************************/

USE [master]
GO
IF DB_ID(N'Zentraldateien') IS NULL
    CREATE DATABASE [Zentraldateien]
GO
ALTER DATABASE [Zentraldateien] SET COMPATIBILITY_LEVEL = 140   -- SQL Server 2017 oder neuer
GO
ALTER DATABASE [Zentraldateien] SET RECOVERY SIMPLE
GO
ALTER DATABASE [Zentraldateien] SET ANSI_NULLS ON
GO
ALTER DATABASE [Zentraldateien] SET QUOTED_IDENTIFIER ON
GO

-- ===== tabellen/Abrechnungen.sql =====
USE [Zentraldateien]
GO
/****** Objekt:  Table [dbo].[Abrechnungen]    Skriptdatum: 15.11.2026 16:09:00 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[Abrechnungen](
	[Abr_ID] [int] IDENTITY(1,1) NOT NULL,
	[VER_ID] [int] NOT NULL,
	[Re_ID] [int] NOT NULL,
	[Auf_ID] [int] NULL,
	[Abr_Datum] [datetime] NULL,
	[Abr_Uhrzeit_von] [time](0) NULL,
	[Abr_Uhrzeit_bis] [time](0) NULL,
	[Abr_Anzahl_Stunden] [int] NULL,
	[Abr_Anzahl_Minuten] [int] NULL,
	[Abr_Stundensatz] [money] NULL,
	[Abr_Ehrenamtspauschale] [bit] NOT NULL,
	[Abr_Übungsleiterpauschale] [bit] NOT NULL,
	[Abr_Kostenvoranschlag] [bit] NOT NULL,
	[Abr_Zusatztext] [nvarchar](max) NULL,
	[Abr_Anlagedatum] [datetime] NULL,
	[Abr_angelegt_durch] [nvarchar](100) NULL,
	[Abr_Letzte_Änderung] [datetime] NULL,
	[Abr_geändert_durch] [nvarchar](100) NULL,
	[Abr_Timestamp] [timestamp] NOT NULL,
 CONSTRAINT [PK_Abrechnung] PRIMARY KEY CLUSTERED 
(
	[Abr_ID] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
) ON [PRIMARY] TEXTIMAGE_ON [PRIMARY]
GO
ALTER TABLE [dbo].[Abrechnungen] ADD  CONSTRAINT [DF_Abrechnungen_VER_ID]  DEFAULT ((0)) FOR [VER_ID]
GO
ALTER TABLE [dbo].[Abrechnungen] ADD  CONSTRAINT [DF_Abrechnungen_Re_ID]  DEFAULT ((0)) FOR [Re_ID]
GO
ALTER TABLE [dbo].[Abrechnungen] ADD  CONSTRAINT [DF_Abrechnungen_Abr_Stundensatz]  DEFAULT ((15)) FOR [Abr_Stundensatz]
GO
ALTER TABLE [dbo].[Abrechnungen] ADD  CONSTRAINT [DF_Abrechnung_Abr_Ehrenamtspauschale]  DEFAULT ((0)) FOR [Abr_Ehrenamtspauschale]
GO
ALTER TABLE [dbo].[Abrechnungen] ADD  CONSTRAINT [DF_Abrechnung_Abr_Übungsleiterpauschale]  DEFAULT ((0)) FOR [Abr_Übungsleiterpauschale]
GO
ALTER TABLE [dbo].[Abrechnungen] ADD  CONSTRAINT [DF_Abrechnung_Abr_Kostenvoranschlag]  DEFAULT ((0)) FOR [Abr_Kostenvoranschlag]
GO
GO

-- ===== tabellen/Aufträge.sql =====
USE [Zentraldateien]
GO
/****** Objekt:  Table [dbo].[Aufträge]    Skriptdatum: 15.11.2026 16:09:00 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[Aufträge](
	[Auf_ID] [int] IDENTITY(1,1) NOT NULL,
	[VER_ID] [int] NULL,
	[Version_Nr] [int] NOT NULL,
	[Auf_Datum] [datetime] NULL,
	[Auf_Auftraggeber] [nvarchar](100) NULL,
	[Auf_Titel] [nvarchar](150) NULL,
	[Auf_Beschreibung] [nvarchar](max) NULL,
	[Auf_erledigt] [bit] NOT NULL,
	[Auf_Forenlink] [nvarchar](255) NULL,
	[Auf_Forum_ID] [int] NULL,
	[Auf_Thread_ID] [int] NULL,
	[Auf_Anlagedatum] [datetime] NULL,
	[Auf_angelegt_durch] [nvarchar](100) NULL,
	[Auf_Letzte_Änderung] [datetime] NULL,
	[Auf_geändert_durch] [nvarchar](100) NULL,
	[Auf_Timestamp] [timestamp] NULL,
 CONSTRAINT [PK_Aufträge] PRIMARY KEY CLUSTERED 
(
	[Auf_ID] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
) ON [PRIMARY] TEXTIMAGE_ON [PRIMARY]
GO
ALTER TABLE [dbo].[Aufträge] ADD  CONSTRAINT [DF_Aufträge_Version_Nr]  DEFAULT ((0)) FOR [Version_Nr]
GO
ALTER TABLE [dbo].[Aufträge] ADD  CONSTRAINT [DF_Aufträge_Auf_erledigt]  DEFAULT ((0)) FOR [Auf_erledigt]
GO
GO

-- ===== tabellen/Banken.sql =====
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
GO

-- ===== tabellen/Bibeltexte.sql =====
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
GO

-- ===== tabellen/Buchungsart.sql =====
USE [Zentraldateien]
GO
/****** Objekt:  Table [dbo].[Buchungsart]    Skriptdatum: 15.11.2026 16:09:00 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[Buchungsart](
	[BUA_ID] [int] NOT NULL,
	[BUA_Titel] [nvarchar](50) NULL,
	[BUA_Wert] [int] NOT NULL,
	[BUA_PersFZ] [bit] NOT NULL,
	[BUA_PersFZ_manuell] [bit] NOT NULL,
	[BUA_PersFZ_Storno] [bit] NOT NULL,
	[BUA_PersFZ_Zielgruppe] [int] NOT NULL,
	[BUA_pro_PersFZ] [bit] NOT NULL,
	[BUA_Titelübernahme] [bit] NOT NULL,
	[BUA_FZ] [bit] NOT NULL,
	[BUA_JUR] [bit] NOT NULL,
	[BUA_Pers] [bit] NOT NULL,
	[BUA_Pers_Pflicht] [bit] NOT NULL,
	[BUA_EÜR] [bit] NOT NULL,
	[BUA_Spendenquittung] [bit] NOT NULL,
	[BUA_Kostenvoranschlag] [bit] NOT NULL
) ON [PRIMARY]
GO
GO

-- ===== tabellen/Führungszeugnisse.sql =====
USE [Zentraldateien]
GO
/****** Objekt:  Table [dbo].[Führungszeugnisse]    Skriptdatum: 15.11.2026 16:09:00 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[Führungszeugnisse](
	[ZFÜZ_ID] [int] IDENTITY(1,1) NOT NULL,
	[ZFÜZ_Hash_Person] [varbinary](50) NULL,
	[ZFÜZ_Hash_Person_ohne_Vorname] [varbinary](50) NULL,
	[ZFÜZ_Hash_Person_nur_Namen] [varbinary](50) NULL,
	[VER_ID] [int] NOT NULL,
	[Benutzer_ID] [int] NOT NULL,
	[FÜZ_ID] [int] NOT NULL,
	[Pers_ID] [int] NOT NULL,
	[FÜZ_Status] [int] NOT NULL,
	[FÜZ_Ausstellungsdatum] [datetime] NULL,
	[FÜZ_eingesehen_am] [datetime] NULL,
	[FÜZ_eingesehen_durch] [nvarchar](100) NULL,
	[FÜZ_72a_Abs1_SGB_8] [bit] NOT NULL,
	[FÜZ_ohne_Einträge] [bit] NOT NULL,
	[FÜZ_Hinweistext] [nvarchar](255) NULL,
	[FÜZ_Anlagedatum] [datetime] NULL,
	[FÜZ_angelegt_durch] [nvarchar](100) NULL,
	[FÜZ_Letzte_Änderung] [datetime] NULL,
	[FÜZ_geändert_durch] [nvarchar](100) NULL,
	[ZFÜZ_Timestamp] [timestamp] NOT NULL,
 CONSTRAINT [PK_Führungszeugnisse] PRIMARY KEY CLUSTERED 
(
	[ZFÜZ_ID] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
) ON [PRIMARY]
GO
ALTER TABLE [dbo].[Führungszeugnisse] ADD  CONSTRAINT [DF_Führungszeugnisse_VER_ID]  DEFAULT ((0)) FOR [VER_ID]
GO
ALTER TABLE [dbo].[Führungszeugnisse] ADD  CONSTRAINT [DF_Führungszeugnisse_Benutzer_ID]  DEFAULT ((0)) FOR [Benutzer_ID]
GO
ALTER TABLE [dbo].[Führungszeugnisse] ADD  CONSTRAINT [DF_Führungszeugnisse_FÜZ_ID]  DEFAULT ((0)) FOR [FÜZ_ID]
GO
ALTER TABLE [dbo].[Führungszeugnisse] ADD  CONSTRAINT [DF_Führungszeugnisse_Pers_ID]  DEFAULT ((0)) FOR [Pers_ID]
GO
ALTER TABLE [dbo].[Führungszeugnisse] ADD  CONSTRAINT [DF_Führungszeugnisse_FÜZ_Status]  DEFAULT ((0)) FOR [FÜZ_Status]
GO
ALTER TABLE [dbo].[Führungszeugnisse] ADD  CONSTRAINT [DF_Führungszeugnisse_FÜZ_72a_Abs1_SGB_8]  DEFAULT ((0)) FOR [FÜZ_72a_Abs1_SGB_8]
GO
ALTER TABLE [dbo].[Führungszeugnisse] ADD  CONSTRAINT [DF_Führungszeugnisse_FÜZ_ohne_Einträge]  DEFAULT ((-1)) FOR [FÜZ_ohne_Einträge]
GO
GO

-- ===== tabellen/Katalogwerte.sql =====
USE [Zentraldateien]
GO
/****** Objekt:  Table [dbo].[Katalogwerte]    Skriptdatum: 15.11.2026 16:09:00 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[Katalogwerte](
	[Kat_ID] [int] IDENTITY(1,1) NOT NULL,
	[Kat_Schlüssel] [int] NOT NULL,
	[Kat_Wert] [int] NOT NULL,
	[Kat_Kürzel] [nvarchar](20) NULL,
	[Kat_Klartext] [nvarchar](255) NULL,
	[Kat_Beschreibung] [nvarchar](255) NULL,
	[Kat_nicht_löschbar] [bit] NOT NULL,
	[Kat_inaktuell] [bit] NOT NULL,
	[Kat_Anlagedatum] [datetime] NULL,
	[Kat_angelegt_durch] [nvarchar](100) NULL,
	[Kat_Letzte_Änderung] [datetime] NULL,
	[Kat_geändert_durch] [nvarchar](100) NULL,
 CONSTRAINT [PK_Katalogwerte] PRIMARY KEY CLUSTERED 
(
	[Kat_ID] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
) ON [PRIMARY]
GO
ALTER TABLE [dbo].[Katalogwerte] ADD  CONSTRAINT [DF_Katalogwerte_Kat_Schlüssel]  DEFAULT ((0)) FOR [Kat_Schlüssel]
GO
ALTER TABLE [dbo].[Katalogwerte] ADD  CONSTRAINT [DF_Katalogwerte_Kat_Wert]  DEFAULT ((0)) FOR [Kat_Wert]
GO
ALTER TABLE [dbo].[Katalogwerte] ADD  CONSTRAINT [DF_Katalogwerte_Kat_nicht_löschbar]  DEFAULT ((0)) FOR [Kat_nicht_löschbar]
GO
ALTER TABLE [dbo].[Katalogwerte] ADD  CONSTRAINT [DF_Katalogwerte_Kat_inaktuell]  DEFAULT ((0)) FOR [Kat_inaktuell]
GO
GO

-- ===== tabellen/LogSys.sql =====
USE [Zentraldateien]
GO
/****** Objekt:  Table [dbo].[LogSys]    Skriptdatum: 15.11.2026 16:09:00 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[LogSys](
	[LogSys_ID] [int] IDENTITY(1,1) NOT NULL,
	[LogSys_Art] [int] NOT NULL,
	[LogSys_Art_Klartext] [nvarchar](100) NULL,
	[LogSys_VER_ID] [int] NOT NULL,
	[LogSys_Benutzer_ID] [int] NOT NULL,
	[LogSys_Benutzer_Klartext] [nvarchar](100) NULL,
	[LogSys_Zusatztext] [nvarchar](255) NULL,
	[LogSys_Timestamp] [datetime2](7) NOT NULL,
 CONSTRAINT [PK_LogSys] PRIMARY KEY CLUSTERED 
(
	[LogSys_ID] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
) ON [PRIMARY]
GO
ALTER TABLE [dbo].[LogSys] ADD  CONSTRAINT [DF_LogSys_LogSys_Art]  DEFAULT ((0)) FOR [LogSys_Art]
GO
ALTER TABLE [dbo].[LogSys] ADD  CONSTRAINT [DF_LogSys_LogSys_VER_ID]  DEFAULT ((0)) FOR [LogSys_VER_ID]
GO
ALTER TABLE [dbo].[LogSys] ADD  CONSTRAINT [DF_LogSys_LogSys_Benutzer_ID]  DEFAULT ((0)) FOR [LogSys_Benutzer_ID]
GO
ALTER TABLE [dbo].[LogSys] ADD  CONSTRAINT [DF_LogSys_LogSys_Timestamp]  DEFAULT (sysdatetime()) FOR [LogSys_Timestamp]
GO
GO

-- ===== tabellen/Mandanten.sql =====
USE [Zentraldateien]
GO
/****** Objekt:  Table [dbo].[Mandanten]    neu für Munus ******/
-- Datenbanken, die an diese Zentraldatei angeschlossen sind (eine Zeile pro Verband).
-- Die Verwaltungsprozeduren der Zentraldatei arbeiten alle aktiven Einträge ab.
--   Mand_Datenbank: Name der Munus-Datenbank auf diesem Server, z.B. Munus
--   Mand_Vorlage:   1 = Quelle für Versionsnummern und Katalogwerte (genau eine Zeile)
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[Mandanten](
	[Mand_ID] [int] IDENTITY(1,1) NOT NULL,
	[Mand_Datenbank] [sysname] NOT NULL,
	[Mand_Bezeichnung] [nvarchar](100) NULL,
	[VER_ID] [int] NULL,
	[Mand_Vorlage] [bit] NOT NULL,
	[Mand_aktiv] [bit] NOT NULL,
 CONSTRAINT [PK_Mandanten] PRIMARY KEY CLUSTERED 
(
	[Mand_ID] ASC
) ON [PRIMARY],
 CONSTRAINT [UQ_Mandanten_Datenbank] UNIQUE NONCLUSTERED 
(
	[Mand_Datenbank] ASC
) ON [PRIMARY]
) ON [PRIMARY]
GO
ALTER TABLE [dbo].[Mandanten] ADD  CONSTRAINT [DF_Mandanten_Mand_Vorlage]  DEFAULT ((0)) FOR [Mand_Vorlage]
GO
ALTER TABLE [dbo].[Mandanten] ADD  CONSTRAINT [DF_Mandanten_Mand_aktiv]  DEFAULT ((1)) FOR [Mand_aktiv]
GO
GO

-- ===== tabellen/PLZVorwahl.sql =====
USE [Zentraldateien]
GO
/****** Objekt:  Table [dbo].[PLZVorwahl]    Skriptdatum: 15.11.2026 16:09:00 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[PLZVorwahl](
	[PLZ_ID] [int] IDENTITY(1,1) NOT NULL,
	[VER_ID] [int] NULL,
	[PLZ_PLZ] [nvarchar](10) NULL,
	[PLZ_Ort] [nvarchar](50) NULL,
	[PLZ_Bundesland_Schlüssel] [nvarchar](2) NULL,
	[PLZ_Bundesland_Klartext] [nvarchar](25) NULL,
	[PLZ_Bezirk_Schlüssel] [nvarchar](3) NULL,
	[PLZ_Bezirk_Klartext] [nvarchar](50) NULL,
	[PLZ_Kreis_Schlüssel] [nvarchar](5) NULL,
	[PLZ_Kreis_Klartext] [nvarchar](50) NULL,
	[PLZ_Gemeinde_Schlüssel] [nvarchar](15) NULL,
	[PLZ_Gemeinde_Klartext] [nvarchar](50) NULL,
	[PLZ_Gemeindeteil_Schlüssel] [nvarchar](15) NULL,
	[PLZ_Tel_Vorwahl] [nvarchar](10) NULL,
	[PLZ_Straße] [nvarchar](50) NULL,
	[PLZ_Timestamp] [timestamp] NOT NULL,
 CONSTRAINT [PK_PLZVorwahl] PRIMARY KEY CLUSTERED 
(
	[PLZ_ID] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
) ON [PRIMARY]
GO
GO

-- ===== tabellen/QR_FormatInformation.sql =====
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
GO

-- ===== tabellen/QR_Generator_Polynomial.sql =====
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
GO

-- ===== tabellen/QR_Versionen.sql =====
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
GO

-- ===== tabellen/QR_Versionen_Eckdaten.sql =====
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
GO

-- ===== tabellen/QR_Versionsinformationen.sql =====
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
GO

-- ===== tabellen/Qualifikationen.sql =====
USE [Zentraldateien]
GO
/****** Objekt:  Table [dbo].[Qualifikationen]    Skriptdatum: 15.11.2026 16:09:00 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[Qualifikationen](
	[ZQF_ID] [int] IDENTITY(1,1) NOT NULL,
	[ZQF_Hash_Person] [varbinary](50) NULL,
	[ZQF_Hash_Person_ohne_Vorname] [varbinary](50) NULL,
	[ZQF_Hash_Person_nur_Namen] [varbinary](50) NULL,
	[VER_ID] [int] NOT NULL,
	[Benutzer_ID] [int] NOT NULL,
	[QF_ID] [int] NOT NULL,
	[Pers_ID] [int] NOT NULL,
	[PersFZ_ID] [int] NOT NULL,
	[QF_Status] [int] NOT NULL,
	[QF_Art] [int] NOT NULL,
	[QF_beschränkte_Gültigkeit] [bit] NOT NULL,
	[QF_gültig_von] [datetime] NULL,
	[QF_gültig_bis] [datetime] NULL,
	[QF_Stufe] [int] NOT NULL,
	[QF_Hinweistext] [nvarchar](255) NULL,
	[QF_Anlagedatum] [datetime] NULL,
	[QF_angelegt_durch] [nvarchar](100) NULL,
	[QF_Letzte_Änderung] [datetime] NULL,
	[QF_geändert_durch] [nvarchar](100) NULL,
	[ZQF_Timestamp] [timestamp] NOT NULL,
 CONSTRAINT [PK_Qualifikationen] PRIMARY KEY CLUSTERED 
(
	[ZQF_ID] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
) ON [PRIMARY]
GO
ALTER TABLE [dbo].[Qualifikationen] ADD  CONSTRAINT [DF_QF_VER_ID]  DEFAULT ((0)) FOR [VER_ID]
GO
ALTER TABLE [dbo].[Qualifikationen] ADD  CONSTRAINT [DF_Benutzer_ID]  DEFAULT ((0)) FOR [Benutzer_ID]
GO
ALTER TABLE [dbo].[Qualifikationen] ADD  CONSTRAINT [DF_QF_ID]  DEFAULT ((0)) FOR [QF_ID]
GO
ALTER TABLE [dbo].[Qualifikationen] ADD  CONSTRAINT [DF_PersFZ_ID]  DEFAULT ((0)) FOR [PersFZ_ID]
GO
ALTER TABLE [dbo].[Qualifikationen] ADD  CONSTRAINT [DF_QF_Status]  DEFAULT ((0)) FOR [QF_Status]
GO
ALTER TABLE [dbo].[Qualifikationen] ADD  CONSTRAINT [DF_QF_beschränkte_Gültigkeit]  DEFAULT ((0)) FOR [QF_beschränkte_Gültigkeit]
GO
ALTER TABLE [dbo].[Qualifikationen] ADD  CONSTRAINT [DF_QF_Stufe]  DEFAULT ((0)) FOR [QF_Stufe]
GO
GO

-- ===== tabellen/Rechnungen.sql =====
USE [Zentraldateien]
GO
/****** Objekt:  Table [dbo].[Rechnungen]    Skriptdatum: 15.11.2026 16:09:00 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[Rechnungen](
	[Re_ID] [int] IDENTITY(1,1) NOT NULL,
	[VER_ID] [int] NULL,
	[Re_Datum] [datetime] NULL,
	[Re_Nummer] [nvarchar](10) NULL,
	[Re_abgeschickt] [bit] NOT NULL,
	[Re_bezahlt] [bit] NOT NULL,
	[Re_Zusatztext] [nvarchar](max) NULL,
	[Re_Anlagedatum] [datetime] NULL,
	[Re_angelegt_durch] [nvarchar](100) NULL,
	[Re_Letzte_Änderung] [datetime] NULL,
	[Re_geändert_durch] [nvarchar](100) NULL,
	[Re_Timestamp] [timestamp] NOT NULL,
 CONSTRAINT [PK_Rechnungen] PRIMARY KEY CLUSTERED 
(
	[Re_ID] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
) ON [PRIMARY] TEXTIMAGE_ON [PRIMARY]
GO
ALTER TABLE [dbo].[Rechnungen] ADD  CONSTRAINT [DF_Rechnungen_Re_abgeschickt]  DEFAULT ((0)) FOR [Re_abgeschickt]
GO
ALTER TABLE [dbo].[Rechnungen] ADD  CONSTRAINT [DF_Rechnungen_Re_bezahlt]  DEFAULT ((0)) FOR [Re_bezahlt]
GO
GO

-- ===== tabellen/Verbände.sql =====
USE [Zentraldateien]
GO
/****** Objekt:  Table [dbo].[Verband]    Skriptdatum: 15.11.2026 16:09:00 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[Verbände](
	[VER_ID] [int] IDENTITY(1,1) NOT NULL,
	[VER_Name] [nvarchar](50) NULL,
	[VER_Kürzel] [nvarchar](5) NULL,
	[VER_Homepage] [nvarchar](100) NULL,
	[VER_Zusatz] [nvarchar](max) NULL,
	[VER_Anlagedatum] [datetime] NULL,
	[VER_Datenbankabrechnung] [bit] NOT NULL,
	[VER_Datenbank] [nvarchar](25) NULL,
	[VER_Ansprechpartner_Datenbank] [nvarchar](100) NULL,
	[VER_angelegt_durch] [nvarchar](100) NULL,
	[VER_Letzte_Änderung] [datetime] NULL,
	[VER_geändert_durch] [nvarchar](100) NULL,
	[VER_Online_URL] [nvarchar](255) NULL,
	[VER_App_anzeigen] [bit] NOT NULL,
	[VER_Timestamp] [timestamp] NULL,
 CONSTRAINT [PK_VER] PRIMARY KEY CLUSTERED 
(
	[VER_ID] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
) ON [PRIMARY] TEXTIMAGE_ON [PRIMARY]
GO
ALTER TABLE [dbo].[Verbände] ADD  CONSTRAINT [DF_VER_VER_Datenbankabrechnung]  DEFAULT ((0)) FOR [VER_Datenbankabrechnung]
GO
ALTER TABLE [dbo].[Verbände] ADD  CONSTRAINT [DF_VER_VER_App_anzeigen]  DEFAULT ((0)) FOR [VER_App_anzeigen]
GO
GO

-- ===== tabellen/Vornamen.sql =====
USE [Zentraldateien]
GO
/****** Objekt:  Table [dbo].[Vornamen]    Skriptdatum: 15.11.2026 16:09:00 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[Vornamen](
	[VN_ID] [int] IDENTITY(1,1) NOT NULL,
	[VN_Vorname] [nvarchar](50) NULL,
	[VN_Geschlecht] [nvarchar](20) NULL,
 CONSTRAINT [PK_Vornamen] PRIMARY KEY CLUSTERED 
(
	[VN_ID] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
) ON [PRIMARY]
GO
GO

-- ===== prozeduren/Benutzer_Emailadressen.sql =====
USE [Zentraldateien]
GO
/****** Objekt:  StoredProcedure [dbo].[Benutzer_Emailadressen]    für Munus auf die Tabelle Mandanten umgestellt ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
 
CREATE PROCEDURE [dbo].[Benutzer_Emailadressen]

AS

BEGIN

SET NOCOUNT ON

-- Aktive Benutzer aller angeschlossenen Datenbanken mit E-Mail-Adresse
DECLARE @SQL nvarchar(MAX) = N''

SELECT	@SQL = @SQL + CASE WHEN @SQL = N'' THEN N'' ELSE N' UNION ' END +
		N'SELECT Benutzer_Nachname, Benutzer_Vorname, Benutzer_Emailadresse, ' +
		N'CONVERT(nvarchar(100), ' + QUOTENAME(ISNULL(Mand_Bezeichnung, Mand_Datenbank), '''') + N') AS Verband ' +
		N'FROM ' + QUOTENAME(Mand_Datenbank) + N'.dbo.Benutzer WHERE Benutzer_inaktiv = 0'
FROM	[dbo].[Mandanten]
WHERE	Mand_aktiv = 1
ORDER BY Mand_ID

IF @SQL = N''
	RETURN

SET @SQL = @SQL + N' ORDER BY Benutzer_Nachname, Benutzer_Vorname'
EXEC sp_executesql @SQL

END
GO
GO

-- ===== prozeduren/Benutzer_aufrufen.sql =====
USE [Zentraldateien]
GO
/****** Objekt:  StoredProcedure [dbo].[Benutzer_aufrufen]    Skriptdatum: 15.11.2026 16:09:00 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

 
CREATE PROCEDURE [dbo].[Benutzer_aufrufen]

	@intVER_ID				int				= NULL,
	@intBenutzer_ID			int				= NULL,
	@strBenutzer_Klartext	nvarchar(100)	= NULL,
	@dTimestamp				nvarchar(20)	= NULL


AS

BEGIN

SELECT			LogSys_ID, LogSys_Art, LogSys_Art_Klartext, VER_Name, LogSys_Benutzer_ID,
				LogSys_Benutzer_Klartext, LogSys_Zusatztext, LogSys_Timestamp

FROM			LogSys LS

				LEFT OUTER JOIN
				Verbände G	ON	LS.LogSys_VER_ID = G.VER_ID

WHERE			(LogSys_Benutzer_ID = @intBenutzer_ID OR @intBenutzer_ID IS NULL)
			AND	(LogSys_VER_ID = @intVER_ID OR @intVER_ID IS NULL)
			AND	(LogSys_Benutzer_Klartext = @strBenutzer_Klartext OR @strBenutzer_Klartext IS NULL)
			AND	(CONVERT(date, LogSys_Timestamp) = @dTimestamp OR @dTimestamp IS NULL)


ORDER BY		LogSys_ID


END

GO
GO

-- ===== prozeduren/Benutzer_kopieren.sql =====
USE [Zentraldateien]
GO
/****** Objekt:  StoredProcedure [dbo].[Benutzer_kopieren]    Skriptdatum: 15.11.2026 16:09:00 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

 
CREATE PROCEDURE [dbo].[Benutzer_kopieren]

@strVER_Quelle				nvarchar(50)	= NULL,
@strVER_Ziel				nvarchar(50)	= NULL,
@strBenutzer_ID_Quelle		int				= 0


AS


DECLARE @SQL nvarchar(Max)
DECLARE	@Parameter nvarchar(4000)
DECLARE	@debug bit = 0



SELECT @SQL = 'INSERT INTO ' + QUOTENAME(@strVER_Ziel) + '.[dbo].[Benutzer]
				
				(	VER_ID,
					Benutzer_Vorname,
					Benutzer_Nachname,
					Benutzer_Funktion,
					Benutzer_Emailadresse,
					Benutzer_Vorwahl,
					Benutzer_Rufnummer,
					Benutzer_Durchwahl,
					Benutzer_Vorwahl_Fax,
					Benutzer_Rufnummer_Fax,
					Benutzer_Durchwahl_Fax,
					Benutzer_Ort,
					Benutzer_Systemname,
					Benutzer_Computername,
					Benutzer_Kennwort,
					Benutzer_Komplettliste,
					Benutzer_Newsletter,
					Benutzer_Geburtstagsmail,
					Benutzer_Berechtigungen_setzen,
					Benutzer_Katalogverwaltung,
					Benutzer_Entwickler,
					Benutzer_Datenimport,
					Benutzer_Onlinerecht,
					Benutzer_Freizeitdokumente,
					Benutzer_Freizeitfinanzen,
					Benutzer_Teilnehmergebühren,
					Benutzer_Kassierer,
					Benutzer_Buchhaltungsdaten_sehen,
					Benutzer_Buchhaltungsdaten_schreiben,
					Benutzer_Buchungskonten_schreiben,
					Benutzer_Vorortanmeldung,
					Benutzer_Datenänderung,
					Benutzer_Datenlöschung,
					Benutzer_Emailversand_über_DB,
					Benutzer_Log_anzeigen,
					Benutzer_Adressexport,
					Benutzer_Führungszeugnis_sehen,
					Benutzer_Führungszeugnis_schreiben,
					Benutzer_Führungszeugnis_email,
					Benutzer_Abrechnungsdaten_sehen,
					Benutzer_Abrechnungsdaten_schreiben,
					Benutzer_Programmpfad,
					Benutzer_Speicherpfad,
					Benutzer_inaktiv,
					Benutzer_Anlagedatum,
					Benutzer_angelegt_durch,
					Benutzer_Letzte_Änderung,
					Benutzer_geändert_durch
					
				)
				
				SELECT	VER_ID,
						Benutzer_Vorname,
						Benutzer_Nachname,
						Benutzer_Funktion,
						Benutzer_Emailadresse,
						Benutzer_Vorwahl,
						Benutzer_Rufnummer,
						Benutzer_Durchwahl,
						Benutzer_Vorwahl_Fax,
						Benutzer_Rufnummer_Fax,
						Benutzer_Durchwahl_Fax,
						Benutzer_Ort,
						Benutzer_Systemname,
						Benutzer_Computername,
						Benutzer_Kennwort,
						Benutzer_Komplettliste,
						Benutzer_Newsletter,
						Benutzer_Geburtstagsmail,
						Benutzer_Berechtigungen_setzen,
						Benutzer_Katalogverwaltung,
						Benutzer_Entwickler,
						Benutzer_Datenimport,
						Benutzer_Onlinerecht,
						Benutzer_Freizeitdokumente,
						Benutzer_Freizeitfinanzen,
						Benutzer_Teilnehmergebühren,
						Benutzer_Kassierer,
						Benutzer_Buchhaltungsdaten_sehen,
						Benutzer_Buchhaltungsdaten_schreiben,
						Benutzer_Buchungskonten_schreiben,
						Benutzer_Vorortanmeldung,
						Benutzer_Datenänderung,
						Benutzer_Datenlöschung,
						Benutzer_Emailversand_über_DB,
						Benutzer_Log_anzeigen,
						Benutzer_Adressexport,
						Benutzer_Führungszeugnis_sehen,
						Benutzer_Führungszeugnis_schreiben,
						Benutzer_Führungszeugnis_email,
						Benutzer_Abrechnungsdaten_sehen,
						Benutzer_Abrechnungsdaten_schreiben,
						Benutzer_Programmpfad,
						Benutzer_Speicherpfad,
						Benutzer_inaktiv,
						Benutzer_Anlagedatum,
						NULL,	-- IDs gelten nur in der Quelldatenbank
						Benutzer_Letzte_Änderung,
						NULL

				FROM	' + QUOTENAME(@strVER_Quelle) + '.[dbo].[Benutzer]

				WHERE	Benutzer_ID = ' + CONVERT(NVARCHAR, @strBenutzer_ID_Quelle)



If @debug = 1
   Print @SQL


EXEC sp_executesql @SQL


RETURN


GO
GO

-- ===== prozeduren/Codezeilen.sql =====
USE [Zentraldateien]
GO
/****** Objekt:  StoredProcedure [dbo].[Codezeilen]    Skriptdatum: 15.11.2026 16:09:00 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

 
CREATE PROCEDURE [dbo].[Codezeilen]

AS

BEGIN


SELECT	SUM(lines_ofcode) AS  Codezeilen

FROM	(	SELECT	t.sp_name, sum(t.lines_of_code) - 1 as lines_ofcode, t.type_desc
			FROM	(	SELECT	o.name as sp_name, 
								(len(c.text) - len(replace(c.text, char(10), ''))) as lines_of_code,
								CASE	WHEN o.xtype = 'P' THEN 'Stored Procedure'
										WHEN o.xtype in ('FN', 'IF', 'TF') THEN 'Function'
										END as type_desc
						FROM	sysobjects o
								
								inner join 
								syscomments c	ON c.id = o.id
						WHERE		o.xtype in ('P', 'FN', 'IF', 'TF')
								AND	o.category = 0
								AND	o.name not in ('fn_diagramobjects', 'sp_alterdiagram', 'sp_creatediagram', 'sp_dropdiagram', 'sp_helpdiagramdefinition', 'sp_helpdiagrams', 'sp_renamediagram', 'sp_upgraddiagrams', 'sysdiagrams')
					) t
			GROUP BY t.sp_name, t.type_desc

		) AS ZR


SELECT	t.sp_name, sum(t.lines_of_code) - 1 as lines_ofcode, t.type_desc
FROM	(	SELECT	o.name as sp_name, 
					(len(c.text) - len(replace(c.text, char(10), ''))) as lines_of_code,
					CASE	WHEN o.xtype = 'P' THEN 'Stored Procedure'
							WHEN o.xtype in ('FN', 'IF', 'TF') THEN 'Function'
							END as type_desc
			FROM	sysobjects o
								
					inner join 
					syscomments c	ON c.id = o.id
			WHERE		o.xtype in ('P', 'FN', 'IF', 'TF')
					AND	o.category = 0
					AND	o.name not in ('fn_diagramobjects', 'sp_alterdiagram', 'sp_creatediagram', 'sp_dropdiagram', 'sp_helpdiagramdefinition', 'sp_helpdiagrams', 'sp_renamediagram', 'sp_upgraddiagrams', 'sysdiagrams')
		) t

GROUP BY t.sp_name, t.type_desc




END

GO
GO

-- ===== prozeduren/Datenbanken_offline.sql =====
USE [Zentraldateien]
GO
/****** Objekt:  StoredProcedure [dbo].[Datenbanken_offline]    Skriptdatum: 15.11.2026 16:09:00 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
 
CREATE PROCEDURE [dbo].[Datenbanken_offline]

AS

BEGIN


ALTER DATABASE [Zentraldateien] SET OFFLINE WITH
ROLLBACK IMMEDIATE


END
GO
GO

-- ===== prozeduren/Kopfzeile_Änderungen.sql =====
USE [Zentraldateien]
GO
/****** Objekt:  StoredProcedure [dbo].[Kopfzeile_Änderungen]    Skriptdatum: 15.11.2026 16:09:00 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
 
CREATE PROCEDURE [dbo].[Kopfzeile_Änderungen]

AS

BEGIN



SELECT 0 AS Temp


END
GO
GO

-- ===== prozeduren/Kopfzeile_Änderungen_alle_User_neu.sql =====
USE [Zentraldateien]
GO
/****** Objekt:  StoredProcedure [dbo].[Kopfzeile_Änderungen_alle_User_neu]    Skriptdatum: 15.11.2026 16:09:00 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
 
CREATE PROCEDURE [dbo].[Kopfzeile_Änderungen_alle_User_neu]

AS

BEGIN









SELECT 0 AS Temp


END
GO
GO

-- ===== prozeduren/Neue_Datensätze_anzeigen.sql =====
USE [Zentraldateien]
GO
/****** Objekt:  StoredProcedure [dbo].[Neue_Datensätze_anzeigen]    für Munus auf die Tabelle Mandanten umgestellt ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
 
CREATE PROCEDURE [dbo].[Neue_Datensätze_anzeigen]

@dStartdatum	datetime	= NULL

-- Anzahl der seit @dStartdatum geänderten Datensätze je Tabelle, eine Zeile je aktiver Datenbank

AS

BEGIN

SET NOCOUNT ON

IF	@dStartdatum IS NULL
	SET @dStartdatum = GETDATE()-1

DECLARE @strDB			nvarchar(260)
DECLARE @strBezeichnung	nvarchar(100)
DECLARE @SQL			nvarchar(MAX) = N''

DECLARE curMandanten CURSOR LOCAL FAST_FORWARD FOR
	SELECT QUOTENAME(Mand_Datenbank), ISNULL(Mand_Bezeichnung, Mand_Datenbank) FROM [dbo].[Mandanten] WHERE Mand_aktiv = 1 ORDER BY Mand_ID

OPEN curMandanten
FETCH NEXT FROM curMandanten INTO @strDB, @strBezeichnung
WHILE @@FETCH_STATUS = 0
	BEGIN
	SET @SQL = @SQL + CASE WHEN @SQL = N'' THEN N'' ELSE N' UNION ALL ' END +
		N'SELECT CONVERT(nvarchar(100), ' + QUOTENAME(@strBezeichnung, '''') + N') AS Verband, ' +
		CONCAT_WS(CONVERT(nvarchar(MAX), N', '),
		N'(SELECT COUNT(*) FROM ' + @strDB + N'.dbo.[Adressen] WHERE Adr_Letzte_Änderung >= @Start) AS Adressen',
		N'(SELECT COUNT(*) FROM ' + @strDB + N'.dbo.[Benutzer] WHERE Benutzer_Letzte_Änderung >= @Start) AS Benutzer',
		N'(SELECT COUNT(*) FROM ' + @strDB + N'.dbo.[Jugendringe] WHERE JUR_Letzte_Änderung >= @Start) AS Jugendringe',
		N'(SELECT COUNT(*) FROM ' + @strDB + N'.dbo.[Buchungen] WHERE BU_Letzte_Änderung >= @Start) AS Buchungen',
		N'(SELECT COUNT(*) FROM ' + @strDB + N'.dbo.[Emailadressen] WHERE Email_Letzte_Änderung >= @Start) AS Emailadressen',
		N'(SELECT COUNT(*) FROM ' + @strDB + N'.dbo.[Freizeiten] WHERE FZ_Letzte_Änderung >= @Start) AS Freizeiten',
		N'(SELECT COUNT(*) FROM ' + @strDB + N'.dbo.[Freizeitoptionen] WHERE FZO_Letzte_Änderung >= @Start) AS Freizeitoptionen',
		N'(SELECT COUNT(*) FROM ' + @strDB + N'.dbo.[Führungszeugnisse] WHERE FÜZ_Letzte_Änderung >= @Start) AS Führungszeugnisse',
		N'(SELECT COUNT(*) FROM ' + @strDB + N'.dbo.[Gemeinden] WHERE Gmd_Letzte_Änderung >= @Start) AS Gemeinden',
		N'(SELECT COUNT(*) FROM ' + @strDB + N'.dbo.[GmdJUR] WHERE GmdJUR_Letzte_Änderung >= @Start) AS GmdJUR',
		N'(SELECT COUNT(*) FROM ' + @strDB + N'.dbo.[Konten] WHERE Kto_Letzte_Änderung >= @Start) AS Konten',
		N'(SELECT COUNT(*) FROM ' + @strDB + N'.dbo.[LogFüz] WHERE LogFüz_Datum >= @Start) AS LogFüz',
		N'(SELECT COUNT(*) FROM ' + @strDB + N'.dbo.[LogPersFZ] WHERE LogPersFZ_Datum >= @Start) AS LogPersFZ',
		N'(SELECT COUNT(*) FROM ' + @strDB + N'.dbo.[Newsletter] WHERE NL_Letzte_Änderung >= @Start) AS Newsletter',
		N'(SELECT COUNT(*) FROM ' + @strDB + N'.dbo.[NLA_XML] WHERE NLA_Anlagedatum >= @Start) AS NLA_XML',
		N'(SELECT COUNT(*) FROM ' + @strDB + N'.dbo.[NLS_XML] WHERE NLS_Datum >= @Start) AS NLS_XML',
		N'(SELECT COUNT(*) FROM ' + @strDB + N'.dbo.[PersAdr] WHERE PersAdr_Letzte_Änderung >= @Start) AS PersAdr',
		N'(SELECT COUNT(*) FROM ' + @strDB + N'.dbo.[PersJUR] WHERE PersJUR_Letzte_Änderung >= @Start) AS PersJUR',
		N'(SELECT COUNT(*) FROM ' + @strDB + N'.dbo.[PersEmail] WHERE PersEmail_Letzte_Änderung >= @Start) AS PersEmail',
		N'(SELECT COUNT(*) FROM ' + @strDB + N'.dbo.[PersFZ] WHERE PersFZ_Letzte_Änderung >= @Start) AS PersFZ',
		N'(SELECT COUNT(*) FROM ' + @strDB + N'.dbo.[PersFZRes] WHERE PersFZRes_Letzte_Änderung >= @Start) AS PersFZRes',
		N'(SELECT COUNT(*) FROM ' + @strDB + N'.dbo.[PersVER] WHERE PersVER_Letzte_Änderung >= @Start) AS PersVER',
		N'(SELECT COUNT(*) FROM ' + @strDB + N'.dbo.[PersGmd] WHERE PersGmd_Letzte_Änderung >= @Start) AS PersGmd',
		N'(SELECT COUNT(*) FROM ' + @strDB + N'.dbo.[PersGmd_XML] WHERE GM_importiert_am >= @Start) AS PersGmd_XML',
		N'(SELECT COUNT(*) FROM ' + @strDB + N'.dbo.[PersKto] WHERE PersKto_Letzte_Änderung >= @Start) AS PersKto',
		N'(SELECT COUNT(*) FROM ' + @strDB + N'.dbo.[Personen] WHERE Pers_Letzte_Änderung >= @Start) AS Personen',
		N'(SELECT COUNT(*) FROM ' + @strDB + N'.dbo.[PersTel] WHERE PersTel_Letzte_Änderung >= @Start) AS PersTel',
		N'(SELECT COUNT(*) FROM ' + @strDB + N'.dbo.[Ressourcen] WHERE Res_Letzte_Änderung >= @Start) AS Ressourcen',
		N'(SELECT COUNT(*) FROM ' + @strDB + N'.dbo.[Rufnummern] WHERE Tel_Letzte_Änderung >= @Start) AS Rufnummern',
		N'(SELECT COUNT(*) FROM ' + @strDB + N'.dbo.[TLA_XML] WHERE TLA_Datum >= @Start) AS TLA_XML',
		N'(SELECT COUNT(*) FROM ' + @strDB + N'.dbo.[Umsätze] WHERE Ums_Letzte_Änderung >= @Start) AS Umsätze',
		N'(SELECT COUNT(*) FROM ' + @strDB + N'.dbo.[XML] WHERE XML_Letzte_Änderung >= @Start) AS [XML]')
	FETCH NEXT FROM curMandanten INTO @strDB, @strBezeichnung
	END
CLOSE curMandanten
DEALLOCATE curMandanten

IF @SQL <> N''
	EXEC sp_executesql @SQL, N'@Start datetime', @Start = @dStartdatum

END
GO
GO

-- ===== prozeduren/Prod_Insert_Buchungsart_Zentral.sql =====
USE [Zentraldateien]
GO
/****** Objekt:  StoredProcedure [dbo].[Prod_Insert_Buchungsart_Zentral]    für Munus auf die Tabelle Mandanten umgestellt ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

 
CREATE PROCEDURE [dbo].[Prod_Insert_Buchungsart_Zentral]

	@intBUA_ID					int				= NULL,
	@strBUA_Titel				nvarchar(50)	= NULL,
	@intBUA_Wert				int				= 0,
	@bBUA_PersFZ				bit				= 0,
	@bBUA_PersFZ_manuell		bit				= 0,
	@bBUA_PersFZ_Storno			bit				= 0,
	@intBUA_PersFZ_Zielgruppe	int				= 0,
	@bBUA_pro_PersFZ			bit				= 0,
	@bBUA_Titelübernahme		bit				= 0,
	@bBUA_FZ					bit				= 0,
	@bBUA_JUR					bit				= 0,
	@bBUA_Pers					bit				= 0,
	@bBUA_Pers_Pflicht			bit				= 0,
	@bBUA_EÜR					bit				= 0,
	@bBUA_Spendenquittung		bit				= 0,
	@bBUA_Kostenvoranschlag		bit				= 0,
	@strBenutzername			nvarchar(100)	= NULL,
	@bRückgabeID				bit				= 1

-- Legt eine Buchungsart mit derselben BUA_ID in allen aktiven Datenbanken an
-- (eine vorhandene Buchungsart mit dieser ID wird ersetzt).

AS

SET NOCOUNT ON

DECLARE @strDatenbank	sysname
DECLARE @SQL			nvarchar(MAX)
DECLARE @Parameter		nvarchar(4000) =
		N'@ID int, @Titel nvarchar(50), @Wert int, @PersFZ bit, @PersFZ_manuell bit, @PersFZ_Storno bit, @Zielgruppe int, ' +
		N'@pro_PersFZ bit, @Titelübernahme bit, @FZ bit, @JUR bit, @Pers bit, @Pers_Pflicht bit, @EÜR bit, @Spendenquittung bit, @Kostenvoranschlag bit'

DECLARE curMandanten CURSOR LOCAL FAST_FORWARD FOR
	SELECT Mand_Datenbank FROM [dbo].[Mandanten] WHERE Mand_aktiv = 1 ORDER BY Mand_ID

OPEN curMandanten
FETCH NEXT FROM curMandanten INTO @strDatenbank
WHILE @@FETCH_STATUS = 0
	BEGIN
	SET @SQL = N'DELETE FROM ' + QUOTENAME(@strDatenbank) + N'.dbo.Buchungsart WHERE BUA_ID = @ID; ' +
			   N'INSERT INTO ' + QUOTENAME(@strDatenbank) + N'.dbo.Buchungsart ' +
			   N'(BUA_ID, BUA_Titel, BUA_Wert, BUA_PersFZ, BUA_PersFZ_manuell, BUA_PersFZ_Storno, BUA_PersFZ_Zielgruppe, BUA_pro_PersFZ, ' +
			   N'BUA_Titelübernahme, BUA_FZ, BUA_JUR, BUA_Pers, BUA_Pers_Pflicht, BUA_EÜR, BUA_Spendenquittung, BUA_Kostenvoranschlag) ' +
			   N'VALUES (@ID, @Titel, @Wert, @PersFZ, @PersFZ_manuell, @PersFZ_Storno, @Zielgruppe, @pro_PersFZ, ' +
			   N'@Titelübernahme, @FZ, @JUR, @Pers, @Pers_Pflicht, @EÜR, @Spendenquittung, @Kostenvoranschlag)'
	EXEC sp_executesql @SQL, @Parameter,
					   @ID = @intBUA_ID, @Titel = @strBUA_Titel, @Wert = @intBUA_Wert, @PersFZ = @bBUA_PersFZ,
					   @PersFZ_manuell = @bBUA_PersFZ_manuell, @PersFZ_Storno = @bBUA_PersFZ_Storno,
					   @Zielgruppe = @intBUA_PersFZ_Zielgruppe, @pro_PersFZ = @bBUA_pro_PersFZ,
					   @Titelübernahme = @bBUA_Titelübernahme, @FZ = @bBUA_FZ, @JUR = @bBUA_JUR, @Pers = @bBUA_Pers,
					   @Pers_Pflicht = @bBUA_Pers_Pflicht, @EÜR = @bBUA_EÜR, @Spendenquittung = @bBUA_Spendenquittung,
					   @Kostenvoranschlag = @bBUA_Kostenvoranschlag
	FETCH NEXT FROM curMandanten INTO @strDatenbank
	END
CLOSE curMandanten
DEALLOCATE curMandanten

IF @bRückgabeID = 1
	SELECT @intBUA_ID AS BUA_ID

RETURN

GO
GO

-- ===== prozeduren/Prod_Insert_Versionsnummer_Zentral.sql =====
USE [Zentraldateien]
GO
/****** Objekt:  StoredProcedure [dbo].[Prod_Insert_Versionsnummer_Zentral]    für Munus auf die Tabelle Mandanten umgestellt ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

 
CREATE PROCEDURE [dbo].[Prod_Insert_Versionsnummer_Zentral]

	@intVersion_Nr					int				= NULL,
	@strVersionsdatum				nvarchar(10)

-- Überträgt eine Versionsnummer samt Änderungstext aus der Vorlage-Datenbank
-- (Mandanten.Mand_Vorlage = 1) in alle übrigen aktiven Datenbanken.

AS

SET NOCOUNT ON

DECLARE @strVorlage		sysname
DECLARE @strDatenbank	sysname
DECLARE @strZusatz		nvarchar(4000)
DECLARE @SQL			nvarchar(MAX)

SELECT	TOP 1 @strVorlage = Mand_Datenbank
FROM	[dbo].[Mandanten]
WHERE	Mand_Vorlage = 1 AND Mand_aktiv = 1
ORDER BY Mand_ID

IF @strVorlage IS NULL
	BEGIN
	RAISERROR(N'In der Tabelle Mandanten ist keine Vorlage-Datenbank (Mand_Vorlage = 1) eingetragen.', 16, 1)
	RETURN
	END

SET @SQL = N'SELECT @Zusatz = Version_Zusatz FROM ' + QUOTENAME(@strVorlage) + N'.dbo.Version WHERE Version_Nr = @Nr'
EXEC sp_executesql @SQL, N'@Nr int, @Zusatz nvarchar(4000) OUTPUT', @Nr = @intVersion_Nr, @Zusatz = @strZusatz OUTPUT

DECLARE curMandanten CURSOR LOCAL FAST_FORWARD FOR
	SELECT Mand_Datenbank FROM [dbo].[Mandanten] WHERE Mand_aktiv = 1 AND Mand_Datenbank <> @strVorlage ORDER BY Mand_ID

OPEN curMandanten
FETCH NEXT FROM curMandanten INTO @strDatenbank
WHILE @@FETCH_STATUS = 0
	BEGIN
	SET @SQL = N'DELETE FROM ' + QUOTENAME(@strDatenbank) + N'.dbo.Version WHERE Version_Nr = @Nr; ' +
			   N'INSERT INTO ' + QUOTENAME(@strDatenbank) + N'.dbo.Version (Version_Nr, Version_Datum, Version_Zusatz) VALUES (@Nr, @Datum, @Zusatz)'
	EXEC sp_executesql @SQL, N'@Nr int, @Datum nvarchar(10), @Zusatz nvarchar(4000)',
					   @Nr = @intVersion_Nr, @Datum = @strVersionsdatum, @Zusatz = @strZusatz
	FETCH NEXT FROM curMandanten INTO @strDatenbank
	END
CLOSE curMandanten
DEALLOCATE curMandanten

RETURN

GO
GO

-- ===== prozeduren/Prod_Insert_Vorname.sql =====
USE [Zentraldateien]
GO
/****** Objekt:  StoredProcedure [dbo].[Prod_Insert_Vorname]    Skriptdatum: 15.11.2026 16:09:00 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO



CREATE PROCEDURE [dbo].[Prod_Insert_Vorname] 
           
		@strVN_Vorname			nvarchar(50)	= NULL,
		@strVN_Geschlecht		nvarchar(20)	= NULL
		

AS



SET NOCOUNT ON


DECLARE @intVN_ID int


INSERT INTO [Zentraldateien].[dbo].[Vornamen]
					
			(	VN_Vorname,
				VN_Geschlecht
			)
     
	 	 VALUES

			(	@strVN_Vorname,
				@strVN_Geschlecht
			
			)
				
				
				

-- Jetzt die ID holen
SET @intVN_ID = SCOPE_IDENTITY();        


-- ID als Ausgabewert laden
SELECT @intVN_ID AS VN_ID



RETURN @intVN_ID


GO
GO

-- ===== prozeduren/Prod_Kopie_Katalogwerte_Zentral.sql =====
USE [Zentraldateien]
GO
/****** Objekt:  StoredProcedure [dbo].[Prod_Kopie_Katalogwerte_Zentral]    für Munus auf die Tabelle Mandanten umgestellt ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO



CREATE PROCEDURE [dbo].[Prod_Kopie_Katalogwerte_Zentral]

	@intKat_ID_Quelle			int				= NULL,
	@strBenutzername			nvarchar(100)	= NULL

-- Kopiert einen Katalogwert aus der Vorlage-Datenbank (Mandanten.Mand_Vorlage = 1)
-- in die Katalogwerte der Zentraldatei und gibt die neue Kat_ID zurück.

AS

SET NOCOUNT ON


DECLARE		@intKat_ID_Ziel			int
DECLARE		@intKat_Schlüssel		int
DECLARE		@intKat_Wert			int
DECLARE		@strKat_Kürzel			nvarchar(20)
DECLARE		@strKat_Klartext		nvarchar(255)
DECLARE		@strKat_Beschreibung	nvarchar(MAX)
DECLARE		@bKat_nicht_löschbar	bit
DECLARE		@strVorlage				sysname
DECLARE		@SQL					nvarchar(MAX)


SELECT	TOP 1 @strVorlage = Mand_Datenbank
FROM	[dbo].[Mandanten]
WHERE	Mand_Vorlage = 1 AND Mand_aktiv = 1
ORDER BY Mand_ID

IF @strVorlage IS NULL
	BEGIN
	RAISERROR(N'In der Tabelle Mandanten ist keine Vorlage-Datenbank (Mand_Vorlage = 1) eingetragen.', 16, 1)
	RETURN
	END


SET @SQL = N'SELECT @Schlüssel = Kat_Schlüssel, @Wert = Kat_Wert, @Kürzel = Kat_Kürzel, @Klartext = Kat_Klartext, ' +
		   N'@Beschreibung = Kat_Beschreibung, @nicht_löschbar = Kat_nicht_löschbar ' +
		   N'FROM ' + QUOTENAME(@strVorlage) + N'.dbo.Katalogwerte WHERE Kat_ID = @ID'
EXEC sp_executesql @SQL,
		N'@ID int, @Schlüssel int OUTPUT, @Wert int OUTPUT, @Kürzel nvarchar(20) OUTPUT, @Klartext nvarchar(255) OUTPUT, @Beschreibung nvarchar(MAX) OUTPUT, @nicht_löschbar bit OUTPUT',
		@ID = @intKat_ID_Quelle, @Schlüssel = @intKat_Schlüssel OUTPUT, @Wert = @intKat_Wert OUTPUT, @Kürzel = @strKat_Kürzel OUTPUT,
		@Klartext = @strKat_Klartext OUTPUT, @Beschreibung = @strKat_Beschreibung OUTPUT, @nicht_löschbar = @bKat_nicht_löschbar OUTPUT


INSERT INTO		[Zentraldateien].[dbo].[Katalogwerte]	
				
				(	Kat_Schlüssel, 
					Kat_Wert, 
					Kat_Kürzel, 
					Kat_Klartext, 
					Kat_Beschreibung, 
					Kat_nicht_löschbar, 
					Kat_Anlagedatum, 
					Kat_angelegt_durch, 
					Kat_Letzte_Änderung, 
					Kat_geändert_durch
				) 

VALUES			(	@intKat_Schlüssel, 
					@intKat_Wert, 
					@strKat_Kürzel, 
					@strKat_Klartext, 
					@strKat_Beschreibung, 
					ISNULL(@bKat_nicht_löschbar, 0), 
					CONVERT(DATE, GETDATE()), 
					@strBenutzername, 
					CONVERT(DATE, GETDATE()), 
					@strBenutzername
				)



SET @intKat_ID_Ziel = SCOPE_IDENTITY()

SELECT @intKat_ID_Ziel AS KAT_ID



RETURN


GO
GO

-- ===== prozeduren/Prod_Suche_offene_Zahlung.sql =====
USE [Zentraldateien]
GO
/****** Objekt:  StoredProcedure [dbo].[Prod_Suche_offene_Zahlung]    Skriptdatum: 15.11.2026 16:09:00 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO



CREATE PROCEDURE [dbo].[Prod_Suche_offene_Zahlung] 
           
		@büberfällige_Anzahlungen			bit				= NULL,
		@büberfällige_Restzahlungen			bit				= NULL,
		@bNur_Freizeiten					bit				= NULL,
		@bzukünftige_Freizeiten				bit				= NULL,
		@bTage_seit_Bestätigung				bit				= NULL,
		@intTage_seit_Bestätigung			int				= 0,
		@bTage_bis_FZ_Beginn				bit				= NULL,
		@intTage_bis_FZ_Beginn				int				= 0



AS

SET NOCOUNT ON

DECLARE @strFZ_Art					nvarchar(20)
DECLARE @büberfällige_Zahlungen		bit	= NULL



IF	@büberfällige_Anzahlungen	= 1 AND @büberfällige_Restzahlungen = 1
	BEGIN
	SET @büberfällige_Zahlungen = 1
	SET	@büberfällige_Anzahlungen = NULL
	SET @büberfällige_Restzahlungen = NULL
	END




SELECT *
FROM	(	SELECT	F.FZ_ID, FZ_Art, FZ_Ort, FZ_Beginn, FZ_Titel, PFZ.PersFZ_ID, PersFZ_Status_Person, 
					PersFZ_Zahlung_angemahnt, PersFZ_Datum_Mahnung, P.Pers_ID, Pers_Nachname, Pers_Vorname, 

					(ISNULL(TN_Gebühren, 0) + ISNULL(TN_Gebühren_Extra, 0) + ISNULL(Rabatt, 0) - ISNULL(Bezahlter_Betrag, 0)) AS Offene_Restzahlung,

					CASE	WHEN (	((DATEDIFF(dd, PersFZ_Anmeldedatum, { fn NOW() }) > 30) 
								OR	(DATEDIFF(dd, PersFZ_Anmeldedatum, FZ_Beginn) < 30))
								AND PersFZ_Status_Person <> 'Mitarbeiter'
								AND	(CASE	WHEN ((FZ_Preis - Rabatt) < FZ_Anzahlung)
											THEN ISNULL(FZ_Preis, 0) - ISNULL(Rabatt, 0) - ISNULL(Bezahlter_Betrag, 0)
											ELSE ISNULL(FZ_Anzahlung, 0) - ISNULL(Bezahlter_Betrag, 0) END) > 0)
							THEN - 1 
							ELSE 0 
							END AS Offene_Anzahlungen, 

	  				CASE	WHEN (DATEDIFF(dd, { fn NOW() }, FZ_Beginn) < 14) AND ((ISNULL(TN_Gebühren, 0) + ISNULL(TN_Gebühren_Extra, 0) + ISNULL(Rabatt, 0) - ISNULL(Bezahlter_Betrag, 0)) > 0) 
							THEN - 1 
							ELSE 0 
							END AS Offene_Restzahlungen,

				DATEDIFF(dd, { fn NOW() }, FZ_Beginn) AS Tage_bis_Freizeitbeginn,
				DATEDIFF(dd, PersFZ_Anmeldedatum, { fn NOW() }) AS Tage_seit_Anmeldung, 
				DATEDIFF(dd, PersFZ_Teilnahmebestätigung_Datum, { fn NOW() }) AS Tage_seit_Bestätigung,
				CASE WHEN (DATEDIFF(dd, FZ_Beginn, { fn NOW() })) > 1 THEN - 1 ELSE 0 END AS Freizeitbeginn_in_Vergangenheit,
				@büberfällige_Zahlungen AS büberfällige_Zahlungen, @büberfällige_Anzahlungen AS büberfällige_Anzahlungen, @büberfällige_Restzahlungen as büberfällige_Restzahlungen


		FROM		PersFZ PFZ

					INNER JOIN 
					Personen P ON P.Pers_ID = PFZ.Pers_ID 
			
					INNER JOIN
					Freizeiten F ON F.FZ_ID = PFZ.FZ_ID
	
					LEFT OUTER JOIN
					(	SELECT		PersFZ_ID, SUM(BU_Betrag) AS Bezahlter_Betrag
						FROM		Buchungen
						WHERE		BUA_ID IN (11, 111)
						GROUP BY	PersFZ_ID) AS BB ON BB.PersFZ_ID = PFZ.PersFZ_ID

					LEFT OUTER JOIN
					(	SELECT		PersFZ_ID, SUM(BU_Betrag) AS TN_Gebühren
						FROM		Buchungen
						WHERE		BUA_ID IN (51, 54)
						GROUP BY	PersFZ_ID) AS TNG ON TNG.PersFZ_ID = PFZ.PersFZ_ID

					LEFT OUTER JOIN
					(	SELECT		PersFZ_ID, SUM(BU_Betrag) AS TN_Gebühren_Extra
						FROM		Buchungen
						WHERE		BUA_ID IN (52, 55)
						GROUP BY	PersFZ_ID) AS TNGE ON TNGE.PersFZ_ID = PFZ.PersFZ_ID

					LEFT OUTER JOIN
					(	SELECT		PersFZ_ID, SUM(BU_Betrag) AS Rabatt
						FROM		Buchungen
						WHERE		BUA_ID > 150
						GROUP BY	PersFZ_ID) AS RA ON RA.PersFZ_ID = PFZ.PersFZ_ID

					-- Obligatorische Bedingungen
		WHERE			PersFZ_Absage = 0
					AND PersFZ_Stornierung = 0
					AND PersFZ_Warteliste = 0) AS Unterabfrage


WHERE	Offene_Restzahlung > 0

		AND	(Tage_bis_Freizeitbeginn > 0 OR @bzukünftige_Freizeiten IS NULL)

		AND	(Offene_Anzahlungen = -1 OR @büberfällige_Anzahlungen IS NULL)

		AND (Offene_Restzahlungen = -1 OR @büberfällige_Restzahlungen IS NULL)

		AND (Offene_Anzahlungen = -1 OR Offene_Restzahlungen = -1 OR @büberfällige_Zahlungen IS NULL)

		AND (FZ_Art = 'Freizeit' OR @bNur_Freizeiten IS NULL)

		AND	(Tage_seit_Bestätigung >= @intTage_seit_Bestätigung OR @bTage_seit_Bestätigung IS NULL)

		AND	(Tage_bis_Freizeitbeginn <= @intTage_bis_FZ_Beginn OR @bTage_bis_FZ_Beginn IS NULL)



RETURN
GO
GO

-- ===== prozeduren/SP_Abarbeitung.sql =====
USE [Zentraldateien]
GO
/****** Objekt:  StoredProcedure [dbo].[SP_Abarbeitung]    Skriptdatum: 15.11.2026 16:09:00 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO


CREATE PROCEDURE [dbo].[SP_Abarbeitung] 
           
@strSP_Name		nvarchar(20),
@strDatenbank	nvarchar(20)
		

AS

SET NOCOUNT ON


DECLARE	@strStoredProcedure	nvarchar(255)


SELECT @strStoredProcedure = @strDatenbank + '.dbo.' + @strSP_Name



SELECT OBJECT_DEFINITION(OBJect_ID(@strStoredProcedure)) AS Def, @strStoredProcedure AS SP







RETURN




GO
GO

-- ===== prozeduren/SYSTEM_Fragmentierungsgrad_Indices.sql =====
USE [Zentraldateien]
GO
/****** Objekt:  StoredProcedure [dbo].[SYSTEM_Fragmentierungsgrad_Indices]    Skriptdatum: 15.11.2026 16:09:00 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO



 
CREATE PROCEDURE [dbo].[SYSTEM_Fragmentierungsgrad_Indices]

	@strDatenbank_Name	nvarchar(100)	= NULL

AS

BEGIN

SELECT		a.object_id, object_name(a.object_id) AS Tabelle,
			a.index_id AS Index_ID, name AS Index_Name, avg_fragmentation_in_percent AS Fragmentierung_in_Prozent, 
			index_type_desc AS Index_Typ, alloc_unit_type_desc, index_depth AS Index_Tiefe, fragment_count AS Anzahl_Fragmente

FROM		sys.dm_db_index_physical_stats	(DB_ID (@strDatenbank_Name), NULL, NULL, NULL, NULL) AS a
			
			INNER JOIN sys.indexes AS b		ON	a.object_id = b.object_id
											AND	a.index_id = b.index_id

ORDER BY	avg_fragmentation_in_percent DESC


END


GO
GO

-- ===== prozeduren/SYSTEM_Prozesse_mit_langen_Laufzeiten.sql =====
USE [Zentraldateien]
GO
/****** Objekt:  StoredProcedure [dbo].[SYSTEM_Prozesse_mit_langen_Laufzeiten]    Skriptdatum: 15.11.2026 16:09:00 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

 
CREATE PROCEDURE [dbo].[SYSTEM_Prozesse_mit_langen_Laufzeiten]


AS

BEGIN

SELECT  st.text,
        qp.query_plan,
        qs.*
FROM    (
    SELECT  TOP 50 *
    FROM    sys.dm_exec_query_stats
    ORDER BY total_worker_time DESC
) AS qs
CROSS APPLY sys.dm_exec_sql_text(qs.sql_handle) AS st
CROSS APPLY sys.dm_exec_query_plan(qs.plan_handle) AS qp
WHERE qs.max_worker_time > 300
      OR qs.max_elapsed_time > 300

ORDER BY qs.max_worker_time DESC


END



GO
GO

-- ===== prozeduren/SYSTEM_UPDATE_STATISTICS.sql =====
USE [Zentraldateien]
GO
/****** Objekt:  StoredProcedure [dbo].[SYSTEM_UPDATE_STATISTICS]    für Munus auf die Tabelle Mandanten umgestellt ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
 
CREATE PROCEDURE [dbo].[SYSTEM_UPDATE_STATISTICS]

AS

BEGIN

SET NOCOUNT ON

-- Statistiken aller Tabellen in allen aktiven Datenbanken und in der Zentraldatei aktualisieren
DECLARE @strDatenbank	sysname
DECLARE @SQL			nvarchar(MAX)

DECLARE curMandanten CURSOR LOCAL FAST_FORWARD FOR
	SELECT Mand_Datenbank FROM [dbo].[Mandanten] WHERE Mand_aktiv = 1
	UNION
	SELECT DB_NAME()

OPEN curMandanten
FETCH NEXT FROM curMandanten INTO @strDatenbank
WHILE @@FETCH_STATUS = 0
	BEGIN
	SET @SQL = N'EXEC ' + QUOTENAME(@strDatenbank) + N'.sys.sp_updatestats'
	EXEC sp_executesql @SQL
	FETCH NEXT FROM curMandanten INTO @strDatenbank
	END
CLOSE curMandanten
DEALLOCATE curMandanten

END
GO
GO

-- ===== prozeduren/SYSTEM_aktuelle_Prozesse.sql =====
USE [Zentraldateien]
GO
/****** Objekt:  StoredProcedure [dbo].[SYSTEM_aktuelle_Prozesse]    Skriptdatum: 15.11.2026 16:09:00 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

 
CREATE PROCEDURE [dbo].[SYSTEM_aktuelle_Prozesse]


AS

BEGIN

SELECT sqltext.TEXT,
req.session_id,
req.status,
req.command,
req.cpu_time,
req.total_elapsed_time
FROM sys.dm_exec_requests req
CROSS APPLY sys.dm_exec_sql_text(sql_handle) AS sqltext


END



GO
GO

-- ===== prozeduren/SYSTEM_aktuelle_Prozesse_who2.sql =====
USE [Zentraldateien]
GO
/****** Objekt:  StoredProcedure [dbo].[SYSTEM_aktuelle_Prozesse_who2]    Skriptdatum: 15.11.2026 16:09:00 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

 
CREATE PROCEDURE [dbo].[SYSTEM_aktuelle_Prozesse_who2]


AS

BEGIN

EXEC sp_who2

END



GO
GO

-- ===== prozeduren/SYSTEM_alle_Datenbanken_zeigen.sql =====
USE [Zentraldateien]
GO
/****** Objekt:  StoredProcedure [dbo].[SYSTEM_alle_Datenbanken_zeigen]    Skriptdatum: 15.11.2026 16:09:00 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

 
CREATE PROCEDURE [dbo].[SYSTEM_alle_Datenbanken_zeigen]


AS

BEGIN

SELECT name, database_id, create_date  
FROM sys.databases
ORDER by name


END



GO
GO

-- ===== prozeduren/SYSTEM_gelöschte_Prozesse.sql =====
USE [Zentraldateien]
GO
/****** Objekt:  StoredProcedure [dbo].[SYSTEM_gelöschte_Prozesse]    Skriptdatum: 15.11.2026 16:09:00 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

 
CREATE PROCEDURE [dbo].[SYSTEM_gelöschte_Prozesse]


AS

BEGIN

SELECT spid, kpid, login_time, last_batch, status, hostname, nt_username, loginame, hostprocess, cpu, memusage, physical_io
FROM sys.sysprocesses
WHERE cmd = 'KILLED/ROLLBACK'


END



GO
GO

-- ===== prozeduren/Tabelle_Timestamp.sql =====
USE [Zentraldateien]
GO
/****** Objekt:  StoredProcedure [dbo].[Tabelle_Timestamp]    Skriptdatum: 15.11.2026 16:09:00 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

 
CREATE PROCEDURE [dbo].[Tabelle_Timestamp]

@strVER_Quelle				nvarchar(50)	= NULL,
@str_Tabelle				nvarchar(50)	= NULL,
@strTimestamp				nvarchar(50)	= NULL

AS


DECLARE @SQL nvarchar(Max)
DECLARE	@Parameter nvarchar(4000)
DECLARE	@debug bit = 0



SELECT @SQL = '	SELECT * 
				FROM	' + QUOTENAME(@strVER_Quelle) + '.[dbo].[' + @str_Tabelle + ']

				ORDER BY ' + @strTimestamp



If @debug = 1
   Print @SQL


EXEC sp_executesql @SQL


RETURN


GO
GO

-- ===== prozeduren/Tabelle_kopieren.sql =====
USE [Zentraldateien]
GO
/****** Objekt:  StoredProcedure [dbo].[Tabelle_kopieren]    Skriptdatum: 15.11.2026 16:09:00 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
 
CREATE PROCEDURE [dbo].[Tabelle_kopieren]

@strDB_Quelle			nvarchar(50) = NULL,
@strTabelle_Quelle		nvarchar(50) = NULL,
@strDB_Ziel				nvarchar(50) = NULL,
@strTabelle_Ziel		nvarchar(50) = NULL

AS

BEGIN

IF		@strDB_Quelle		IS NULL
	OR	@strTabelle_Quelle	IS NULL
	OR	@strDB_Ziel			IS NULL
	OR	@strTabelle_Ziel	IS NULL
	BEGIN
	SELECT 'Fehler - Eingabewert ist Null' as Fehler
	RETURN
	END



DECLARE @SQL nvarchar(Max),
        @Parameter nvarchar(4000),
		@debug bit = 0



SELECT @SQL = '	SELECT * INTO [' + @strDB_Ziel + '].dbo.' +  @strTabelle_Ziel + '
				FROM [' + @strDB_Quelle + '].dbo.' + @strTabelle_Quelle



If @debug = 1
   Print @SQL



EXEC sp_executesql @SQL



END
GO
GO

-- ===== prozeduren/Text_für_Statistik.sql =====
USE [Zentraldateien]
GO
/****** Objekt:  StoredProcedure [dbo].[Text_für_Statistik]    Skriptdatum: 15.11.2026 16:09:00 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
 
CREATE PROCEDURE [dbo].[Text_für_Statistik]

AS

DECLARE @SQL	VARCHAR(1000) 
DECLARE @DB		sysname 


DECLARE	curDB CURSOR FORWARD_ONLY STATIC FOR 
		
SELECT [name] 
FROM master..sysdatabases
WHERE [name] NOT IN ('model', 'tempdb')
ORDER BY [name]
    
OPEN curDB 
FETCH NEXT FROM curDB INTO @DB 

WHILE @@FETCH_STATUS = 0 
   BEGIN 
       SELECT @SQL = 'USE [' + @DB +']' + CHAR(13) + 'EXEC sp_updatestats' + CHAR(13) 
       PRINT @SQL 
       FETCH NEXT FROM curDB INTO @DB 
   END 
   
CLOSE curDB 
DEALLOCATE curDB




RETURN
GO
GO

