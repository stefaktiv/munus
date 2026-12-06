USE [Munus]
GO
/****** Objekt:  StoredProcedure [dbo].[Prod_Insert_TLA_XML]    Skriptdatum: 14.11.2026 23:19:07 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE PROCEDURE [dbo].[Prod_Insert_TLA_XML]


	@intTLA_XML_ID					int				= NULL,
	@intFZ_ID						int				= NULL,
	@intPers_ID						int				= NULL,
	@intEmail_ID					int				= NULL,
	@strFZ_online_MA_ZC				nvarchar(20)	= NULL,
	@strTLA_Listenart				nvarchar(2)		= NULL,
	@strTLA_Datum					nvarchar(10)	= NULL,
	@strTLA_Zeit					nvarchar(16)	= NULL,
	@strTLA_IP						nvarchar(20)	= NULL,
	@bTLA_importiert				bit				= 0,
	@dTLA_importiert_am				datetime		= NULL,
	@intTLA_importiert_durch		int	= NULL,
	@bTLA_bearbeitet				bit				= 0,
	@intBenutzer_ID				int	= NULL

AS

SET NOCOUNT ON


DECLARE @intTLA_ID      int


INSERT INTO TLA_XML  (		TLA_XML_ID, 
							FZ_ID, 
							Pers_ID, 
							Email_ID, 
							FZ_online_MA_ZC, 
							TLA_Listenart, 
							TLA_Datum, 
							TLA_Zeit, 
							TLA_IP, 
							TLA_importiert, 
							TLA_importiert_am, 
							TLA_importiert_durch, 
							TLA_bearbeitet) 

 VALUES (					@intTLA_XML_ID, 
							@intFZ_ID, 
							@intPers_ID, 
							@intEmail_ID, 
							@strFZ_online_MA_ZC, 
							@strTLA_Listenart, 
							@strTLA_Datum, 
							@strTLA_Zeit, 
							@strTLA_IP, 
							@bTLA_importiert, 
							@dTLA_importiert_am, 
							@intTLA_importiert_durch, 
							@bTLA_bearbeitet)


SET @intTLA_ID = SCOPE_IDENTITY()

SELECT @intTLA_ID AS TLA_ID


RETURN



GO
