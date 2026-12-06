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
