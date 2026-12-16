# PURR v0.1 — offline reference data

Parser-guided Understanding, Repair & References. First step from the [development roadmap](../../docs/DEVELOPMENT_ROADMAP.md). Only the actual experimental fused-minimal and fused-keywords grammar is taught as accepted; future syntax in the full development baseline is design material, not compiler support.

- card.txt: compact grammar card for the two current profiles.
- anchors.json: 54 foreign-language suggestions copied from the supplied design; all automatic fixes disabled until actual parser context and semantic equivalence justify them.
- examples.json: 21 positive/negative versioned fixtures, verified by real assembled seeds with independent exact ELF oracle for x64 and ARM64 targets.
- purr.py: optional offline Python reference data interface; not a mandatory native toolchain dependency. No LLM, external service, inference, source editing or claim of check/fix support.

```sh
python3 tools/purr/purr.py card
python3 tools/purr/purr.py card --json
python3 tools/purr/purr.py anchors
python3 tools/purr/purr.py anchor fn
python3 tools/purr/purr.py examples hello_world
python3 tests/test_purr_data.py
```

Local test: 54 advisory anchors, 21 examples, 58 native compiler/output oracle checks. Future semantic check, structured diagnostics, safe fix and translate require the verified parser/typechecker; do not infer them from these data. Native port follows the self-hosted toolchain.

The separate [typed u64 frontend](../../frontend/typed/README.md) has its own grammar and is not yet a PURR profile. Do not mix syntax between profiles.

See [Language profile](../../docs/LANGUAGE_PROFILE.md) for semantic laws versus style and NIR2. This PURR checker still targets fused profiles; NIR2 grammar diagnostics are not implemented by PURR yet.
