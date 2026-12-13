<?php
/*****************************************************************************
 * Legt die Tabellen der Onlinekomponente an (sql/schema.sql), wenn sie fehlen.
 *
 * Aufruf: php datenbank.php WEBORDNER [neu]
 *   WEBORDNER  Ordner mit config/DBConnect.inc.php
 *   neu        Tabellen auch dann neu anlegen, wenn sie schon da sind
 *              (löscht alle Daten der Onlinekomponente)
 *****************************************************************************/

if (PHP_SAPI !== 'cli') {
    exit(1);
}

$web = rtrim((string) ($argv[1] ?? ''), '/');
$neu = ($argv[2] ?? '') === 'neu';
require $web.'/config/DBConnect.inc.php';

$pdo = new PDO("mysql:host=$Server;dbname=$DB;charset=utf8mb4", $user, $PW, [
    PDO::ATTR_ERRMODE => PDO::ERRMODE_EXCEPTION,
]);

$vorhanden = (bool) $pdo->query("SHOW TABLES LIKE 'Freizeiten'")->fetchColumn();
if ($vorhanden && ! $neu) {
    echo "Tabellen der Onlinekomponente sind vorhanden.\n";
    exit(0);
}

$sql = (string) file_get_contents(__DIR__.'/../sql/schema.sql');
// Kommentarzeilen entfernen, dann an den Semikolons am Zeilenende trennen
$sql = preg_replace('/^\s*--.*$/m', '', $sql);
$anzahl = 0;
foreach (preg_split('/;\s*$/m', $sql) as $befehl) {
    if (trim($befehl) !== '') {
        $pdo->exec($befehl);
        $anzahl++;
    }
}
echo ($neu ? 'Tabellen der Onlinekomponente neu angelegt' : 'Tabellen der Onlinekomponente angelegt')." ($anzahl Befehle).\n";
