# Omada SDN Controller v6 Installation und Updates per Script
Mit diesen einfachen Bash Scripten kann der Omada SDN Controller ab der Version 6 intsalliert unf geupdatet werden.

### Info:
In meinen Texten und Erklärungen werde ich mich an User orientieren, welche von einem Omada Hardware Controller zu einem Omada SDN Controller (Software Controller) wechseln möchen, aber von einer Installation und zukünftigen Updates abgeschreckt werden.
Ich werde somit die Texte so einfach (umgangssprachlich) halten, damit alle Schrite ohne Probleme verstanden werden können.

### Hintergurund:
Ich selbst Teste sehr viel mit dem Omada SDN Controller auf verschiedenen Hardwaresystemen.
Allerdings nervte mich die ständige Neuinstallation und das Durchführen der Updates.
Deshalb entschloss ich mich nach einer einfachen und simplen Möglichkeit diesen Aufwand zu Minimieren und weitgehent zu Automatisieren.
Entstanden sind daher 2 Scripe für die Installation und Aktuallisierung.
Ein 3. Script kam hinzu, da ich auch sehr gerne die zukünftige Neuerungen der Betaversionen teste.

Jeglichen Installationsaufwand auf einem neuen Hardwaresystem wollte ich so schnell wie möglich und mit wenig Aufwand erledigen können.

## Die einzelnen Scripte:
### Script 1 - Installationsscript:
Das Installationsscript installiert den Omada SDN Controller ab Version 6 auf ein neues System. Es beinhaltet die benötigten Abhängikeiten (openssh-server, openjdk-17-jre-headless, jsvc, curl, gnupg2, wget), installiert die benötigte Datenbank MongoDB 8.0 und startet alle Dienste. Somit ist nach der Installation nur noch der Zugriff über den Browser notwendig.

### Script 2 - Updatescript:
Das Updatescript setzt voraus, dass der Omada SDN Controller v6 bereits lauffähig auf dem System installiert ist. Das Script stopt und überprüft den laufenden Prozess des Omada SDN Controller, startet das Update auf die neue gewünsche Version und startet danach den Omada SDN Controller neu.

### Script 3 - BETA-Updatescript:
Das BETA-Updatescript setzt ebenfalls voraus, dass der Omada SDN Controller v6 bereits lauffähig auf dem System installiert ist. Das Script stopt und überprüft den laufenden Prozess des Omada SDN Controller, startet das Update auf die neue gewünsche BETA-Version und startet danach den Omada SDN Controller neu.
Da Betaversionen allerdings immer als ein gepacktes Archiv (ich nutze immer die Zip-Archive) vorhanden ist, ist es hier nötig dieses Archiv vor der Installation zu entpacken. Dieser Vorgang wird automatisch innerhalb des Scriptes dabei erledigt.

## Warum Script 2 und Script 3 getrennt:
Wer BETA-Verionen einsetzt und testet weiss, dass es sich bei einer Betaversion um eine Version handelt die lauffähig ist,
allerdings

- fehlerbehaftet sein kann
- unvorhergesehen Fehler verursacht
- falsche Darstellungen zeigt
- fehlerhafte Übersetzungen aufweist
- eingeschränkte neue Funktionen hat.

Betaversionen sollten daher NIEMALS in einer produktiven Umgebung eingesetzt werden und deshalb habe ich diese Scripte getrennt behandelt.

## Voraussetzungen:
Die hier aufgelisteten Hardwaresysteme setze ich selbst bei meinen Tests ein. Sie sind von der Leiszung her von gut bis hervorragend einzustufen, in der Anschaffung preislich akzeptabel und im Stromverbrauch sparsam.

### Hardware:
- Raspberry Pi 4 - 4 GB und 8 GB - MicroSD 32 GB und höher
- Raspberry Pi 5 - 8 GB und 16 GB - MicroSD 32 GB oder NVME M.2 SSD (z.B. WD Red SN700 250 GB) und höher
- DreamQuest Mini Plus (N95) - 8 GB und 12 GB - NVME M.2 SSD (z.B. WD Red SN700 250 GB) und höher
- Lenovo ThinkCentre M710q, M910q, M910x (i3-6100T 2/4, i5-6500T 4/4, i7-7700T 4/8) - 8 GB bis max. 32 GB - SATA SSD (z.B. WD Red SA500 500 GB) oder NVME M.2 SSD (z.B. WD Red SN 250 GB) und höher

Ich habe natürlich noch viele weitere Systeme z.B. das NUC DN2820FYK mit 8 GB aus dem Jahr 2014, um zu testen was darauf noch lauffähig ist (Omada SDN Controller v6 mit Windows 10 ist lauffähig, mir allerdings doch etwas zu träge) und setze diese auch weiterhin als Testsysteme ein.
Für total überdimensionierte Tests setze ich auch ein System mit einem Ultra 9 Prozessor 285K, 128 GB DDR-5 RAM und einer NVME M.2 SSD WD SN700 2 TB ein (dieses System ist natürlich bezüglich des Stromverbrauches absolut nicht empfehlenswert).

Von den oben genannten Sytemen bevorzuge ich die Rasperry Pi's und das DreamQuest Mini Plus. Alle 3 Systeme kann ich problemlos mit meinem Switch per POE mit Stromversorgen (ein entsprechender Adapter wird allerdings benötigt). Bei mir aktiv im Einsatz ist das DreamQuest Mini Plus (N95) mit 12 GB LPDDR 5 Ram und einer NVME M.2 SSD (WD Red SN 250 GB) mit einem Stromverbrauch von 6-14 Watt. Zum Testen der Clustermöglichkeit des Omada SDN Controller v6 setzte ich ein weiteres DreamQuest Mini Plus System ein.

### Software:
 - Ubuntu 22.04

Für die Installation von Ubuntu 22.04 gibt es im Netzt bereits genügend Anletungen, daher werde ich hier nicht darauf eingehen.
Ich bin aber gerne bereit, bei Bedarf aine Schnellanleitung für die Installation auszuarbeiten.

## Vorgehensweise:
Für jedes Script muss auf dem System eine Datei angelegt und ausführbar gemacht werden. Wer noch keinen SSH Server auf dem System laufen hat, kann das ganze natürlich mit einem angeschlossenem Monitor und einer angeschlossenen Tastatur direkt am System erledigen.
Der OpenSSH Server wird automatisch mit dem Script 1 installiert und ermöglicht somit auch einen zukünftig einen Fernzugriff auf das Terminal.

Ich setze also hier voraus, dass irgenwie auf das Systemterminal zugegriffen werden kann, neben dem Root-Nutzer auch ein normaler Benutzer angelegt ist (das passiert bereits bei der Installation von Ubuntu 22.04) und der normale Benutzer bereits zur sudo-Gruppe gehört.
Fehlen die Rechte für die sudo-Gruppe oder ist sudo nicht installiert, sollte dies im Vorfeld nachgeholt werden (bei Ubuntu 22.04 hatte ich dies noch nicht).

##### Sudo installieren
```bash
apt update && apt install sudo -y
```

##### Dem User die entsprechenden Rechte geben
```bash
sudo usermod -aG sudo benutzername
```
"benutzername" wird durch den tatsächlichen Namen des Benutzers ersetzt.

### Hier beginnt die eigentliche Vorgehensweise

Als erstes sollten wir das System auf einen aktuellsten Stand bringen. Dies erledigen wir mit folgendem Befehl:
```bash
sudo apt update && sudo apt upgrade -y
```
Wichtig: Wir aktuallisieren unser Sytsem NICHT auf eine neue Hauptversion.

### Die Scripte werden nun angelegt
Mun werden die Scripte angelegt und ausführbar gemacht. Dies ist mit 3x Kopieren und 3x Einfügen je Script schnell erledigt.
Wenn das Beta-Updatescript nicht benötigt wird, ist schneller am Ziel. Jetzt aber mal Schritt für Schritt.

#### Script 1 - Installationsscript
Das Installationsscript hat die Aufgabe den Omada SDN Controller v6 mit allen benötigten Abhängikeiten zu installieren.
Als erstes erstellen wir das Installationsscript
```bash
sudo nano omada-install.sh
```
Den Inhalt von Script-1 komplett kopieren und in die erstellte Datei einfügen.
Mit Strg+O speichern und mit Strg+x die Datei schließen.

Ausführbar machen der Installationsdatei
```bash
sudo nano omada-install.sh
```

Um die Installtion von Omada SDN Controller v6 zu starten führen wir den folgenden Befehl mit dem angehängtem URL-Downloadlink aus.
```bash
sudo omada-install.sh
```
Den Downloadlink finden wir auf der Downloadseite von TP-Link unter

LINK

Der auszuführende Befehl um den Omada SDN Controller v6.0.0.25 sollte dann folgendermaßen aussehen:
```bash
sudo omada-install.sh
```
