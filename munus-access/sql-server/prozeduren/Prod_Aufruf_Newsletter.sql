USE [Munus]
GO
/****** Objekt:  StoredProcedure [dbo].[Prod_Aufruf_Newsletter]    Skriptdatum: 14.11.2026 23:19:07 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO


CREATE PROCEDURE [dbo].[Prod_Aufruf_Newsletter] 
           
	@intNL_ID		int = NULL,
	@intVER_ID		int = NULL,
	@bNL_aktuell	bit = NULL,
	@intEmail_ID	int = 0,
	@intAufrufart	int	= 1
		

AS





IF	@intAufrufart = 1

	BEGIN

	SELECT	*
	FROM	Newsletter
	WHERE	NL_ID = @intNL_ID

	END


IF	@intAufrufart = 2

	BEGIN

	IF @intEmail_ID = 0
   
		BEGIN
            
		SELECT	NL_ID, VER_ID, NL_Titel, NL_Beschreibung, NL_aktuell, NL_Anlagedatum,
				NL_angelegt_durch, NL_Letzte_Änderung, NL_geändert_durch
			   
		FROM	dbo.Newsletter
		   
		WHERE		(NL_ID = @intNL_ID OR @intNL_ID IS NULL) 
				AND	(VER_ID = @intVER_ID OR @intVER_ID IS NULL) 
				AND	(NL_aktuell = @bNL_aktuell OR @bNL_aktuell IS NULL)

		END

		ELSE

		BEGIN

		SELECT DISTINCT dbo.Newsletter.NL_ID, NL_Titel, NL_aktuell
			   
		FROM	[EmailNL] RIGHT OUTER JOIN
				[Newsletter] ON dbo.EmailNL.NL_ID = dbo.Newsletter.NL_ID
		   
		 WHERE	(dbo.Newsletter.NL_ID = @intNL_ID OR @intNL_ID IS NULL) AND
				(VER_ID = @intVER_ID OR @intVER_ID IS NULL) AND
				(NL_aktuell = @bNL_aktuell OR @bNL_aktuell IS NULL) AND
				(dbo.Newsletter.NL_ID NOT IN 
										(SELECT NL_ID as NLID
										 FROM EmailNL
										 WHERE	EmailNL_inaktuell = 0 AND
												Email_ID = @intEmail_ID))

		END

	END








RETURN






GO
