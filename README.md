# omada_sdn_controller_v6
Einfache Omada SDN Controller v6 Installation und Updates per Script.

Mit diesem einfachen Bash Script kann der Omada SDN Controller ab der Version 6 intsalliert unf geupdatet werden.

Hintergurund:

Ich selbst Teste sehr viel mit dem Omada SDN Controller auf verschiedenen Hardwaresystemen.
Allerdings nervte mich die ständige Neuinstallation und das Durchführen der Updates.
Deshalb entschloss ich mich nach einer einfachen und simplen Möglichkeit diesen Aufwand zu Minimieren und weitgehent zu Automatisieren.
Entstanden sind daher 2 Scripe für die Installation und Aktuallisierung.
Ein 3. Script kam hinzu, da ich auch sehr gerne die zukünftige Neuerungen der Betaversionen teste.

Jeglichen Installationsaufwand auf einem neuen Hardwaresystem wollte ich so schnell wie möglich und mit wenigen Klcks erledigen können.


Die einzelnen Scripte:


Script 1 - Installationsscript:

Das Installationsscript installiert den Omada SDN Controller ab Version 6 auf ein neues System. Es beinhaltet die benötigten Abhängikeiten (openssh-server, openjdk-17-jre-headless, jsvc, curl, gnupg2, wget), installiert die benötigte Datenbank MongoDB 8.0 und startet alle Dienste. Somit ist nach der Installation nur noch der Zugriff über den Browser notwendig.


Script 2 - Updatescript:

Das Updatescript setzt voraus, dass der Omada SDN Controller v6 bereits lauffähig auf dem System installiert ist. Das Script stopt und überprüft den laufenden Prozess des Omada SDN Controller, startet das Update auf die neue gewünsche Version und startet danach den Omada SDN Controller neu.


Script 3 - BETA-Updatescript:

Das BETA-Updatescript setzt ebenfalls voraus, dass der Omada SDN Controller v6 bereits lauffähig auf dem System installiert ist. Das Script stopt und überprüft den laufenden Prozess des Omada SDN Controller, startet das Update auf die neue gewünsche BETA-Version und startet danach den Omada SDN Controller neu.
Da Betaversionen allerdings immer als ein gepacktes Archiv (ich nutze immer die Zip-Archive) vorhanden ist, ist es hier nötig dieses Archiv vor der Installation zu entpacken. Dieser Vorgang wird automatisch innerhalb des Scriptes dabei erledigt.

Warum Script 2 und Script 3 getrennt:

Wer BETA-Verionen einsetzt und testet weiss, dass es sich bei einer Betaversion um eine Version handelt die lauffähig ist,
allerdings

- fehlerbehaftet sein kann
- unvorhergesehen Fehler verursacht
- falsche Darstellungen zeigt
- fehlerhafte Übersetzungen aufweist
- eingeschränkte neue Funktionen hat.

Betaversionen sollten daher NIEMALS in einer produktiven Umgebung eingesetzt werden und deshalb habe ich diese Scripte getrennt behandelt.


Voraussetzungen:

Die hier aufgelisteten Hardwaresysteme setze ich selbst bei meinen Tests ein. Sie sind von der Leiszung her von gut bis hervorragend einzustufen, in der Anschaffung preislich akzeptabel und im Stromverbrauch sparsam.


Hardware:

- Raspberry Pi 4 - 4 GB und 8 GB - MicroSD 32 GB und höher
- Raspberry Pi 5 - 8 GB und 16 GB - MicroSD 32 GB oder NVME M.2 SSD (z.B. WD Red SN700 250 GB) und höher
- DreamQuest Mini Plus (N95) - 8 GB und 12 GB - NVME M.2 SSD (z.B. WD Red SN700 250 GB) und höher
- Lenovo ThinkCentre M710q, M910q, M910x (i3-6100T 2/4, i5-6500T 4/4, i7-7700T 4/8) - 8 GB bis max. 32 GB - SATA SSD (z.B. WD Red SA500 500 GB) oder NVME M.2 SSD (z.B. WD Red SN 250 GB) und höher

Ich habe natürlich noch viele weitere Systeme z.B. das NUC DN2820FYK mit 8 GB aus dem Jahr 2014, um zu testen was darauf noch lauffähig ist (Omada SDN Controller v6 mit Windows 10 ist lauffähig, mir allerdings doch etwas zu träge) und setze diese auch weiterhin als Testsysteme ein.
Für total überdimensionierte Tests setze ich auch ein System mit einem Ultra 9 Prozessor 285K, 128 GB DDR-5 RAM und einer NVME M.2 SSD WD SN700 2 TB ein (dieses System ist natürlich bezüglich des Stromverbrauches absolut nicht empfehlenswert).

Von den oben genannten Sytemen bevorzuge ich die Rasperry Pi's und das DreamQuest Mini Plus. Alle 3 Geräte kann ich problemlos mit meinem Switch per POE mit Stromversorgen (ein entsprechender Adapter wird allerdings benötigt). Bei mir aktiv im Einsatz ist das DreamQuest Mini Plus (N95) mit 12 GB LPDDR 5 Ram und einer NVME M.2 SSD (WD Red SN 250 GB) mit einem Stromverbrauch von 6-14 Watt. Zum Testen der Clustermöglichkeit des Omada SDN Controller v6 setzte ich ein weiteres DreamQuest Mini Plus System ein.


Software:


Ubuntu 22.04


Vorgehensweise:


Für jedes Script muss über das Terminal eine entsprechende Datei angelegt und ausfürhrbar gebacht werden. 
