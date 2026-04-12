#!/bin/bash
# ╔══════════════════════════════════════════════════════════════════════╗
# ║    Evidence Protector — Self-Contained Installer                     ║
# ║    Usage: curl -fsSL https://your-host/install.sh | sudo bash        ║
# ║    Or:    sudo bash install-standalone.sh                            ║
# ╚══════════════════════════════════════════════════════════════════════╝
set -e

RED='\033[0;31m'; GREEN='\033[0;32m'; YELLOW='\033[1;33m'
CYAN='\033[0;36m'; BOLD='\033[1m'; RESET='\033[0m'

banner() {
  echo -e "${CYAN}${BOLD}"
  echo " ╔══════════════════════════════════════════════════════════╗"
  echo " ║       THE EVIDENCE PROTECTOR — Installer v1.0.0         ║"
  echo " ║       Automated Log Integrity Monitor                    ║"
  echo " ╚══════════════════════════════════════════════════════════╝"
  echo -e "${RESET}"
}

log()  { echo -e "${GREEN}[✓]${RESET} $*"; }
info() { echo -e "${CYAN}[*]${RESET} $*"; }
warn() { echo -e "${YELLOW}[!]${RESET} $*"; }
err()  { echo -e "${RED}[✗]${RESET} $*"; exit 1; }

# ── Root check ────────────────────────────────────────────────────────────────
[ "$EUID" -ne 0 ] && err "Run with sudo: sudo bash install-standalone.sh"

banner

# ── OS check ──────────────────────────────────────────────────────────────────
command -v dpkg &>/dev/null || err "Debian/Ubuntu required (dpkg not found)"
OS_NAME=$(lsb_release -ds 2>/dev/null || grep PRETTY_NAME /etc/os-release | cut -d= -f2 | tr -d '"')
info "System: $OS_NAME"

# ── Python check ──────────────────────────────────────────────────────────────
info "Checking Python 3..."
if ! command -v python3 &>/dev/null; then
  warn "python3 not found — installing..."
  apt-get update -qq
  apt-get install -y -q python3
fi
PYVER=$(python3 --version | cut -d' ' -f2)
log "python3 $PYVER OK"

# ── Extract embedded .deb ─────────────────────────────────────────────────────
TMP_DIR=$(mktemp -d)
trap "rm -rf $TMP_DIR" EXIT

info "Extracting package..."
# The base64-encoded .deb is appended below the __DEB_PAYLOAD__ marker
PAYLOAD_LINE=$(grep -n '^__DEB_PAYLOAD__$' "$0" | cut -d: -f1)
tail -n "+$((PAYLOAD_LINE + 1))" "$0" | base64 -d > "$TMP_DIR/evidence-protector_1.0.0_all.deb"
log "Package extracted ($(wc -c < "$TMP_DIR/evidence-protector_1.0.0_all.deb") bytes)"

# ── Install ───────────────────────────────────────────────────────────────────
info "Installing evidence-protector..."
dpkg -i "$TMP_DIR/evidence-protector_1.0.0_all.deb" 2>&1 | grep -v "^(Reading\|Selecting\|Preparing\|Unpacking\|Setting)" || true
dpkg -i "$TMP_DIR/evidence-protector_1.0.0_all.deb"

# ── Config ────────────────────────────────────────────────────────────────────
CONFIG=/etc/evidence-protector/config
if [ ! -f "$CONFIG" ]; then
  cp /etc/evidence-protector/config.example "$CONFIG"
  log "Config created at $CONFIG"
else
  log "Config already exists at $CONFIG"
fi

# ── Verify ────────────────────────────────────────────────────────────────────
command -v evprot &>/dev/null || err "Installation failed: evprot not found in PATH"
log "evprot $(evprot --version 2>&1 | grep -o '[0-9.]*') installed at $(which evprot)"
log "evprot-testlogs installed at $(which evprot-testlogs)"

# ── Done ──────────────────────────────────────────────────────────────────────
echo ""
echo -e "${GREEN}${BOLD}╔══════════════════════════════════════════════════════╗${RESET}"
echo -e "${GREEN}${BOLD}║          Installation complete!                      ║${RESET}"
echo -e "${GREEN}${BOLD}╚══════════════════════════════════════════════════════╝${RESET}"
echo ""
echo -e "  ${BOLD}Quick start:${RESET}"
echo -e "    ${CYAN}evprot${RESET} -f /var/log/nginx/access.log --html report.html"
echo -e "    ${CYAN}evprot${RESET} -f /var/log/apache2/access.log --json out.json --csv out.csv"
echo -e "    ${CYAN}evprot${RESET} --help"
echo ""
echo -e "  ${BOLD}Generate test logs:${RESET}"
echo -e "    ${CYAN}evprot-testlogs${RESET} && evprot -f test_access.log --html report.html"
echo ""
echo -e "  ${BOLD}Add API keys (IPInfo + VirusTotal):${RESET}"
echo -e "    ${CYAN}sudo nano /etc/evidence-protector/config${RESET}"
echo ""
echo -e "  ${BOLD}Man page:${RESET}  man evprot"
echo -e "  ${BOLD}Uninstall:${RESET} sudo dpkg -r evidence-protector"
echo ""

exit 0
__DEB_PAYLOAD__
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
pyySpm74UXS48sF4IxeX33kW+caVMQo=
