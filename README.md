# ip_converter

A zero-dependency Bash CLI tool for converting between dotted-decimal IP addresses and their 32-bit binary representations — with an interactive menu, verbose octet tables, subnet info, and full pipe support.

```
  ╔══════════════════════════════════════╗
  ║     Binary  ↔  IP  Converter         ║
  ║     v1.0.0                           ║
  ╚══════════════════════════════════════╝
```

---

## Features

- **Binary → IP** and **IP → Binary** conversion
- **Interactive menu** — run with no arguments for a guided experience
- **Verbose mode** — per-octet breakdown table
- **CIDR / network info** — class, type, default subnet mask, usable hosts
- **Quiet mode** — raw output only, perfect for piping
- **Pipe-friendly** — accepts input from stdin
- **Combined short flags** — e.g. `-ivc` or `-bq`
- **Zero dependencies** — pure Bash + `bc` (standard on every Linux distro)
- Coloured output that degrades gracefully when piped or in non-TTY contexts

---

## Installation

```bash
# Clone the repo
git clone https://github.com/YOUR_USERNAME/ip_converter.git
cd ip_converter

# Make executable
chmod +x ip_converter.sh

# (Optional) install system-wide
sudo cp ip_converter.sh /usr/local/bin/ip_converter
```

After the optional install step you can run it from anywhere as `ip_converter`.

---

## Usage

```
Usage:
  ip_converter [options] [value]

Modes:
  -b, --bin-to-ip   Convert binary → IP  (e.g. 11000000.10101000.00000001.00000001)
  -i, --ip-to-bin   Convert IP → binary  (e.g. 192.168.1.1)

Options:
  -c, --cidr        Show CIDR / subnet info alongside
  -v, --verbose     Show per-octet breakdown table
  -q, --quiet       Print result only (pipe-friendly)
  -h, --help        Show this help
  -V, --version     Show version

Interactive mode:
  Run ip_converter with no arguments to enter the interactive menu.
```

---

## Examples

### One-shot conversions

```bash
# Binary → IP
./ip_converter.sh -b 11000000.10101000.00000001.00000001
# → 192.168.1.1

# IP → Binary
./ip_converter.sh -i 192.168.1.1
# → 11000000.10101000.00000001.00000001
```

### Verbose octet table

```bash
./ip_converter.sh -iv 10.0.0.255
```

```
  IP addr   10.0.0.255
  ▶
  Binary    00001010.00000000.00000000.11111111

  Octet breakdown:
  #      Decimal      Binary
  ──────────────────────────────
  oct.1  10           00001010
  oct.2  0            00000000
  oct.3  0            00000000
  oct.4  255          11111111
```

### With subnet / network info

```bash
./ip_converter.sh -ic 192.168.1.1
```

```
  Network info:
  Class:             C
  Type:              Private (RFC 1918)
  Default mask:      255.255.255.0
  Usable hosts:      254
```

### Quiet mode (pipe-friendly)

```bash
# Pipe the result into another command
./ip_converter.sh -iq 192.168.1.1 | xargs echo "Binary:"

# Read from stdin
echo "192.168.1.1" | ./ip_converter.sh -iq
```

### Combined short flags

```bash
# IP → Binary, verbose + CIDR info
./ip_converter.sh -ivc 10.0.0.1

# Binary → IP, quiet output
./ip_converter.sh -bq 11000000.10101000.00000001.00000001
```

### Interactive mode

```bash
./ip_converter.sh
```

Launches a persistent menu — choose a direction, enter a value, and get a full breakdown including octet table and subnet info. `Ctrl-C` or `q` to exit.

---

## Requirements

| Dependency | Notes |
|------------|-------|
| `bash` ≥ 4 | Ships with all major Linux distros |
| `bc`       | Standard on Debian/Ubuntu/Fedora/Arch |

To install `bc` if missing:
```bash
sudo apt install bc    # Debian / Ubuntu
sudo dnf install bc    # Fedora / RHEL
sudo pacman -S bc      # Arch
```

---

## License

MIT — do whatever you like with it.
