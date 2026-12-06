USE [Munus]
GO
/****** Objekt:  StoredProcedure [dbo].[Prod_Update_Banken]    Skriptdatum: 14.11.2026 23:19:07 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE PROCEDURE [dbo].[Prod_Update_Banken]


	@intBank_ID							int				= 0,
	@strBank_Name						nvarchar(100)	= NULL,
	@strBank_Ort						nvarchar(50)	= NULL,
	@strBank_Ort_Zusatz					nvarchar(50)	= NULL,
	@strBank_PLZ						nvarchar(10)	= NULL,
	@strBank_BLZ						nvarchar(15)	= NULL,
	@strBank_BIC						nvarchar(20)	= NULL



AS

SET NOCOUNT ON

IF 	@intBank_ID = 0
	RETURN


UPDATE [Zentraldateien].[dbo].Banken

SET

	Bank_Name					= COALESCE(@strBank_Name, Bank_Name), 
	Bank_Ort					= COALESCE(@strBank_Ort, Bank_Ort), 
	Bank_Ort_Zusatz				= COALESCE(@strBank_Ort_Zusatz, Bank_Ort_Zusatz), 
	Bank_PLZ					= COALESCE(@strBank_PLZ, Bank_PLZ), 
	Bank_BLZ					= COALESCE(@strBank_BLZ, Bank_BLZ), 
	Bank_BIC					= COALESCE(@strBank_BIC, Bank_BIC)


WHERE Bank_ID= @intBank_ID


SELECT @@ROWCOUNT AS Treffer


RETURN



GO
