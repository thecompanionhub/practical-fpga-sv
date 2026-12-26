#!/usr/bin/env bash
# check_versions.sh - compare the tools on this machine with versions.txt.
# Run from the repository's top level:  bash scripts/check_versions.sh
# A different version is not an error; it tells you where to look first.
cd "$(dirname "$0")/.."

found() {                       # print the installed version, or "missing"
  case $1 in
    verilator) verilator --version 2>/dev/null | awk '{print $2}' ;;
    iverilog)  iverilog -V 2>/dev/null | head -1 | awk '{print $4}' ;;
    yosys)     yosys -V 2>/dev/null | awk '{print $2}' ;;
    nextpnr)   command -v nextpnr-himbaechel >/dev/null &&
               nextpnr-himbaechel --version 2>&1 \
                 | grep -o 'nextpnr-[0-9][0-9.]*' | head -1 | cut -d- -f2 ;;
    apycula)   python3 -c 'import importlib.metadata as m;
print(m.version("apycula"))' 2>/dev/null ;;
    cocotb)    cocotb-config --version 2>/dev/null ;;
    riscv-gcc) riscv64-unknown-elf-gcc -dumpversion 2>/dev/null ;;
    vivado)    vivado -version 2>/dev/null | grep -o 'v20[0-9.]*' \
                 | head -1 | tr -d v ;;
  esac
}

grep -v '^#' versions.txt | while read -r tool want _; do
  [ -z "$tool" ] && continue
  have=$(found "$tool"); have=${have:-missing}
  if [ "$have" = "$want" ]; then s=ok
  elif [ "$have" = missing ]; then s=MISSING
  else s=DIFFERENT; fi
  printf "%-10s expected %-9s found %-9s %s\n" "$tool" "$want" "$have" "$s"
done
