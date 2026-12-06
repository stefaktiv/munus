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
