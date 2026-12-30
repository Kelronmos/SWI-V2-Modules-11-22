#!/data/data/com.termux/files/usr/bin/bash
set -eu

BASE="/storage/1291-1611/TERMUX/WORKSPACE"
PKG="$BASE/SWI-BUILD-5.1-FULL-PACKAGE"
REPOS="$HOME/swi-repos"

STAMP="$(date -u +%Y%m%dT%H%M%SZ)"
OUT="$PKG/RUN-$STAMP"

mkdir -p "$OUT"

REPORT="$OUT/MASTER-REPORT.txt"
exec > >(tee "$REPORT") 2>&1

TARGET="swi_v2/trusted_source/spine_inspector.py"
TARGET_SIZE=20747
IDENTIFIER="7b8d4f"

REPOSITORIES=(
    "SWI-V1-Module-1-10"
    "SWI-V2-Modules-11-22"
    "SWI-Node-Access-Boundary"
    "swi-firefly-memory"
    "structured-workflow-intelligence-rust"
    "SWI_V103_API_Foundation"
)

echo "=================================================="
echo "SWI BUILD 5.1 — FULL AUTONOMOUS EXAMINATION"
echo "=================================================="
echo "UTC=$STAMP"
echo "OUTPUT=$OUT"
echo "IDENTIFIER=$IDENTIFIER"
echo "TARGET_SOURCE=$TARGET"
echo "TARGET_ORIGINAL_SIZE=$TARGET_SIZE"
echo "MODE=READ_ONLY_EXAMINATION_AND_CANDIDATE_INVENTORY"
echo

echo "=================================================="
echo "PHASE 0 — SAFETY AND ENVIRONMENT BASELINE"
echo "=================================================="

python --version 2>&1 || true
git --version
df -h "$BASE" "$HOME"

echo "DEPENDENCY_INSTALLATION=PROHIBITED"
echo "ORIGINAL_REPOSITORY_MODIFICATION=PROHIBITED"
echo "AUTOMATIC_SEALING=PROHIBITED"
echo "PRODUCTION_AUTHORIZATION=NO"

echo
echo "=================================================="
echo "PHASE 1 — REPOSITORY BASELINES"
echo "=================================================="

: > "$OUT/repository-baselines.txt"

for NAME in "${REPOSITORIES[@]}"; do
    REPO="$REPOS/$NAME"

    {
        echo
        echo "REPOSITORY=$NAME"

        if [ ! -d "$REPO/.git" ]; then
            echo "STATUS=NOT_AVAILABLE_LOCALLY"
            continue
        fi

        echo "PATH=$REPO"
        echo "BRANCH=$(git -C "$REPO" branch --show-current)"
        echo "HEAD=$(git -C "$REPO" rev-parse HEAD)"
        echo "WORKTREE_STATUS:"
        git -C "$REPO" status --short

        if [ -z "$(git -C "$REPO" status --porcelain)" ]; then
            echo "WORKTREE_CLEAN=YES"
        else
            echo "WORKTREE_CLEAN=NO"
        fi

        echo "REMOTE_CONFIGURATION:"
        git -C "$REPO" remote -v
    } >> "$OUT/repository-baselines.txt" 2>&1
done

cat "$OUT/repository-baselines.txt"

echo
echo "=================================================="
echo "PHASE 2 — IDENTIFIER 7b8d4f RESOLUTION"
echo "=================================================="

: > "$OUT/identifier-resolution.txt"

for NAME in "${REPOSITORIES[@]}"; do
    REPO="$REPOS/$NAME"
    [ -d "$REPO/.git" ] || continue

    {
        echo
        echo "REPOSITORY=$NAME"

        if git -C "$REPO" rev-parse --verify \
            "$IDENTIFIER^{commit}" >/dev/null 2>&1; then
            echo "COMMIT=$(git -C "$REPO" rev-parse "$IDENTIFIER^{commit}")"
            git -C "$REPO" show -s \
                --format='DATE=%cI%nSUBJECT=%s%nAUTHOR=%an' \
                "$IDENTIFIER^{commit}"
        elif git -C "$REPO" rev-parse --verify \
            "$IDENTIFIER^{object}" >/dev/null 2>&1; then
            OBJECT="$(git -C "$REPO" rev-parse "$IDENTIFIER^{object}")"
            echo "OBJECT=$OBJECT"
            git -C "$REPO" cat-file -t "$OBJECT"
        else
            echo "IDENTIFIER_NOT_RESOLVED_LOCALLY=YES"
        fi
    } >> "$OUT/identifier-resolution.txt" 2>&1
done

cat "$OUT/identifier-resolution.txt"

echo
echo "=================================================="
echo "PHASE 3 — UNREACHABLE OBJECT EXAMINATION"
echo "=================================================="

for NAME in "${REPOSITORIES[@]}"; do
    REPO="$REPOS/$NAME"
    [ -d "$REPO/.git" ] || continue

    DEST="$OUT/objects-$NAME"
    mkdir -p "$DEST"

    echo
    echo "REPOSITORY=$NAME"

    git -C "$REPO" fsck --full --no-reflogs --unreachable \
        > "$DEST/fsck-unreachable.txt" 2>&1 || true

    grep -E '^unreachable (commit|blob|tree|tag) ' \
        "$DEST/fsck-unreachable.txt" \
        > "$DEST/unreachable-index.txt" || true

    awk '$2=="commit" {print $3}' \
        "$DEST/unreachable-index.txt" \
        > "$DEST/unreachable-commits.txt"

    awk '$2=="blob" {print $3}' \
        "$DEST/unreachable-index.txt" \
        > "$DEST/unreachable-blobs.txt"

    echo "UNREACHABLE_COMMITS=$(wc -l < "$DEST/unreachable-commits.txt")"
    echo "UNREACHABLE_BLOBS=$(wc -l < "$DEST/unreachable-blobs.txt")"

    : > "$DEST/unreachable-target-paths.txt"

    while IFS= read -r COMMIT; do
        [ -n "$COMMIT" ] || continue

        git -C "$REPO" ls-tree -r --full-tree "$COMMIT" \
            2>/dev/null |
            grep -E 'spine_inspector\.py|trusted.source|trusted_source' |
            sed "s#^#$COMMIT #g" \
            >> "$DEST/unreachable-target-paths.txt" || true
    done < "$DEST/unreachable-commits.txt"

    echo "UNREACHABLE_TARGET_PATH_MATCHES=$(wc -l < "$DEST/unreachable-target-paths.txt")"
    cat "$DEST/unreachable-target-paths.txt"

    echo "PROMISOR_CONFIGURATION:"
    git -C "$REPO" config --get-regexp \
        '^(remote\..*\.promisor|extensions\.partialclone)' \
        2>/dev/null || echo "NO_PROMISOR_CONFIGURATION_REPORTED"
done

echo
echo "=================================================="
echo "PHASE 4 — ORIGINAL SOURCE BLOB SEARCH"
echo "=================================================="

for NAME in "${REPOSITORIES[@]}"; do
    REPO="$REPOS/$NAME"
    [ -d "$REPO/.git" ] || continue

    DEST="$OUT/objects-$NAME"
    mkdir -p "$DEST"

    echo
    echo "REPOSITORY=$NAME"

    git -C "$REPO" cat-file --batch-all-objects \
        --batch-check='%(objectname) %(objecttype) %(objectsize)' \
        2>"$DEST/object-scan-errors.txt" |
        awk -v size="$TARGET_SIZE" \
        '$2=="blob" && $3==size {print $1}' \
        > "$DEST/exact-size-blobs.txt" || true

    echo "EXACT_SIZE_BLOB_COUNT=$(wc -l < "$DEST/exact-size-blobs.txt")"

    while IFS= read -r OID; do
        [ -n "$OID" ] || continue

        DESTFILE="$DEST/candidate-$OID.bin"

        if git -C "$REPO" cat-file blob "$OID" > "$DESTFILE"; then
            echo "CANDIDATE=$DESTFILE"
            echo "OBJECT=$OID"
            wc -c "$DESTFILE"
            sha256sum "$DESTFILE"
        else
            rm -f "$DESTFILE"
            echo "OBJECT_READ_FAILED=$OID"
        fi
    done < "$DEST/exact-size-blobs.txt"

    if [ -s "$DEST/object-scan-errors.txt" ]; then
        echo "OBJECT_SCAN_WARNINGS=PRESENT"
        head -20 "$DEST/object-scan-errors.txt"
    fi
done

echo
echo "=================================================="
echo "PHASE 5 — CROSS-REPOSITORY COMPONENT INVENTORY"
echo "=================================================="

for NAME in "${REPOSITORIES[@]}"; do
    REPO="$REPOS/$NAME"
    [ -d "$REPO/.git" ] || continue

    echo
    echo "REPOSITORY=$NAME"

    git -C "$REPO" ls-tree -r --name-only HEAD \
        > "$OUT/$NAME-file-index.txt" || true

    grep -Ei \
        'governance|authority|approval|admission|evidence|integrity|recovery|provenance|trusted|policy|audit|ledger|workflow|security|signature|nonce|validation|test' \
        "$OUT/$NAME-file-index.txt" \
        > "$OUT/$NAME-relevant-components.txt" || true

    echo "RELEVANT_COMPONENT_COUNT=$(wc -l < "$OUT/$NAME-relevant-components.txt")"
    cat "$OUT/$NAME-relevant-components.txt"
done

echo
echo "=================================================="
echo "PHASE 6 — HISTORY AND PROVENANCE INVENTORY"
echo "=================================================="

for NAME in "${REPOSITORIES[@]}"; do
    REPO="$REPOS/$NAME"
    [ -d "$REPO/.git" ] || continue

    git -C "$REPO" log --all --reflog \
        --date=iso-strict \
        --format='%H | %cI | %an | %s' \
        > "$OUT/$NAME-history.txt" 2>&1 || true

    echo "$NAME HISTORY_ENTRIES=$(wc -l < "$OUT/$NAME-history.txt")"
done

echo
echo "=================================================="
echo "PHASE 7 — TEST AND VALIDATION DISCOVERY"
echo "=================================================="

for NAME in "${REPOSITORIES[@]}"; do
    REPO="$REPOS/$NAME"
    [ -d "$REPO/.git" ] || continue

    echo
    echo "REPOSITORY=$NAME"

    git -C "$REPO" ls-tree -r --name-only HEAD |
        grep -Ei '(^|/)(tests?|specs?)(/|$)|test_.*\.py$|.*_test\.py$|\.github/workflows/' \
        > "$OUT/$NAME-validation-index.txt" || true

    echo "VALIDATION_FILES=$(wc -l < "$OUT/$NAME-validation-index.txt")"
    cat "$OUT/$NAME-validation-index.txt"
done

echo
echo "=================================================="
echo "PHASE 8 — UPGRADE CANDIDATE REQUIREMENTS"
echo "=================================================="

cat > "$OUT/UPGRADE-REQUIREMENTS.txt" <<'SWI_REQ'
SWI BUILD 5.1 UPGRADE REQUIREMENTS

A. SOURCE IDENTITY
- Original source recovery must be established by provenance.
- Reconstructed source must remain separately identified.
- No silent substitution.

B. TRUSTED SOURCE
- HEADER -> SOURCE -> PROVENANCE -> VERSION -> STATUS -> SCOPE
  -> JURISDICTION -> EVIDENCE -> BOUNDARY -> CLAIM -> DECISION.
- Missing, unknown, contradictory or unverifiable mandatory data halts.
- Structural GREEN is not trust, admission or authorization.

C. AUTHORITY
- DATA != EVIDENCE != ADMISSION != AUTHORIZATION != ACTION.
- MATCH != PERMIT != EXECUTE.
- STANDARD != LAW.
- LAW != POLICY.
- POLICY != HUMAN_AUTHORITY.
- SOURCE != AUTHORIZATION.
- OBSERVATION != AUTHORITY.
- SIGNATURE != AUTHORITY.
- API != AUTHORIZATION.
- VPN != AUTHORIZATION.

D. RECOVERY
- Preserve original and failed evidence.
- Recovery produces a separate candidate.
- Recovery never silently restores authorization.

E. VALIDATION
- Reproducible dependencies and test environments.
- V1 and V2 validation.
- Cross-version evidence transfer.
- Adversarial tests.
- CI evidence.
- Independent review.

F. RELEASE
- Exact release identity and hashes.
- All mandatory gates pass.
- Human sealing decision separately recorded.
- Production authorization remains a separate decision.
SWI_REQ

cat "$OUT/UPGRADE-REQUIREMENTS.txt"

echo
echo "=================================================="
echo "PHASE 9 — REVIEW GATE"
echo "=================================================="

cat > "$OUT/GATE-STATUS.txt" <<'SWI_GATES'
GATE_01_SOURCE_IDENTITY=NOT_ESTABLISHED
GATE_02_REQUIREMENTS_TRACEABILITY=REVIEW_REQUIRED
GATE_03_SOURCE_INTEGRITY=PARTIALLY_EXAMINED
GATE_04_DEPENDENCY_REPRODUCIBILITY=NOT_ESTABLISHED
GATE_05_V1_VALIDATION=NOT_ESTABLISHED
GATE_06_V2_VALIDATION=NOT_ESTABLISHED
GATE_07_CROSS_VERSION=NOT_ESTABLISHED
GATE_08_AUTHORITY_BOUNDARIES=NOT_ESTABLISHED
GATE_09_RECOVERY=IN_PROGRESS
GATE_10_ADVERSARIAL_VALIDATION=INCOMPLETE
GATE_11_CI=NOT_ESTABLISHED
GATE_12_INDEPENDENT_REVIEW=PENDING
GATE_13_HUMAN_SEALING_DECISION=PENDING
GATE_14_PRODUCTION_AUTHORIZATION=NO
SWI_GATES

cat "$OUT/GATE-STATUS.txt"

echo
echo "=================================================="
echo "PHASE 10 — FINAL INTEGRITY CHECK"
echo "=================================================="

for NAME in "${REPOSITORIES[@]}"; do
    REPO="$REPOS/$NAME"
    [ -d "$REPO/.git" ] || continue

    echo
    echo "REPOSITORY=$NAME"
    echo "HEAD=$(git -C "$REPO" rev-parse HEAD)"
    if [ -z "$(git -C "$REPO" status --porcelain)" ]; then
        echo "WORKTREE_CLEAN=YES"
    else
        echo "WORKTREE_CLEAN=NO"
        git -C "$REPO" status --short
    fi
done

echo
echo "=================================================="
echo "FINAL STATUS"
echo "=================================================="

echo "EXAMINATION=COMPLETED"
echo "ORIGINAL_SOURCE_RECOVERY=NOT_ESTABLISHED"
echo "CROSS_REPOSITORY_INVENTORY=GENERATED"
echo "UPGRADE_IMPLEMENTATION=NOT_PERFORMED"
echo "FULL_TEST_EXECUTION=NOT_PERFORMED"
echo "DEPENDENCIES_INSTALLED=NO"
echo "REMOTE_FETCH=NO"
echo "MERGE=NO"
echo "DEPLOYMENT=NOT_PERFORMED"
echo "PROVEN=NOT_ESTABLISHED"
echo "SEALED=NO"
echo "PRODUCTION_AUTHORIZED=NO"
echo "LIVE_SIM_OPERATION=NOT_AUTHORIZED"

echo
echo "REPORT=$REPORT"
echo "OUTPUT=$OUT"

find "$OUT" -type f -print0 |
    sort -z |
    xargs -0 sha256sum \
    > "$OUT/SHA256SUMS.txt"

echo
echo "PACKAGE_EVIDENCE_HASHES:"
cat "$OUT/SHA256SUMS.txt"

echo
echo "SWI_BUILD_5_1_EXAMINATION_FINISHED"
