# Omada SDN Controller v6 Installation und spätere Updates per Skript
Mit diesen einfachen Bash Skripten kann der Omada SDN Controller ab der Version 6 installiert und aktualisiert werden.

> [!NOTE]
> ### Erklärung zu SDN:
> SDN steht für Software Defined Networking - auch bekannt als TP-Link Omada Netzwerk-Anwendung oder TP-Link Omada Network Application

### <ins>Information:</ins>
In meinen Texten und Erklärungen werde ich mich an User orientieren, welche von einem Omada Hardware Controller zu einem Omada SDN Controller (Omada SDN Controller auf eigener Hardware) wechseln möchten, aber von einer Installation und zukünftigen Updates abgeschreckt werden.
Ich werde somit die Texte so einfach (umgangssprachlich) halten, damit alle Schritte ohne Probleme nachvollzogen werden können.

### <ins>Hintergrund:</ins>
Ich selbst teste und experimentiere sehr viel mit dem Omada SDN Controller auf verschiedenen Hardwaresystemen.
Allerdings nervte mich die ständige Neuinstallation und das Durchführen der Updates.
Deshalb entschloss ich mich, nach einer einfachen und simplen Möglichkeit zu suchen, diesen Aufwand zu Minimieren und weitgehend zu Automatisieren.
Entstanden sind daher 2 Skripte für die Installation und Aktualisierung.
Ein drittes Skript kam hinzu, da ich auch sehr gerne die zukünftige Neuerungen in Betaversionen teste.

Jeglichen Installationsaufwand auf einem neuen Hardwaresystem wollte ich so schnell wie möglich und mit wenig Aufwand erledigen können,
daher richtet sich diese Anleitung bewusst an Anwender, die keine Linux-Experten sind.
Deshalb erkläre ich jeden Schritt möglichst einfach und nachvollziehbar.

### <ins>Warum kein Hardware Controller:</ins>
Ich hatte zuvor den Hardware Controller OC200 sowie den Hardware Controller OC300 im aktiven Einsatz.
Beide Controller sind nach meiner Auffassung sehr träge, daher bin ich irgendwann auf eine eigne Hardwarelösung umgestiegen und vergleiche heute nur noch die Lauffähigkeit dieser Systeme.
Die Hardware Controller haben für mich auch einen weiteren entscheidenden Nachteil, während sich die Software immer weiter entwickelt und neue Ansprüche erfüllen muss, bleibt die Hardware auf dem selben Stand stehen.
Ein ständiger Neukauf von Hardware ist daher für viele Benutzer zu kostspielig und es müssen Kompromisse eingegangen werden.
Was z.B. bei älterer Hardware bedeutet, dass neue Funktionen ausbleiben oder sogar vorhandene Funktionen in einer neuen Softwareversion verschwinden.
Mein Hauptargument ist, dass ich neue Hardware Controller teuer bezahle und bei den Hardwareressourcen bereits beim Kauf an einer Grenze angekommen bin.

## Die einzelnen Skripte:
### <ins>Skript 1 - Installationsskript:</ins>
Das Installationsskript installiert den Omada SDN Controller ab Version 6 auf ein neues System. Es beinhaltet die benötigten Abhängigkeiten (openssh-server, openjdk-17-jre-headless, jsvc, curl, gnupg2, wget), installiert die benötigte Datenbank MongoDB 8.0 und startet alle Dienste. Somit ist nach der Installation nur noch der Zugriff über den Browser notwendig.

### <ins>Skript 2 - Updateskript:</ins>
Das Updateskript setzt voraus, dass der Omada SDN Controller v6 bereits lauffähig auf dem System installiert ist. Das Script stoppt und überprüft den laufenden Prozess des Omada SDN Controller, startet das Update auf die neue gewünschte Version und startet danach den Omada SDN Controller neu.

### <ins>Skript 3 - BETA-Updateskript:</ins>
Das BETA-Updateskript setzt ebenfalls voraus, dass der Omada SDN Controller v6 bereits lauffähig auf dem System installiert ist. Das Script stoppt und überprüft den laufenden Prozess des Omada SDN Controller, startet das Update auf die neue gewünschte BETA-Version und startet danach den Omada SDN Controller neu.
Da Betaversionen allerdings immer als ein gepacktes Archiv (ich nutze immer die Zip-Archive) vorhanden ist, ist es hier nötig dieses Archiv vor der Installation zu entpacken. Dieser Vorgang wird automatisch innerhalb des Skriptes dabei erledigt.

> [!WARNING]
> ## Warum Skript 2 und Skript 3 separat:
> Wer BETA-Versionen einsetzt und testet nimmt das Risiko auf sich, dass es sich bei einer Betaversion zwar um eine lauffähige Version handelt,
> allerdings
>
> - fehlerbehaftet sein kann
> - unvorhergesehen Fehler verursacht
> - falsche Darstellungen zeigt
> - fehlerhafte Übersetzungen aufweist
> - eingeschränkte neue Funktionen hat.
>
> Betaversionen sollten daher NIEMALS in einer produktiven Umgebung eingesetzt werden und deshalb habe ich diese Skripte getrennt behandelt.

## Voraussetzungen:
Die hier aufgelisteten Hardwaresysteme setze ich selbst bei meinen Tests ein. Sie sind von der Leistung her von gut bis hervorragend einzustufen, in der Anschaffung preislich akzeptabel und im Stromverbrauch sparsam.

### <ins>Hardware:</ins>
- Raspberry Pi 4 - 4 GB und 8 GB - MicroSD 32 GB und höher
- Raspberry Pi 5 - 8 GB und 16 GB - MicroSD 32 GB oder NVME M.2 SSD (z.B. WD Red SN700 250 GB) und höher
- DreamQuest Mini Plus (N95) - 8 GB und 12 GB - NVME M.2 SSD (z.B. WD Red SN700 250 GB) und höher
- Lenovo ThinkCentre M710q, M910q, M910x (i3-6100T 2/4, i5-6500T 4/4, i7-7700T 4/8) - 8 GB bis max. 32 GB - SATA SSD (z.B. WD Red SA500 500 GB) oder NVME M.2 SSD (z.B. WD Red SN700 250 GB) und höher

Ich habe natürlich noch viele weitere Systeme z.B. das NUC DN2820FYK mit 8 GB aus dem Jahr 2014, um zu testen was darauf noch lauffähig ist (Omada SDN Controller v6 mit Windows 10 ist lauffähig, mir allerdings doch etwas zu träge) und setze diese auch weiterhin als Testsysteme ein.
Für total überdimensionierte Tests setze ich auch ein System mit einem Ultra 9 Prozessor 285K, 128 GB DDR-5 RAM und einer NVME M.2 SSD WD SN700 2 TB ein (dieses System ist natürlich bezüglich des Stromverbrauches absolut nicht empfehlenswert).

Von den oben genannten Systemen bevorzuge ich die Raspberry Pi's und das DreamQuest Mini Plus. Alle 3 Systeme kann ich problemlos mit meinem Switch per POE mit Stromversorgen (ein entsprechender Adapter wird allerdings benötigt).
Bei mir aktiv im Einsatz ist das DreamQuest Mini Plus (N95) mit 12 GB LPDDR 5 Ram und einer NVME M.2 SSD (WD Red SN 250 GB) mit einem Stromverbrauch von 6-14 Watt. Zum Testen der Clustermöglichkeit des Omada SDN Controller v6 setzte ich ein weiteres DreamQuest Mini Plus System ein.

### <ins>Software:</ins>
 - Ubuntu 22.04
 - Ubuntu 24.04

Für die Installation von Ubuntu 22.04 gibt es im Netzt bereits genügend Anleitungen, daher werde ich hier nicht darauf eingehen.
Ich bin aber gerne bereit, bei Bedarf eine Schnellanleitung für die Installation auszuarbeiten.

## Vorgehensweise:
Für jedes Skript muss auf dem System eine Datei angelegt und ausführbar gemacht werden. Wer noch keinen SSH Server auf dem System laufen hat, kann das ganze natürlich mit einem angeschlossenem Monitor und einer angeschlossenen Tastatur direkt am System erledigen.
Der OpenSSH Server wird automatisch mit dem Skript 1 installiert und ermöglicht somit auch einen zukünftig einen Fernzugriff auf das Terminal.

Ich setze also hier voraus, dass irgendwie auf das Systemterminal zugegriffen werden kann, neben dem Root-Nutzer auch ein normaler Benutzer angelegt ist (das passiert bereits bei der Installation von Ubuntu 22.04) und der normale Benutzer bereits zur sudo-Gruppe gehört.
Fehlen die Rechte für die sudo-Gruppe oder ist sudo nicht installiert, sollte dies im Vorfeld nachgeholt werden (bei Ubuntu 22.04 hatte ich dies noch nicht).

##### sudo installieren
```bash
apt update && apt install sudo -y
```

##### Dem User die entsprechenden Rechte geben
```bash
sudo usermod -aG sudo benutzername
```
"benutzername" wird durch den tatsächlichen Namen des Benutzers ersetzt.

### <ins>Hier beginnt die eigentliche Vorgehensweise:</ins>

Als erstes sollten wir das System auf einen aktuellsten Stand bringen. Dies erledigen wir mit folgendem Befehl:
```bash
sudo apt update && sudo apt upgrade -y
```
> [!IMPORTANT]
> Wichtig: Wir aktualisieren unser Systsem NICHT auf eine neue Hauptversion.

### <ins>Die Skripte werden nun angelegt:</ins>
Nun werden die Skripte angelegt und ausführbar gemacht. Dies ist mit 3x Kopieren und 3x Einfügen je Script schnell erledigt.
Wenn das Beta-Updateskript nicht benötigt wird, ist schneller am Ziel. Jetzt aber mal Schritt für Schritt.

#### <ins>Skript 1 - Installationsskript:</ins>
Das Installationsskript hat die Aufgabe den Omada SDN Controller v6 mit allen benötigten Abhängigkeiten zu installieren.

Als erstes erstellen wir das Installationsskript
```bash
sudo nano omada-install.sh
```
Den Inhalt von Skript-1 komplett kopieren und in die erstellte Datei einfügen.
Mit Strg+o speichern und mit Strg+x die Datei schließen.

Ausführbar machen des Installationsskriptes
```bash
sudo chmod +x omada-install.sh
```

Um die Installation von Omada SDN Controller v6 zu starten, führen wir im Terminal nun den folgenden Befehl mit dem angehängtem URL-Downloadlink aus.
```bash
sudo ./omada-install.sh
```
> [!TIP]
> Den Downloadlink für den aktuellen [Omada SDN Controller](https://support.omadanetworks.com/us/download/software/omada-controller/) finden wir auf der Downloadseite von TP-Link.

> [!NOTE]
> Der auszuführende Befehl, um z.B. den Omada SDN Controller v6.0.0.24 zu installieren, sollte dann folgendermaßen aussehen:
> ```bash
> sudo ./omada-install.sh https://static.tp-link.com/upload/software/2025/202510/20251031/omada_v6.0.0.24_linux_x64_20251027202535.deb
> ```

#### <ins>Skript 2 - Updateskript:</ins>
Das Updateskript hat die Aufgabe den Omada SDN Controller v6 auf die gewünschte Version (z.B. von v6.0.0.24 auf v6.0.0.25) zu aktualisieren.

Als erstes erstellen wir das Updateskript
```bash
sudo nano omada-update.sh
```
Den Inhalt von Skript-2 komplett kopieren und in die erstellte Datei einfügen.
Mit Strg+o speichern und mit Strg+x die Datei schließen.

Ausführbar machen des Updateskriptes
```bash
sudo chmod +x omada-update.sh
```

Um das Update von Omada SDN Controller v6 zu starten, führen wir im Terminal nun den folgenden Befehl mit dem angehängtem URL-Downloadlink aus.
```bash
sudo ./omada-update.sh
```
> [!TIP]
> Den Downloadlink für den aktuellen [Omada SDN Controller](https://support.omadanetworks.com/us/download/software/omada-controller/) finden wir auf der Downloadseite von TP-Link.

> [!NOTE]
> Der auszuführende Befehl, um z.B. den Omada SDN Controller auf v6.0.0.25 zu aktualisieren, sollte dann folgendermaßen aussehen:
> ```bash
> sudo ./omada-update.sh https://static.tp-link.com/upload/software/2025/202512/20251203/omada_v6.0.0.25_linux_x64_20251120205747.deb
> ```

#### <ins>Skript 3 - BETA-Updateskript:</ins>
Das BETA-Updateskript hat die Aufgabe den Omada SDN Controller v6 auf die gewünschte Beta-Version (z.B. von v6.0.0.25 auf v6.0.0.25) zu aktualisieren.
Als erstes erstellen wir das Updateskript
```bash
sudo nano omada-update-beta.sh
```

Den Inhalt von Skript-3 komplett kopieren und in die erstellte Datei einfügen.
Mit Strg+o speichern und mit Strg+x die Datei schließen.

Ausführbar machen des Updateskriptes
```bash
sudo chmod +x omada-update-beta.sh
```

Um das Update von Omada SDN Controller v6 zu starten, führen wir im Terminal nun den folgenden Befehl mit dem angehängtem URL-Downloadlink aus.
```bash
sudo ./omada-update-beta.sh
```

> [!TIP]
> Den Downloadlink für die aktuelle [Omada SDN Controller Beta-Version](https://community.tp-link.com/en/business/forum/582) finden wir im TP-Link Forum.  
> Hier ist es jetzt dringend erforderlich, genau auf die Bezeichnung zu achten.  
> Denn der Omada SDN Controller wird hier als *``Omada Network Application``* bezeichnet.  
>   
> Ein entsprechender Seitentitel könnte wie folgt aussehen:  
> ``Omada_Network_Application_V6.1.x.x Pre-Release Firmware (Updated on 9th Jan, 2026)``
>   
> Weiter unten in der Seite finden wir den Bereich:  
> ``Firmware Download -> Firmware Download Link -> Direct Download``
>   
> Dies schaut etwa so aus:  
>  
> Omada_Network_Application_v6.1.0.18 Windows (Windows 10/11/Server, 64-bit Recommended)  
> Omada_Network_Application_v6.1.0.18_linux_x64.tar.gz  
> Omada_Network_Application_v6.1.0.18_linux_x64.deb  
>   
> ~Omada_Network_Application_v6.1.0.17 Windows (Windows 10/11/Server, 64-bit Recommended)~  
> ~Omada_Network_Application_v6.1.0.17_linux_x64.tar.gz~  
> ~Omada_Network_Application_v6.1.0.17_linux_x64.deb~  
>   
> ~Omada_Network_Application_v6.1.0.11 Windows (Windows 10/11/Server, 64-bit Recommended)~  
> ~Omada_Network_Application_v6.1.0.11_linux_x64.tar.gz~  
> ~Omada_Network_Application_v6.1.0.11_linux_x64.deb~  
>   

> [!IMPORTANT]
> Wir kopieren nun den Downloadlink ``Omada_Network_Application_v6.1.0.18_linux_x64.deb``  
> Erkennbar ist nun, dass der Downloadlink auf ``.deb.zip`` endet.  
> https://static.tp-link.com/upload/beta/2026/202601/20260109/Omada_Network_Application_v6.1.0.18_linux_x64_20260109092432.deb.zip  

> [!NOTE]
> Der auszuführende Befehl, um z.B. den Omada SDN Controller auf Beta v6.1.0.18 zu aktualisieren, sollte dann folgendermaßen aussehen:
> ```bash
> sudo ./omada-update-beta.sh https://static.tp-link.com/upload/beta/2026/202601/20260109/Omada_Network_Application_v6.1.0.18_linux_x64_20260109092432.deb.zip
> ```

> [!IMPORTANT]
> HERZLICHEN GLÜCKWUNSCH
> Wenn wir hier unten angekommen sind, sollten wir nun einen frisch aufgesetzten und lauffähigen Omada SDN Controller v6 haben und zukünftige Aktualisierungen schnell erledigen können.
