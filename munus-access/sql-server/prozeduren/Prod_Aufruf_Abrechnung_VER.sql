USE [Munus]
GO
/****** Objekt:  StoredProcedure [dbo].[Prod_Aufruf_Abrechnung_VER]    Skriptdatum: 14.11.2026 23:19:07 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO


CREATE PROCEDURE [dbo].[Prod_Aufruf_Abrechnung_VER] 
           
@bDatenbankabrechnung		bit		= 0
		

AS


SELECT	VER_ID, VER_Name
FROM	Zentraldateien.dbo.Verbände 
WHERE	VER_Datenbankabrechnung = 1




RETURN





GO
