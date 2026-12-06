USE [Munus]
GO
/****** Objekt:  StoredProcedure [dbo].[Prod_Insert_Katalogwerte]    Skriptdatum: 14.11.2026 23:19:07 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO


CREATE PROCEDURE [dbo].[Prod_Insert_Katalogwerte]

	@intKat_Schlüssel		int				= NULL,
	@intKat_Wert			int				= NULL,
	@strKat_Kürzel			nvarchar(20)	= NULL,
	@strKat_Klartext		nvarchar(255)	= NULL,
	@strKat_Beschreibung	nvarchar(255)	= NULL,
	@bKat_nicht_löschbar	bit				= NULL,
	@intBenutzer_ID			int				= 0,
	@bRückgabeID			bit				= 1



AS

SET NOCOUNT ON

	DECLARE		@intKat_ID			int



	
	
INSERT INTO Katalogwerte	( 	Kat_Schlüssel, 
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

 VALUES						(	@intKat_Schlüssel, 
								@intKat_Wert, 
								@strKat_Kürzel, 
								@strKat_Klartext, 
								@strKat_Beschreibung, 
								@bKat_nicht_löschbar, 
								CONVERT(DATE, GETDATE()), 
								@intBenutzer_ID, 
								CONVERT(DATE, GETDATE()), 
								@intBenutzer_ID
							)


SET @intKat_ID = SCOPE_IDENTITY()

SELECT @intKat_ID AS Kat_ID


RETURN
GO
