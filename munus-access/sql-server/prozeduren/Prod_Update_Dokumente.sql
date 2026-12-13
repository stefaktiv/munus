USE [Munus]
GO
/****** Objekt:  StoredProcedure [dbo].[Prod_Update_Dokumente]    Skriptdatum: 14.11.2026 23:19:07 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO



CREATE PROCEDURE [dbo].[Prod_Update_Dokumente]
           
	@intDS_ID					int,
	@intVER_ID					int,
	@intFZ_ID					int,
	@intFZ_Versand				bit,
	@intPersFZ_ID				int,
	@intDS_Verwendungszweck		int,
	@intDS_Zielgruppe			int,
	@strDS_Dateiname			nvarchar(50),
	@strDS_Dateiendung			nvarchar(10),
	@strDS_Copyright			nvarchar(100),
	@strDS_Copyright_Link		nvarchar(100),
	@strDS_Hashwert				nvarchar(50),
	@intBenutzer_ID				int				= 0,
	@intAufrufart				int				= 1


AS

SET NOCOUNT ON

DECLARE	@intAnzahl				int





-- Es sollen nur die übergebenen Werte geändert werden - Nullwerte werden ignoriert
IF	@intAufrufart = 1
	
	BEGIN
	UPDATE	dbo.Dokumentenspeicher

	SET		VER_ID							= COALESCE(@intVER_ID, VER_ID), 
			FZ_ID							= COALESCE(@intFZ_ID, FZ_ID), 
			FZ_Versand						= COALESCE(@intFZ_Versand, FZ_Versand), 
			PersFZ_ID						= COALESCE(@intPersFZ_ID, PersFZ_ID), 
			DS_Verwendungszweck				= COALESCE(@intDS_Verwendungszweck, DS_Verwendungszweck), 
			DS_Zielgruppe					= COALESCE(@intDS_Zielgruppe, DS_Zielgruppe), 
			DS_Dateiname					= COALESCE(@strDS_Dateiname, DS_Dateiname), 
			DS_Dateiendung					= COALESCE(@strDS_Dateiendung, DS_Dateiendung), 
			DS_Copyright					= COALESCE(@strDS_Copyright, DS_Copyright), 
			DS_Copyright_Link				= COALESCE(@strDS_Copyright_Link, DS_Copyright_Link), 
			DS_Hashwert						= COALESCE(@strDS_Hashwert, DS_Hashwert), 
			DS_Letzte_Änderung				= CONVERT(DATE, GETDATE()), 
			DS_geändert_durch				= @intBenutzer_ID 

	WHERE	DS_ID= @intDS_ID

	SELECT @@ROWCOUNT AS Treffer

	RETURN

	END



-- Es sollen alle Werte geändert werden - Nullwerte werden auch geschrieben
IF	@intAufrufart = 2
	BEGIN

	UPDATE	dbo.Dokumentenspeicher

	SET		VER_ID							= @intVER_ID, 
			FZ_ID							= @intFZ_ID, 
			FZ_Versand						= @intFZ_Versand, 
			PersFZ_ID						= @intPersFZ_ID, 
			DS_Verwendungszweck				= @intDS_Verwendungszweck, 
			DS_Zielgruppe					= @intDS_Zielgruppe, 
			DS_Dateiname					= @strDS_Dateiname, 
			DS_Dateiendung					= @strDS_Dateiendung, 
			DS_Copyright					= @strDS_Copyright, 
			DS_Copyright_Link				= @strDS_Copyright_Link,
			DS_Hashwert						= @strDS_Hashwert, 
			DS_Letzte_Änderung				= CONVERT(DATE, GETDATE()), 
			DS_geändert_durch				= @intBenutzer_ID 

	WHERE	DS_ID= @intDS_ID

	SELECT @@ROWCOUNT AS Treffer

	RETURN

	END








RETURN





GO
