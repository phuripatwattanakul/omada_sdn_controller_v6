#!/bin/bash
# Omada SDN Controller v6 – Beta-Updateskript, Entwicklungsstand V0.1
# Ziel: abgesicherter direkter Upgradepfad fuer offizielle Beta-ZIP-Pakete.
# Erster Testumfang: Ubuntu 24.04 amd64, Zielversionen 6.3.x.x und 6.4.x.x.
# Nicht zur Veröffentlichung freigegeben. Keine automatische Deinstallation.
set -Eeuo pipefail
umask 077
export PATH=/usr/sbin:/usr/bin:/sbin:/bin

CYAN=$'\033[1;36m'; YELLOW=$'\033[1;33m'; GREEN=$'\033[1;32m'; RED=$'\033[1;31m'; RESET=$'\033[0m'
section() { printf '\n%s--- %s ---%s\n' "$YELLOW" "$*" "$RESET"; }
ok() { printf '%s%s%s\n' "$GREEN" "$*" "$RESET"; }
fail() { printf '%sFEHLER: %s%s\n' "$RED" "$*" "$RESET" >&2; exit 1; }
usage() { cat <<'USAGE'
Aufruf: sudo ./omada-update-beta.sh [--check] [--rollback-deb DATEI] URL
  --check              Download, Paketpruefung und APT-Simulation; keine Installation.
  --rollback-deb DATEI  Lokales DEB-Paket der aktuell installierten Controller-Version.
                       Alternativ wird beim echten Update danach gefragt.
  URL                  Offizieller TP-Link-Beta-Download (.deb.zip, linux_x64).
USAGE
}

CHECK=0; ROLLBACK=''; URL=''
while (($#)); do
    case "$1" in
        --help|-h) usage; exit 0 ;;
        --check) CHECK=1; shift ;;
        --rollback-deb) (($# >= 2)) || fail 'Pfad zum Rueckfallpaket fehlt.'; ROLLBACK=$2; shift 2 ;;
        -*) fail "Unbekannter Parameter: $1" ;;
        *) [[ -z "$URL" ]] || fail 'Nur eine Download-URL angeben.'; URL=$1; shift ;;
    esac
done
[[ -n "$URL" ]] || { usage; fail 'Download-URL fehlt.'; }
[[ "$URL" =~ ^https://static\.tp-link\.com/upload/beta/[^[:space:]\?\#]+\.deb\.zip$ ]] || fail 'Offizieller HTTPS-Beta-ZIP-Link von TP-Link erforderlich.'
[[ "${URL##*/}" == *linux_x64* ]] || fail 'V0.1 unterstuetzt nur den linux_x64-Paketnamen.'
[[ $EUID -eq 0 ]] || fail 'Bitte mit sudo starten.'

for cmd in curl mongod dpkg-deb dpkg-query apt-get flock tar sha256sum python3 lsof pgrep ss tpeap update-alternatives; do
    command -v "$cmd" >/dev/null || fail "Befehl fehlt: $cmd"
done
. /etc/os-release
[[ "$ID" == ubuntu && "$VERSION_ID" == 24.04 && "$(dpkg --print-architecture)" == amd64 ]] || fail 'V0.1: nur Ubuntu 24.04 amd64.'
exec 9>/run/lock/omada-update.lock
flock -n 9 || fail 'Ein anderes Omada-Update verwendet die Sperre.'

OMADA_HOME=/opt/tplink/EAPController
BACKUP_ROOT=/var/backups/omada
MAIN_CLASS='[c]om\.tplink\.smb\.omada\.starter\.OmadaLinuxMain'
WORK=''; BACKUP=''; PHASE=PREPARATION; JAVA_CHANGED=0
OLD_VERSION=''; OLD_JAVA=''; OLD_MAJOR=''; TARGET=''; JAVA_MAJOR=''
running() { pgrep -f "$MAIN_CLASS" >/dev/null; }
local_mongo_running() { pgrep -u omada -x mongod >/dev/null 2>&1; }
loaded_jvm() {
    local pid home=$1
    while read -r pid; do
        if grep -Fq "$home/lib/server/libjvm.so" "/proc/$pid/maps" 2>/dev/null; then
            printf '%s\n' "$pid"; return 0
        fi
    done < <(pgrep -f "$MAIN_CLASS" || true)
    return 1
}
cleanup() {
    local rc=$?
    trap - EXIT
    set +e
    if ((rc != 0)); then
        printf '\n%sAbbruch in Phase: %s%s\n' "$RED" "$PHASE" "$RESET" >&2
        case "$PHASE" in
            JAVA_PREP|STOPPED|JAVA_SWITCH)
                if [[ "$JAVA_CHANGED" == 1 ]]; then
                    update-alternatives --set java "$OLD_JAVA" || { printf '%sJava-Rueckstellung fehlgeschlagen. Kein automatischer Start.%s\n' "$RED" "$RESET"; PHASE=RECOVERY_FAILED; }
                    if [[ "$PHASE" != RECOVERY_FAILED ]]; then
                        echo 'Bisheriges Java manuell festgeschrieben; Auto-Modus nicht automatisch wiederhergestellt.'
                    fi
                fi
                if [[ "$PHASE" == STOPPED || "$PHASE" == JAVA_SWITCH ]]; then
                    if [[ "$(dpkg-query -W -f='${Status} ${Version}' omadac 2>/dev/null)" == "install ok installed $OLD_VERSION" && "$(readlink -f /usr/bin/java)" == "$OLD_JAVA" ]]; then
                        if ! running && ! local_mongo_running; then tpeap start; fi
                        tpeap status
                        echo 'Bisherigen Controller und Weboberflaeche manuell auf Betriebsbereitschaft pruefen.'
                    else
                        echo 'Kein automatischer Start: Paket- oder Java-Zustand unerwartet.'
                    fi
                fi ;;
            UPGRADE|VERIFICATION)
                echo 'Paketupgrade bereits begonnen. Keine automatische Java-Rueckstellung, Deinstallation oder Downgrade.'
                dpkg-query -W omadac; java -version ;;
        esac
        [[ -z "$BACKUP" ]] || printf 'Sicherung/Arbeitsstand: %s\n' "$BACKUP"
    fi
    [[ -z "$WORK" ]] || rm -rf -- "$WORK"
    exit "$rc"
}
trap cleanup EXIT
trap 'exit 130' INT
trap 'exit 143' TERM

printf '%s========================================\n Omada - BETA-Updateskript V0.1\n========================================%s\n' "$CYAN" "$RESET"
printf '%s' "$YELLOW"
cat <<'WARNING'
ACHTUNG: BETA-VERSION
Betaversionen koennen Fehler, unvollstaendige Funktionen oder unerwartetes
Verhalten enthalten. Betaversionen sollten NIEMALS in einer produktiven
Umgebung eingesetzt werden. Ein Rueckfall kann Datenwiederherstellung erfordern.
WARNING
printf '%s' "$RESET"
section 'Ausgangssystem pruefen'
OLD_VERSION=$(dpkg-query -W -f='${Version}' omadac) || fail 'Kein Controller installiert.'
[[ "$(dpkg-query -W -f='${Status}' omadac)" == 'install ok installed' ]] || fail 'Controller-Paket nicht vollstaendig installiert.'
[[ "$OLD_VERSION" =~ ^6\.[0-4]\.[0-9]+\.[0-9]+$ ]] || fail 'Ausgangsversion ausserhalb des Testumfangs.'
[[ -d "$OMADA_HOME/data/db" && ! -d "$OMADA_HOME/jre" ]] || fail 'Unerwartete Controller-Verzeichnisstruktur.'
for d in hsConfig haPersistentConfig; do
    [[ ! -e "$OMADA_HOME/data/cluster/$d" ]] || fail 'Cluster-Konfiguration erkannt. V0.1 nur fuer Einzelcontroller.'
done
OLD_JAVA=$(readlink -f /usr/bin/java)
case "$OLD_JAVA" in
    /usr/lib/jvm/java-17-openjdk-amd64/bin/java) OLD_MAJOR=17 ;;
    /usr/lib/jvm/java-21-openjdk-amd64/bin/java) OLD_MAJOR=21 ;;
    *) fail 'Nicht unterstuetzte aktive Java-Laufzeit.' ;;
esac
[[ -x "$OLD_JAVA" ]] || fail 'Aktives Java nicht ausfuehrbar.'
[[ "$(readlink -f "$(command -v java)")" == "$OLD_JAVA" ]] || fail 'Java aus PATH weicht von /usr/bin/java ab.'
running || fail 'Controller laeuft nicht.'
local_mongo_running || fail 'Lokaler Omada-MongoDB-Prozess fehlt; externe Datenbanken nicht unterstuetzt.'
loaded_jvm "${OLD_JAVA%/bin/java}" >/dev/null || fail 'Aktive Java-Auswahl und geladene Controller-JVM stimmen nicht ueberein.'
[[ -z "$(dpkg --audit)" ]] || fail 'DPKG meldet unvollstaendige Pakete.'
apt-get -s check
printf 'Omada: %s | Java: %s\n' "$OLD_VERSION" "$OLD_MAJOR"

section 'BETA-ZIP herunterladen und pruefen'
WORK=$(mktemp -d /var/tmp/omada-update.XXXXXXXX)
ZIP="$WORK/omada.deb.zip"
DEB="$WORK/omada.deb"
# Kein Redirect und nur HTTPS. Extraktion ohne Uebernahme von Archivpfaden.
curl --fail --silent --show-error --proto '=https' --connect-timeout 20 --max-time 900 --output "$ZIP" "$URL"
python3 - "$ZIP" "$DEB" <<'PYZIP'
import shutil
import sys
import zipfile

try:
    with zipfile.ZipFile(sys.argv[1]) as archive:
        files = [entry for entry in archive.infolist() if not entry.is_dir()]
        if len(files) != 1 or not files[0].filename.lower().endswith('.deb'):
            raise ValueError('ZIP muss genau eine DEB-Datei enthalten.')
        entry = files[0]
        if not 0 < entry.file_size <= 2 * 1024**3:
            raise ValueError('DEB-Groesse ausserhalb des Testumfangs (max. 2 GiB).')
        if entry.flag_bits & 1:
            raise ValueError('Verschluesseltes ZIP wird nicht unterstuetzt.')
        # ZipExtFile prueft beim vollstaendigen Lesen die CRC des Eintrags.
        with archive.open(entry) as src, open(sys.argv[2], 'xb') as dst:
            shutil.copyfileobj(src, dst, length=1024**2)
        print('ZIP-Integritaet und eindeutiges DEB bestaetigt.')
except (OSError, ValueError, RuntimeError, NotImplementedError, zipfile.BadZipFile) as exc:
    print(f'FEHLER: BETA-ZIP ungueltig: {exc}', file=sys.stderr)
    sys.exit(1)
PYZIP
printf 'SHA256 ZIP (lokale Referenz): %s\n' "$(sha256sum "$ZIP" | awk '{print $1}')"
dpkg-deb --info "$DEB" >/dev/null || fail 'Ungueltiges Debian-Archiv.'
[[ "$(dpkg-deb -f "$DEB" Package)" == omadac ]] || fail 'Falscher Paketname.'
TARGET=$(dpkg-deb -f "$DEB" Version)
[[ "$TARGET" =~ ^6\.[34]\.[0-9]+\.[0-9]+$ ]] || fail 'Zielversion ausserhalb des Testumfangs (6.3 / 6.4).'
[[ "$(dpkg-deb -f "$DEB" Architecture)" =~ ^(all|amd64)$ ]] || fail 'Falsche Paketarchitektur.'
dpkg --compare-versions "$TARGET" gt "$OLD_VERSION" || fail 'Zielversion ist nicht neuer als installierte Version.'
dpkg-deb --fsys-tarfile "$DEB" | tar -tf - >/dev/null
NEW_SHA=$(sha256sum "$DEB" | awk '{print $1}')
printf 'SHA256 (lokale Referenz): %s\n' "$NEW_SHA"
dpkg-deb -f "$DEB" Package Version Architecture Depends
# _apt darf nur das oeffentliche DEB lesen, nicht die privaten Sicherungsdaten.
chmod 0755 "$WORK"; chmod 0644 "$DEB"

check_ecspv1() {
    python3 - "$OMADA_HOME/data/db/upgrade_precheck.json" <<'PY'
import json, sys
with open(sys.argv[1]) as f:
    data = json.load(f)
v = data.get('ecspv1_device_count')
print('ecspv1_device_count:', v)
raise SystemExit(0 if type(v) is int and v == 0 else 1)
PY
}
JAVA_MAJOR=17
if [[ "$TARGET" == 6.4.* ]]; then
    JAVA_MAJOR=21
    section 'ECSPv1-Kompatibilitaet'
    check_ecspv1 || fail 'ECSPv1-Pruefung nicht bestanden. Kein Update.'
    ok 'ECSPv1-Pruefung bestanden.'
elif [[ "$OLD_MAJOR" != 17 ]]; then
    fail '6.3 mit bereits aktivem Java 21 ist in V0.1 nicht freigegeben; kein automatischer Java-Downgrade.'
fi
JAVA_PKG="openjdk-${JAVA_MAJOR}-jre-headless"
TARGET_JAVA="/usr/lib/jvm/java-${JAVA_MAJOR}-openjdk-amd64/bin/java"
NEED_JAVA=0
if [[ "$(dpkg-query -W -f='${Status}' "$JAVA_PKG" 2>/dev/null || true)" != 'install ok installed' ]]; then NEED_JAVA=1; fi
if (( NEED_JAVA == 0 )); then [[ -x "$TARGET_JAVA" ]] || fail 'Installiertes Ziel-Java nicht ausfuehrbar.'; fi

section 'MongoDB und JSVC pruefen'
MONGO=$(mongod --version | awk '/^db version v/ {sub(/^v/,"",$3); print $3}')
[[ -n "$MONGO" ]] || fail 'MongoDB-Version nicht ermittelt.'
# V0.1 konservativ nur MongoDB 8.0.x, wie am Master praktisch geprueft.
[[ "$MONGO" =~ ^8\.0\.[0-9]+$ ]] || fail 'MongoDB ausserhalb des Testumfangs (8.0.x).'
JSVC=$(dpkg-query -W -f='${Version}' jsvc)
[[ "$JSVC" == 1.0.15* ]] || fail 'JSVC ausserhalb des Testumfangs (1.0.15).'
printf 'MongoDB: %s | JSVC: %s | Ziel-Java: %s\n' "$MONGO" "$JSVC" "$JAVA_MAJOR"

if (( CHECK == 0 )); then
    section 'APT-Paketlisten aktualisieren (keine Systemupdates)'
    apt-get -o APT::Update::Error-Mode=any update
fi

simulate() {
    local mode=$1 output want_java=0 want_omada=0
    shift
    [[ "$mode" == java || "$mode" == combined ]] && want_java=$NEED_JAVA
    [[ "$mode" == omada || "$mode" == combined ]] && want_omada=1
    output=$(LC_ALL=C apt-get -s --no-remove install "$@") || fail 'APT-Simulation fehlgeschlagen.'
    printf '%s\n' "$output"
    printf '%s\n' "$output" | awk -v j="$JAVA_PKG" -v v="$TARGET" -v wj="$want_java" -v wo="$want_omada" '
        $1=="Inst" { p=$2; sub(/:.*/,"",p); if(p==j) nj++; else if(p=="omadac" && index($0,"(" v " ")) no++; else bad=1 }
        $1=="Remv" || $1=="Purg" {bad=1}
        END {exit !(nj==wj && no==wo && !bad)}' || fail 'APT plant unerwartete Paketaenderungen.'
}
section 'APT-Gesamtsimulation'
if ((NEED_JAVA)); then simulate combined "$JAVA_PKG" "$DEB"; else simulate omada "$DEB"; fi

section 'Rueckfallpaket suchen'
if [[ -z "$ROLLBACK" ]]; then
    shopt -s nullglob
    for candidate in /var/cache/apt/archives/*omada*.deb; do
        if [[ "$(dpkg-deb -f "$candidate" Package 2>/dev/null || true)" == omadac && "$(dpkg-deb -f "$candidate" Version 2>/dev/null || true)" == "$OLD_VERSION" ]]; then ROLLBACK=$candidate; break; fi
    done
    shopt -u nullglob
fi
if [[ -n "$ROLLBACK" ]]; then
    [[ -f "$ROLLBACK" ]] || fail 'Rueckfallpaket nicht vorhanden.'
    [[ "$(dpkg-deb -f "$ROLLBACK" Package)" == omadac && "$(dpkg-deb -f "$ROLLBACK" Version)" == "$OLD_VERSION" ]] || fail 'Rueckfallpaket passt nicht zur Ausgangsversion.'
    printf 'Rueckfallpaket: %s\n' "$ROLLBACK"
else
    printf '%sAltes DEB fehlt. Fuer die Ausfuehrung wird es benoetigt.%s\n' "$YELLOW" "$RESET"
fi
if (( CHECK )); then
    ok 'Vorpruefung BESTANDEN (Paketaufloesung, kein Upgrade).'
    echo 'APT-Listen nicht aktualisiert; keine Pakete installiert, keine Dienste gestoppt. Temporaeres Downloadpaket wird entfernt.'
    exit 0
fi

section 'Freigabe und lokale Sicherung vorbereiten'
[[ -r /dev/tty && -w /dev/tty ]] || fail 'Interaktives Terminal erforderlich.'
if [[ -z "$ROLLBACK" ]]; then
    read -r -p "Pfad zum alten DEB ($OLD_VERSION; Enter=Abbruch): " ROLLBACK </dev/tty
    [[ -n "$ROLLBACK" ]] || fail 'Kein Rueckfallpaket angegeben.'
fi
[[ -f "$ROLLBACK" ]] || fail 'Altes DEB nicht gefunden.'
[[ "$(dpkg-deb -f "$ROLLBACK" Package)" == omadac && "$(dpkg-deb -f "$ROLLBACK" Version)" == "$OLD_VERSION" ]] || fail 'Falsches Rueckfallpaket.'
dpkg-deb --fsys-tarfile "$ROLLBACK" | tar -tf - >/dev/null
printf 'Upgrade %s -> %s | Java %s -> %s\n' "$OLD_VERSION" "$TARGET" "$OLD_MAJOR" "$JAVA_MAJOR"
echo 'Bitte zuvor ein Omada-internes Backup exportieren, sofern der Controller eingerichtet ist. Das Skript sichert lokal, keine externe DB und kein Systemabbild.'
echo 'BETA: NIEMALS in einer produktiven Umgebung einsetzen.'
read -r -p 'BETA-Update und Wartungsfenster ausdruecklich freigegeben (Backup bei eingerichtetem Controller vorhanden)? (j/N): ' answer </dev/tty
[[ "$answer" =~ ^([jJ]|[jJ][aA])$ ]] || { echo 'Abbruch vor Aenderungen an Java oder Controller.'; exit 0; }
install -d -m 0700 "$BACKUP_ROOT"
[[ ! -L "$BACKUP_ROOT" && "$(stat -c '%u:%a' "$BACKUP_ROOT")" == '0:700' ]] || fail 'Sicherungsverzeichnis hat unerwartete Rechte.'
BACKUP=$(mktemp -d "$BACKUP_ROOT/$(date +%Y%m%d-%H%M%S)-${OLD_VERSION}.XXXXXXXX")
required=$(du -sb "$OMADA_HOME" | awk '{print $1}')
oldsize=$(stat -c %s "$ROLLBACK"); newsize=$(stat -c %s "$DEB")
free=$(df -B1 --output=avail "$BACKUP" | tail -n 1)
(( free > required + oldsize + newsize + 2147483648 )) || fail 'Nicht genug Speicherplatz fuer Sicherung.'
cp -- "$ROLLBACK" "$BACKUP/omada-${OLD_VERSION}.deb"
cp -- "$DEB" "$BACKUP/omada-${TARGET}.deb"
[[ "$(dpkg-deb -f "$BACKUP/omada-${OLD_VERSION}.deb" Version)" == "$OLD_VERSION" && "$(dpkg-deb -f "$BACKUP/omada-${OLD_VERSION}.deb" Package)" == omadac ]] || fail 'Kopiertes Rueckfallpaket ungueltig.'
printf '%s  %s\n' "$NEW_SHA" "$BACKUP/omada-${TARGET}.deb" | sha256sum -c -
update-alternatives --query java > "$BACKUP/java-auswahl.txt"
dpkg-query -W > "$BACKUP/paketbestand.txt"
{ date -Is; hostname; uname -a; tpeap status; } > "$BACKUP/systemzustand.txt"

if (( NEED_JAVA )); then
    section 'Ziel-Java parallel installieren'
    PHASE=JAVA_PREP
    JAVA_CHANGED=1
    update-alternatives --set java "$OLD_JAVA"
    simulate java "$JAVA_PKG"
    NEEDRESTART_MODE=l apt-get -y --no-remove install "$JAVA_PKG" </dev/tty
    [[ -x "$TARGET_JAVA" && "$(readlink -f /usr/bin/java)" == "$OLD_JAVA" ]] || fail 'Java-Parallelbetrieb nicht nachgewiesen.'
    loaded_jvm "${OLD_JAVA%/bin/java}" >/dev/null || fail 'Bisherige Controller-JVM nicht nachgewiesen.'
fi
section 'Letzte Upgrade-Simulation'
simulate omada "$DEB"
[[ "$(sha256sum "$DEB" | awk '{print $1}')" == "$NEW_SHA" ]] || fail 'DEB wurde veraendert.'
if [[ "$TARGET" == 6.4.* ]]; then check_ecspv1 || fail 'ECSPv1-Pruefung fehlgeschlagen.'; fi
section 'Controller unter bisherigem Java anhalten'
PHASE=STOPPED
tpeap stop
for ((i=0;i<30;i++)); do
    if ! running && ! local_mongo_running; then break; fi
    sleep 1
done
if running || local_mongo_running; then fail 'Controller oder lokale MongoDB noch aktiv.'; fi
lsof_rc=0
lsof -nP +D "$OMADA_HOME/data" > "$BACKUP/offene-dateien.txt" 2> "$BACKUP/lsof-fehler.txt" || lsof_rc=$?
[[ "$lsof_rc" == 1 && ! -s "$BACKUP/offene-dateien.txt" && ! -s "$BACKUP/lsof-fehler.txt" ]] || fail 'Datenbankruhe nicht nachgewiesen.'
if [[ "$TARGET" == 6.4.* ]]; then check_ecspv1 || fail 'ECSPv1-Pruefung nach Stopp fehlgeschlagen.'; fi

section 'Offline-Sicherung erstellen und vergleichen'
tar --acls --xattrs --numeric-owner -cpf "$BACKUP/EAPController-${OLD_VERSION}.tar" -C /opt/tplink EAPController
tar --acls --xattrs --numeric-owner -df "$BACKUP/EAPController-${OLD_VERSION}.tar" -C /opt/tplink
(
    cd "$BACKUP"
    sha256sum ./*.deb ./*.tar ./*.txt > SHA256SUMS
    sha256sum -c SHA256SUMS
)
ok 'Offline-Sicherung und Pruefsummen bestanden.'

if [[ "$OLD_JAVA" != "$TARGET_JAVA" ]]; then
    section 'Ziel-Java aktivieren'
    PHASE=JAVA_SWITCH; JAVA_CHANGED=1
    update-alternatives --set java "$TARGET_JAVA"
fi
[[ "$(readlink -f /usr/bin/java)" == "$TARGET_JAVA" ]] || fail 'Ziel-Java nicht aktiv.'
java -version
section 'Direktes Controller-Upgrade'
PHASE=UPGRADE
# Herstellerdialoge bleiben interaktiv. Keine automatische Paketentfernung.
NEEDRESTART_MODE=l apt-get --no-remove install "$DEB" </dev/tty
PHASE=VERIFICATION
[[ "$(dpkg-query -W -f='${Status} ${Version}' omadac)" == "install ok installed $TARGET" ]] || fail 'Zielpaket nicht vollstaendig installiert.'
if ! running; then tpeap start; fi
section 'Betriebsbereitschaft pruefen'
deadline=$((SECONDS+240)); READY=0
while ((SECONDS < deadline)); do
    pid=$(loaded_jvm "${TARGET_JAVA%/bin/java}" || true)
    http=$(curl --noproxy '*' -s --max-time 3 -o /dev/null -w '%{http_code}' http://127.0.0.1:8088/ || true)
    https=$(curl --noproxy '*' -ks --max-time 3 -o /dev/null -w '%{http_code}' https://127.0.0.1:8043/ || true)
    printf 'JVM PID: %s | HTTP: %s | HTTPS: %s\n' "${pid:--}" "$http" "$https"
    if [[ -n "$pid" && "$http" =~ ^[23][0-9]{2}$ && "$https" =~ ^[23][0-9]{2}$ ]] && local_mongo_running; then READY=1; break; fi
    sleep 3
done
((READY)) || fail 'Betriebsbereitschaft nicht innerhalb des Prueffensters nachgewiesen.'
[[ "$(readlink -f /usr/bin/java)" == "$TARGET_JAVA" ]] || fail 'Java-Auswahl unerwartet veraendert.'
[[ -z "$(dpkg --audit)" ]] || fail 'DPKG meldet unvollstaendige Pakete.'
apt-get -s check
tpeap status
PHASE=COMPLETED
ok "Technische Aktualisierung auf $TARGET abgeschlossen. Java $JAVA_MAJOR im Prozess nachgewiesen."
echo 'HTTPS-Pruefung nur lokal und ohne Zertifikatsvalidierung. Weboberflaeche, Daten und Geraete manuell abnehmen.'
printf 'Sicherungsverzeichnis: %s\n' "$BACKUP"
