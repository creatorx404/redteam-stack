#!/bin/bash
# RedTeam-Tools (github.com/A-poc/RedTeam-Tools) bulk installer for Kali
# Installs the 150+ curated tools by category: apt, pip, go, git clones, binaries.
# Logs to /var/log/redteam-setup.log
set -u
export DEBIAN_FRONTEND=noninteractive
LOG=/var/log/redteam-setup.log
touch "$LOG"

ok()   { echo "[OK] $1"  | tee -a "$LOG"; }
fail() { echo "[FAIL] $1" | tee -a "$LOG"; }
section() { echo "" | tee -a "$LOG"; echo "=== $1 ===" | tee -a "$LOG"; }

if [ "$(id -u)" -ne 0 ]; then echo "Run as root (sudo)."; exit 1; fi

BASE=/opt/redteam-tools
mkdir -p "$BASE"

section "0. Prerequisites (go, ruby, dotnet, build deps)"
apt-get update -y >>"$LOG" 2>&1 || fail "apt update"
apt-get install -y git curl wget python3-pip golang-go ruby ruby-dev rubygems build-essential \
  cmake swig libssl-dev libffi-dev python3-dev mingw-w64 osslsigncode openssl p7zip-full \
  jq xxd libc-bin perl gawk graphviz 7zip >>"$LOG" 2>&1 && ok "prereq apt packages" || fail "prereq apt packages"

section "1. apt packages"
for pkg in gobuster feroxbuster dnsrecon enum4linux shellter metasploit-framework \
           hydra john crackmapexec metasploit veil slowloris; do
  apt-get install -y "$pkg" >>"$LOG" 2>&1 && ok "apt: $pkg" || fail "apt: $pkg"
done
# Veil post-setup
if [ -x /usr/share/veil/config/setup.sh ]; then
  /usr/share/veil/config/setup.sh --force --silent >>"$LOG" 2>&1 && ok "veil setup.sh" || fail "veil setup.sh"
fi

section "2. pip packages (system, --break-system-packages fallback)"
PIPOPTS="--break-system-packages"
pip3 install $PIPOPTS impacket dploot adidnsdump coercer slowloris smtp-user-enum \
  donut-shellcode trufflehog evil-winrm 2>>"$LOG" || \
  pip3 install impacket dploot adidnsdump coercer slowloris smtp-user-enum donut-shellcode trufflehog >>"$LOG" 2>&1
ok "pip batch (individual failures logged above if any)"

section "3. go tools (need ~/go/bin or /root/go/bin on PATH)"
GOBIN=$(go env GOPATH 2>/dev/null)/bin
for pkg in github.com/PentestPad/subzy@latest \
           github.com/projectdiscovery/nuclei/v3/cmd/nuclei@latest \
           github.com/j3ssie/metabigor@latest \
           github.com/sensepost/gowitness@latest \
           github.com/ropnop/kerbrute@latest \
           github.com/trufflesecurity/trufflehog@latest \
           github.com/michenriksen/gitrob@latest \
           github.com/Binject/debug/pe@latest \
           github.com/fatih/color@latest \
           github.com/yeka/zip@latest \
           github.com/josephspurrier/goversioninfo@latest \
           github.com/gohugoio/hugo@latest \
           goshs.de/goshs/v2@latest; do
  go install -v "$pkg" >>"$LOG" 2>&1 && ok "go: $pkg" || fail "go: $pkg"
done

section "4. git clone repos -> $BASE"
clone() { # clone <name> <url> [post-cmd...]
  local name="$1" url="$2"; shift 2
  if [ -d "$BASE/$name" ]; then ok "clone: $name (exists)"; else
    git clone --depth 1 "$url" "$BASE/$name" >>"$LOG" 2>&1 && ok "clone: $name" || { fail "clone: $name"; return 1; }
  fi
  local pc; pc="$(printf ' %s' "$@")"
  [ -n "${pc// /}" ] && (cd "$BASE/$name" && sh -c "$pc" >>"$LOG" 2>&1) && ok "  $name: $pc" || true
}
clone RedTeam-Tools https://github.com/A-poc/RedTeam-Tools.git
clone reconftw https://github.com/six2dez/reconftw.git "./install.sh"
clone spiderfoot https://github.com/smicallef/spiderfoot.git "pip3 install $PIPOPTS -r requirements.txt"
clone certSniff https://github.com/A-poc/certSniff.git "pip3 install $PIPOPTS -r requirements.txt"
clone AORT https://github.com/D3Ext/AORT.git "pip3 install $PIPOPTS -r requirements.txt"
clone spoofcheck https://github.com/BishopFox/spoofcheck.git "pip3 install $PIPOPTS -r requirements.txt"
clone AWSBucketDump https://github.com/jordanpoti/AWSBucketDump.git "pip3 install $PIPOPTS -r requirements.txt"
clone GitHarvester https://github.com/metac0rtex/GitHarvester.git
clone chimera https://github.com/tokyoneon/Chimera.git "chmod +x chimera.sh"
clone Freeze https://github.com/optiv/Freeze.git "go build Freeze.go"
clone WordSteal https://github.com/0x09AL/WordSteal.git
clone CUPP https://github.com/Mebus/cupp.git
clone evilgophish https://github.com/fin3ss3g0d/evilgophish
clone CredMaster https://github.com/knavesec/CredMaster.git "pip3 install $PIPOPTS -r requirements.txt"
clone evilqr https://github.com/kgretzky/evilqr.git
clone remoteinjector https://github.com/JohnWoodman/remoteinjector.git
clone social-engineering-toolkit https://github.com/trust/SET.git "python3 setup.py install"
clone SquarePhish https://github.com/secureworks/squarephish.git "pip3 install $PIPOPTS -r requirements.txt"
clone Responder https://github.com/lgandx/Responder.git
clone evil-winrm https://github.com/Hackplayers/evil-winrm.git "gem install evil-winrm"
clone donut https://github.com/TheWover/donut.git "make -f Makefile.mingw"
clone macro_pack https://github.com/sevagas/macro_pack.git "pip3 install $PIPOPTS -r requirements.txt"
clone PowerSploit https://github.com/PowerShellMafia/PowerSploit.git
clone PowerZure https://github.com/hausec/PowerZure.git
clone demiguise https://github.com/nccgroup/demiguise.git
clone Empire https://github.com/BC-SECURITY/Empire.git "bash -c 'yes | ./setup/install.sh'"
clone Sherlock https://github.com/rasta-mouse/Sherlock.git
clone BeRoot https://github.com/AlessandroZ/BeRoot.git
clone Invoke-Obfuscation https://github.com/danielbohannon/Invoke-Obfuscation.git
clone nanodump https://github.com/helpsystems/nanodump.git "make -f Makefile.mingw"
clone eviltree https://github.com/t3l3machus/eviltree.git
clone SeeYouCM-Thief https://github.com/trustedsec/SeeYouCM-Thief.git "pip3 install $PIPOPTS -r requirements.txt"
clone MailSniper https://github.com/dafthack/MailSniper.git
clone PCredz https://github.com/lgandx/PCredz.git "pip3 install $PIPOPTS -r requirements.txt"
clone ADRecon https://github.com/sense-of-security/adrecon.git
clone scavenger https://github.com/SpiderLabs/scavenger.git
clone WMIOps https://github.com/FortyNorthSecurity/WMIOps.git
clone PowerLessShell https://github.com/Mr-Un1k0d3r/PowerLessShell.git
clone ADFSpoof https://github.com/mandiant/ADFSpoof.git "pip3 install $PIPOPTS -r requirements.txt"
clone linWinPwn https://github.com/lefayjey/linWinPwn.git "chmod +x linWinPwn.sh install.sh"
clone Havoc https://github.com/HavocFramework/Havoc.git "cd Teamserver && ./Install.sh && make && cd ../Client && make"
git clone --depth 1 --recurse-submodules https://github.com/cobbr/Covenant.git "$BASE/Covenant" >>"$LOG" 2>&1 && ok "clone: Covenant" || fail "clone: Covenant"
clone NimPlant https://github.com/chvancooten/NimPlant.git "cd client && nimble install -d; cd ../server && pip3 install $PIPOPTS -r requirements.txt"
clone hoaxshell https://github.com/t3l3machus/hoaxshell.git "pip3 install $PIPOPTS -r requirements.txt && chmod +x hoaxshell.py"
clone dnscat2 https://github.com/iagox86/dnscat2.git "cd server && gem install bundler && bundle install"
clone Cloakify https://github.com/TryCatchHCF/Cloakify.git
clone PyExfil https://github.com/ytisf/PyExfil.git "pip3 install $PIPOPTS -r requirements.txt"
clone Powershell-RAT https://github.com/Viralmaniar/Powershell-RAT.git
clone GD-Thief https://github.com/antman1p/GD-Thief.git "pip3 install $PIPOPTS --upgrade google-api-python-client google-auth-httplib2 google-auth-oauthlib"
clone usbkill https://github.com/hephaest0s/usbkill.git "python3 setup.py install"
clone kbd-audio https://github.com/ggerganov/kbd-audio.git "git submodule update --init && mkdir -p build && cd build && cmake .. && make"
clone Mangle https://github.com/optiv/Mangle.git "go build Mangle.go"
clone ScareCrow https://github.com/optiv/ScareCrow.git "go build ScareCrow.go"
git clone --depth 1 https://github.com/vfp/Crassus "$BASE/Crassus" >>"$LOG" 2>&1 && ok "clone: Crassus" || fail "clone: Crassus"
git clone --depth 1 https://github.com/GhostPack/SharpUp "$BASE/SharpUp-src" >>"$LOG" 2>&1 && ok "clone: SharpUp (source)" || true
git clone --depth 1 https://github.com/GhostPack/Seatbelt "$BASE/Seatbelt-src" >>"$LOG" 2>&1 && ok "clone: Seatbelt (source)" || true
git clone --depth 1 https://github.com/GhostPack/Rubeus "$BASE/Rubeus-src" >>"$LOG" 2>&1 && ok "clone: Rubeus (source)" || true
git clone --depth 1 https://github.com/GhostPack/Certify "$BASE/Certify-src" >>"$LOG" 2>&1 && ok "clone: Certify (source)" || true

section "5. Binary releases"
BDIR=$BASE/binaries; mkdir -p "$BDIR"; cd "$BDIR" || exit 1
dl() { # dl <name> <url>
  if [ ! -f "$BDIR/$1" ]; then curl -sL "$2" -o "$BDIR/$1" >>"$LOG" 2>&1 && ok "dl: $1" || fail "dl: $1"
  else ok "dl: $1 (exists)"; fi
}
dl linpeas.sh "https://github.com/peass-ng/PEASS-ng/releases/latest/download/linpeas.sh"; chmod +x linpeas.sh 2>/dev/null
dl lse.sh "https://github.com/diego-trejos/linux-smart-enumeration/releases/latest/download/lse.sh"; chmod +x lse.sh 2>/dev/null
dl winPEASx64.exe "https://github.com/peass-ng/PEASS-ng/releases/latest/download/winPEASx64.exe"
dl winPEASbat.bat "https://github.com/peass-ng/PEASS-ng/releases/latest/download/winPEASbat.bat"
dl mimikatz_trunk.7z "https://github.com/gentilkiwi/mimikatz/releases/latest/download/mimikatz_trunk.7z"
dl LaZagne.exe "https://github.com/AlessandroZ/LaZagne/releases/latest/download/LaZagne.exe"
dl PingCastle.zip "https://github.com/vletoux/pingcastle/releases/latest/download/PingCastle.zip"
dl PSTools.zip "https://download.sysinternals.com/files/PSTools.zip"
dl Snaffler.zip "https://github.com/SnaffCon/Snaffler/releases/latest/download/Snaffler.zip"
dl ligolo-ng-agent.zip "https://github.com/nicocha30/ligolo-ng/releases/latest/download/ligolo-ng-agent.zip"
curl -sL "https://github.com/nicocha30/ligolo-ng/releases/latest/download/ligolo-ng_proxy_linux_amd64.tar.gz" -o ligolo-proxy.tgz >>"$LOG" 2>&1 && tar xzf ligolo-proxy.tgz >>"$LOG" 2>&1 && ok "dl: ligolo-ng proxy" || fail "dl: ligolo-ng proxy"
curl -sL "https://github.com/nicocha30/ligolo-ng/releases/latest/download/ligolo-ng_agent_linux_amd64.tar.gz" -o ligolo-agent.tgz >>"$LOG" 2>&1 && tar xzf ligolo-agent.tgz >>"$LOG" 2>&1 && ok "dl: ligolo-ng agent" || fail "dl: ligolo-ng agent"
dl dismap-linux "https://github.com/zhzyker/dismap/releases/latest/download/dismap-0.6-linux-amd64"; chmod +x dismap-linux 2>/dev/null
dl skanuvaty-linux "https://github.com/Esc4iCEscEsc/skanuvaty/releases/latest/download/skanuvaty-linux-x86_64"; chmod +x skanuvaty-linux 2>/dev/null
mkdir -p /opt/merlin && cd /opt/merlin && curl -sL "https://github.com/Ne0nd0g/merlin/releases/latest/download/merlinServer-Linux-x64.7z" -o merlin.7z >>"$LOG" 2>&1 && 7z x -y merlin.7z >>"$LOG" 2>&1 && ok "dl: merlin server" || fail "dl: merlin server"
cd "$BDIR" || exit 1

section "6. Wordlists"
apt-get install -y wordlists seclists >>"$LOG" 2>&1 && ok "wordlists + seclists" || fail "wordlists + seclists"
gunzip -k /usr/share/wordlists/rockyou.txt.gz 2>/dev/null; ok "rockyou prepared"

section "7. BloodHound (Community Edition)"
apt-get install -y bloodhound >>"$LOG" 2>&1 && ok "apt: bloodhound" || fail "apt: bloodhound (try docker CE)"

section "DONE"
echo "Install run finished $(date). Check $LOG for per-tool status." | tee -a "$LOG"
echo "Git tools live in $BASE ; binaries in $BASE/binaries ; go tools in $GOBIN"
