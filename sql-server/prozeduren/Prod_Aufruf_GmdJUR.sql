USE [Munus]
GO
/****** Objekt:  StoredProcedure [dbo].[Prod_Aufruf_GmdJUR]    Skriptdatum: 14.11.2026 23:19:07 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO


CREATE PROCEDURE [dbo].[Prod_Aufruf_GmdJUR] 
           
	@intID					int,
	@bGmdJUR_aktuell		bit		= NULL,
	@intAufrufart			int		= 1
		

AS





If	@intAufrufart = 1

	BEGIN

	SELECT		*
			   
	FROM		GmdJUR
		   
	WHERE		GmdJUR_ID = @intID 
			
	END






RETURN








GO
