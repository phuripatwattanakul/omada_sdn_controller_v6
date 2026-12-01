#!/bin/bash
# Omada SDN Controller v6 – Installationsskript V0.2 (Entwicklung)
# Testumfang: Ubuntu 24.04 LTS noble, amd64, Einzelcontroller, reguläre DEB-Pakete.
# Keine Freigabe zur Produktion; vorhandene Installationen werden nicht verändert.
set -Eeuo pipefail
umask 077
export PATH=/usr/sbin:/usr/bin:/sbin:/bin
CYAN=$'\033[1;36m'; YELLOW=$'\033[1;33m'; GREEN=$'\033[1;32m'; RED=$'\033[1;31m'; RESET=$'\033[0m'
section() { printf '\n%s--- %s ---%s\n' "$YELLOW" "$*" "$RESET"; }
ok() { printf '%s%s%s\n' "$GREEN" "$*" "$RESET"; }
fail() { printf '%sFEHLER: %s%s\n' "$RED" "$*" "$RESET" >&2; exit 1; }
usage() { cat <<'USAGE'
Aufruf: sudo ./omada-install.sh [--check] URL
  URL      Regulaeres TP-Link-Installationspaket (.deb, linux_x64).
  --check  Vorpruefung, Download, Paketpruefung; keine APT-Aktualisierung,
           keine Installation, keine Aenderung von Diensten oder Java.
           Auf einem frischen System ohne MongoDB-Repository ist dies
           noch keine vollstaendige APT-Abhaengigkeitssimulation.
USAGE
}
CHECK=0; URL=''
while (($#)); do
    case "$1" in
        --help|-h) usage; exit 0 ;;
        --check) CHECK=1; shift ;;
        -*) fail "Unbekannter Parameter: $1" ;;
        *) [[ -z "$URL" ]] || fail 'Nur eine Download-URL angeben.'; URL=$1; shift ;;
    esac
done
[[ -n "$URL" ]] || { usage; fail 'Download-URL fehlt.'; }
[[ "$URL" =~ ^https://static\.tp-link\.com/upload/software/[^[:space:]\?\#]+\.deb$ ]] || fail 'Regulaerer HTTPS-DEB-Link von TP-Link erforderlich (keine Beta/ZIP).'
[[ "${URL##*/}" == *linux_x64* ]] || fail 'V0.2 unterstuetzt nur den linux_x64-Paketnamen.'
[[ $EUID -eq 0 ]] || fail 'Bitte mit sudo starten.'
for cmd in dpkg dpkg-deb dpkg-query apt-get apt-cache flock tar sha256sum pgrep ss systemctl update-alternatives awk grep; do
    command -v "$cmd" >/dev/null || fail "Befehl fehlt: $cmd"
done
. /etc/os-release
[[ "${ID:-}" == ubuntu && "${VERSION_ID:-}" == 24.04 && "${VERSION_CODENAME:-}" == noble && "$(dpkg --print-architecture)" == amd64 ]] || fail 'V0.2: nur Ubuntu 24.04 noble amd64.'
exec 9>/run/lock/omada-update.lock
flock -n 9 || fail 'Eine andere Omada-Operation verwendet die Sperre.'
OMADA_HOME=/opt/tplink/EAPController
KEY=/usr/share/keyrings/mongodb-server-8.0.gpg
LIST=/etc/apt/sources.list.d/mongodb-org-8.0.list
MAIN_CLASS='[c]om\.tplink\.smb\.omada\.starter\.OmadaLinuxMain'
WORK=''; PHASE=PREPARATION; MONGO_MASKED=0
verify_system_mongo_off() {
    local ports state
    state=$(systemctl show mongod.service -p ActiveState --value) || return 1
    [[ "$state" == inactive ]] || return 1
    if pgrep -u mongodb -x mongod >/dev/null 2>&1; then return 1; fi
    ports=$(ss -H -lnt) || return 1
    if awk '$4 ~ /:27017$/ {found=1} END {exit !found}' <<< "$ports"; then return 1; fi
    return 0
}
cleanup() {
    local rc=$?
    trap - EXIT
    set +e
    if ((rc != 0)); then
        printf '\n%sAbbruch in Phase: %s%s\n' "$RED" "$PHASE" "$RESET" >&2
        echo 'Keine automatische Deinstallation oder Rueckstellung. Erreichten Zustand pruefen.'
        if ((MONGO_MASKED)); then echo 'System-MongoDB bleibt absichtlich maskiert; Zustand vor Freigabe pruefen.'; fi
        if [[ "$PHASE" != PREPARATION ]]; then
            dpkg --audit; printf 'MongoDB-Repository: %s\n' "$LIST"
            printf 'MongoDB-Schluessel: %s\n' "$KEY"
        fi
    fi
    [[ -z "$WORK" ]] || rm -rf -- "$WORK"
    exit "$rc"
}
trap cleanup EXIT
trap 'exit 130' INT
trap 'exit 143' TERM
check_maintenance() {
    local unit state
    for unit in apt-daily.service apt-daily-upgrade.service; do
        state=$(systemctl show "$unit" -p ActiveState --value)
        [[ "$state" == inactive ]] || fail "APT-Wartung nicht inaktiv: $unit ($state)"
    done
}
# Kein Überschreiben bereits installierter oder deinstallierter Controller.
check_clean() {
    local status path packages ports
    status=$(dpkg-query -W -f='${db:Status-Status}' omadac 2>/dev/null || true)
    [[ -z "$status" || "$status" == not-installed ]] || fail "Controller-Paket vorhanden (Status: $status). Updateskript oder gesonderten Wiederherstellungsweg verwenden."
    for path in "$OMADA_HOME" /opt/tplink/omada_db_backup /var/backups/omada /usr/bin/tpeap /etc/init.d/tpeap /etc/mongod.conf /var/lib/mongodb /var/log/mongodb "$KEY" "$LIST"; do
        [[ ! -e "$path" && ! -L "$path" ]] || fail "Vorhandener Bestand: $path. Keine Neuinstallation darueber."
    done
    packages=$(dpkg-query -W -f='${db:Status-Status} ${Package}\n')
    if awk '$1!="not-installed" && $2 ~ /^(mongodb|mongosh)/ {print; found=1} END {exit !found}' <<< "$packages"; then
        fail 'MongoDB-Paketbestand vorhanden.'
    fi
    if grep -RqiE 'repo\.mongodb\.(org|com)' /etc/apt/sources.list /etc/apt/sources.list.d 2>/dev/null; then
        fail 'MongoDB-Paketquelle bereits vorhanden.'
    fi
    if command -v mongod >/dev/null || pgrep -x mongod >/dev/null || pgrep -f "$MAIN_CLASS" >/dev/null; then
        fail 'MongoDB oder Omada bereits vorhanden/aktiv.'
    fi
    ports=$(ss -H -lnt)
    if awk '$4 ~ /:(27017|27217|8043|8088)$/ {print; found=1} END {exit !found}' <<< "$ports"; then
        fail 'Erforderlicher Port bereits belegt.'
    fi
}
# Frische Abhängigkeiten dürfen installiert werden; keine vorhandenen Pakete aktualisieren/entfernen.
simulate() {
    local output
    output=$(LC_ALL=C apt-get -s --no-remove -o APT::Get::AutomaticRemove=false install "$@") || fail 'APT-Simulation fehlgeschlagen.'
    printf '%s\n' "$output"
    awk '$1=="Remv" || $1=="Purg" || ($1=="Inst" && $3 ~ /^\[/) {bad=1} END {exit bad}' <<< "$output" || fail 'APT plant bestehende Pakete zu aktualisieren oder zu entfernen. System separat vorbereiten.'
}
confirm() {
    local answer
    read -r -p "$1 (j/N): " answer </dev/tty
    [[ "$answer" =~ ^([jJ]|[jJ][aA])$ ]] || { echo "Abbruch in Phase $PHASE. Keine weiteren Aenderungen."; exit 0; }
}
install_packages() {
    simulate "$@"
    # Absichtlich interaktiv; auch APT darf seinen Paketplan anzeigen.
    NEEDRESTART_MODE=l apt-get --no-remove -o APT::Get::AutomaticRemove=false install "$@" </dev/tty
}
fetch() {
    local url=$1 file=$2
    if command -v curl >/dev/null; then
        curl --fail --show-error --silent --proto '=https' --max-redirs 0 --connect-timeout 15 --max-time 900 --output "$file" "$url"
    elif command -v wget >/dev/null; then
        wget --https-only --max-redirect=0 --timeout=30 --tries=2 -O "$file" "$url"
    else
        fail 'curl oder wget fuer die Vorpruefung erforderlich.'
    fi
}
printf '%s========================================\n Omada - Installationsskript V0.2\n========================================%s\n' "$CYAN" "$RESET"
section 'Frisches Zielsystem pruefen'
hostname; date -Is; uname -r
[[ -d /run/systemd/system ]] || fail 'Systemd-System erforderlich.'
# MongoDB 8.0 auf x86-64 benötigt AVX.
grep -Eq '^flags[[:space:]]*:.*[[:space:]]avx([[:space:]]|$)' /proc/cpuinfo || fail 'AVX fehlt (CPU/VM-Konfiguration pruefen).'
check_clean
[[ -z "$(dpkg --audit)" ]] || fail 'DPKG meldet unvollstaendige Pakete.'
apt-get -s check
check_maintenance
ok 'Keine vorhandene Controller- oder MongoDB-Installation erkannt.'
section 'Regulaeres DEB herunterladen und pruefen'
WORK=$(mktemp -d /var/tmp/omada-install.XXXXXXXX)
DEB="$WORK/omada.deb"
fetch "$URL" "$DEB" || fail 'DEB-Download fehlgeschlagen.'
if ! dpkg-deb -I "$DEB" >/dev/null; then fail 'Ungueltiges DEB-Paket.'; fi
[[ "$(dpkg-deb -f "$DEB" Package)" == omadac ]] || fail 'Falscher Paketname.'
TARGET=$(dpkg-deb -f "$DEB" Version)
[[ "$TARGET" =~ ^6\.[34]\.[0-9]+\.[0-9]+$ ]] || fail 'V0.2: Zielversion ausserhalb 6.3/6.4.'
[[ "$(dpkg-deb -f "$DEB" Architecture)" =~ ^(all|amd64)$ ]] || fail 'Falsche Paketarchitektur.'
dpkg-deb --fsys-tarfile "$DEB" | tar -tf - >/dev/null
SHA=$(sha256sum "$DEB" | awk '{print $1}')
printf 'SHA256 (lokale Referenz, keine Herstellersignatur): %s\n' "$SHA"
dpkg-deb -f "$DEB" Package Version Architecture Depends
JAVA_MAJOR=17; [[ "$TARGET" != 6.4.* ]] || JAVA_MAJOR=21
JAVA_PKG="openjdk-${JAVA_MAJOR}-jre-headless"
JAVA_HOME_TARGET="/usr/lib/jvm/java-${JAVA_MAJOR}-openjdk-amd64"
chmod 0755 "$WORK"; chmod 0644 "$DEB"
section 'Installationsplan'
printf 'Omada: %s | Java: %s | MongoDB: 8.0 | JSVC: 1.0.15\n' "$TARGET" "$JAVA_MAJOR"
apt-cache policy "$JAVA_PKG" jsvc
if (( CHECK )); then
    ok 'Vorpruefung BESTANDEN (System, DEB, Versionsauswahl).'
    echo 'Keine APT-Listen aktualisiert, keine Pakete installiert, keine Dienste veraendert.'
    echo 'Vollstaendige APT-Simulation erst nach Einrichtung der MongoDB-Paketquelle.'
    exit 0
fi
section 'Anwenderfreigabe'
echo 'Nur fuer ein frisches, ausschliesslich fuer Omada bestimmtes System.'
echo 'Installiert Abhaengigkeiten inkl. OpenSSH, MongoDB und Java; setzt java systemweit.'
echo 'System-MongoDB wird vor Paketinstallation maskiert und nach erfolgreicher Controller-Abnahme deaktiviert.' 
echo 'OpenSSH kann einen Netzwerkdienst aktivieren. Zugriffsschutz vorher sicherstellen.'
echo 'Keine allgemeine Systemaktualisierung und keine automatische Paketentfernung.'
confirm 'Neuinstallation und Einrichtung der MongoDB-Paketquelle freigeben?'
check_clean
check_maintenance
PHASE=APT_PREPARATION
apt-get -o APT::Update::Error-Mode=any update
section 'Grundabhaengigkeiten installieren'
# Die ursprüngliche Skriptliste bleibt erhalten; ca-certificates/lsof sind zusätzliche Hilfsprogramme.
install_packages openssh-server curl gnupg2 wget ca-certificates lsof
section 'MongoDB-Paketschluessel beziehen'
fetch https://pgp.mongodb.com/server-8.0.asc "$WORK/mongodb-server-8.0.asc" || fail 'MongoDB-Schluessel konnte nicht geladen werden.'
mkdir -m 0700 "$WORK/gnupg"
gpg --homedir "$WORK/gnupg" --batch --show-keys --with-fingerprint "$WORK/mongodb-server-8.0.asc"
gpg --homedir "$WORK/gnupg" --batch --yes --dearmor --output "$WORK/mongodb-server-8.0.gpg" "$WORK/mongodb-server-8.0.asc"
# Offizielle HTTPS-Quelle; keine unbestätigte Fingerprint-Konstante verwenden.
# scoped signed-by, niemals apt-key oder unsignierte Paketquellen.
confirm 'Angezeigten MongoDB-8.0-Schluessel aus offizieller HTTPS-Quelle verwenden?'
PHASE=MONGODB_REPOSITORY
[[ ! -e "$KEY" && ! -L "$KEY" && ! -e "$LIST" && ! -L "$LIST" ]] || fail 'Paketquelle oder Schluessel inzwischen vorhanden.'
install -m 0644 "$WORK/mongodb-server-8.0.gpg" "$KEY"
( set -o noclobber; printf '%s\n' "deb [arch=amd64 signed-by=$KEY] https://repo.mongodb.org/apt/ubuntu noble/mongodb-org/8.0 multiverse" > "$LIST" )
chmod 0644 "$LIST"
apt-get -o APT::Update::Error-Mode=any update
section 'Abhaengigkeiten und Omada gemeinsam simulieren'
MONGO_CANDIDATE=$(LC_ALL=C apt-cache policy mongodb-org | awk '$1=="Candidate:" {print $2}')
[[ "$MONGO_CANDIDATE" =~ ^8\.0\.[0-9]+$ ]] || fail 'MongoDB-Kandidat nicht 8.0.x.'
JSVC_CANDIDATE=$(LC_ALL=C apt-cache policy jsvc | awk '$1=="Candidate:" {print $2}')
[[ "$JSVC_CANDIDATE" == 1.0.15* ]] || fail 'JSVC-Kandidat ausserhalb des Testumfangs.'
apt-cache policy mongodb-org mongodb-org-server jsvc "$JAVA_PKG"
simulate mongodb-org "$JAVA_PKG" jsvc "$DEB"
confirm 'Geprueften Installationsplan ausfuehren?'
PHASE=DEPENDENCIES
section 'System-MongoDB vor Paketinstallation sperren'
[[ ! -e /etc/systemd/system/mongod.service && ! -L /etc/systemd/system/mongod.service ]] || fail 'Vorhandene lokale mongod.service-Konfiguration.'
systemctl mask mongod.service
MONGO_MASKED=1
[[ "$(systemctl show mongod.service -p UnitFileState --value)" == masked ]] || fail 'System-MongoDB nicht maskiert.'
verify_system_mongo_off || fail 'System-MongoDB unerwartet aktiv.'
install_packages mongodb-org "$JAVA_PKG" jsvc
[[ "$(dpkg-query -W -f='${Version}' mongodb-org-server)" =~ ^8\.0\.[0-9]+$ ]] || fail 'MongoDB-Serverversion unerwartet.'
[[ "$(dpkg-query -W -f='${Version}' jsvc)" == 1.0.15* ]] || fail 'JSVC-Version unerwartet.'
section 'Java-Auswahl und System-MongoDB'
PHASE=JAVA_AND_MONGODB
[[ -x "$JAVA_HOME_TARGET/bin/java" ]] || fail 'Ziel-Java fehlt.'
update-alternatives --set java "$JAVA_HOME_TARGET/bin/java"
[[ "$(readlink -f /usr/bin/java)" == "$JAVA_HOME_TARGET/bin/java" ]] || fail 'Ziel-Java nicht aktiv.'
java -version
[[ "$(systemctl show mongod.service -p UnitFileState --value)" == masked ]] || fail 'MongoDB-Maskierung nicht erhalten.'
verify_system_mongo_off || fail 'System-MongoDB vor Controller-Installation aktiv.'
ok 'System-MongoDB nicht gestartet; Port 27017 frei.' 
mongod --version
section 'Controller installieren'
PHASE=CONTROLLER_INSTALLATION
[[ "$(sha256sum "$DEB" | awk '{print $1}')" == "$SHA" ]] || fail 'DEB wurde veraendert.'
# Nach Installation der Abhaengigkeiten darf nur noch das Controller-Paket neu hinzukommen.
PLAN=$(LC_ALL=C apt-get -s --no-remove -o APT::Get::AutomaticRemove=false install "$DEB")
printf '%s\n' "$PLAN"
[[ "$(awk '$1=="Inst" {print $2}' <<< "$PLAN")" == omadac ]] || fail 'Weitere Paketaenderungen vorgesehen.'
if grep -Eq '^(Remv|Purg) ' <<< "$PLAN"; then fail 'Paketentfernung vorgesehen.'; fi
NEEDRESTART_MODE=l apt-get --no-remove -o APT::Get::AutomaticRemove=false install "$DEB" </dev/tty
PHASE=VERIFICATION
[[ "$(dpkg-query -W -f='${Status} ${Version}' omadac)" == "install ok installed $TARGET" ]] || fail 'Controller-Paket nicht vollstaendig installiert.'
command -v tpeap >/dev/null || fail 'tpeap fehlt.'
if ! pgrep -f "$MAIN_CLASS" >/dev/null; then tpeap start; fi
section 'Betriebsbereitschaft und JVM pruefen'
READY=0; deadline=$((SECONDS+240))
while ((SECONDS < deadline)); do
    JVM_PID=''
    while read -r pid; do
        if grep -Fq "$JAVA_HOME_TARGET/lib/server/libjvm.so" "/proc/$pid/maps" 2>/dev/null; then JVM_PID=$pid; break; fi
    done < <(pgrep -f "$MAIN_CLASS" || true)
    HTTP=$(curl --noproxy '*' -s --max-time 3 -o /dev/null -w '%{http_code}' http://127.0.0.1:8088/ || true)
    HTTPS=$(curl --noproxy '*' -ks --max-time 3 -o /dev/null -w '%{http_code}' https://127.0.0.1:8043/ || true)
    printf 'JVM PID: %s | HTTP: %s | HTTPS: %s\n' "${JVM_PID:--}" "$HTTP" "$HTTPS"
    if [[ -n "$JVM_PID" && "$HTTP" == 302 && "$HTTPS" == 200 ]] && pgrep -u omada -x mongod >/dev/null; then READY=1; break; fi
    sleep 5
done
((READY)) || fail 'Betriebsbereitschaft nicht nachgewiesen.'
[[ "$(systemctl show mongod.service -p UnitFileState --value)" == masked ]] || fail 'MongoDB-Maskierung nicht erhalten.'
verify_system_mongo_off || fail 'System-MongoDB wurde unerwartet gestartet.'
[[ "$(readlink -f "$OMADA_HOME/bin/mongod")" == /usr/bin/mongod ]] || fail 'MongoDB-Verknuepfung unerwartet.'
ss -H -lnt | awk '$4 ~ /:27217$/ {found=1} END {exit !found}' || fail 'Interner MongoDB-Port fehlt.'
ok 'Omada-Erststart ohne System-MongoDB nachgewiesen.' 
[[ "$(readlink -f /usr/bin/java)" == "$JAVA_HOME_TARGET/bin/java" ]] || fail 'Java-Auswahl unerwartet veraendert.'
[[ -z "$(dpkg --audit)" ]] || fail 'DPKG meldet unvollstaendige Pakete.'
apt-get -s check
section 'System-MongoDB dauerhaft deaktiviert lassen'
systemctl unmask mongod.service
MONGO_MASKED=0
systemctl disable mongod.service
[[ "$(systemctl show mongod.service -p UnitFileState --value)" == disabled ]] || fail 'System-MongoDB nicht deaktiviert.'
verify_system_mongo_off || fail 'System-MongoDB nach Freigabe aktiv.'
tpeap version; tpeap status
ss -lntp | grep -E ':(27017|27217|8088|8043)[[:space:]]' || true
PHASE=COMPLETED
ok "Technische Neuinstallation Omada $TARGET abgeschlossen. Java $JAVA_MAJOR im Prozess nachgewiesen."
printf 'Controller-URL (erste Host-IP): https://%s:8043\n' "$(hostname -I | awk '{print $1}')"
echo 'HTTPS nur lokal ohne Zertifikatsvalidierung geprueft. Weboberflaeche und Neustart separat abnehmen.'
