USE [Munus]
GO
/****** Objekt:  Table [dbo].[Kalender]    Skriptdatum: 14.11.2026 23:19:07 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[Kalender](
	[Kal_ID] [int] IDENTITY(1,1) NOT NULL,
	[Kal_UID] [nvarchar](800) NOT NULL,
	[Kal_Titel] [nvarchar](100) NULL,
	[Kal_Typ] [int] NULL,
	[Kal_Ort] [nvarchar](255) NULL,
	[Kal_Beginn_Datum] [date] NULL,
	[Kal_Beginn_Zeit] [time](7) NULL,
	[Kal_Ende_Datum] [date] NULL,
	[Kal_Ende_Zeit] [time](7) NULL,
	[Kal_Ganzer_Tag] [bit] NOT NULL,
	[Kal_unscharf] [bit] NOT NULL,
	[Kal_Serie] [bit] NOT NULL,
	[Kal_Serienmuster] [int] NULL,
	[Kal_Serienmuster_Anzahl] [int] NULL,
	[Kal_Serienmuster_Tage] [int] NULL,
	[Kal_Seriendauer_Anzahl] [int] NULL,
	[Kal_Serienende_Datum] [date] NULL,
	[Kal_Serie_Tag] [int] NULL,
	[Kal_Serie_Monat] [int] NULL,
	[Kal_Serie_Instanz] [int] NULL,
	[Kal_Beschreibung] [nvarchar](max) NULL,
	[Kal_aktuell] [bit] NOT NULL,
	[Kal_Anlagedatum] [datetime] NULL,
	[Kal_angelegt_durch] [int] NULL,
	[Kal_Letzte_Änderung] [datetime] NULL,
	[Kal_geändert_durch] [int] NULL,
	[Kal_Timestamp] [timestamp] NOT NULL,
 CONSTRAINT [PK__Kalender__4D4BB9C2445BBB66] PRIMARY KEY CLUSTERED 
(
	[Kal_ID] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
) ON [PRIMARY] TEXTIMAGE_ON [PRIMARY]
GO
ALTER TABLE [dbo].[Kalender] ADD  CONSTRAINT [DF_Kalender_Kal_Ganzer_Tag]  DEFAULT ((0)) FOR [Kal_Ganzer_Tag]
GO
ALTER TABLE [dbo].[Kalender] ADD  CONSTRAINT [DF_Kalender_Kal_unscharf]  DEFAULT ((0)) FOR [Kal_unscharf]
GO
ALTER TABLE [dbo].[Kalender] ADD  CONSTRAINT [DF_Kalender_Kal_Serie]  DEFAULT ((0)) FOR [Kal_Serie]
GO
ALTER TABLE [dbo].[Kalender] ADD  CONSTRAINT [DF_Kalender_Kal_aktuell]  DEFAULT ((-1)) FOR [Kal_aktuell]
GO
