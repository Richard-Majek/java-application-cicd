#!/usr/bin/env bash
# Sanitized teaching reference. Requires an authorized, separately prepared demo host.
# Does not contain or discover live endpoints, keys or credential IDs.
set -euo pipefail
umask 077

: "${STAGING_HOST:?Set approved user@host for the isolated demo}"
: "${STAGING_KNOWN_HOSTS:?Provide a locally stored, independently verified host-key file}"
: "${BUILD_NUMBER:?Missing build number}"
[[ "$STAGING_HOST" =~ ^[a-zA-Z0-9_][a-zA-Z0-9_.-]*@[a-zA-Z0-9][a-zA-Z0-9.-]*$ ]]
[[ "$BUILD_NUMBER" =~ ^[0-9]+$ ]]
[[ -f "$STAGING_KNOWN_HOSTS" && -r "$STAGING_KNOWN_HOSTS" ]] 

BASE=/opt/java-ci-cd-demo
ARTIFACT=build/hello.jar
RELEASE="build-${BUILD_NUMBER}"
CHECKSUM=$(sha256sum "$ARTIFACT" | awk '{print $1}')
[[ "$CHECKSUM" =~ ^[a-f0-9]{64}$ ]]

SSH_OPTIONS=(
    -o BatchMode=yes
    -o ConnectTimeout=10
    -o StrictHostKeyChecking=yes
    -o GlobalKnownHostsFile=/dev/null
    -o UserKnownHostsFile="$STAGING_KNOWN_HOSTS"
    -o PreferredAuthentications=publickey
)

ssh -T "${SSH_OPTIONS[@]}" "$STAGING_HOST" "mkdir -m 0750 '$BASE/releases/$RELEASE'"
scp "${SSH_OPTIONS[@]}" "$ARTIFACT" "$STAGING_HOST:$BASE/releases/$RELEASE/hello.jar"

ssh -T "${SSH_OPTIONS[@]}" "$STAGING_HOST" bash -s -- "$RELEASE" "$CHECKSUM" <<'REMOTE'
set -euo pipefail
RELEASE="$1"
CHECKSUM="$2"
[[ "$RELEASE" =~ ^build-[0-9]+$ && "$CHECKSUM" =~ ^[a-f0-9]{64}$ ]]
cd /opt/java-ci-cd-demo
CANDIDATE="releases/$RELEASE"
PREVIOUS=""
printf '%s %s\n' "$CHECKSUM" "$CANDIDATE/hello.jar" | sha256sum -c -
chmod 640 "$CANDIDATE/hello.jar"

if [[ -L current ]]; then
    PREVIOUS=$(readlink current)
    [[ "$PREVIOUS" =~ ^releases/build-[0-9]+$ ]]
    test -f "$PREVIOUS/hello.jar"
elif [[ -e current ]]; then
    echo "ERROR: current is not a symbolic link" >&2
    exit 1
fi

switch_release() {
    ln -s "$1" ".current-$RELEASE" &&
        mv -Tf ".current-$RELEASE" current
}

health_check() {
    for attempt in {1..20}; do
        if systemctl is-active --quiet java-ci-cd-demo.service &&
           HEALTH=$(curl --noproxy '*' -fsS --max-time 2 http://127.0.0.1:8081/health 2>/dev/null) &&
           [[ "$HEALTH" == "OK" ]] &&
           OUTPUT=$(curl --noproxy '*' -fsS --max-time 2 http://127.0.0.1:8081/ 2>/dev/null) &&
           [[ "$OUTPUT" == "GitLab Jenkins CI/CD successful!" ]]; then
            echo "Application health check passed"
            return 0
        fi
        sleep 2
    done
    return 1
}

switch_release "$CANDIDATE"
if sudo -n /usr/bin/systemctl restart java-ci-cd-demo.service && health_check; then
    echo "Deployment successful: $RELEASE"
    exit 0
fi

echo "Deployment failed" >&2
if [[ -n "$PREVIOUS" ]]; then
    if switch_release "$PREVIOUS" &&
       sudo -n /usr/bin/systemctl restart java-ci-cd-demo.service &&
       health_check; then
        echo "Rollback successful; attempted deployment remains failed"
    else
        echo "ERROR: recovery requires administrator review" >&2
    fi
else
    echo "No previous release available" >&2
    if sudo -n /usr/bin/systemctl stop java-ci-cd-demo.service; then
        rm -f current
    else
        echo "ERROR: unable to stop candidate; administrator review required" >&2
    fi
fi
exit 1
REMOTE
