USE [Munus]
GO
/****** Objekt:  StoredProcedure [dbo].[Prod_Dlookup_Gemeindemitarbeit]    Skriptdatum: 14.11.2026 23:19:07 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO


CREATE PROCEDURE [dbo].[Prod_Dlookup_Gemeindemitarbeit] 

@intPers_ID		int

AS

DECLARE @intPersGmd_ID	int



SET	@intPersGmd_ID =	(	SELECT			PersGmd_ID

							FROM			Personen P
			
											LEFT OUTER JOIN
											Akt_Gemeinde(0) AS PG ON PG.Pers_ID = P.Pers_ID

							WHERE			P.Pers_ID = @intPers_ID

						)
				


IF @intPersGmd_ID IS NULL
   BEGIN
   SET @intPersGmd_ID = 0
   END



SELECT @intPersGmd_ID AS PersGmd_ID



RETURN






GO
