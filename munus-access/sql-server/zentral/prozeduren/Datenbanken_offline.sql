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
