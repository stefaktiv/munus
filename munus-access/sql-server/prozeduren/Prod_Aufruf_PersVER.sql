USE [Munus]
GO
/****** Objekt:  StoredProcedure [dbo].[Prod_Aufruf_PersVER]    Skriptdatum: 14.11.2026 23:19:07 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO


CREATE PROCEDURE [dbo].[Prod_Aufruf_PersVER] 
           
@intID					int,
@intVerknüpfung			int		= 1,
@bPersVER_inaktuell		bit		= NULL
		


AS  



-- Es handelt sich um die Tabelle PersVER selbst
IF	@intVerknüpfung = 1

	BEGIN

	SELECT	PersVER_ID, VER_ID, Pers_ID, PersVER_Arbeitsbereich, PersVER_Funktion, PersVER_Vorstand, 
			PersVER_Hauptamtlich, PersVER_Hauptamtlich_Stundenzahl, PersVER_aktuell, PersVER_aktuell_seit, 
			PersVER_inaktuell, PersVER_inaktuell_seit, PersVER_gewählt, PersVER_letzte_Wahl, PersVER_Anlagedatum, 
			PersVER_angelegt_durch, PersVER_letzte_Änderung, PersVER_geändert_durch

	FROM	dbo.PersVER
		   
	WHERE	PersVER_ID = @intID 

	RETURN

	END



-- Es handelt sich um die Auflistung "PersVER Mehrfachtreffer"
IF	@intVerknüpfung = 2

	BEGIN

	SELECT		PersVER_ID, Pers_ID, V.VER_ID, VER_Kürzel, VER_Name, K.Kat_Klartext AS VER_Art_Klartext,
				PersVER_Arbeitsbereich, PersVER_Funktion, PersVER_Hauptamtlich, PersVER_Vorstand, PersVER_aktuell

	FROM		dbo.PersVER PV 

				INNER JOIN 
				dbo.Verbände V ON PV.VER_ID = V.VER_ID

				LEFT OUTER JOIN
				dbo.Katalogwerte K	ON	K.Kat_Schlüssel = 42
									AND	K.Kat_Wert = V.VER_Art
		   
	WHERE		Pers_ID = @intID 
			AND (PersVER_inaktuell = @bPersVER_inaktuell OR @bPersVER_inaktuell is null)

	ORDER BY	V.VER_Art, V.VER_Name
	
	RETURN
	
	END


		 
						 






GO
