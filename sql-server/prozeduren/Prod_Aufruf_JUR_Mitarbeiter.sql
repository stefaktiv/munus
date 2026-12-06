USE [Munus]
GO
/****** Objekt:  StoredProcedure [dbo].[Prod_Aufruf_JUR_Mitarbeiter]    Skriptdatum: 14.11.2026 23:19:07 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO




CREATE PROCEDURE [dbo].[Prod_Aufruf_JUR_Mitarbeiter] 
           
@intJUR_ID			int,
@intAufrufart		int
		


AS  





-- Es handelt sich um die hauptamtlichen Mitarbeiter des Jugendrings
If	@intAufrufart = 1

	BEGIN

	SELECT		P.Pers_ID, Pers_Nachname, Pers_Vorname, 
				PersJUR_ID, JUR_ID, PersJUR_Funktion, PersJUR_aktuell

	FROM		dbo.Personen P 
		
				INNER JOIN
				dbo.PersJUR PB ON P.Pers_ID = PB.Pers_ID

	WHERE		JUR_ID=@intJUR_ID 
			AND PersJUR_Hauptamtlich = 1
	
	RETURN

	END


-- Es handelt sich um die Verbands-Vertreter in diesem Jugendring
If	@intAufrufart = 2

	BEGIN

	SELECT		P.Pers_ID, Pers_Nachname, Pers_Vorname, 
				PersJUR_ID, JUR_ID, PersJUR_VER_Vertreter, PersJUR_aktuell

	FROM		dbo.Personen P 
		
				INNER JOIN
				dbo.PersJUR PB ON P.Pers_ID = PB.Pers_ID

	WHERE		JUR_ID=@intJUR_ID 
			AND PersJUR_Hauptamtlich = 0

	RETURN

	END



RETURN





GO
