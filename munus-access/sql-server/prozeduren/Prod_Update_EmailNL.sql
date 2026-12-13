USE [Munus]
GO
/****** Objekt:  StoredProcedure [dbo].[Prod_Update_EmailNL]    Skriptdatum: 14.11.2026 23:19:07 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO


CREATE PROCEDURE [dbo].[Prod_Update_EmailNL] 

           
		@intEmailNL_ID					int				= NULL,
		@intEmail_ID					int				= NULL,  
		@intNL_ID						int				= NULL,  
		@bEmailNL_inaktuell				bit				= NULL,
		@intBenutzer_ID  				int


AS


SET NOCOUNT ON


DECLARE @dEmailNL_inaktuell_seit date


IF @bEmailNL_inaktuell = 1
   BEGIN
   SET @dEmailNL_inaktuell_seit = CONVERT(DATE, GETDATE())
   END


UPDATE EmailNL 

SET 

Email_ID = COALESCE(@intEmail_ID, Email_ID),
NL_ID = COALESCE(@intNL_ID, NL_ID),
EmailNL_inaktuell = COALESCE(@bEmailNL_inaktuell, EmailNL_inaktuell),
EmailNL_inaktuell_seit = COALESCE(@dEmailNL_inaktuell_seit, EmailNL_inaktuell_seit),
EmailNL_Letzte_Änderung = CONVERT(DATE, GETDATE()),
EmailNL_geändert_durch = @intBenutzer_ID


WHERE EmailNL_ID = @intEmailNL_ID



RETURN @@ROWCOUNT






GO
