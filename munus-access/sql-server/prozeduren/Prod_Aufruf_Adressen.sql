USE [Munus]
GO
/****** Objekt:  StoredProcedure [dbo].[Prod_Aufruf_Adressen]    Skriptdatum: 14.11.2026 23:19:07 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE PROCEDURE [dbo].[Prod_Aufruf_Adressen] 
           
@intAufrufart_ID		int
		

AS  


-- Alle Adressen ohne Zuordnung eines Gemeindeschlüssels aufrufen
IF	@intAufrufart_ID = 1
	
	BEGIN

	SELECT		*
	FROM		dbo.Adressen
	WHERE		(Adr_Land = 'Deutschland'	OR Adr_Land IS NULL)
			AND	Adr_Gemeinde_Schlüssel IS NULL
			AND Adr_PLZ IS NOT NULL
			AND Adr_PLZ <> ''
			AND LEN(Adr_PLZ) = 5

	END






RETURN



GO
