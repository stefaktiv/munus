USE [Munus]
GO
/****** Objekt:  StoredProcedure [dbo].[Prod_Update_NLS_XML]    Skriptdatum: 14.11.2026 23:19:07 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE PROCEDURE [dbo].[Prod_Update_NLS_XML]

    @intNLS_ID					int				= 0,
    @intNLS_XML_ID				int				= NULL,
    @strNLS_Email_Adresse		nvarchar(100)	= NULL,
    @strNLS_Datum				nvarchar(10)	= NULL,
    @strNLS_Zeit				nvarchar(16)	= NULL,
    @strNLS_IP					nvarchar(20)	= NULL,
    @bNLS_importiert			bit				= NULL,
    @dNLS_importiert_am			datetime		= NULL,
    @intNLS_importiert_durch	int	= NULL,
    @bNLS_bearbeitet			bit				= NULL,
    @intBenutzer_ID			int	= NULL

AS

SET NOCOUNT ON

IF  @intNLS_ID = 0
    RETURN

UPDATE NLS_XML

SET

    NLS_XML_ID				= COALESCE(@intNLS_XML_ID, NLS_XML_ID), 
    NLS_Email_Adresse		= COALESCE(@strNLS_Email_Adresse, NLS_Email_Adresse), 
    NLS_Datum				= COALESCE(@strNLS_Datum, NLS_Datum), 
    NLS_Zeit				= COALESCE(@strNLS_Zeit, NLS_Zeit), 
    NLS_IP					= COALESCE(@strNLS_IP, NLS_IP), 
    NLS_importiert			= COALESCE(@bNLS_importiert, NLS_importiert), 
    NLS_importiert_am		= COALESCE(@dNLS_importiert_am, NLS_importiert_am), 
    NLS_importiert_durch	= COALESCE(@intNLS_importiert_durch, NLS_importiert_durch), 
    NLS_bearbeitet			= COALESCE(@bNLS_bearbeitet, NLS_bearbeitet)

WHERE NLS_ID= @intNLS_ID


SELECT @@ROWCOUNT AS Treffer

RETURN




GO
