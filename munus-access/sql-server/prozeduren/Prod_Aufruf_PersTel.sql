USE [Munus]
GO
/****** Objekt:  StoredProcedure [dbo].[Prod_Aufruf_PersTel]    Skriptdatum: 14.11.2026 23:19:07 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE PROCEDURE [dbo].[Prod_Aufruf_PersTel] 
           
@intID					int,
@bPersTel_inaktuell		bit		= NULL,
@intVerknüpfung			int
		


AS  




-- Es handelt sich um eine Personenverknüpfung
If	@intVerknüpfung = 1

	BEGIN

	SELECT		PersTel_ID, Pers_ID, PersTel_inaktuell, 
				R.Tel_ID, Tel_Landesvorwahl, Tel_Vorwahl, Tel_Rufnummer, Tel_Durchwahl, 
				Tel_Dienstlich, Tel_Privat, Tel_Handy, Tel_Fax, Tel_Aktuell
			   
	FROM		dbo.Rufnummern R

				INNER JOIN
				dbo.PersTel PT ON PT.Tel_ID = R.Tel_ID
		   
	WHERE		Pers_ID = @intID
			AND	(PersTel_inaktuell = @bPersTel_inaktuell OR @bPersTel_inaktuell is null)

	RETURN

	END



-- Es handelt sich um eine Gemeindeverknüpfung
If	@intVerknüpfung = 2

	BEGIN

	SELECT		PersTel_ID, Gmd_ID, PersTel_inaktuell, 
				R.Tel_ID, Tel_Landesvorwahl, Tel_Vorwahl, Tel_Rufnummer, Tel_Durchwahl, 
				Tel_Dienstlich, Tel_Privat, Tel_Handy, Tel_Fax, Tel_Aktuell
			   
	FROM		dbo.Rufnummern R

				INNER JOIN
				dbo.PersTel PT ON PT.Tel_ID = R.Tel_ID
		   
	WHERE		Gmd_ID = @intID
			AND	(PersTel_inaktuell = @bPersTel_inaktuell OR @bPersTel_inaktuell is null)

	RETURN

	END


-- Es handelt sich um eine Verbands-Verknüpfung
If	@intVerknüpfung = 3

	BEGIN

	SELECT		PersTel_ID, VER_ID, PersTel_inaktuell, 
				R.Tel_ID, Tel_Landesvorwahl, Tel_Vorwahl, Tel_Rufnummer, Tel_Durchwahl, 
				Tel_Dienstlich, Tel_Privat, Tel_Handy, Tel_Fax, Tel_Aktuell
			   
	FROM		dbo.Rufnummern R

				INNER JOIN
				dbo.PersTel PT ON PT.Tel_ID = R.Tel_ID
		   
	WHERE		VER_ID = @intID
			AND	(PersTel_inaktuell = @bPersTel_inaktuell OR @bPersTel_inaktuell is null)

	RETURN

	END



-- Es handelt sich um eine Jugendring-Verknüpfung
If	@intVerknüpfung = 4

	BEGIN

	SELECT		PersTel_ID, JUR_ID, PersTel_inaktuell, 
				R.Tel_ID, Tel_Landesvorwahl, Tel_Vorwahl, Tel_Rufnummer, Tel_Durchwahl, 
				Tel_Dienstlich, Tel_Privat, Tel_Handy, Tel_Fax, Tel_Aktuell
			   
	FROM		dbo.Rufnummern R

				INNER JOIN
				dbo.PersTel PT ON PT.Tel_ID = R.Tel_ID
		   
	WHERE		JUR_ID = @intID
			AND	(PersTel_inaktuell = @bPersTel_inaktuell OR @bPersTel_inaktuell is null)

	RETURN

	END


-- Es handelt sich um eine Organisations-Verknüpfung
If	@intVerknüpfung = 5

	BEGIN

	SELECT		PersTel_ID, JUR_ID, PersTel_inaktuell, 
				R.Tel_ID, Tel_Landesvorwahl, Tel_Vorwahl, Tel_Rufnummer, Tel_Durchwahl, 
				Tel_Dienstlich, Tel_Privat, Tel_Handy, Tel_Fax, Tel_Aktuell
			   
	FROM		dbo.Rufnummern R

				INNER JOIN
				dbo.PersTel PT ON PT.Tel_ID = R.Tel_ID
		   
	WHERE		Org_ID = @intID
			AND	(PersTel_inaktuell = @bPersTel_inaktuell OR @bPersTel_inaktuell is null)

	RETURN

	END


-- Es handelt sich um eine Freizeit-Verknüpfung
If	@intVerknüpfung = 6

	BEGIN

	SELECT		PersTel_ID, JUR_ID, PersTel_inaktuell, 
				R.Tel_ID, Tel_Landesvorwahl, Tel_Vorwahl, Tel_Rufnummer, Tel_Durchwahl, 
				Tel_Dienstlich, Tel_Privat, Tel_Handy, Tel_Fax, Tel_Aktuell
			   
	FROM		dbo.Rufnummern R

				INNER JOIN
				dbo.PersTel PT ON PT.Tel_ID = R.Tel_ID
		   
	WHERE		FZ_ID = @intID
			AND	(PersTel_inaktuell = @bPersTel_inaktuell OR @bPersTel_inaktuell is null)

	RETURN

	END



-- Es handelt sich um eine Verknüpfung zu den Datenbankeinstellungen
If	@intVerknüpfung = 7

	BEGIN

	SELECT		PersTel_ID, JUR_ID, PersTel_inaktuell, 
				R.Tel_ID, Tel_Landesvorwahl, Tel_Vorwahl, Tel_Rufnummer, Tel_Durchwahl, 
				Tel_Dienstlich, Tel_Privat, Tel_Handy, Tel_Fax, Tel_Aktuell
			   
	FROM		dbo.Rufnummern R

				INNER JOIN
				dbo.PersTel PT ON PT.Tel_ID = R.Tel_ID
		   
	WHERE		DE_ID = @intID
			AND	(PersTel_inaktuell = @bPersTel_inaktuell OR @bPersTel_inaktuell is null)

	RETURN

	END



RETURN





GO
