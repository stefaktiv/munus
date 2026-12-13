USE [Munus]
GO
/****** Objekt:  StoredProcedure [dbo].[Prod_Aufruf_PersJUR]    Skriptdatum: 14.11.2026 23:19:07 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO



CREATE PROCEDURE [dbo].[Prod_Aufruf_PersJUR] 
           
	@intID					int,
	@intVerknüpfung			int		= 4,
	@bPersJUR_aktuell		bit		= NULL
	


AS  



-- Es handelt sich um eine Personenverknüpfung
If	@intVerknüpfung = 1

	BEGIN

	SELECT		B.JUR_ID, Pers_ID, JUR_Art, JUR_Ort, JUR_Bezirk, PersJUR_ID, 
				PersJUR_Hauptamtlich, PersJUR_Funktion, PersJUR_VER_Vertreter,
				PersJUR_aktuell
			   
	FROM		dbo.Jugendringe B
	
				INNER JOIN 
				dbo.PersJUR PB ON PB.JUR_ID = B.JUR_ID
		   
	WHERE		Pers_ID = @intID 
	         
			AND	(PersJUR_aktuell=@bPersJUR_aktuell OR @bPersJUR_aktuell IS NULL)

	RETURN

	END


-- Es handelt sich um eine Gemeindeverknüpfung
If	@intVerknüpfung = 2

	BEGIN

	SELECT		B.JUR_ID, Gmd_ID, JUR_Art, JUR_Ort, JUR_Bezirk, GmdJUR_ID, 
				GmdJUR_ist_Mitglied, GmdJUR_Mitgliedschaft_beantragt
			   
	FROM		dbo.Jugendringe B
	
				INNER JOIN 
				dbo.GmdJUR GB ON GB.JUR_ID = B.JUR_ID
		   
	WHERE		Gmd_ID = @intID 
	         
			AND	GmdJUR_Mitgliedschaft_beendet = 0

	RETURN

	END


-- Es handelt sich um eine Jugendring-Verknüpfung
If	@intVerknüpfung = 3

	BEGIN

	SELECT		GB.JUR_ID, G.Gmd_ID, GmdJUR_ID,
				Gmd_Ort, Gmd_Name, 
				GmdJUR_ist_Mitglied, GmdJUR_Mitgliedschaft_beantragt
			   
	FROM		dbo.Gemeinden G
	
				INNER JOIN 
				dbo.GmdJUR GB ON GB.Gmd_ID = G.Gmd_ID
		   
	WHERE		JUR_ID = @intID 
	         
			AND	GmdJUR_Mitgliedschaft_beendet = 0

	RETURN

	END


-- Es handelt sich um den Aufruf einer Verknüpfung mittels ADO zur Veränderung
If	@intVerknüpfung = 4

	BEGIN

	SELECT		PersJUR_ID, Pers_ID, JUR_ID, PersJUR_Hauptamtlich, PersJUR_Funktion, 
				PersJUR_VER_Vertreter, PersJUR_aktuell, PersJUR_Vertreter_seit, PersJUR_Vertreter_bis,
				PersJUR_Zusatz, PersJUR_Anlagedatum, PersJUR_angelegt_durch, PersJUR_Letzte_Änderung, 
				PersJUR_geändert_durch

	FROM		dbo.PersJUR
		   
	WHERE		PersJUR_ID = @intID 

	RETURN
			
	END


RETURN



GO
