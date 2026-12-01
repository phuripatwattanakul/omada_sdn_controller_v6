# Omada SDN Controller v6 Installation und spätere Updates per Skript

Mit diesen einfachen Bash-Skripten kann der Omada SDN Controller der Versionsreihen 6.3 und 6.4 auf eigener Hardware installiert und aktualisiert werden.

**Stand: 01.12.2026 – Release Candidate 1 (RC1)**

> [!NOTE]
> ### Erklärung zu SDN:
> SDN steht für Software Defined Networking. Der Software-Controller von TP-Link wird auch als Omada Netzwerk-Anwendung oder Omada Network Application bezeichnet.

### <ins>Information:</ins>
In meinen Texten und Erklärungen werde ich mich an Usern orientieren, welche von einem Omada Hardware Controller zu einem Omada SDN Controller (Omada SDN Controller auf eigener Hardware) wechseln möchten, aber von einer Installation und zukünftigen Updates abgeschreckt werden.
Ich werde somit die Texte so einfach (umgangssprachlich) halten, damit alle Schritte ohne Probleme nachvollzogen werden können.

### <ins>Hintergrund:</ins>
Ich selbst teste und experimentiere sehr viel mit dem Omada SDN Controller auf verschiedenen Hardwaresystemen.
Allerdings nervte mich die ständige Neuinstallation und das Durchführen der Updates.
Deshalb entschloss ich mich, nach einer einfachen und simplen Möglichkeit zu suchen, diesen Aufwand zu minimieren und weitgehend zu automatisieren.
Entstanden sind daher 2 Skripte für die Installation und Aktualisierung.
Ein drittes Skript kam hinzu, da ich auch sehr gerne die zukünftigen Neuerungen in Betaversionen teste.

Jeglichen Installationsaufwand auf einem neuen Hardwaresystem wollte ich so schnell wie möglich und mit wenig Aufwand erledigen können,
daher richtet sich diese Anleitung bewusst an Anwender, die keine Linux-Experten sind.
Deshalb erkläre ich jeden Schritt möglichst einfach und nachvollziehbar.

Mit der Versionsreihe 6.4 und dem Wechsel von Java 17 auf Java 21 war es notwendig, die Skripte zu überarbeiten. Dabei habe ich auch die Sicherheitsprüfungen, die Datensicherung und die Überprüfung des Controllerstarts erweitert. Der Aufruf der einzelnen Skripte bleibt dabei so einfach wie bisher.

### <ins>Warum kein Hardware Controller:</ins>
Ich hatte zuvor den Hardware Controller OC200 sowie den Hardware Controller OC300 im aktiven Einsatz.
Beide Controller sind nach meiner Auffassung sehr träge, daher bin ich irgendwann auf eine eigene Hardwarelösung umgestiegen und vergleiche heute nur noch die Lauffähigkeit dieser Systeme.
Die Hardware Controller haben für mich auch einen weiteren entscheidenden Nachteil: Während sich die Software immer weiter entwickelt und neue Ansprüche erfüllen muss, bleibt die Hardware auf demselben Stand stehen.
Ein ständiger Neukauf von Hardware ist daher für viele Benutzer zu kostspielig und es müssen Kompromisse eingegangen werden.
Was z. B. bei älterer Hardware bedeutet, dass neue Funktionen ausbleiben oder sogar vorhandene Funktionen in einer neuen Softwareversion verschwinden können.
Mein Hauptargument ist, dass ich neue Hardware Controller teuer bezahle und bei den Hardwareressourcen bereits beim Kauf an einer Grenze angekommen bin.

## Die einzelnen Skripte:

### <ins>Skript 1 - Installationsskript:</ins>
Das [Installationsskript](omada-install.sh) (V0.2) installiert den Omada SDN Controller v6.3 oder v6.4 auf einem neuen, ausschließlich für Omada vorgesehenen System. Es installiert die benötigten Abhängigkeiten (openssh-server, die passende OpenJDK-Laufzeit, jsvc, curl, gnupg2, wget, ca-certificates und lsof) sowie MongoDB 8.0. Die benötigte Java-Version wird automatisch anhand der heruntergeladenen Controller-Version ausgewählt.

Das Skript prüft vorab, ob bereits ein Controller oder eine MongoDB-Installation vorhanden ist, und schützt bestehende Datenbestände vor einer unbeabsichtigten Neuinstallation. Nach der Installation werden der Controllerstart, die tatsächlich verwendete Java-Version und die Erreichbarkeit der Weboberfläche geprüft.

### <ins>Skript 2 - Updateskript:</ins>
Das [Updateskript](omada-update.sh) (V0.2) setzt voraus, dass der Omada SDN Controller v6 bereits lauffähig auf dem System installiert ist. Es prüft das heruntergeladene Paket, die benötigte Java-Version und die geplanten Paketänderungen. Bei Bedarf wird die neue Java-Version parallel zur bisherigen installiert.

Das Skript stoppt den laufenden Omada SDN Controller, überprüft die Prozess- und Datenbankruhe und erstellt eine lokale Datensicherung. Erst danach wird die benötigte Java-Version aktiviert und das eigentliche Update durchgeführt. Anschließend wird die Betriebsbereitschaft des Controllers geprüft.

### <ins>Skript 3 - BETA-Updateskript:</ins>
Das [BETA-Updateskript](omada-update-beta.sh) (V0.1) setzt ebenfalls voraus, dass der Omada SDN Controller v6 bereits lauffähig auf dem System installiert ist. Es verfügt über dieselben grundlegenden Prüfungen und Sicherungsmechanismen wie das reguläre Updateskript.

Da ich bei Betaversionen die von TP-Link bereitgestellten ZIP-Archive nutze, wird das Archiv vor dem Update geprüft und die darin enthaltene DEB-Datei automatisch entpackt. Unterstützt wird ein `.deb.zip`-Archiv mit genau einer DEB-Datei.

> [!WARNING]
> ## Warum Skript 2 und Skript 3 separat:
> Wer BETA-Versionen einsetzt und testet, nimmt das Risiko auf sich, dass es sich bei einer Betaversion zwar um eine lauffähige Version handelt, die allerdings
>
> - fehlerbehaftet sein kann
> - unvorhergesehene Fehler verursacht
> - falsche Darstellungen zeigt
> - fehlerhafte Übersetzungen aufweist
> - eingeschränkte neue Funktionen hat.
>
> Betaversionen sollten daher NIEMALS in einer produktiven Umgebung eingesetzt werden und deshalb habe ich diese Skripte getrennt behandelt.

## Voraussetzungen:
Die hier aufgelisteten Hardwaresysteme setze ich selbst bei meinen Tests ein. Sie sind von der Leistung her von gut bis hervorragend einzustufen, in der Anschaffung preislich akzeptabel und im Stromverbrauch sparsam.

### <ins>Hardware:</ins>
- Raspberry Pi 4 - 4 GB und 8 GB - MicroSD 32 GB und höher
- Raspberry Pi 5 - 8 GB und 16 GB - MicroSD 32 GB oder NVMe M.2 SSD (z. B. WD Red SN700 250 GB) und höher
- DreamQuest Mini Plus (N95) - 8 GB und 12 GB - NVMe M.2 SSD (z. B. WD Red SN700 250 GB) und höher
- Lenovo ThinkCentre M710q, M910q, M910x (i3-6100T 2/4, i5-6500T 4/4, i7-7700T 4/8) - 8 GB bis max. 32 GB - SATA SSD (z. B. WD Red SA500 500 GB) oder NVMe M.2 SSD (z. B. WD Red SN700 250 GB) und höher

Ich habe natürlich noch viele weitere Systeme, z. B. das NUC DN2820FYK mit 8 GB aus dem Jahr 2014, um zu testen, was darauf noch lauffähig ist (Omada SDN Controller v6 mit Windows 10 ist lauffähig, mir allerdings doch etwas zu träge), und setze diese auch weiterhin als Testsysteme ein.
Für total überdimensionierte Tests setze ich auch ein System mit einem Ultra 9 Prozessor 285K, 128 GB DDR-5 RAM und einer NVMe M.2 SSD WD SN700 2 TB ein (dieses System ist natürlich bezüglich des Stromverbrauches absolut nicht empfehlenswert).

Von den oben genannten Systemen bevorzuge ich die Raspberry Pis und das DreamQuest Mini Plus. Alle 3 Systeme kann ich problemlos mit meinem Switch per PoE mit Strom versorgen (ein entsprechender Adapter wird allerdings benötigt).
Bei mir aktiv im Einsatz ist das DreamQuest Mini Plus (N95) mit 12 GB LPDDR5 RAM und einer NVMe M.2 SSD (WD Red SN700 250 GB) mit einem Stromverbrauch von 6–14 Watt. Zum Testen der Clustermöglichkeit des Omada SDN Controller v6 setze ich ein weiteres DreamQuest Mini Plus System ein.

> [!IMPORTANT]
> Die Hardwareaufzählung beschreibt meine bisherigen Testsysteme und ist keine Kompatibilitäts- oder Mindestanforderungsliste für die neuen Skripte.
> Die aktuelle Skriptgeneration wurde auf einem DreamQuest Mini Plus (N95) mit Ubuntu 24.04 LTS (amd64) praktisch getestet. Raspberry Pi (ARM) und die übrigen genannten Systeme sind für diese Skriptgeneration noch nicht praktisch abgenommen.

### <ins>Software:</ins>
- Ubuntu 24.04 LTS (Noble), 64 Bit (amd64 / x86-64)
- Prozessor mit AVX-Unterstützung (auch bei einer virtuellen Maschine erforderlich)
- systemd, Internetzugang, funktionierende Namensauflösung und gültige Systemzertifikate
- Ein normaler Benutzer mit sudo-Rechten sowie Zugriff auf ein interaktives Terminal
- Ausreichend freier Speicherplatz für die Installation und bei Updates zusätzlich für die lokale Datensicherung

Für die Vorprüfung des Installationsskripts muss `curl` oder `wget` bereits vorhanden sein. Die Updateskripte benötigen außerdem u. a. `curl`, `python3`, `lsof`, `tar`, `flock`, `ss` und die Debian-Paketwerkzeuge.

Für die Installation von Ubuntu 24.04 gibt es im Netz bereits genügend Anleitungen, daher werde ich hier nicht darauf eingehen.
Ich bin aber gerne bereit, bei Bedarf eine Schnellanleitung für die Installation auszuarbeiten.

> [!IMPORTANT]
> Ubuntu 22.04 war Bestandteil meiner bisherigen Anleitung, wird von dieser Skriptgeneration aber noch nicht unterstützt. Die Skripte prüfen das Betriebssystem und die Architektur vorab.
> Die aktuelle Fassung ist für lokale Einzelcontroller auf dedizierten Omada-Systemen vorgesehen. Hot-Standby, Distributed Cluster und externe Datenbanken sind nicht freigegeben. Die direkte Neuinstallation von 6.4 und das reguläre Update auf 6.4 sind im Code vorgesehen, aber noch nicht praktisch abgenommen.

### <ins>Welche Java-Version wird benötigt:</ins>

| Zielversion des Omada SDN Controller | Benötigte Java-Version |
| --- | --- |
| v6.3.x.x | OpenJDK 17 |
| v6.4.x.x | OpenJDK 21 |

Die Auswahl erledigen die Skripte automatisch. Java 17 wird bei einem Update auf Java 21 nicht automatisch deinstalliert. Die Umschaltung erfolgt systemweit erst nach dem Stopp des bisherigen Controllers. Daher sollten die Skripte ausschließlich auf einem für Omada vorgesehenen System eingesetzt werden.

> [!NOTE]
> Bei der getesteten Version 6.4.0.33 steht Java 17 noch in den Paketabhängigkeiten, obwohl der eigentliche Hersteller-Installer Java 21 voraussetzt. Die Skripte berücksichtigen deshalb die tatsächliche Zielversion und nicht nur die Paketabhängigkeiten.

### <ins>Warum wird der MongoDB-Systemdienst nicht mehr gestartet:</ins>
MongoDB 8.0 wird weiterhin benötigt und vollständig installiert. Omada startet jedoch seine eigene MongoDB-Instanz auf Port 27217 und nutzt einen eigenen Datenbestand. Der zusätzliche MongoDB-Systemdienst auf Port 27017 wird dafür im getesteten Einzelcontrollerbetrieb nicht benötigt.

Das Installationsskript maskiert den Systemdienst bereits vor der Installation der MongoDB-Pakete und lässt ihn nach erfolgreicher Controllerprüfung deaktiviert. Ich habe die Neuinstallation von Omada 6.3.0.44 sowie das anschließende Update auf 6.4.0.33 inklusive Systemneustarts mit deaktiviertem Systemdienst erfolgreich getestet.

Die Updateskripte ändern den vorhandenen Dienstzustand nicht absichtlich. Bei einem bestehenden System sollte der MongoDB-Dienst nicht einfach deaktiviert werden, solange nicht geklärt ist, ob er von anderen Anwendungen oder einer Clusterkonfiguration benötigt wird.

## Vorgehensweise:
Für jedes Skript muss auf dem System eine Datei angelegt und ausführbar gemacht werden. Wer noch keinen SSH Server auf dem System laufen hat, kann das Ganze natürlich mit einem angeschlossenen Monitor und einer angeschlossenen Tastatur direkt am System erledigen.
Der OpenSSH Server wird automatisch mit dem Skript 1 installiert und ermöglicht somit zukünftig einen Fernzugriff auf das Terminal.

> [!IMPORTANT]
> OpenSSH kann einen Netzwerkdienst aktivieren. Sicheren SSH-Zugang und Firewall vorher berücksichtigen. Den Controller nicht ungeschützt im Internet bereitstellen.

Ich setze also hier voraus, dass irgendwie auf das Systemterminal zugegriffen werden kann, neben dem Root-Nutzer auch ein normaler Benutzer angelegt ist und der normale Benutzer bereits zur sudo-Gruppe gehört.
Fehlen die Rechte für die sudo-Gruppe oder ist sudo nicht installiert, sollte dies im Vorfeld nachgeholt werden. Die folgenden beiden Befehle werden in einer bereits autorisierten Root-Sitzung ausgeführt.

##### sudo installieren
```bash
apt update && apt install sudo
```

##### Dem User die entsprechenden Rechte geben
```bash
usermod -aG sudo benutzername
```

"benutzername" wird durch den tatsächlichen Namen des Benutzers ersetzt. Danach mit diesem Benutzer neu anmelden.

### <ins>Hier beginnt die eigentliche Vorgehensweise:</ins>

Als erstes sollten wir ein neues System auf einen aktuellen Stand bringen. Dies erledigen wir mit folgendem Befehl:
```bash
sudo apt update && sudo apt upgrade
```

Den angezeigten Paketplan prüfen und die Aktualisierung bestätigen. Falls erforderlich, das System anschließend neu starten. Bei einem bereits eingerichteten Controller die Betriebssystemwartung separat in einem geeigneten Wartungsfenster durchführen.

> [!IMPORTANT]
> Wichtig: Wir aktualisieren unser System NICHT auf eine neue Hauptversion.
> Die Skripte führen selbst keine allgemeine Systemaktualisierung und kein automatisches `autoremove` durch. Sind Aktualisierungen vorhandener Abhängigkeiten notwendig, kann das Skript absichtlich abbrechen. Die betreffenden Pakete müssen dann separat geprüft und aktualisiert werden.

### <ins>Die Skripte werden nun angelegt:</ins>
Nun werden die Skripte angelegt und ausführbar gemacht. Wer die Dateien aus diesem Repository direkt herunterlädt und auf das System kopiert, braucht sie natürlich nicht noch einmal mit nano anzulegen.
Wenn das BETA-Updateskript nicht benötigt wird, ist man schneller am Ziel. Jetzt aber mal Schritt für Schritt.

#### <ins>Skript 1 - Installationsskript:</ins>
Das Installationsskript hat die Aufgabe, den Omada SDN Controller v6 mit allen benötigten Abhängigkeiten auf einem neuen System zu installieren.

Als erstes erstellen wir das Installationsskript
```bash
sudo nano omada-install.sh
```

Den Inhalt von [Skript 1](omada-install.sh) komplett kopieren und in die erstellte Datei einfügen.
Mit Strg+O und Enter speichern und mit Strg+X die Datei schließen.

Ausführbar machen des Installationsskriptes
```bash
sudo chmod +x omada-install.sh
```

Um die Installation des Omada SDN Controller v6 zu starten, führen wir im Terminal nun den folgenden Befehl mit dem angehängten URL-Downloadlink aus. `URL` ersetzen wir durch den tatsächlichen Downloadlink.
```bash
sudo ./omada-install.sh URL
```

> [!TIP]
> Den Downloadlink für den aktuellen [Omada SDN Controller](https://support.omadanetworks.com/us/download/software/omada-controller/) finden wir auf der Downloadseite von TP-Link.
> Wir benötigen den regulären Linux-x64-Download, dessen Link auf `.deb` endet. Unterstützt werden offizielle HTTPS-Links von `static.tp-link.com/upload/software/`.

> [!NOTE]
> Der auszuführende Befehl, um z. B. den Omada SDN Controller v6.3.0.44 zu installieren, sollte dann folgendermaßen aussehen:
> ```bash
> sudo ./omada-install.sh https://static.tp-link.com/upload/software/2026/202608/20260828/Omada_Network_Application_v6.3.0.44_linux_x64_20260824155552.deb
> ```
> Dieses Beispiel entspricht meiner praktisch getesteten Version, nicht zwingend der neuesten verfügbaren Version.

Während der Installation werden mehrere Fragen gestellt. Diese dienen dazu, die einzelnen Installationsschritte bewusst freizugeben. Den angezeigten Installationsplan immer lesen und nur dann mit `j` bestätigen, wenn die Änderungen gewünscht sind.

Bei der Einrichtung der MongoDB-Paketquelle wird auch der Fingerabdruck des MongoDB-8.0-Paketschlüssels angezeigt. Diesen vor der Bestätigung über eine vertrauenswürdige MongoDB-Quelle unabhängig überprüfen. Der Fingerabdruck ist in dieser Skriptfassung noch nicht fest hinterlegt.

#### <ins>Skript 2 - Updateskript:</ins>
Das Updateskript hat die Aufgabe, den Omada SDN Controller v6 auf eine neuere unterstützte Version (z. B. von v6.3.0.42 auf v6.3.0.44) zu aktualisieren.

> [!IMPORTANT]
> Vor einem Update eines eingerichteten Controllers bitte die Controller-Einstellungen über die Weboberfläche sichern, das Backup herunterladen und außerhalb des Controllers aufbewahren. Zusätzlich benötigen wir das DEB-Paket der bisher installierten Controller-Version als Rückfallpaket.

Als erstes erstellen wir das Updateskript
```bash
sudo nano omada-update.sh
```

Den Inhalt von [Skript 2](omada-update.sh) komplett kopieren und in die erstellte Datei einfügen.
Mit Strg+O und Enter speichern und mit Strg+X die Datei schließen.

Ausführbar machen des Updateskriptes
```bash
sudo chmod +x omada-update.sh
```

Um das Update des Omada SDN Controller v6 zu starten, führen wir im Terminal nun den folgenden Befehl mit dem angehängten URL-Downloadlink aus.
```bash
sudo ./omada-update.sh URL
```

> [!TIP]
> Den Downloadlink für den aktuellen [Omada SDN Controller](https://support.omadanetworks.com/us/download/software/omada-controller/) finden wir auf der Downloadseite von TP-Link.

> [!NOTE]
> Der auszuführende Befehl, um z. B. den Omada SDN Controller von v6.3.0.42 auf v6.3.0.44 zu aktualisieren, sollte dann folgendermaßen aussehen:
> ```bash
> sudo ./omada-update.sh https://static.tp-link.com/upload/software/2026/202608/20260828/Omada_Network_Application_v6.3.0.44_linux_x64_20260824155552.deb
> ```

Das Skript sucht vor dem Update nach einem passenden Rückfallpaket im APT-Cache. Ist dort keines vorhanden, werden wir nach dem Pfad zur DEB-Datei der bisher installierten Version gefragt. Ohne dieses Paket findet kein Update statt.

#### <ins>Skript 3 - BETA-Updateskript:</ins>
Das BETA-Updateskript hat die Aufgabe, den Omada SDN Controller v6 auf eine neuere unterstützte BETA-Version (z. B. von v6.3.0.44 auf BETA v6.4.0.33) zu aktualisieren.

> [!WARNING]
> Auch hier benötigen wir das Rückfallpaket der bisher installierten Controller-Version und bei einem eingerichteten Controller ein exportiertes Backup. BETA-Versionen gehören ausschließlich auf ein separates Testsystem!

Als erstes erstellen wir das BETA-Updateskript
```bash
sudo nano omada-update-beta.sh
```

Den Inhalt von [Skript 3](omada-update-beta.sh) komplett kopieren und in die erstellte Datei einfügen.
Mit Strg+O und Enter speichern und mit Strg+X die Datei schließen.

Ausführbar machen des BETA-Updateskriptes
```bash
sudo chmod +x omada-update-beta.sh
```

Um das BETA-Update des Omada SDN Controller v6 zu starten, führen wir im Terminal nun den folgenden Befehl mit dem angehängten URL-Downloadlink aus.
```bash
sudo ./omada-update-beta.sh URL
```

> [!TIP]
> Den Downloadlink für die aktuelle [Omada SDN Controller Beta-Version](https://community.tp-link.com/en/business/forum/582) finden wir im TP-Link Forum.  
> Hier ist es jetzt dringend erforderlich, genau auf die Bezeichnung zu achten.  
> Denn der Omada SDN Controller wird hier als *`Omada Network Application`* bezeichnet.  
>
> Weiter unten im jeweiligen Forumbeitrag suchen wir nach dem Downloadbereich, beispielsweise:  
> `Firmware Download -> Firmware Download Link -> Direct Download`  
>
> Wir benötigen den Linux-x64-DEB-Download, nicht die Windows-Version oder das TAR.GZ-Archiv.  
> Für unser getestetes Beispiel lautet der entsprechende Paketname:  
> `Omada_Network_Application_v6.4.0.33_linux_x64.deb` (DEB-Datei im ZIP-Archiv).

> [!IMPORTANT]
> Wir kopieren nun den entsprechenden Downloadlink.  
> Erkennbar ist, dass der hier unterstützte Downloadlink auf `.deb.zip` endet.  
> https://static.tp-link.com/upload/beta/2026/202611/20261120/Omada_Network_Application_v6.4.0.33_linux_x64_20261119095925.deb.zip

> [!NOTE]
> Der auszuführende Befehl, um z. B. den Omada SDN Controller auf BETA v6.4.0.33 zu aktualisieren, sollte dann folgendermaßen aussehen:
> ```bash
> sudo ./omada-update-beta.sh https://static.tp-link.com/upload/beta/2026/202611/20261120/Omada_Network_Application_v6.4.0.33_linux_x64_20261119095925.deb.zip
> ```

### <ins>Besonderheit beim Wechsel auf Omada v6.4:</ins>
Beide Updateskripte prüfen bei einem Wechsel auf die Versionsreihe 6.4 zusätzlich die ECSPv1-Kompatibilität. Dazu muss die vom bisherigen Controller erzeugte Prüfdatei vorhanden und gültig sein und der Wert `ecspv1_device_count` muss 0 betragen.

Ist dies nicht der Fall, wird das Update abgebrochen. Bei älteren Controller-Versionen oder veralteter Geräte-Firmware müssen wir den vorgesehenen Upgradepfad von TP-Link beachten. Die Prüfdatei darf nicht verändert werden, um ein Update zu erzwingen.

## Zusätzliche Möglichkeiten der Skripte:

### <ins>Vorprüfung ohne Installation oder Update:</ins>
Wer sich vor der Installation oder einem Update zunächst einen Überblick verschaffen möchte, kann den Parameter `--check` verwenden.

```bash
sudo ./omada-install.sh --check URL
sudo ./omada-update.sh --check URL
sudo ./omada-update-beta.sh --check URL
```

Es wird das gewünschte Paket heruntergeladen und geprüft. Es werden keine Pakete installiert, keine Dienste verändert und keine APT-Paketlisten aktualisiert. Die Updateskripte führen mit den vorhandenen Paketlisten auch eine APT-Simulation durch. Beim Installationsskript ist die vollständige Simulation erst nach Einrichtung der MongoDB-Paketquelle möglich.

Die Vorprüfung allein garantiert noch kein erfolgreiches Update und kann auch dann erfolgreich sein, wenn das Rückfallpaket noch fehlt.

### <ins>Rückfallpaket direkt angeben:</ins>
Wer die DEB-Datei der bisher installierten Controller-Version bereits heruntergeladen hat, kann den Pfad direkt mit angeben. `DATEI` und `URL` sind durch die tatsächlichen Werte zu ersetzen.

```bash
sudo ./omada-update.sh --rollback-deb DATEI URL
sudo ./omada-update-beta.sh --rollback-deb DATEI URL
```

Bei einem Pfad mit Leerzeichen muss dieser in Anführungszeichen stehen. Der Parameter ist optional; die Angabe des Rückfallpakets selbst ist beim echten Update erforderlich.

### <ins>Wo befinden sich die Datensicherungen:</ins>
Beide Updateskripte sichern den angehaltenen Controller in einem eigenen, geschützten Verzeichnis unter:

```text
/var/backups/omada/
```

Gesichert werden der vollständige Controller-Verzeichnisbestand als TAR-Archiv, das bisherige und das neue DEB-Paket sowie Informationen zur Paket- und Java-Auswahl. Das Skript vergleicht das Archiv mit dem Original und erstellt und überprüft SHA256-Prüfsummen. Der genaue Sicherungspfad wird am Ende ausgegeben.

> [!WARNING]
> Eine lokale Datensicherung auf derselben SSD schützt nicht vor einem Ausfall des Datenträgers. Deshalb die Sicherungen zusätzlich auf einem anderen Datenträger aufbewahren und vor unberechtigtem Zugriff schützen. Es handelt sich nicht um ein vollständiges Betriebssystem-Backup und externe Datenbanken werden nicht gesichert.
> Die Skripte führen nach Beginn des eigentlichen Paketupgrades keinen automatischen Downgrade durch. Ein Downgrade über bereits migrierte Controller-Daten ist nicht vorgesehen.

### <ins>Hilfe und Prüfsummen:</ins>
Mit `--help` können die Aufrufmöglichkeiten jedes Skripts angezeigt werden, z. B.:

```bash
./omada-install.sh --help
```

Wer alle Dateien einschließlich der Prüfsummendatei aus dem Repository heruntergeladen hat, kann im selben Verzeichnis deren Übereinstimmung mit dem veröffentlichten Dateistand überprüfen:

```bash
sha256sum -c SHA256SUMS
```

Die Prüfsummen ersetzen keine unabhängige Vertrauensprüfung. Die im Skript angezeigten Download-Prüfsummen sind lokale Referenzen und keine Herstellersignaturen.

## Nach der Installation oder dem Update:

Der Zugriff auf die Weboberfläche erfolgt über den Browser:

```text
https://IP-ADRESSE-DES-CONTROLLERS:8043
```

Die IP-Adresse ersetzen wir durch die tatsächliche IP-Adresse unseres Systems. Bei einer Neuinstallation sollte der Einrichtungsassistent erscheinen. Bei einem Update prüfen wir die vorhandenen Einstellungen, Geräte und Funktionen.

Ein selbstsigniertes Zertifikat kann zu einer Browserwarnung führen. Die Skripte prüfen HTTPS lokal ohne Zertifikatsvalidierung lediglich auf Erreichbarkeit. Für den normalen Betrieb sollte ein vertrauenswürdiges Zertifikat bzw. die passende Vertrauenskette verwendet werden.

### <ins>Eine kurze Kontrolle im Terminal:</ins>
```bash
sudo tpeap version
sudo tpeap status
java -version
mongod --version
systemctl show mongod.service -p ActiveState -p SubState -p UnitFileState
sudo dpkg --audit
sudo apt-get -s check
```

Nach erfolgreicher Kontrolle sollte auch ein Systemneustart in einem geeigneten Wartungsfenster durchgeführt und der Controller nochmals überprüft werden. Ein laufender Prozess allein bedeutet noch nicht, dass die Weboberfläche vollständig bereit ist.

### <ins>Was tun, wenn ein Skript abbricht:</ins>
Zunächst die Fehlermeldung und den erreichten Installationszustand prüfen. Die Sicherheitsprüfungen sind bewusst so aufgebaut, dass bei unerwarteten Paketänderungen nicht einfach weitergemacht wird.

So musste ich bei einem meiner Tests beispielsweise das Paket `ca-certificates` separat aktualisieren, bevor die Neuinstallation fortgesetzt werden konnte.

Auch die Meldung `Cannot locate Java Home` trat bei den getesteten Herstellerpaketen auf, obwohl die Installation erfolgreich abgeschlossen wurde. Entscheidend sind hier die tatsächliche geladene Java-Version, der Paketstatus und die Betriebsbereitschaft des Controllers. Die Meldung sollte nicht grundsätzlich ignoriert werden.

> [!IMPORTANT]
> Nach einem Abbruch können bereits Pakete, Paketquellen oder eine MongoDB-Maskierung vorhanden sein. Nicht einfach erneut installieren, den Controller deinstallieren, Java umstellen oder `apt --fix-broken install` ausführen, ohne vorher den Systemzustand und vorhandene Sicherungen zu prüfen. Nach Beginn des Updates wird kein automatischer Rückfall auf die alte Controller-Version durchgeführt.

## Bisheriger Teststand:

Die Überarbeitung der Skripte wurde auf Ubuntu 24.04 LTS (amd64) mit JSVC 1.0.15 und MongoDB 8.0.19 bzw. 8.0.38 praktisch untersucht.

| Test | Ergebnis |
| --- | --- |
| Neuinstallation v6.3.0.44 mit Java 17 und MongoDB 8.0.38 | Bestanden, einschließlich Neustart |
| Reguläres Update v6.3.0.42 auf v6.3.0.44 | Bestanden mit Updateskript V0.1; V0.2 enthält eine lokal geprüfte Korrektur der DEB-Fehlerdiagnose |
| BETA-Update v6.3.0.44 auf v6.4.0.33 mit Java 17 auf Java 21 | Bestanden, einschließlich Neustart, mit aktiver und deaktivierter System-MongoDB |
| Wiederherstellung von v6.3.0.44 nach einem Update auf v6.4.0.33 | Bestanden auf einem nicht eingerichteten Einzelcontroller |
| Direkte Neuinstallation v6.4 mit Java 21 | Im Skript vorgesehen, noch nicht praktisch abgenommen |
| Reguläres Update auf v6.4 | Im Skript vorgesehen, noch nicht separat praktisch abgenommen |
| Hot-Standby, Distributed Cluster und externe Datenbanken | Nicht freigegeben |

Die Wiederherstellung wurde mit einer vorherigen vollständigen Offline-Sicherung und dem passenden alten DEB-Paket erprobt, nicht durch ein direktes Downgrade migrierter Daten. Sie ist kein Nachweis für die vollständige Wiederherstellung produktiver Geräte-, Benutzer- oder Verlaufsdaten.

Im Rahmen der Entwicklung wurden 417 bestandene praktische Einzelprüfungen dokumentiert. Trotzdem bleiben einzelne Negativ- und Fehlerpfadtests offen (u. a. regulärer Anwenderabbruch, ZIP-/ECSPv1-Fehlerfälle und gezielte Fehler während der Migration). Die Bezeichnung RC1 steht daher für einen Veröffentlichungskandidaten und nicht für eine uneingeschränkte Produktionsfreigabe.

Weitere Informationen finden wir in der [Installationsanleitung von TP-Link](https://www.omadanetworks.com/en/support/faq/3272/), im [Omada Upgrade Guide](https://www.omadanetworks.com/en/omada-sdn/controller-upgrade) und in der [MongoDB-8.0-Dokumentation](https://www.mongodb.com/docs/v8.0/tutorial/install-mongodb-on-ubuntu/).

> [!IMPORTANT]
> ## HERZLICHEN GLÜCKWUNSCH
> Wenn wir hier unten angekommen sind und die entsprechenden Prüfungen erfolgreich waren, sollten wir nun einen frisch aufgesetzten oder aktualisierten und lauffähigen Omada SDN Controller v6 haben.
>
> Viel Spaß mit dem eigenen Omada SDN Controller!
