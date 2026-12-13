USE [Munus]
GO
/****** Objekt:  StoredProcedure [dbo].[Prod_Insert_NLS_XML]    Skriptdatum: 14.11.2026 23:19:07 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE PROCEDURE [dbo].[Prod_Insert_NLS_XML]

	@intNLS_XML_ID				int				= NULL,
	@strNLS_Email_Adresse		nvarchar(100)	= NULL,
	@strNLS_Datum				nvarchar(10)	= NULL,
	@strNLS_Zeit				nvarchar(16)	= NULL,
	@strNLS_IP					nvarchar(20)	= NULL,
	@bNLS_importiert			bit				= NULL,
	@dNLS_importiert_am			datetime		= NULL,
	@bNLS_bearbeitet			bit				= NULL,
	@intBenutzer_ID			int	= NULL


AS


SET NOCOUNT ON

DECLARE @intNLS_ID      int



INSERT INTO NLS_XML (	NLS_XML_ID, 
						NLS_Email_Adresse, 
						NLS_Datum, 
						NLS_Zeit, 
						NLS_IP, 
						NLS_importiert, 
						NLS_importiert_am, 
						NLS_importiert_durch, 
						NLS_bearbeitet) 

VALUES (				@intNLS_XML_ID, 
						@strNLS_Email_Adresse, 
						@strNLS_Datum, 
						@strNLS_Zeit, 
						@strNLS_IP, 
						@bNLS_importiert, 
						@dNLS_importiert_am, 
						@intBenutzer_ID, 
						@bNLS_bearbeitet)



SET @intNLS_ID = SCOPE_IDENTITY()

SELECT @intNLS_ID AS NLS_ID



RETURN



GO
