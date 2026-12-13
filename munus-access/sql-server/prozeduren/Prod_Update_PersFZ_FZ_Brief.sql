USE [Munus]
GO
/****** Objekt:  StoredProcedure [dbo].[Prod_Update_PersFZ_FZ_Brief]    Skriptdatum: 14.11.2026 23:19:07 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE PROCEDURE [dbo].[Prod_Update_PersFZ_FZ_Brief] 

           
		@intFZ_ID								int,
		@dPersFZ_Freizeitbrief_verschickt_am	date,
		@dAnmeldedatum							date,
		@intBenutzer_ID						int,
	@strÄnderungshinweis	nvarchar(200)	= NULL	-- Hinweis zur Änderung, z. B. automatischer Vorgang




AS


SET NOCOUNT ON


UPDATE		PersFZ 

SET 
			PersFZ_Freizeitbrief_verschickt = 1,
			PersFZ_Freizeitbrief_verschickt_am = @dPersFZ_Freizeitbrief_verschickt_am,
			PersFZ_Letzte_Änderung = CONVERT(DATE, GETDATE()),
			PersFZ_geändert_durch = @intBenutzer_ID,
			PersFZ_Änderungshinweis = @strÄnderungshinweis
		
		
WHERE		FZ_ID = @intFZ_ID
		AND	PersFZ_Status_Person<>'Mitarbeiter'
		AND	PersFZ_Stornierung = 0
		AND	PersFZ_Absage = 0
		AND	PersFZ_Anmeldedatum < @dAnmeldedatum
		AND	PersFZ_Freizeitbrief_verschickt=0


SELECT @@ROWCOUNT AS Anzahl_geänderte



RETURN @@ROWCOUNT





GO
