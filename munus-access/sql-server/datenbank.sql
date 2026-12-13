/*****************************************************************************
 * Munus - Datenbank auf dem Microsoft SQL Server anlegen
 *
 * Legt die leere Datenbank [Munus] mit den Standardeinstellungen des Servers an
 * (Speicherort, Größe und Sortierung bestimmt der Server).
 * Danach die übrigen Skripte in der Reihenfolge aus README.md ausführen.
 *****************************************************************************/

USE [master]
GO
IF DB_ID(N'Munus') IS NULL
    CREATE DATABASE [Munus]
GO
ALTER DATABASE [Munus] SET COMPATIBILITY_LEVEL = 140   -- SQL Server 2017 oder neuer
GO
ALTER DATABASE [Munus] SET RECOVERY SIMPLE
GO
ALTER DATABASE [Munus] SET ANSI_NULLS ON
GO
ALTER DATABASE [Munus] SET QUOTED_IDENTIFIER ON
GO
