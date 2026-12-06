USE [Munus]
GO
/****** Objekt:  StoredProcedure [dbo].[Prod_Aufruf_FZVER]    Skriptdatum: 14.11.2026 23:19:07 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

CREATE PROCEDURE [dbo].[Prod_Aufruf_FZVER] 
           
	@intFZ_ID			int		= 0,
	@intVER_ID			int		= 0,
	@intAufrufart		int		= 1
		


AS  




-- Aufruf der bereits zugebuchten zusätzlichen Veranstalter
IF	@intAufrufart = 1

	BEGIN
	
	SELECT	FZVER_ID, FZ_ID, G.VER_ID, G.VER_Name
			   
	FROM	dbo.FZVER	FZG

			INNER JOIN
			dbo.Verbände		G	ON FZG.VER_ID = G.VER_ID
		   
	WHERE	FZ_ID = @intFZ_ID

	END



-- Aufruf der noch nicht zugebuchten, aber möglichen zusätzlichen Veranstalter
IF	@intAufrufart = 2

	BEGIN
	
	SELECT		VER_ID, VER_Name
			   
	FROM		dbo.Verbände
		   
	WHERE		VER_ID <> @intVER_ID

			AND	VER_ID NOT IN	(		SELECT	G.VER_ID
			   
										FROM	dbo.FZVER	FZG

												INNER JOIN
												dbo.Verbände		G	ON FZG.VER_ID = G.VER_ID
										
										WHERE	FZ_ID = @intFZ_ID
								
								)

	END



	

RETURN






GO
