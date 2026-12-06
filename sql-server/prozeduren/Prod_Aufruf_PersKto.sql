USE [Munus]
GO
/****** Objekt:  StoredProcedure [dbo].[Prod_Aufruf_PersKto]    Skriptdatum: 14.11.2026 23:19:07 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO



CREATE PROCEDURE [dbo].[Prod_Aufruf_PersKto] 
           
@intID					int,
@bPersKto_inaktuell		bit		= NULL,
@intVerknüpfungsart		int		= 0
		



AS  



-- Es handelt sich um eine Personenverknüpfung
IF	@intID > 0 AND @intVerknüpfungsart = 1

	BEGIN

	SELECT		PersKto_ID, Pers_ID, PersKto_inaktuell, K.Kto_ID, Kto_Nr, Kto_BLZ, Kto_Bank, Kto_aktuell
			   
	FROM		dbo.Konten K
	
				INNER JOIN 
				dbo.PersKto PK ON PK.Kto_ID = K.Kto_ID
		   
	WHERE		Pers_ID = @intID 
			AND	(PersKto_inaktuell = @bPersKto_inaktuell OR @bPersKto_inaktuell is null)

	RETURN

	END



-- Es handelt sich um eine Gemeindeverknüpfung
IF	@intID > 0 AND @intVerknüpfungsart = 2

	BEGIN

	SELECT		PersKto_ID, Gmd_ID, PersKto_inaktuell, K.Kto_ID, Kto_Nr, Kto_BLZ, Kto_Bank, Kto_Bank_Ort, Kto_aktuell
			   
	FROM		dbo.Konten K
	
				INNER JOIN 
				dbo.PersKto PK ON PK.Kto_ID = K.Kto_ID
		   
	WHERE		Gmd_ID = @intID 
			AND	(PersKto_inaktuell = @bPersKto_inaktuell OR @bPersKto_inaktuell is null)

	RETURN

	END


-- Es handelt sich um eine Jugendring-Verknüpfung
IF	@intID > 0 AND @intVerknüpfungsart = 3

	BEGIN

	SELECT		PersKto_ID, JUR_ID, PersKto_inaktuell, K.Kto_ID, Kto_Nr, Kto_BLZ, Kto_Bank, Kto_Bank_Ort, Kto_Onlinebanking, Kto_aktuell
			   
	FROM		dbo.Konten K
	
				INNER JOIN 
				dbo.PersKto PK ON PK.Kto_ID = K.Kto_ID
		   
	WHERE		JUR_ID = @intID 
			AND	(PersKto_inaktuell = @bPersKto_inaktuell OR @bPersKto_inaktuell is null)
	
	RETURN

	END



-- Es handelt sich um eine Verbands-Verknüpfung
IF	@intID > 0 AND @intVerknüpfungsart = 4

	BEGIN

	SELECT		PersKto_ID, VER_ID, PersKto_inaktuell, K.Kto_ID, Kto_Nr, Kto_BLZ, Kto_Bank, Kto_Bank_Ort, Kto_Onlinebanking, Kto_aktuell
			   
	FROM		dbo.Konten K
	
				INNER JOIN 
				dbo.PersKto PK ON PK.Kto_ID = K.Kto_ID
		   
	WHERE		VER_ID = @intID 
			AND	(PersKto_inaktuell = @bPersKto_inaktuell OR @bPersKto_inaktuell is null)
	
	RETURN

	END


-- Es handelt sich um eine Organisations-Verknüpfung
IF	@intID > 0 AND @intVerknüpfungsart = 5

	BEGIN

	SELECT		PersKto_ID, PK.FZ_ID, PersKto_inaktuell, K.Kto_ID, Kto_Nr, Kto_BLZ, Kto_Bank, Kto_Bank_Ort, Kto_Onlinebanking, Kto_aktuell
			   
	FROM		dbo.Konten K
	
				INNER JOIN 
				dbo.PersKto PK ON PK.Kto_ID = K.Kto_ID
		   
	WHERE		PK.Org_ID = @intID
			AND	(PersKto_inaktuell = @bPersKto_inaktuell OR @bPersKto_inaktuell is null)
	
	RETURN

	END



-- Es handelt sich um eine Freizeit-Verknüpfung
IF	@intID > 0 AND @intVerknüpfungsart = 6

	BEGIN

	SELECT		PersKto_ID, PK.FZ_ID, PersKto_inaktuell, K.Kto_ID, Kto_Nr, Kto_BLZ, Kto_Bank, Kto_Bank_Ort, Kto_Onlinebanking, Kto_aktuell
			   
	FROM		dbo.Konten K
	
				INNER JOIN 
				dbo.PersKto PK ON PK.Kto_ID = K.Kto_ID
		   
	WHERE		PK.FZ_ID = @intID
			AND	(PersKto_inaktuell = @bPersKto_inaktuell OR @bPersKto_inaktuell is null)
	
	RETURN

	END



-- Es handelt sich um eine Verknüpfung zu den Datenbankeinstellungen
IF	@intID > 0 AND @intVerknüpfungsart = 7

	BEGIN

	SELECT		PersKto_ID, DE_ID, PersKto_inaktuell, K.Kto_ID, Kto_Nr, Kto_BLZ, Kto_Bank, Kto_Bank_Ort, Kto_Onlinebanking, Kto_aktuell
			   
	FROM		dbo.Konten K
	
				INNER JOIN 
				dbo.PersKto PK ON PK.Kto_ID = K.Kto_ID
		   
	WHERE		DE_ID = @intID 
			AND	(PersKto_inaktuell = @bPersKto_inaktuell OR @bPersKto_inaktuell is null)
	
	RETURN

	END



RETURN




GO
