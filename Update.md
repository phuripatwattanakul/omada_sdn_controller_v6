# 01.12.2026
- Vollständige Überarbeitung des README-Textes sowie der Skripte 1, 2 und 3.
- Anpassung an die geänderten Softwarevoraussetzungen des Omada SDN Controllers ab Version 6.4.
- Automatische Ermittlung und Installation der benötigten Java-Version (Java 17 für Omada v6.3 und Java 21 für Omada v6.4).
- Automatische Migration von Java 17 auf Java 21 unter Beibehaltung der bisherigen Java-Installation.
- Optimierung der MongoDB-Installation durch Vermeidung eines zusätzlich laufenden, im Einzelcontrollerbetrieb nicht benötigten MongoDB-Systemdienstes.
- Erweiterung der Prüfungen der Softwarevoraussetzungen, Paketabhängigkeiten und Systemkompatibilität.
- Einführung eines optionalen Prüfmodus (--check) ohne Installation oder Aktualisierung des Controllers.
- Einführung einer automatischen lokalen Offline-Datensicherung vor jedem Controller-Update.
- Einbindung des bisherigen Installationspakets als Grundlage für eine mögliche Wiederherstellung.
- Einführung einer automatischen ECSPv1-Kompatibilitätsprüfung bei der Migration auf Omada v6.4.
- Erweiterung der Sicherheitsmechanismen zur Vermeidung unbeabsichtigter Paketaktualisierungen und Paketentfernungen.
- Einführung einer gemeinsamen Ausführungssperre zur Vermeidung gleichzeitig laufender Installations- und Updateskripte.
- Erweiterung der Prüfungen zur Betriebsbereitschaft des Controllers einschließlich der tatsächlich verwendeten Java-Laufzeitumgebung.
- Überarbeitung und Vereinheitlichung der farblichen Terminalausgaben.
- Bereitstellung von SHA256-Prüfsummen für die veröffentlichten Dateien.
- Erfolgreiche praktische Erprobung der Neuinstallation, der regulären Aktualisierung, der BETA-Aktualisierung sowie eines Wiederherstellungsverfahrens.
- Durchführung von insgesamt 417 bestandenen praktischen Einzelprüfungen und 30 zusätzlichen lokalen Abschlussprüfungen.
- Bereitstellung als Veröffentlichungskandidat RC1 für Ubuntu 24.04 LTS (amd64). Ubuntu 22.04, ARM64, die direkte Neuinstallation von Omada v6.4 sowie der Cluster- und Hot-Standby-Betrieb sind für diese Skriptgeneration noch nicht praktisch abgenommen.

# 24.01.2026
- Änderung des README-Textes sowie der Skripte 1, 2 und 3, um die Lauffähigkeit und Softwarevoraussetzungen unter Ubuntu 24.04 hinzuzufügen.

# 18.01.2026
- Erstveröffentlichung des README-Textes sowie der Skripte 1, 2 und 3 als Vorlage für die Installation und Aktualisierung des Omada SDN Controllers v6 unter Ubuntu 22.04.
