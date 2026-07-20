# syntax=docker/dockerfile:1.4
# Development container for building Windows installers with Inno Setup 7
# on Linux, using Wine. See:
#   https://jrsoftware.org/isinfo.php
#   https://www.winehq.org/
#   https://gist.github.com/amake/3e7194e5e61d0e1850bba144797fd797
FROM debian:trixie-slim

ARG INNOSETUP_VERSION=7.0.2
ARG INNOSETUP_TAG=is-7_0_2
ARG INNOSETUP_INSTALLER=innosetup-${INNOSETUP_VERSION}-x86.exe

# --- Base packages -----------------------------------------------------
# wine/wine32   : run the Windows Inno Setup compiler (ISCC.exe)
# xvfb/procps   : the Inno Setup installer needs a display even in silent
#                 mode; xvfb provides a virtual one, procps provides pgrep
# curl/ca-certs : download the Inno Setup installer and language files
# git           : version control inside the dev container
# Signing the generated installer is handled by a separate system, so no
# signing tools (e.g. osslsigncode) are installed here.
RUN dpkg --add-architecture i386 \
    && apt-get update \
    && apt-get install -y --no-install-recommends \
        wine \
        wine32 \
        xvfb \
        procps \
        curl \
        ca-certificates \
        git \
    && rm -rf /var/lib/apt/lists/*

# --- Non-root user -------------------------------------------------------
# Wine refuses to run as root, and this also matches the conventions
# expected by VS Code Dev Containers.
RUN groupadd --system xusers \
    && useradd --create-home --home-dir /home/xclient --shell /bin/bash \
        --gid xusers xclient \
    && mkdir /work \
    && chown xclient:xusers /work

# Bind-mounting the repo from the host can leave /work owned by a UID that
# doesn't match the container user, which git otherwise refuses to touch.
RUN git config --system --add safe.directory /work

# --- Helper scripts --------------------------------------------------------
# wine-x11-run : run a command against a throwaway virtual X display
# waitonprocess: block until a background wine process has exited
# iscc         : thin wrapper around `wine ISCC.exe` that translates Unix
#                paths on the command line to Windows paths
# Adapted from https://github.com/amake/innosetup-docker
COPY <<'EOF' /opt/bin/wine-x11-run
#!/bin/sh
set -eu
Xvfb "$DISPLAY" &
tokill=$!
wine wineboot --init
waitonprocess wineserver
"$@"
retval=$?
kill -15 "$tokill"
wine wineboot --shutdown
exit $retval
EOF

COPY <<'EOF' /opt/bin/waitonprocess
#!/bin/sh
COUNT=0
echo "Start waiting on $@"
while pgrep -u xclient "$@" > /dev/null; do
    echo "waiting ..."
    sleep 1
    COUNT=$((COUNT+1))
    if [ "$COUNT" -eq 60 ]; then
        exit 3
    fi
done
echo "$@ completed"
EOF

COPY <<'EOF' /opt/bin/iscc
#!/bin/sh
set -eu

escone() {
    printf %s\\n "$1" | sed "s/'/'\\\\''/g;1s/^/'/;\$s/\$/' \\\\/"
}

winpaths() {
    for arg; do
        if [ -e "$arg" ]; then
            escone "$(winepath -w "$arg")"
        else
            escone "$arg"
        fi
    done
    echo " "
}

winenv() {
    wine cmd /c "echo $1" | tr -d '\r'
}

PROGFILES_PATH="$(winepath -u "$(winenv %PROGRAMFILES%)")"

INNO_BIN="Inno Setup 7/ISCC.exe"
INNO_PATH="${PROGFILES_PATH}/${INNO_BIN}"

eval set -- "$(winpaths "$@")"

exec wine "$INNO_PATH" "$@"
EOF

RUN chmod +x /opt/bin/wine-x11-run /opt/bin/waitonprocess /opt/bin/iscc

ENV PATH=/opt/bin:$PATH

USER xclient
ENV HOME=/home/xclient
ENV WINEPREFIX=/home/xclient/.wine
ENV WINEARCH=win32
ENV WINEDEBUG=-all,err+all
ENV DISPLAY=:99

# --- Install Inno Setup 7 -------------------------------------------------
RUN curl -fsSL "https://github.com/jrsoftware/issrc/releases/download/${INNOSETUP_TAG}/${INNOSETUP_INSTALLER}" -o /tmp/innosetup.exe \
    && wine-x11-run wine /tmp/innosetup.exe /SP- /VERYSILENT /ALLUSERS /SUPPRESSMSGBOXES \
    && rm /tmp/innosetup.exe

WORKDIR /work
