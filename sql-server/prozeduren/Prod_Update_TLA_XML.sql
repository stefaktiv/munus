USE [Munus]
GO
/****** Objekt:  StoredProcedure [dbo].[Prod_Update_TLA_XML]    Skriptdatum: 14.11.2026 23:19:07 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE PROCEDURE [dbo].[Prod_Update_TLA_XML]

    @intTLA_ID					int				= 0,
    @intTLA_XML_ID				int				= NULL,
    @intFZ_ID					int				= NULL,
    @intPers_ID					int				= NULL,
    @intEmail_ID				int				= NULL,
    @strFZ_online_MA_ZC			nvarchar(20)	= NULL,
    @strTLA_Listenart			nvarchar(2)		= NULL,
    @strTLA_Datum				nvarchar(10)	= NULL,
    @strTLA_Zeit				nvarchar(16)	= NULL,
    @strTLA_IP					nvarchar(20)	= NULL,
    @bTLA_importiert			bit				= NULL,
    @dTLA_importiert_am			datetime		= NULL,
    @intTLA_importiert_durch	int	= NULL,
    @bTLA_bearbeitet			bit				= NULL,
    @intBenutzer_ID			int	= NULL

AS


SET NOCOUNT ON

IF  @intTLA_ID = 0
    RETURN


UPDATE TLA_XML

SET

    TLA_XML_ID				= COALESCE(@intTLA_XML_ID, TLA_XML_ID), 
    FZ_ID					= COALESCE(@intFZ_ID, FZ_ID), 
    Pers_ID					= COALESCE(@intPers_ID, Pers_ID), 
    Email_ID				= COALESCE(@intEmail_ID, Email_ID), 
    FZ_online_MA_ZC			= COALESCE(@strFZ_online_MA_ZC, FZ_online_MA_ZC), 
    TLA_Listenart			= COALESCE(@strTLA_Listenart, TLA_Listenart), 
    TLA_Datum				= COALESCE(@strTLA_Datum, TLA_Datum), 
    TLA_Zeit				= COALESCE(@strTLA_Zeit, TLA_Zeit), 
    TLA_IP					= COALESCE(@strTLA_IP, TLA_IP), 
    TLA_importiert			= COALESCE(@bTLA_importiert, TLA_importiert), 
    TLA_importiert_am		= COALESCE(@dTLA_importiert_am, TLA_importiert_am), 
    TLA_importiert_durch	= COALESCE(@intTLA_importiert_durch, TLA_importiert_durch), 
    TLA_bearbeitet			= COALESCE(@bTLA_bearbeitet, TLA_bearbeitet)

WHERE TLA_ID= @intTLA_ID


SELECT @@ROWCOUNT AS Treffer

RETURN




GO
