#!/bin/bash
set -ev

if [[ -n $GITHUB_ACTION ]]; then
    PYTHON_VERSION=3.8.10
    PYFTP=https://www.python.org/ftp/python/$PYTHON_VERSION
    PYPKG_NAME=python-$PYTHON_VERSION-macosx10.9.pkg
    PY_SHA256=4c65bc7534d5f07edacbe0fbd609b5734dbf3ac02f5444f9bd97963d589d8afd
    echo "$PY_SHA256  $PYPKG_NAME" > $PYPKG_NAME.sha256
    curl -O $PYFTP/$PYPKG_NAME
    shasum -a256 -s -c $PYPKG_NAME.sha256
    sudo installer -pkg $PYPKG_NAME -target /
    rm $PYPKG_NAME $PYPKG_NAME.sha256
fi

LIBUSB_VER=1.0.24
LIBUSB_URI=https://github.com/libusb/libusb/releases/download
LIBUSB_SHA=7efd2685f7b327326dcfb85cee426d9b871fd70e22caa15bb68d595ce2a2b12a
LIBUSB_FILE=libusb-${LIBUSB_VER}.tar.bz2
echo "${LIBUSB_SHA}  ${LIBUSB_FILE}" > ${LIBUSB_FILE}.sha256
curl -O -L ${LIBUSB_URI}/v${LIBUSB_VER}/${LIBUSB_FILE}
tar -xzvf ${LIBUSB_FILE}
shasum -a256 -s -c ${LIBUSB_FILE}.sha256
pushd libusb-${LIBUSB_VER}
LIBUSB_ARCH=$(uname -m)
LIBUSB_CONFIGURE_ARGS=()
if [[ "$LIBUSB_ARCH" == "arm64" ]]; then
    # The frozen macOS app uses an x86_64-only Python and python_bls wheel.
    LIBUSB_ARCH=x86_64
    LIBUSB_CONFIGURE_ARGS+=(--host=x86_64-apple-darwin)
fi
LIBUSB_CFLAGS="${CFLAGS:+$CFLAGS }-arch $LIBUSB_ARCH"
LIBUSB_LDFLAGS="${LDFLAGS:+$LDFLAGS }-arch $LIBUSB_ARCH"
CC=clang CFLAGS="$LIBUSB_CFLAGS" LDFLAGS="$LIBUSB_LDFLAGS" \
    ./configure --disable-dependency-tracking --prefix=/opt/libusb "${LIBUSB_CONFIGURE_ARGS[@]}"
sudo env MACOSX_DEPLOYMENT_TARGET=10.13 CC=clang \
    CFLAGS="$LIBUSB_CFLAGS" LDFLAGS="$LIBUSB_LDFLAGS" make install
popd
sudo rm -rf libusb-${LIBUSB_VER}*
cp /opt/libusb/lib/libusb-1.*.dylib .
if ! lipo -archs libusb-1.0.dylib | grep -qw "$LIBUSB_ARCH"; then
    echo "libusb-1.0.dylib does not contain the required $LIBUSB_ARCH architecture" >&2
    exit 1
fi

LSECP256K1_PATH=https://github.com/zebra-lucky/secp256k1/
LSECP256K1_PATH=${LSECP256K1_PATH}releases/download/210521
LSECP256K1_FILE=libsecp256k1-210521-osx.tgz
LIB_SHA256=51c861bfb894ec520cc1ee0225fae00447aa86096782a1acd1fc6e338a576ea7
echo "$LIB_SHA256  $LSECP256K1_FILE" > $LSECP256K1_FILE.sha256
curl -O -L ${LSECP256K1_PATH}/${LSECP256K1_FILE}
shasum -a256 -s -c ${LSECP256K1_FILE}.sha256
tar -xzf ${LSECP256K1_FILE}
rm -f libsecp256k1.0.dylib
cp libsecp256k1/libsecp256k1.0.dylib .
rm -rf libsecp256k1/ ${LSECP256K1_FILE} ${LSECP256K1_FILE}.sha256

if [[ "$(uname -m)" == "arm64" ]]; then
    softwareupdate --install-rosetta --agree-to-license || true
    if [[ ! -x /usr/local/bin/brew ]]; then
        sudo mkdir -p /usr/local/{bin,etc,include,lib,sbin,share,opt,var,Frameworks,Cellar,Caskroom,Homebrew}
        sudo chown -R "$(whoami)" /usr/local/{bin,etc,include,lib,sbin,share,opt,var,Frameworks,Cellar,Caskroom,Homebrew}
        git clone --depth 1 https://github.com/Homebrew/brew /usr/local/Homebrew
        sudo ln -sf /usr/local/Homebrew/bin/brew /usr/local/bin/brew
    fi
    arch -x86_64 /usr/local/bin/brew install gettext libtool automake pkg-config
else
    brew install gettext libtool automake pkg-config
fi

if [[ -n $GITHUB_REF ]]; then
    echo "Building ZBar dylib..."
    rm -f libzbar.0.dylib
    export MACOSX_DEPLOYMENT_TARGET=10.13
    ./contrib/make_zbar.sh
    rm -rf contrib/zbar/
fi

if [[ -n $GITHUB_REF ]]; then
    echo "Building libsparkmobile dylib..."
    rm -f electrum_dash/libelectrum_libsparkmobile.dylib
    export LIBSPARKMOBILE_CMAKE_EXTRA_ARGS="-DCMAKE_OSX_ARCHITECTURES=x86_64"
    ./contrib/make_libsparkmobile.sh
    rm -rf electrum_libsparkmobile/
fi
