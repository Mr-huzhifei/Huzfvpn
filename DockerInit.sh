#!/bin/sh
set -e
# $1 is Docker's TARGETARCH and $2 its TARGETVARIANT (v6/v7 on arm). The
# platform names match the release archives and the mtg-multi packages.
case $1 in
    amd64 | "")
        PLATFORM="amd64"
        ;;
    arm64 | armv8 | aarch64)
        PLATFORM="arm64"
        ;;
    arm | arm32 | armv7)
        PLATFORM="armv7"
        if [ "$2" = "v6" ]; then
            PLATFORM="armv6"
        fi
        ;;
    armv6)
        PLATFORM="armv6"
        ;;
    386 | i386)
        PLATFORM="386"
        ;;
    *)
        echo "DockerInit: unsupported architecture '$1'" >&2
        exit 1
        ;;
esac
case $PLATFORM in
    amd64) XRAY_ZIP="64" ;;
    arm64) XRAY_ZIP="arm64-v8a" ;;
    armv7) XRAY_ZIP="arm32-v7a" ;;
    armv6) XRAY_ZIP="arm32-v6" ;;
    386) XRAY_ZIP="32" ;;
esac
# The panel looks binaries up by GOARCH; on arm Xray's is "arm32"
# (internal/xray/process.go) and mtg's plain "arm", as install.sh renames them.
case $PLATFORM in
    armv7 | armv6)
        XRAY_BIN="xray-linux-arm32"
        MTG_BIN="mtg-linux-arm"
        ;;
    *)
        XRAY_BIN="xray-linux-${PLATFORM}"
        MTG_BIN="mtg-linux-${PLATFORM}"
        ;;
esac
MTG_MULTI_VER=$(curl -sfL "https://api.github.com/repos/mhsanaei/mtg-multi/releases/latest" | jq -r '.tag_name // empty')
if [ -z "$MTG_MULTI_VER" ]; then
    echo "DockerInit: could not resolve the latest mtg-multi release tag" >&2
    exit 1
fi
mkdir -p build/bin
cd build/bin
verify_github_asset() {
    repo=$1
    tag=$2
    asset=$3
    output=$4
    api="https://api.github.com/repos/${repo}/releases/tags/${tag}"
    release_json=$(curl -sfL "$api")
    digest=$(printf '%s' "$release_json" | jq -r --arg name "$asset" '.assets[] | select(.name == $name) | .digest // empty' | head -n1)
    case "$digest" in
        sha256:????????????????????????????????????????????????????????????????) expected=${digest#sha256:} ;;
        *)
            checksum_asset=$(printf '%s' "$release_json" | jq -r --arg asset "$asset" '[.assets[] | select(.name == ($asset + ".sha256") or .name == ($asset + ".sha256sum") or .name == ($asset + ".dgst") or .name == "SHA256SUMS" or .name == "checksums.txt")][0].name // empty')
            if [ -z "$checksum_asset" ]; then
                echo "DockerInit: no SHA-256 digest or checksum asset published for ${repo}/${tag}/${asset}" >&2
                exit 1
            fi
            checksum_file=$(mktemp)
            curl -sfL -o "$checksum_file" "https://github.com/${repo}/releases/download/${tag}/${checksum_asset}"
            expected=$(awk -v wanted="$asset" '$1 == "SHA2-256=" { print $2; exit } {name=$2; sub(/^\*/, "", name); sub(/^.*\//, "", name); if (name == wanted) { print $1; exit }}' "$checksum_file")
            rm -f "$checksum_file"
            if ! printf '%s\n' "$expected" | grep -Eq '^[0-9a-fA-F]{64}$'; then
                echo "DockerInit: malformed checksum for ${repo}/${tag}/${asset}" >&2
                exit 1
            fi
            expected=$(printf '%s' "$expected" | tr 'A-F' 'a-f')
            ;;
    esac
    curl -sfL -o "$output" "https://github.com/${repo}/releases/download/${tag}/${asset}"
    actual=$(sha256sum "$output" | awk '{print $1}' | tr 'A-F' 'a-f')
    [ "$expected" = "$actual" ] || { echo "DockerInit: checksum mismatch for ${asset}" >&2; exit 1; }
}
XRAY_ASSET="Xray-linux-${XRAY_ZIP}.zip"
if curl -sfL "https://api.github.com/repos/Mr-huzhifei/HuzfXray/releases/tags/v26.11.9" | jq -e --arg name "$XRAY_ASSET" '.assets[] | select(.name == $name)' >/dev/null 2>&1; then
    verify_github_asset "Mr-huzhifei/HuzfXray" "v26.11.9" "$XRAY_ASSET" "$XRAY_ASSET"
else
    verify_github_asset "XTLS/Xray-core" "v26.11.9" "$XRAY_ASSET" "$XRAY_ASSET"
fi
unzip "$XRAY_ASSET"
rm -f "$XRAY_ASSET" geoip.dat geosite.dat
mv xray "${XRAY_BIN}"
# HuzfXray's Linux assets are packaged on Windows, so the ZIP carries no
# exec bit — chmod before the image ships, or the panel cannot launch Xray.
chmod +x "${XRAY_BIN}"
# mtg-multi (MTProto sidecar) ships prebuilt release binaries for every target
# we package, so download and unpack the matching one instead of compiling.
MTG_PKG="mtg-multi-${MTG_MULTI_VER#v}-linux-${PLATFORM}"
verify_github_asset "mhsanaei/mtg-multi" "$MTG_MULTI_VER" "${MTG_PKG}.tar.gz" "${MTG_PKG}.tar.gz"
tar -xzf "${MTG_PKG}.tar.gz"
mv "${MTG_PKG}/mtg-multi" "${MTG_BIN}"
rm -rf "${MTG_PKG}" "${MTG_PKG}.tar.gz"
chmod +x "${MTG_BIN}"
for asset in geoip.dat geosite.dat geoip_IR.dat geosite_IR.dat geoip_RU.dat geosite_RU.dat; do
    verify_github_asset "Mr-huzhifei/Huzfvpn" "geodata-latest" "$asset" "$asset"
done
cd ../../
