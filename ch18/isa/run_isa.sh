#!/usr/bin/env bash
# run_isa.sh - Project 18: run the official RV32I tests from riscv-tests
# on the simulated system. Fetches riscv-tests on first use, builds each
# test with our riscv_test.h, runs it and prints one line per test.
# Needs the simulator built by "make sim" (build/vsoc/Vtb_soc).
set -u
cd "$(dirname "$0")/.."
RT=${RISCV_TESTS:-isa/riscv-tests}
COMMIT=d11abcf43810c3f3abcb3e033d4b7de165cd07e7    # the version tested
if [ ! -d "$RT" ]; then
  git clone -q https://github.com/riscv-software-src/riscv-tests.git "$RT"
  git -C "$RT" checkout -q "$COMMIT"
fi
CROSS=${CROSS:-riscv64-unknown-elf-}
# ma_data needs misaligned accesses, which this core does not support
TESTS="simple add addi and andi auipc beq bge bgeu blt bltu bne fence_i
       jal jalr lb lbu lh lhu lw ld_st lui or ori sb sh sw st_ld sll slli
       slt slti sltiu sltu sra srai srl srli sub xor xori"
mkdir -p build/isa
pass=0; fail=0
for t in $TESTS; do
  o=build/isa/$t
  if ! ${CROSS}gcc -march=rv32i_zifencei -mabi=ilp32 \
       -nostdlib -nostartfiles \
       -Iisa/env -I"$RT/isa/macros/scalar" -T fw/link.ld \
       -Wl,--no-warn-rwx-segments -o $o.elf "$RT/isa/rv32ui/$t.S"; then
    echo "FAIL $t (does not build)"; fail=$((fail + 1)); continue
  fi
  ${CROSS}objcopy -O binary $o.elf $o.bin
  python3 fw/bin2hex.py $o.bin $o.hex > /dev/null
  r=$(./build/vsoc/Vtb_soc +hex=$o.hex +max_cycles=200000 | grep -E \
      "^(EXIT|TRAP|TIMEOUT)")
  if [ "${r%% *}" = "EXIT" ] && [ "$(echo $r | cut -d' ' -f2)" = 0 ]; then
    pass=$((pass + 1)); printf "pass %-7s %s\n" $t "${r#EXIT 0 }"
  else
    fail=$((fail + 1)); echo "FAIL $t: $r"
  fi
done
echo "$pass passed, $fail failed"
[ $fail = 0 ]
