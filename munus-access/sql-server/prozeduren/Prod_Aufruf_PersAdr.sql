USE [Munus]
GO
/****** Objekt:  StoredProcedure [dbo].[Prod_Aufruf_PersAdr]    Skriptdatum: 14.11.2026 23:19:07 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

CREATE PROCEDURE [dbo].[Prod_Aufruf_PersAdr] 
           
@intID					int,
@bPersAdr_inaktuell		bit		= NULL,
@intVerknüpfung			int
		


AS  



-- Es handelt sich um eine Personenverknüpfung
If	@intVerknüpfung = 1

	BEGIN

	SELECT		PA.PersAdr_ID, PA.Pers_ID, A.Adr_ID,
				A.Adr_Straße, A.Adr_Nr_von, A.Adr_Nr_bis, A.Adr_Buchstabe, A.Adr_PLZ, A.Adr_Ort, A.Adr_Land, A.Adr_aktuell, PA.PersAdr_inaktuell,
				(CASE WHEN A.Adr_ID = AA.Adr_ID THEN 1 ELSE 0 END) AS Aktuellste_Adresse

	FROM		dbo.Adressen A
		
				INNER JOIN 
				dbo.PersAdr PA ON PA.Adr_ID = A.Adr_ID

				LEFT OUTER JOIN
				dbo.Akt_Adresse(@intID, NULL) AA	ON	PA.PersAdr_ID = AA.PersAdr_ID
		   
	WHERE		PA.Pers_ID = @intID
	         
			AND	(PersAdr_inaktuell=@bPersAdr_inaktuell OR @bPersAdr_inaktuell IS NULL)

	RETURN

	END


-- Es handelt sich um eine Gemeindeverknüpfung
If	@intVerknüpfung = 2

	BEGIN

	SELECT		PersAdr_ID, Gmd_ID, A.Adr_ID,
				Adr_Straße, Adr_Nr_von, Adr_Nr_bis, Adr_Buchstabe, Adr_PLZ, Adr_Ort, Adr_Land, Adr_aktuell, PersAdr_inaktuell,
				0 AS Aktuellste_Adresse

	FROM		dbo.Adressen A
		
				INNER JOIN 
				dbo.PersAdr PA ON A.Adr_ID = PA.Adr_ID
		   
	WHERE		Gmd_ID = @intID
	         
			AND	(PersAdr_inaktuell=@bPersAdr_inaktuell OR @bPersAdr_inaktuell IS NULL)
	
	RETURN

	END


-- Es handelt sich um eine Verbands-Verknüpfung
If	@intVerknüpfung = 3

	BEGIN

	SELECT		PersAdr_ID, VER_ID, A.Adr_ID,
				Adr_Straße, Adr_Nr_von, Adr_Nr_bis, Adr_Buchstabe, Adr_PLZ, Adr_Ort, Adr_Land, Adr_aktuell, PersAdr_inaktuell,
				0 AS Aktuellste_Adresse

	FROM		dbo.Adressen A
		
				INNER JOIN 
				dbo.PersAdr PA ON A.Adr_ID = PA.Adr_ID
		   
	WHERE		VER_ID = @intID
	         
			AND	(PersAdr_inaktuell=@bPersAdr_inaktuell OR @bPersAdr_inaktuell IS NULL)

	RETURN

	END



-- Es handelt sich um eine Jugendring-Verknüpfung
If	@intVerknüpfung = 4

	BEGIN

	SELECT		PersAdr_ID, JUR_ID, A.Adr_ID,
				Adr_Straße, Adr_Nr_von, Adr_Nr_bis, Adr_Buchstabe, Adr_PLZ, Adr_Ort, Adr_Land, Adr_aktuell, PersAdr_inaktuell,
				0 AS Aktuellste_Adresse

	FROM		dbo.Adressen A
		
				INNER JOIN 
				dbo.PersAdr PA ON A.Adr_ID = PA.Adr_ID
		   
	WHERE		JUR_ID = @intID
	         
			AND	(PersAdr_inaktuell=@bPersAdr_inaktuell OR @bPersAdr_inaktuell IS NULL)

	RETURN

	END


-- Es handelt sich um eine Organisations-Verknüpfung
If	@intVerknüpfung = 5

	BEGIN

	SELECT		PersAdr_ID, JUR_ID, A.Adr_ID,
				Adr_Straße, Adr_Nr_von, Adr_Nr_bis, Adr_Buchstabe, Adr_PLZ, Adr_Ort, Adr_Land, Adr_aktuell, PersAdr_inaktuell,
				0 AS Aktuellste_Adresse

	FROM		dbo.Adressen A
		
				INNER JOIN 
				dbo.PersAdr PA ON A.Adr_ID = PA.Adr_ID
		   
	WHERE		Org_ID = @intID
	         
			AND	(PersAdr_inaktuell=@bPersAdr_inaktuell OR @bPersAdr_inaktuell IS NULL)

	RETURN

	END



-- Es handelt sich um eine Freizeit-Verknüpfung
If	@intVerknüpfung = 6

	BEGIN

	SELECT		PersAdr_ID, JUR_ID, A.Adr_ID,
				Adr_Straße, Adr_Nr_von, Adr_Nr_bis, Adr_Buchstabe, Adr_PLZ, Adr_Ort, Adr_Land, Adr_aktuell, PersAdr_inaktuell,
				0 AS Aktuellste_Adresse

	FROM		dbo.Adressen A
		
				INNER JOIN 
				dbo.PersAdr PA ON A.Adr_ID = PA.Adr_ID
		   
	WHERE		FZ_ID = @intID
	         
			AND	(PersAdr_inaktuell=@bPersAdr_inaktuell OR @bPersAdr_inaktuell IS NULL)

	RETURN

	END



-- Es handelt sich um eine Verknüpfung zu den Datenbankeinstellungen
If	@intVerknüpfung = 7

	BEGIN

	SELECT		PersAdr_ID, JUR_ID, A.Adr_ID,
				Adr_Straße, Adr_Nr_von, Adr_Nr_bis, Adr_Buchstabe, Adr_PLZ, Adr_Ort, Adr_Land, Adr_aktuell, PersAdr_inaktuell,
				0 AS Aktuellste_Adresse

	FROM		dbo.Adressen A
		
				INNER JOIN 
				dbo.PersAdr PA ON A.Adr_ID = PA.Adr_ID
		   
	WHERE		DE_ID = @intID
	         
			AND	(PersAdr_inaktuell=@bPersAdr_inaktuell OR @bPersAdr_inaktuell IS NULL)

	RETURN

	END



RETURN





GO
