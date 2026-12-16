# Source seed S0 — first restricted native Niron frontend

Experimental Linux x86-64 host, 797-byte ELF. Canonical HEX and NAS0
(75 symbolic relative fixups); independent .S audit. SHA-256
`7c75773f7007edc075fdf52e3d6d843bab4177c59e17e025ffbcbf1981135a4c`.
24 KiB fixed frame (4097 input bytes including one overflow probe;
remaining bytes staged output) plus at most 24 bytes nested return
addresses. No heap, recursion, libc, external compiler or dynamic runtime.
OS initial stack/loader memory excluded.

The accepted source is a deliberately small, closed, pure 1D subset
consistent with the existing proposed flow/yield syntax:

```niron
flow main() -> u64 pure {
    yield 19 + 23;
}
```

Grammar (all tokens case-sensitive, ASCII whitespace and // line comments
allowed between tokens; keywords have identifier boundaries):

```
program = "flow" "main" "(" ")" "->" "u64" "pure" "{"
          "yield" expression ";" "}" EOF
expression = decimal { ("+" | "-") decimal }
decimal = digit { digit }
```

Unsigned decimal literals must fit u64 (overflow rejected); the operators
are left-associative and wrap modulo 2^64. No variables, loops, arbitrary
memory, effects, raw machine instructions or other types accepted. Unknown
syntax fails closed. Source length <=4096 bytes; this is a seed resource
budget, not a future language limit. Output is D1's existing binary IR
with a zero explicit operand-spill budget: every evaluation uses at most
two live operand slots. No runtime type/proof metadata. Compiler-side
native registers/pointers are inside the trusted boundary, not safe
language values. This is not a full 4D ownership verifier, integrated
1D–8D compiler, or a proof of the complete application's memory budget.

Materialize S0 with existing G0:
```sh
./g0 < frontend/seed/x86_64-linux.hex > s0
chmod +x s0
./s0 x < examples/source42.nir > example.ir
sh frontend/seed/compile.sh x ./g0 examples/source42.nir app
./app
echo $?
```
The program exits 42. The Linux exit code observes only the low 8 bits of
the result; the D1 u64 result is not truncated during evaluation.
Target `a` cross-generates an AArch64 Linux executable; it is not an ARM
frontend host. S0 accepts exactly one target argument. Exit 0/1/2/3:
success/I/O/invalid/limit. Syntax/budget rejection publishes no IR, and
the shell driver preserves an existing executable on stage failure.
Default SIGPIPE may terminate instead of exit 1. Inputs must be immutable
during compilation. The driver requires POSIX shell and file utilities
plus the pinned native stages, not Python, GNU as, C, Rust, LLVM or a
system linker.

S0 → D1 → E0 → P2/P1/L1/L0 → B0 → streaming ELF.
Native images total 9550 B excluding G0, shell, OS and working memory.
S0 emits an exact source-derived D1 stream; D1 checks every operation again.
Native test: `python3 tests/test_source_seed.py --output /tmp/source-audit`.
1,000 deterministic source/IR oracle checks (both selectors), bounds,
overflow, invalid token cases, exact canonical bytes via G0/NAS0 and
GNU as, native x64 execution, repeatable compile, preservation on failure.
CI transfers the generated ARM64 program for native execution.

Next: define a versioned unified typed IR, symbol table and finite
local-variable domains, then bounded control flow and verified resource
joins. Extend the restricted parser until it can express a replacement
frontend/compiler in Niron itself. Do not equate this example with
self-hosting or claim that all compiler layers are written in Niron.
