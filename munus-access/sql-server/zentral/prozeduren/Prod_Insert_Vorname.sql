USE [Zentraldateien]
GO
/****** Objekt:  StoredProcedure [dbo].[Prod_Insert_Vorname]    Skriptdatum: 15.11.2026 16:09:00 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO



CREATE PROCEDURE [dbo].[Prod_Insert_Vorname] 
           
		@strVN_Vorname			nvarchar(50)	= NULL,
		@strVN_Geschlecht		nvarchar(20)	= NULL
		

AS



SET NOCOUNT ON


DECLARE @intVN_ID int


INSERT INTO [Zentraldateien].[dbo].[Vornamen]
					
			(	VN_Vorname,
				VN_Geschlecht
			)
     
	 	 VALUES

			(	@strVN_Vorname,
				@strVN_Geschlecht
			
			)
				
				
				

-- Jetzt die ID holen
SET @intVN_ID = SCOPE_IDENTITY();        


-- ID als Ausgabewert laden
SELECT @intVN_ID AS VN_ID



RETURN @intVN_ID


GO
