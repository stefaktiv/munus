USE [Zentraldateien]
GO
/****** Objekt:  StoredProcedure [dbo].[SP_Abarbeitung]    Skriptdatum: 15.11.2026 16:09:00 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO


CREATE PROCEDURE [dbo].[SP_Abarbeitung] 
           
@strSP_Name		nvarchar(20),
@strDatenbank	nvarchar(20)
		

AS

SET NOCOUNT ON


DECLARE	@strStoredProcedure	nvarchar(255)


SELECT @strStoredProcedure = @strDatenbank + '.dbo.' + @strSP_Name



SELECT OBJECT_DEFINITION(OBJect_ID(@strStoredProcedure)) AS Def, @strStoredProcedure AS SP







RETURN




GO
