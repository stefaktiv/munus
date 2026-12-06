/*****************************************************************************
 * Munus - SQL-Server-Anmeldung für die Access-Datenbank anlegen
 *
 * Legt ein SQL-Server-Login an und berechtigt es in [Munus] und
 * [Zentraldateien]:
 *   - db_datareader, db_datawriter
 *   - EXECUTE auf das Schema dbo (gespeicherte Prozeduren, Funktionen)
 * Mehr braucht Access nicht; db_owner ist nicht nötig.
 *
 * Beide Datenbanken sind nötig: Viele Prozeduren in [Munus] lesen und
 * schreiben direkt in [Zentraldateien]. SQL Server prüft dort die Rechte
 * des angemeldeten Benutzers.
 *
 * Vorgehen:
 *   1. Unten bei @Login und @Passwort eigene Werte eintragen.
 *      Das Passwort NICHT speichern oder einchecken.
 *   2. Mit einer Administrator-Anmeldung (z. B. Windows) ausführen (F5).
 *   3. Login und Passwort in Access in der Tabelle Verbindungseinstellungen
 *      (Verb_UID, Verb_Passwort) eintragen.
 *
 * Das Skript kann mehrfach ausgeführt werden. Gibt es das Login schon, wird
 * nur das Passwort neu gesetzt und die Rechte werden ergänzt.
 *
 * Voraussetzung: Der Server erlaubt SQL-Server-Anmeldungen
 * (Server -> Eigenschaften -> Sicherheit -> "SQL Server- und
 * Windows-Authentifizierungsmodus", danach den SQL-Server-Dienst neu starten).
 *****************************************************************************/
GO

SET NOCOUNT ON;

DECLARE @Login    sysname       = N'munus_app';
DECLARE @Passwort nvarchar(128) = N'HIER_EIGENES_STARKES_PASSWORT';

DECLARE @sql nvarchar(MAX), @db sysname, @proc nvarchar(300);

-- --- Prüfungen: ohne eigenes Passwort oder ohne Datenbanken wird nichts geändert
IF @Passwort = N'HIER_EIGENES_STARKES_PASSWORT' OR LEN(@Passwort) < 12
BEGIN
    RAISERROR(N'Bitte oben bei @Passwort ein eigenes Passwort mit mindestens 12 Zeichen eintragen. Es wurde nichts geändert.', 16, 1);
    RETURN;
END
IF DB_ID(N'Munus') IS NULL OR DB_ID(N'Zentraldateien') IS NULL
BEGIN
    RAISERROR(N'Die Datenbanken [Munus] und [Zentraldateien] müssen zuerst aufgebaut werden (zentral_aufbau.sql, munus_aufbau.sql). Es wurde nichts geändert.', 16, 1);
    RETURN;
END

-- --- Login auf dem Server
IF NOT EXISTS (SELECT 1 FROM sys.server_principals WHERE name = @Login AND type = 'S')
BEGIN
    SET @sql = N'CREATE LOGIN ' + QUOTENAME(@Login) +
               N' WITH PASSWORD = ' + QUOTENAME(@Passwort, '''') +
               N', DEFAULT_DATABASE = [Munus], CHECK_POLICY = ON, CHECK_EXPIRATION = OFF';
    EXEC (@sql);
    PRINT N'Login ' + QUOTENAME(@Login) + N' angelegt.';
END
ELSE
BEGIN
    SET @sql = N'ALTER LOGIN ' + QUOTENAME(@Login) + N' WITH PASSWORD = ' + QUOTENAME(@Passwort, '''') + N'; ' +
               N'ALTER LOGIN ' + QUOTENAME(@Login) + N' ENABLE';
    EXEC (@sql);
    PRINT N'Login ' + QUOTENAME(@Login) + N' gab es schon: Passwort neu gesetzt.';
END

-- --- Benutzer und Rechte in beiden Datenbanken
DECLARE @Datenbanken TABLE (Name sysname);
INSERT INTO @Datenbanken VALUES (N'Munus'), (N'Zentraldateien');

-- Hinweis: EXEC (...) erlaubt nur Texte und Variablen, keine Funktionsaufrufe;
-- deshalb wird der Name vorher in @Q gesetzt.
SET @sql = N'
DECLARE @Q nvarchar(300) = QUOTENAME(@L);
IF DATABASE_PRINCIPAL_ID(@L) IS NULL
    EXEC (N''CREATE USER '' + @Q + N'' FOR LOGIN '' + @Q + N'' WITH DEFAULT_SCHEMA = [dbo]'');
ELSE
    EXEC (N''ALTER USER '' + @Q + N'' WITH LOGIN = '' + @Q);   -- verwaisten Benutzer neu zuordnen
EXEC (N''ALTER ROLE [db_datareader] ADD MEMBER '' + @Q);
EXEC (N''ALTER ROLE [db_datawriter] ADD MEMBER '' + @Q);
EXEC (N''GRANT EXECUTE ON SCHEMA::[dbo] TO '' + @Q);

SELECT  DB_NAME() AS Datenbank, @L AS Benutzer, r.name AS Recht
FROM    sys.database_role_members m
        JOIN sys.database_principals r ON r.principal_id = m.role_principal_id
        JOIN sys.database_principals u ON u.principal_id = m.member_principal_id
WHERE   u.name = @L
UNION ALL
SELECT  DB_NAME(), @L, N''EXECUTE auf Schema dbo''
FROM    sys.database_permissions p
        JOIN sys.database_principals u ON u.principal_id = p.grantee_principal_id
WHERE   u.name = @L AND p.permission_name = N''EXECUTE'' AND p.class_desc = N''SCHEMA'' AND p.state IN (''G'', ''W'');';

DECLARE @Fehler int = 0;
DECLARE curDB CURSOR LOCAL FAST_FORWARD FOR SELECT Name FROM @Datenbanken;
OPEN curDB;
FETCH NEXT FROM curDB INTO @db;
WHILE @@FETCH_STATUS = 0
BEGIN
    SET @proc = QUOTENAME(@db) + N'.sys.sp_executesql';    -- führt @sql in dieser Datenbank aus
    BEGIN TRY
        EXEC @proc @sql, N'@L sysname', @L = @Login;
        PRINT N'Rechte in ' + QUOTENAME(@db) + N' gesetzt.';
    END TRY
    BEGIN CATCH
        SET @Fehler = @Fehler + 1;
        PRINT N'FEHLER in ' + QUOTENAME(@db) + N': ' + ERROR_MESSAGE();
    END CATCH
    FETCH NEXT FROM curDB INTO @db;
END
CLOSE curDB;
DEALLOCATE curDB;

-- --- Anmeldemodus des Servers prüfen
IF @Fehler > 0
    RAISERROR(N'Die Rechte konnten nicht vollständig gesetzt werden (siehe Meldungen oben).', 16, 1);
ELSE IF CONVERT(int, SERVERPROPERTY('IsIntegratedSecurityOnly')) = 1
    RAISERROR(N'ACHTUNG: Der Server erlaubt nur Windows-Anmeldungen. Access kann sich mit diesem Login erst verbinden, wenn unter Server -> Eigenschaften -> Sicherheit "SQL Server- und Windows-Authentifizierungsmodus" eingestellt und der SQL-Server-Dienst neu gestartet ist (sonst Fehler 18456).', 10, 1) WITH NOWAIT;
ELSE
    PRINT N'Fertig. Login und Passwort jetzt in Access in der Tabelle Verbindungseinstellungen eintragen.';
GO


/*****************************************************************************
 * Optional: eigenes Administrator-Login für Wartungsprozeduren
 * (z. B. Indices_neu_erstellen, SYSTEM_UPDATE_STATISTICS), falls diese nicht
 * mit einer Windows-Anmeldung ausgeführt werden. Access braucht es nicht.
 * Zum Verwenden die Kommentarzeichen entfernen und ein eigenes Passwort setzen.
 *****************************************************************************
USE [master];
CREATE LOGIN [munus_admin] WITH PASSWORD = N'ANDERES_STARKES_PASSWORT', DEFAULT_DATABASE = [Munus], CHECK_POLICY = ON;
USE [Munus];
CREATE USER [munus_admin] FOR LOGIN [munus_admin];
ALTER ROLE [db_owner] ADD MEMBER [munus_admin];
USE [Zentraldateien];
CREATE USER [munus_admin] FOR LOGIN [munus_admin];
ALTER ROLE [db_owner] ADD MEMBER [munus_admin];
*/
