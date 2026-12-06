USE [Munus]
GO
/****** Objekt:  StoredProcedure [dbo].[Prod_Insert_Gemeinde]    Skriptdatum: 14.11.2026 23:19:07 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE PROCEDURE [dbo].[Prod_Insert_Gemeinde] 
           
    @strGmd_Name					nvarchar(50)	= NULL,
    @strGmd_Ort						nvarchar(50)	= NULL,
    @strGmd_Konfession				nvarchar(50)	= NULL,
    @strGmd_Erwachsenenverband			nvarchar(50)	= NULL,
    @strGmd_Bezirk					nvarchar(50)	= NULL,
    @bGmd_Brüdergemeinde			bit				= NULL,
	@bGmd_internationale_Gemeinde	bit				= NULL,
    @strGmd_Homepage				nvarchar(255)	= NULL,
    @strGmd_Zusatz					nvarchar(255)	= NULL,
    @bGmd_aktuell					bit				= NULL,
	@intBenutzer_ID				int	= NULL,
	@bRückgabeID					bit				= 1




AS  


DECLARE @intGmd_ID	int




INSERT INTO dbo.Gemeinden	(	Gmd_Name,
								Gmd_Ort,
								Gmd_Konfession,
								Gmd_Erwachsenenverband,
								Gmd_Bezirk,
								Gmd_Brüdergemeinde,
								Gmd_internationale_Gemeinde,
								Gmd_Homepage,
								Gmd_Zusatz,
								Gmd_aktuell,
								Gmd_Anlagedatum,
								Gmd_angelegt_durch,
								Gmd_Letzte_Änderung,
								Gmd_geändert_durch
							)

VALUES						(	@strGmd_Name, 
								@strGmd_Ort, 
								@strGmd_Konfession,
								@strGmd_Erwachsenenverband, 
								@strGmd_Bezirk,
								@bGmd_Brüdergemeinde,
								@bGmd_internationale_Gemeinde,
								@strGmd_Homepage,
								@strGmd_Zusatz,
								@bGmd_aktuell,
								CONVERT(DATE, GETDATE()), 
								@intBenutzer_ID, 
								CONVERT(DATE, GETDATE()), 
								@intBenutzer_ID
							)


SET  @intGmd_ID = SCOPE_IDENTITY();        


IF	@bRückgabeID = 0
	BEGIN
	RETURN @intGmd_ID
	END

	ELSE

	BEGIN
	SELECT @intGmd_ID AS Gmd_ID
	END




RETURN




GO
