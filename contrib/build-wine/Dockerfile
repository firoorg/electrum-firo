FROM ubuntu:18.04
LABEL description="Building Electrum Firo executables for Windows"

ENV LC_ALL=C.UTF-8 LANG=C.UTF-8

USER root
WORKDIR /root

ENV WKEY_SHA1 c51bcb8cc4a12abfbd7c7660eaf90f49674d15e222c262f27e6c96429111b822
ENV WKEY_SHA2 78b185fabdb323971d13bd329fefc8038e08559aa51c4996de18db0639a51df6

RUN dpkg --add-architecture i386 \
    && apt-get update \
    && apt-get install -y --no-install-recommends \
        wget git binutils-mingw-w64 gcc-mingw-w64-i686 gcc-mingw-w64-x86-64 \
        win-iconv-mingw-w64-dev \
        build-essential libtool autoconf automake \
        gnupg2 \
        dirmngr \
        gettext \
        locales \
        python3-software-properties \
        software-properties-common \
    && wget -qO - https://dl.winehq.org/wine-builds/winehq.key | apt-key add - \
    && apt-add-repository 'deb https://dl.winehq.org/wine-builds/ubuntu/ bionic main' \
    && apt-get update \
    && apt-get install -y \
        wine-stable=8.0.1~bionic-1 \
        wine-stable-i386=8.0.1~bionic-1 \
        wine-stable-amd64=8.0.1~bionic-1 \
        cabextract xauth xvfb ca-certificates zip unzip p7zip-full  \
    && wget https://raw.githubusercontent.com/Winetricks/winetricks/master/src/winetricks \
    && sed -i 's#https://aka.ms/vc14/vc_redist.x86.exe f0bab33a302b3cdb2e11113760d016f54fd3d2632c65ba7834fac4f0abd7f1a3#https://download.visualstudio.microsoft.com/download/pr/6f02464a-5e9b-486d-a506-c99a17db9a83/E7267C1BDF9237C0B4A28CF027C382B97AA909934F84F1C92D3FB9F04173B33E/VC_redist.x86.exe e7267c1bdf9237c0b4a28cf027c382b97aa909934f84f1c92d3fb9f04173b33e#' winetricks \
    && grep -q 'E7267C1BDF9237C0B4A28CF027C382B97AA909934F84F1C92D3FB9F04173B33E/VC_redist.x86.exe e7267c1bdf9237c0b4a28cf027c382b97aa909934f84f1c92d3fb9f04173b33e' winetricks \
    && chmod +x winetricks && mv winetricks /usr/local/bin \
    && rm -rf /var/lib/apt/lists/*

ENV WINEPATH c:/git/cmd;c:/Python310;c:/Python310/Scripts
ENV WINEDEBUG -all
ENV WINEPREFIX /root/.wine-32
ENV WINEARCH win32
ENV PYHOME $WINEPREFIX/drive_c/Python310

ENV PY_PATH https://python.org/ftp/python/3.10.11/
ENV PY32_FILE python-3.10.11.exe
ENV PY32_SHA bd115a575e86e61cea9136c5a2c47e090ba484dc2dee8b51a34111bb094266d5
ENV PY64_FILE python-3.10.11-amd64.exe
ENV PY64_SHA d8dede5005564b408ba50317108b765ed9c3c510342a598f9fd42681cbe0648b

ENV LIBUSB_PATH https://github.com/libusb/libusb/releases/download/v1.0.24/
ENV LIBUSB_FILE libusb-1.0.24.7z
ENV LIBUSB_SHA 620cec4dbe4868202949294157da5adb75c9fbb4f04266146fc833eef85f90fb

ENV NSIS_FILE nsis-3.05-setup.exe
ENV NSIS_PATH https://downloads.sourceforge.net/project/nsis/NSIS%203/3.05/
ENV NSIS_SHA 1a3cc9401667547b9b9327a177b13485f7c59c2303d4b6183e7bc9e6c8d6bfdb

ENV PATH=$PATH:/opt/wine-stable/bin

# Pin the VC++ redistributable because the aka.ms alias changes independently of Winetricks.
RUN echo 'download and install 32-bit Python/git/NSIS' \
    && wineboot -i \
    && xvfb-run -a winetricks win10 \
    && wget -nv https://download.visualstudio.microsoft.com/download/pr/6f02464a-5e9b-486d-a506-c99a17db9a83/E7267C1BDF9237C0B4A28CF027C382B97AA909934F84F1C92D3FB9F04173B33E/VC_redist.x86.exe \
    && echo "e7267c1bdf9237c0b4a28cf027c382b97aa909934f84f1c92d3fb9f04173b33e VC_redist.x86.exe" | sha256sum -c - \
    && xvfb-run -a wine VC_redist.x86.exe /install /quiet /norestart \
    && rm VC_redist.x86.exe \
    \
    && wget -nv ${PY_PATH}${PY32_FILE} \
    && echo "${PY32_SHA} ${PY32_FILE}" | sha256sum -c - \
    && xvfb-run -a wine $PY32_FILE /quiet InstallAllUsers=1 \
        TargetDir=$PYHOME && rm $PY32_FILE \
    && wine python -m pip install -U pip \
    \
    && wget -nv ${LIBUSB_PATH}${LIBUSB_FILE} \
    && echo "${LIBUSB_SHA} ${LIBUSB_FILE}" | sha256sum -c - \
    && 7z x -olibusb $LIBUSB_FILE -aos && rm $LIBUSB_FILE  \
    && cp libusb/VS2019/MS32/dll/libusb-1.0.dll $PYHOME/ \
    \
    && wget -nv ${NSIS_PATH}${NSIS_FILE} \
    && echo "${NSIS_SHA} ${NSIS_FILE}" | sha256sum -c - \
    && wine $NSIS_FILE /S \
    \
    && rm -rf /tmp/.wine-0


ENV WINEPREFIX /root/.wine-64
ENV WINEARCH win64
ENV PYHOME $WINEPREFIX/drive_c/Python310

RUN echo 'download and install 64-bit Python/git/NSIS' \
    && wineboot -i && xvfb-run -a winetricks win10 \
    \
    && wget -nv ${PY_PATH}${PY64_FILE} \
    && echo "${PY64_SHA} ${PY64_FILE}" | sha256sum -c - \
    && xvfb-run -a wine $PY64_FILE /quiet InstallAllUsers=1 \
        TargetDir=$PYHOME && rm $PY64_FILE \
    && wine python -m pip install -U pip \
    \
    && cp libusb/VS2019/MS64/dll/libusb-1.0.dll $PYHOME/ && rm -rf libusb \
    \
    && wine $NSIS_FILE /S  && rm $NSIS_FILE \
    \
    && rm -rf /tmp/.wine-0
