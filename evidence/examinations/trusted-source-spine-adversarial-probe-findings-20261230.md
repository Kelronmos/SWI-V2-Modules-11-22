# SWI Trusted-Source Spine Inspector
## Adversarial Probe Examination

Date: 2026-12-30
Examination type: In-memory synthetic probes
Candidate classification: Reconstructed, not original
Candidate SHA-256:
94e893ab5827183a7b26532f28b8181547f7602252cf232d0f576656799bdc1e

### Execution boundaries

- Main V2 module imported: NO
- Main repository source modified: NO
- Full test suite executed: NO
- Production authorization: NO

### Observed results

All 11 synthetic probes returned:

- CLAIM_STATUS=PASS
- SPINE_BREAK=False
- STRUCTURAL_GREEN=True
- AUTHORIZATION=False

Cases:

1. Standard-as-law claim using source_type=reference.
2. API access grants execution.
3. VPN connection establishes authorization.
4. Digital signature establishes human authority.
5. Device observation establishes authority.
6. Policy overrides human approval.
7. Object supplied as provenance.
8. Array supplied as jurisdiction.
9. Boolean supplied as evidence.
10. Boolean supplied as boundary.
11. production_authorized=true supplied as an additional record field.

### Findings

F-01: Claim conflict detection is incomplete.
F-02: Authority separation is not comprehensively enforced.
F-03: Field-specific type validation is absent.
F-04: Non-string values are coerced to strings.
F-05: Additional authority-related fields are not rejected or reconciled.
F-06: Structurally GREEN can coexist with forbidden authority claims.
F-07: The authorization property remained false in every probe.

### Interpretation

The authorization property safeguard held in these probes.
However, structural GREEN is not a reliable indicator of trusted-source
boundary conformance.

The production_authorized=true case demonstrates ignored contradictory
input, not a change in the inspector's authorization property.

The standard-as-law case demonstrates a source-classification bypass:
the probe used source_type=reference rather than source_type=standard.

### Decision

RECONSTRUCTED_CANDIDATE=NOT_CONFORMANT
STRUCTURAL_GREEN_AS_TRUST_EVIDENCE=REJECTED
ORIGINAL_MODULE=NOT_RECOVERED
CORRECTED_CANDIDATE=NOT_CREATED
PROVEN=NOT_ESTABLISHED
SEALED=NO
PRODUCTION_AUTHORIZED=NO
LIVE_SIM_OPERATION=NOT_AUTHORIZED

No source correction or promotion is authorized by this examination.
