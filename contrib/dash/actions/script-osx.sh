#!/bin/bash
set -ev

export MACOSX_DEPLOYMENT_TARGET=11.0

export PYTHON_BINDIR=/Library/Frameworks/Python.framework/Versions/3.10/bin/
echo osx build version is $DASH_ELECTRUM_VERSION

export PATH="$PYTHON_BINDIR:$PATH"
if [[ -n $GITHUB_REF ]]; then
    PIP_CMD="sudo -H $PYTHON_BINDIR/python3 -m pip"
else
    "$PYTHON_BINDIR/python3" -m virtualenv env
    source env/bin/activate
    PIP_CMD="pip"
fi


$PIP_CMD install --no-warn-script-location -U pip==24.0

$PIP_CMD install --no-dependencies --no-warn-script-location -U \
    -r contrib/deterministic-build/requirements.txt
$PIP_CMD install --no-dependencies --no-warn-script-location -U \
    -r contrib/deterministic-build/requirements-binaries-mac.txt
$PIP_CMD install --no-dependencies --no-warn-script-location -U \
    -r contrib/deterministic-build/requirements-hw.txt
$PIP_CMD install --no-dependencies --no-warn-script-location -U x11_hash>=1.4

$PIP_CMD install --no-dependencies --no-warn-script-location -U \
    -r contrib/deterministic-build/requirements-build-mac.txt

if [[ -x /usr/local/bin/brew ]]; then
  export PATH="$(/usr/local/bin/brew --prefix gettext)/bin:$PATH"
elif command -v brew >/dev/null 2>&1; then
  export PATH="$(brew --prefix gettext)/bin:$PATH"
else
  export PATH="/usr/local/opt/gettext/bin:$PATH"
fi

./contrib/make_locale
find . -name '*.po' -delete
find . -name '*.pot' -delete

cp contrib/osx/osx_actions.spec osx.spec
cp contrib/dash/pyi_runtimehook.py .
cp contrib/dash/pyi_tctl_runtimehook.py .

pyinstaller --clean \
    -y \
    --name electrum-firo-$DASH_ELECTRUM_VERSION.bin \
    osx.spec

sudo hdiutil create -fs HFS+ -volname "Firo Electrum" \
    -srcfolder dist/Firo\ Electrum.app \
    dist/Firo-Electrum-$DASH_ELECTRUM_VERSION-macosx.dmg
