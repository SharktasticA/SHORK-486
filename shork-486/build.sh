#!/bin/bash

######################################################
## SHORK 486 Builder                                ##
######################################################
## Kali (links.sharktastica.co.uk)                  ##
######################################################



START_TIME=$(date +%s)



set -e



# The highest working directory
CURR_DIR=$(pwd)

# If CURR_DIR contains any spaces, some Makefiles/GNU Make will not like it.
# Thus, we create a temporary, working directory guaranteed to NOT have
# spaces in its path, that we bind CURR_DIR to.
if [[ "$CURR_DIR" == *" "* ]]; then
    WORK_DIR="$(mktemp -d /tmp/shork-486-build.XXXXXX)"
    sudo mount --bind "$CURR_DIR" "$WORK_DIR"
    trap 'sudo umount "$WORK_DIR" 2>/dev/null; rmdir "$WORK_DIR" 2>/dev/null' EXIT
    cd "$WORK_DIR"
    CURR_DIR="$WORK_DIR"
fi



# TUI colour palette
RED='\033[0;31m'
LIGHT_RED='\033[0;91m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
RESET='\033[0m'



# A general confirmation prompt
confirm()
{
    while true; do
        read -p "$(echo -e "${YELLOW}"Do you want to "$1"? [Yy/Nn]: "${RESET}")" yn
        case $yn in
            [Yy]*) return 0 ;;
            [Nn]*) return 1 ;;
            *) echo -e "${RED}Please answer [Y/y] or [N/n]. Try again.${RESET}" ;;
        esac
    done
}



echo -e "${BLUE}========================"
echo -e "${BLUE}== SHORK build script =="
echo -e "${BLUE}========================${RESET}"



######################################################
## Global variables                                 ##
######################################################

# General global vars
ARCH="i486"
BOOT_PART_SIZE=6
BOOT_PART_GRUB_MULTI=3
BOOTLDR_USED=""
BOUNDARY_ALIGN=2
BUILD_PKGS=false
BUILD_TYPE="mini"
DEFAULT_TARGET_DISK=8
DEFAULT_TARGET_SWAP=0
DISK_CYLINDERS=0
DISK_HEADS=16
DISK_SECTORS_TRACK=63
DONT_DEL_ROOT=false
DOTENV_USED=false
EST_MIN_RAM="8MiB"
EXCLUDED_BB_CMDS=()
EXCLUDED_FEATURES=()
INCLUDED_BB_CMDS=()
INCLUDED_FEATURES=()
JOBS=$(nproc)
MICRO_TARGET_DISK=4
MINI_TARGET_DISK=8
ROOT_PART_SIZE=0
TARGET_ARCH="486SX"
TOTAL_DISK_SIZE=0
TRIM_FAT=true
USED_PARAMS=""
USED_WM="TWM"

# Branding
BUG_REPORT_URL="$(cat "${CURR_DIR}"/branding/BUG_REPORT_URL | tr -d '\n')"
DIST="SHORK 486 Mini"
ID="shork-486"
HOME_URL="$(cat "${CURR_DIR}"/branding/HOME_URL | tr -d '\n')"
HOSTNAME="shork-486"
NAME="$(cat "${CURR_DIR}"/branding/NAME | tr -d '\n')"
SUPPORT_URL="$(cat "${CURR_DIR}"/branding/SUPPORT_URL | tr -d '\n')"
VERSION="$(cat "${CURR_DIR}"/branding/VERSION | tr -d '\n')"
VERSION_CODENAME="$(cat "${CURR_DIR}"/branding/VERSION_CODENAME | tr -d '\n')"
VERSION_ID="$(cat "${CURR_DIR}"/branding/VERSION_ID | tr -d '\n')"

# Common compiler/compiler-related locations
HOST_CC="$(command -v gcc || command -v cc)"
CARGO_HOME="${CURR_DIR}/build/cargo"
CROSS_ARCH="i486"
CROSS="${CROSS_ARCH}-linux-musl-cross"
PREFIX="${CURR_DIR}/build/${CROSS}"
AR="${PREFIX}/bin/${CROSS_ARCH}-linux-musl-ar"
AS="${PREFIX}/bin/${CROSS_ARCH}-linux-musl-as"
CC="${PREFIX}/bin/${CROSS_ARCH}-linux-musl-gcc"
CC_STATIC="${CURR_DIR}/compilation/${CROSS_ARCH}-linux-musl-gcc-static"
CXX="${PREFIX}/bin/${CROSS_ARCH}-linux-musl-g++"
CXX_STATIC="${CURR_DIR}/compilation/${CROSS_ARCH}-linux-musl-gxx-static"
DESTDIR="${CURR_DIR}/build/root"
HOST="${CROSS_ARCH}-linux-musl"
LD="${PREFIX}/bin/${CROSS_ARCH}-linux-musl-ld"
RANLIB="${PREFIX}/bin/${CROSS_ARCH}-linux-musl-ranlib"
RUSTUP_HOME="${CURR_DIR}/build/rustup"
STAGE_DIR="${CURR_DIR}/build/stage"
STRIP="${PREFIX}/bin/${CROSS_ARCH}-linux-musl-strip"
SYSROOT="${PREFIX}/${CROSS_ARCH}-linux-musl"

# Standardised compiler flags
CFLAGS_SOFTFP="-mno-fancy-math-387 -msoft-float -mno-80387 \
    -mno-fp-ret-in-387"
CFLAGS_COMMON_486="-Os -m32 -march=i486 -mtune=i486 -mhard-float \
    -D__gnuc_va_list=va_list -D__NR_landlock_create_ruleset=444 \
    -D__NR_landlock_add_rule=445 -D__NR_landlock_restrict_self=446 \
    --sysroot=${SYSROOT} -I$SYSROOT/usr/include -I${PREFIX}/include \
    -I${PREFIX}/include/ncursesw -L${PREFIX}/lib"
CFLAGS_COMMON_586="-Os -m32 -march=i586 -mtune=i586 -mhard-float \
    -D__gnuc_va_list=va_list -D__NR_landlock_create_ruleset=444 \
    -D__NR_landlock_add_rule=445 -D__NR_landlock_restrict_self=446 \
    --sysroot=${SYSROOT} -I$SYSROOT/usr/include -I${PREFIX}/include \
    -I${PREFIX}/include/ncursesw -L${PREFIX}/lib"
CFLAGS_COMMON_586TSC="-Os -m32 -march=pentium -mtune=pentium -mhard-float \
    -D__gnuc_va_list=va_list -D__NR_landlock_create_ruleset=444 \
    -D__NR_landlock_add_rule=445 -D__NR_landlock_restrict_self=446 \
    --sysroot=${SYSROOT} -I$SYSROOT/usr/include -I${PREFIX}/include \
    -I${PREFIX}/include/ncursesw -L${PREFIX}/lib"
CFLAGS_COMMON_586MMX="-Os -m32 -march=pentium-mmx -mtune=pentium-mmx \
    -mhard-float -D__gnuc_va_list=va_list \
    -D__NR_landlock_create_ruleset=444 -D__NR_landlock_add_rule=445 \
    -D__NR_landlock_restrict_self=446 --sysroot=${SYSROOT} \
    -I$SYSROOT/usr/include -I${PREFIX}/include \
    -I${PREFIX}/include/ncursesw -L${PREFIX}/lib"
LDLIBS_COMMON_486=""
LDFLAGS_COMMON_486="-L${SYSROOT}/lib -all-static"

if [ "$TARGET_ARCH" = "486SX" ] || [ "$TARGET_ARCH" = "486DX" ]; then
    ARCH="i486"
    CFLAGS_COMMON="${CFLAGS_COMMON_486}"
elif [ "$TARGET_ARCH" = "586" ]; then
    ARCH="i586"
    CFLAGS_COMMON="${CFLAGS_COMMON_586}"
elif [ "$TARGET_ARCH" = "586TSC" ]; then
    CFLAGS_COMMON="${CFLAGS_COMMON_586TSC}"
    ARCH="i586"
elif [ "$TARGET_ARCH" = "586MMX" ]; then
    ARCH="i586"
    CFLAGS_COMMON="${CFLAGS_COMMON_586MMX}"
fi

CFLAGS_NOPIE="${CFLAGS_COMMON} -no-pie -fno-pie -fno-pic"
LDLIBS_COMMON="${LDLIBS_COMMON_486}"
LDFLAGS_COMMON="${LDFLAGS_COMMON_486}"

# Other common locations
CONFIGS_DIR="${CURR_DIR}/configs"
PATCHES_DIR="${CURR_DIR}/patches"

# Required host toolchain component versions
NEEDED_MESON="1.4.0"

# Target software/feature versions
LINUX_STABLE_SRC_1="https://git.kernel.org/pub/scm/linux/kernel/git/stable/linux.git"
LINUX_STABLE_SRC_2="https://github.com/gregkh/linux.git"
LINUX_TORVALDS_SRC_1="https://git.kernel.org/pub/scm/linux/kernel/git/torvalds/linux.git"
LINUX_TORVALDS_SRC_2="https://github.com/torvalds/linux.git"
LINUX_VER="7.3.9"

BUSYBOX_SRC="https://busybox.net/downloads"
BUSYBOX_VER="1.38.0"

SHORKBIN_SRC="https://github.com/SharktasticA/shorkbin.git"
SHORKFETCH_SRC="https://github.com/SharktasticA/shorkfetch.git"
SHORKFETCH_VER="0.6.4"
SHORKMINES_SRC="https://github.com/SharktasticA/shorkmines.git"
SHORKUT_SRC="https://github.com/SharktasticA/shorkut.git"

APORTS_SRC="https://gitlab.alpinelinux.org/alpine/aports.git"
APORTS_VER="3.21.10"

AUTOCONF_SRC="https://ftp.gnu.org/gnu/autoconf"
AUTOCONF_VER="2.73"

AUTOMAKE_SRC="https://ftp.gnu.org/gnu/automake"
AUTOMAKE_VER="1.19"

BIND9_SRC="https://downloads.isc.org/isc/bind9"
BIND9_VER="9.20.30"

BINUTILS_TEST_SRC="https://ftp.gnu.org/gnu/binutils"
BINUTILS_TEST_VER="2.47"
BINUTILS_VER="2.37"

BROTLI_SRC="https://github.com/google/brotli.git"
BROTLI_VER="1.2.1"

BTRFS_PROGS_SRC="https://www.kernel.org/pub/linux/kernel/people/kdave/btrfs-progs"
BTRFS_PROGS_VER="7.3"

C3270_SRC="https://github.com/pmattes/x3270.git"
C3270_VER="4.5ga6"

CARES_SRC="https://github.com/c-ares/c-ares.git"
CARES_VER="1.34.8"

CHRONY_SRC="https://chrony-project.org/releases"
CHRONY_VER="4.9"

CON_DATA_SRC="http://deb.debian.org/debian/pool/main/c/console-data"
CON_DATA_VER="1.12"

CON_SETUP_SRC="http://deb.debian.org/debian/pool/main/c/console-setup"
CON_SETUP_VER="1.250"

CSCOPE_SRC="https://git.code.sf.net/p/cscope/cscope cscope-cscope"
CSCOPE_VER="15.9"
CTAGS_SRC="https://github.com/universal-ctags/ctags.git"
CTAGS_VER="6.2.1"

CTRIS_SRC="https://github.com/MitchelPaulin/CTris.git"
CTRIS_VER="4cf68a9"

CURL_SRC="https://curl.se/download"
CURL_VER="8.23.0"

DIALOG_SRC="https://invisible-mirror.net/archives/dialog"
DIALOG_VER="1.3-20260721"

DMIDECODE_SRC="https://download.savannah.gnu.org/releases/dmidecode"
DMIDECODE_VER="3.7"

DOSEMU2_SRC="https://codeload.github.com/dosemu2/dosemu2/tar.gz/refs/tags"
DOSEMU2_VER="2.0pre9-2"
DOSFSTOOLS_SRC="https://github.com/dosfstools/dosfstools.git"
DOSFSTOOLS_VER="4.2"
DROPBEAR_SRC="https://github.com/mkj/dropbear.git"
DROPBEAR_VER="2026.94"
E2FSPROGS_SRC="https://mirrors.edge.kernel.org/pub/linux/kernel/people/tytso/e2fsprogs"
E2FSPROGS_VER="1.47.4"
EMACS_SRC="https://ftp.gnu.org/gnu/emacs"
EMACS_VER="31.1"

EXFATPROGS_SRC="https://github.com/exfatprogs/exfatprogs.git"
EXFATPROGS_VER="1.4.5"

FDUTILS_SRC="https://fdutils.linux.lu"
FDUTILS_VER="5.6"

FILE_SRC="https://github.com/file/file.git"
FILE_VER="5_48"

FLTK_SRC="https://github.com/fltk/fltk.git"
FLTK_VER="1.4.5"

GCC_SRC="https://more.musl.cc/11/i686-linux-musl"
GCC_VER="11.2.1"
GCCGO_SRC="https://ftp.gnu.org/gnu/gcc"
GCCGO_VER="16.2.0"

GIT_LICENCE="GNU GPLv2"
GIT_SRC="https://github.com/git/git.git"
GIT_VER="2.56.0"
GIT_VER_DATE="2026-06-29"

GPTFDISK_SRC="https://sourceforge.net/projects/gptfdisk/files/gptfdisk"
GPTFDISK_VER="1.0.10"

GLIB_SRC="https://download.gnome.org/sources/glib"
GLIB_DIST="2.90"
GLIB_VER="2.90.1"

GLIBC_SRC="https://ftp.gnu.org/gnu/glibc"
GLIBC_VER="2.44"

GMP_SRC_1="https://gmplib.org/download/gmp"
GMP_SRC_2="https://ftp.gnu.org/gnu/gmp"
GMP_VER="6.3.0"

GNUPG_SRC="https://gnupg.org/ftp/gcrypt/gnupg"
GNUPG_VER="2.5.24"

GNUTLS_SRC="https://www.gnupg.org/ftp/gcrypt/gnutls"
GNUTLS_DIST="v3.8"
GNUTLS_VER="3.8.13"

GPM_SRC="https://github.com/telmich/gpm.git"
GPM_VER="1.20.7"

HDPARM_SRC="https://sourceforge.net/projects/hdparm/files/hdparm"
HDPARM_VER="9.65"

HTOP_SRC="https://github.com/htop-dev/htop.git"
HTOP_VER="3.5.3"

HWINFO_SRC="https://github.com/opensuse/hwinfo.git"
HWINFO_VER="25.5"

ICU_SRC="https://github.com/unicode-org/icu/releases/download"
ICU_VER="79.1"

IBM3161_FONT_SRC="https://github.com/wyatt8740/IBM3161-font.git"
IBM3161_FONT_VER="1.0"

INCONSOLATA_SRC="https://github.com/xeechou/Inconsolata-psf.git"

INDENT_SRC="https://ftp.gnu.org/gnu/indent"
INDENT_VER="2.2.13"

INIH_SRC="https://github.com/benhoyt/inih.git"
INIH_VER="r63"

ISAPNPTOOLS_SRC="https://github.com/retroprom/isapnptools.git"
ISAPNPTOOLS_VER="1.27"

JOE_SRC="https://github.com/joe-editor/joe.git"
JOE_VER="4.8"
JQ_SRC="https://github.com/jqlang/jq.git"
JQ_VER="1.8.2"

KBD_SRC="https://git.kernel.org/pub/scm/linux/kernel/git/legion/kbd.git"
KBD_VER="2.10.0"

KRB5_SRC="https://kerberos.org/dist/krb5"
KRB5_DIST="1.22"
KRB5_VER="1.22.2"

LIBAO_SRC="https://github.com/xiph/libao.git"
LIBAO_VER="1.2.2"
LIBASSUAN_SRC="https://gnupg.org/ftp/gcrypt/libassuan"
LIBASSUAN_VER="3.0.2"

LIBB64_SRC="https://github.com/libb64/libb64.git"
LIBB64_VER="2.0.0.1"

LIBCAP_SRC="https://git.kernel.org/pub/scm/libs/libcap/libcap.git"
LIBCAP_VER="1.2.78"

LIBEDIT_SRC_1="https://thrysoee.dk/editline"
LIBEDIT_SRC_2="https://sources.voidlinux.org"
LIBEDIT_DIST="20260512.3.1"
LIBEDIT_VER="20260512-3.1"

LIBEVENT_SRC="https://github.com/libevent/libevent.git"
LIBEVENT_VER="release-2.1.13-stable"

LIBFFI_SRC="https://github.com/libffi/libffi.git"
LIBFFI_VER="3.8.3"

LIBGCRYPT_SRC="https://gnupg.org/ftp/gcrypt/libgcrypt"
LIBGCRYPT_VER="1.12.4"
LIBGPG_ERROR_SRC="https://gnupg.org/ftp/gcrypt/libgpg-error"
LIBGPG_ERROR_VER="1.61"
LIBID3TAG_SRC="https://github.com/markjeee/libid3tag.git"
LIBID3TAG_VER="7929736a334804dc5670b203c9129cac2708d31c"

LIBIDN2_SRC="https://ftp.gnu.org/gnu/libidn"
LIBIDN2_VER="2.3.8"

LIBKSBA_SRC="https://gnupg.org/ftp/gcrypt/libksba"
LIBKSBA_VER="1.8.1"

LIBLUA_SRC="https://www.lua.org/ftp"
LIBLUA_VER="5.5.1"

LIBMAD_SRC="https://github.com/markjeee/libmad.git"
LIBMAD_VER="c2f96fa4166446ac99449bdf6905f4218fb7d6b5"

LIBNL_SRC="https://github.com/thom311/libnl.git"
LIBNL_VER="3.12.0"

LIBPCAP_SRC="https://www.tcpdump.org/release"
LIBPCAP_VER="1.11.0"

LIBPOPT_SRC="https://github.com/rpm-software-management/popt"
LIBPOPT_VER="1.19"

LIBSMI_SRC="https://github.com/gitzone83/libsmi.git"
LIBSMI_VER="import/0.4.8+dfsg2-16.1build1"

LIBSSH_SRC="https://gitlab.com/libssh/libssh-mirror.git"
LIBSSH_VER="0.12.2"

LIBSSH2_SRC="https://github.com/libssh2/libssh2.git"
LIBSSH2_VER="1.11.1"

LIBT3_SRC_1="https://os.ghalkes.nl/dist"
LIBT3_SRC_2="https://sources.voidlinux.org"
LIBT3CONFIG_VER="1.0.0"
LIBT3HIGHLIGHT_VER="0.5.0"
LIBT3KEY_VER="0.2.11"
LIBT3WIDGET_VER="1.2.2"
LIBT3WINDOW_VER="0.4.2"

LIBTASN1_SRC="https://ftp.gnu.org/gnu/libtasn1"
LIBTASN1_VER="4.21.0"

LIBTIRPC_SRC="git://git.linux-nfs.org/projects/steved/libtirpc.git"
LIBTIRPC_VER="1-3-8"

LIBTOOL_SRC="https://ftp.gnu.org/gnu/libtool"
LIBTOOL_VER="2.6.2"

LIBTRANSCRIPT_VER="0.3.4"
LIBUNISTRING_SRC="https://ftp.gnu.org/gnu/libunistring"
LIBUNISTRING_VER="1.4.2"

LIBURCU_SRC="https://github.com/urcu/userspace-rcu.git"
LIBURCU_VER="0.15.7"

LIBUV_SRC="https://github.com/libuv/libuv.git"
LIBUV_VER="1.53.0"

LIBXLSXWRITER_SRC="https://github.com/jmcnamara/libxlsxwriter.git"
LIBXLSXWRITER_VER="1.2.5"
LIBXML2_SRC="https://github.com/gnome/libxml2.git"
LIBXML2_VER="2.15.4"
LIBZIP_SRC="https://github.com/nih-at/libzip.git"
LIBZIP_VER="1.12.1"
LLVM_SRC="https://github.com/llvm/llvm-project.git"
LLVM_VER="23.1.1"
LSB_RELEASE_MIN_SRC="https://github.com/deepin-community/lsb-release-minimal.git"
LSB_RELEASE_MIN_VER="12.0-2"

LSHW_SRC="https://github.com/lyonel/lshw.git"
LSHW_VER="B.02.20"

LUA_SRC="https://github.com/lua/lua.git"
LUA_VER="5.5.1"
LYNX_SRC="https://github.com/ThomasDickey/lynx-snapshots.git"
LYNX_VER="2-9-3g"

LZ4_SRC="https://github.com/lz4/lz4.git"
LZ4_VER="1.10.0"

M4_SRC="https://ftp.gnu.org/gnu/m4"
M4_VER="1.4.21"

MAKE_SRC="https://ftp.gnu.org/gnu/make"
MAKE_VER="4.4.1"

MEMTESTER_SRC_1="https://fossies.org/linux/misc"
MEMTESTER_SRC_2="https://pyropus.ca/software/memtester/old-versions"
MEMTESTER_SRC_3="https://mirrors.mit.edu/macports/distfiles/memtester"
MEMTESTER_VER="4.7.1"

MG_SRC="https://github.com/troglobit/mg.git"
MG_VER="4.8"
MICRO_SRC="https://github.com/micro-editor/MICRO.git"
MICRO_VER="2.0.15"
MICROPYTHON_SRC="https://github.com/micropython/micropython.git"
MICROPYTHON_VER="1.29.0"

MIDNIGHT_CMDR_SRC="https://github.com/MidnightCommander/mc.git"
MIDNIGHT_CMDR_VER="4.8.33"

MPG321_SRC="https://github.com/GiterMirror/mpg321.git"
MPG321_VER="a41a9397d10576d3aee39c2ed7628a78c285714d"
MT_ST_SRC="https://github.com/iustin/mt-st.git"
MT_ST_VER="1.9"

MTOOLS_SRC="https://ftp.gnu.org/gnu/mtools"
MTOOLS_VER="4.0.50"

MUSL_SRC_1="https://mirror.freedif.org/gentoo/distfiles/9d"
MUSL_SRC_2="https://musl.libc.org/releases"
MUSL_VER="1.2.6"

MUSL_FTS_SRC="https://github.com/void-linux/musl-fts.git"
MUSL_FTS_VER="1.2.7"

NANO_SRC="https://www.nano-editor.org/dist"
NANO_DIST="v9"
NANO_VER="9.2"
NASM_SRC="https://github.com/netwide-assembler/nasm.git"
NASM_VER="3.02"

NBSDGAMES_SRC="https://github.com/abakh/nbsdgames.git"
NBSDGAMES_VER="6.0.3"

NCDU_SRC="https://dev.yorhel.nl/download"
NCDU_VER="1.22"
NCURSES_SRC="https://ftp.gnu.org/gnu/ncurses"
NCURSES_VER="6.6"

NETHACK_SRC="https://github.com/NetHack/NetHack.git"
NETHACK_VER="5.0.0"

NETTLE_SRC="https://ftp.gnu.org/gnu/nettle"
NETTLE_VER="4.0"

NFS_UTILS_SRC="https://www.kernel.org/pub/linux/utils/nfs-utils"
NFS_UTILS_VER="3.2.1"

NPTH_SRC="https://gnupg.org/ftp/gcrypt/npth"
NPTH_VER="1.8"

NTFSPROGS_PLUS_SRC="https://github.com/ntfsprogs-plus/ntfsprogs-plus.git"
NTFSPROGS_PLUS_VER="1.0.0"

OPENSSL_SRC="https://github.com/openssl/openssl.git"
OPENSSL_VER="3.6.5"
PATCHELF_SRC="https://github.com/NixOS/patchelf/archive/refs/tags"
PATCHELF_VER="0.19.3"

PCIUTILS_SRC="https://github.com/pciutils/pciutils.git"
PCIUTILS_VER="3.15.0"

PCMCIAUTILS_SRC="https://www.kernel.org/pub/linux/utils/kernel/pcmcia"
PCMCIAUTILS_VER="018"

PCRE2_SRC="https://github.com/PCRE2Project/pcre2/releases/download"
PCRE2_VER="10.49"

PERL_CROSS_SRC="https://github.com/arsv/perl-cross.git"
PERL_CROSS_VER="1.6.5"
PERL_SRC="https://www.cpan.org/src/5.0"
PERL_VER="5.44.0"

PINENTRY_SRC="https://www.gnupg.org/ftp/gcrypt/pinentry"
PINENTRY_VER="1.3.3"

RUSTID_SRC="https://github.com/timw4mail/rustid.git"
RUSTID_VER="2.3.0"

SC_IM_SRC="https://github.com/andmarti1424/sc-im.git"
SC_IM_VER="0.8.5"

SDPARM_SRC="http://sg.danny.cz/sg/p"
SDPARM_VER="1.12"

SETSERIAL_SRC="https://sourceforge.net/projects/setserial/files/setserial"
SETSERIAL_VER="2.17"

SLANG_SRC="https://www.jedsoft.org/releases/slang"
SLANG_VER="2.3.3"

SNAPPY_SRC="https://github.com/google/snappy.git"
SNAPPY_VER="1.2.2"

SQLITE_SRC="https://sqlite.org/2026"
SQLITE_VER="3540100"

STRACE_SRC="https://github.com/strace/strace.git"
STRACE_VER="7.3"

SUDO_SRC="https://www.sudo.ws/dist"
SUDO_VER="1.9.17p2"

SYSFSUTILS_SRC="https://github.com/linux-ras/sysfsutils.git"
SYSFSUTILS_VER="2.1.1"

TCC_SRC="https://github.com/Tiny-C-Compiler/tinycc-mirror-repository.git"
TCC_VER="e5eedc0"

TCPDUMP_SRC="https://www.tcpdump.org/release"
TCPDUMP_VER="4.99.7"

TILDE_VER="1.1.3"
TMUX_SRC="https://github.com/tmux/tmux.git"
TMUX_VER="3.8"
TN5250_SRC="https://github.com/tn5250/tn5250.git"
TN5250_VER="0.18.0"
TNFTP_SRC="https://ftp.netbsd.org/pub/NetBSD/misc/tnftp"
TNFTP_VER="20260211"

TREX_SRC="https://github.com/jserv/trex.git"
TREX_VER="447710c"

TWM_SRC="https://gitlab.freedesktop.org/xorg/app/twm.git"
TWM_VER="1.0.13.1"
UTIL_LINUX_SRC="https://github.com/util-linux/util-linux.git"
UTIL_LINUX_VER="2.42.4"
VIM_SRC="https://github.com/vim/vim.git"
VIM_VER="9.2.1164"
WIRESHARK_SRC="https://www.wireshark.org/download/src"
WIRESHARK_VER="4.7.4"
X86EMU_SRC="https://github.com/wfeldt/libx86emu.git"
X86EMU_VER="3.7"

XFSPROGS_SRC="https://www.kernel.org/pub/linux/utils/fs/xfs/xfsprogs"
XFSPROGS_VER="7.3.0"

XXHASH_SRC="https://github.com/Cyan4973/xxHash.git"
XXHASH_VER="0.8.4"

ZLIB_SRC="https://github.com/madler/zlib.git"
ZLIB_VER="1.4"

ZSTD_SRC="https://github.com/facebook/zstd.git"
ZSTD_VER="1.6.0"

# MBR binary
MBR_BIN=""

# Build parameters/arguments
ALWAYS_BUILD=false
ENABLE_DYN_SWAP=false
ENABLE_VMDK=false
FIX_EXTLINUX=false
IS_ARCH=false
IS_DEBIAN=false
IS_FEDORA=false
PATCH_TEST=false
PHYSICAL_ALIGN=0x2000
PHYSICAL_START=""
ROOT_PASSWD=""
SCANCODE_SET=-1
SERIAL_CON_PORT="ttyS0"
SET_KEYMAP="qwerty_en_us"
SETUP_DYN_SWAP=false
SHORKUTILS_RECLONE=false
SKIP_BB=false
SKIP_KRN=false
TARGET_DISK=$DEFAULT_TARGET_DISK
ENABLE_BOOT_PART=false
TARGET_SWAP=$DEFAULT_TARGET_SWAP
USE_TORVALDS=false

ENABLE_BTRFS=false
ENABLE_CDROM=false
ENABLE_DMI=false
ENABLE_EPOLL=false
ENABLE_EVDEV=false
ENABLE_EXFAT=false
ENABLE_FB=false
ENABLE_HELP_VERBOSE=false
ENABLE_HIGHMEM=false
ENABLE_LOOP=false
ENABLE_MENU=false
ENABLE_MODULES=false
ENABLE_MOUSE=false
ENABLE_MULTIUSER_KRN=false
ENABLE_MULTIUSER_REAL=false
ENABLE_NET_BASE=false
ENABLE_NET_ETH=false
ENABLE_NET_PCMCIA=false
ENABLE_NFS=false
ENABLE_NO_VDS032=true
ENABLE_NTFS=false
ENABLE_PCMCIA=false
ENABLE_PREEMPT_FULL=false
ENABLE_SATA=false
ENABLE_SCSI_EXP=false
ENABLE_SERIAL_CON=false
ENABLE_SMP=false
ENABLE_SOUND=false
ENABLE_SYSVIPC=false
ENABLE_TASKSTATS=false
ENABLE_UNICODE_CF=false
ENABLE_USB=false
ENABLE_VM86=false
ENABLE_XFS=false
ENABLE_ZSWAP=false

INCLUDE_AUTOCONF=false
INCLUDE_AUTOMAKE=false
INCLUDE_BIND9_DNSUTILS=false
INCLUDE_BTRFS_PROGS=false
INCLUDE_C3270=false
INCLUDE_CHRONY=false
INCLUDE_CON_FONTS=false
INCLUDE_CSCOPE=false
INCLUDE_CTAGS=false
INCLUDE_CTRIS=false
INCLUDE_CURL=false
INCLUDE_DIALOG=false
INCLUDE_DMIDECODE=false
INCLUDE_DOSEMU2=false
INCLUDE_DOSFSTOOLS=false
INCLUDE_DROPBEAR=false
INCLUDE_E2FSPROGS=false
INCLUDE_EMACS=false
INCLUDE_EXFATPROGS=false
INCLUDE_FILE=false
INCLUDE_FDUTILS=false
INCLUDE_FREEDOS=false
INCLUDE_GCC=false
INCLUDE_GIT=false
INCLUDE_GNUPG=false
INCLUDE_GPM=false
INCLUDE_GPTFDISK=false
INCLUDE_HDPARM=false
INCLUDE_HTOP=false
INCLUDE_HWINFO=false
INCLUDE_INDENT=false
INCLUDE_ISAPNPTOOLS=false
INCLUDE_JOE=false
INCLUDE_JQ=false
INCLUDE_KEYMAPS=false
INCLUDE_LIBTOOL=false
INCLUDE_LSB_RELEASE_MIN=false
INCLUDE_LSHW=false
INCLUDE_LUA=false
INCLUDE_LYNX=false
INCLUDE_M4=false
INCLUDE_MAKE=false
INCLUDE_MEMTESTER=false
INCLUDE_MG=false
INCLUDE_MICRO=false
INCLUDE_MICROPYTHON=false
INCLUDE_MIDNIGHT_CMDR=false
INCLUDE_MPG321=false
INCLUDE_MT_ST=false
INCLUDE_MTOOLS=false
INCLUDE_NANO=false
INCLUDE_NASM=false
INCLUDE_NBSDGAMES=false
INCLUDE_NCDU=false
INCLUDE_NETHACK=false
INCLUDE_NFS_UTILS=false
INCLUDE_NTFSPROGS_PLUS=false
INCLUDE_PATCHELF=false
INCLUDE_PCI_IDS=false
INCLUDE_PCIUTILS=false
INCLUDE_PCMCIAUTILS=false
INCLUDE_PERL=false
INCLUDE_RUSTID=false
INCLUDE_SC_IM=false
INCLUDE_SDPARM=false
INCLUDE_SETSERIAL=false
INCLUDE_SUDO=false
INCLUDE_SHORKGUI=false
INCLUDE_SHORKSTALL=false
INCLUDE_SHORKTAINMENT=false
INCLUDE_STRACE=false
INCLUDE_SYSFSUTILS=false
INCLUDE_TESTS=false
INCLUDE_TCC=false
INCLUDE_TCPDUMP=false
INCLUDE_TILDE=false
INCLUDE_TMUX=false
INCLUDE_TN5250=false
INCLUDE_TNFTP=false
INCLUDE_TSHARK=false
INCLUDE_UTIL_LINUX=false
INCLUDE_VIM=false
INCLUDE_XFSPROGS=false

USE_GRUB=false

while [ $# -gt 0 ]; do
    USED_PARAMS+="\n $1"
    case "$1" in
        --always-build)
            ALWAYS_BUILD=true
            ;;
        --include-tests)
            INCLUDE_TESTS=true
            ;;
        --is-arch)
            IS_ARCH=true
            IS_DEBIAN=false
            IS_FEDORA=false
            ;;
        --is-debian)
            IS_ARCH=false
            IS_DEBIAN=true
            IS_FEDORA=false
            ;;
        --is-fedora)
            IS_ARCH=false
            IS_DEBIAN=false
            IS_FEDORA=true
            ;;
        --patch-test)
            PATCH_TEST=true
            ;;
        --shorkutils-reclone)
            SHORKUTILS_RECLONE=true
            ;;
        --skip-busybox)
            SKIP_BB=true
            DONT_DEL_ROOT=true
            ;;
        --skip-kernel)
            SKIP_KRN=true
            ;;
        --use-torvalds)
            USE_TORVALDS=true
            ;;
    esac
    shift
done

# If in Docker, make sure that the default target distro is Debian
if [ -n "$IN_DOCKER" ] && [ "$IS_DEBIAN" = false ]; then
    IS_ARCH=false
    IS_DEBIAN=true
    IS_FEDORA=false
fi

# Import build configuration if config.sh was used
if [[ -f .env ]]; then
    DOTENV_USED=true
    source .env
fi



######################################################
## Overrides                                        ##
######################################################

# Override to ensure the USED_WM is empty when no SHORKGUI
if ! $INCLUDE_SHORKGUI; then
    USED_WM=""
else
    # If USED_WM is empty but SHORKGUI is desired, ensure the default WM
    # (TWM) is set
    if [[ $USED_WM == "" ]]; then
        USED_WM="TWM"
    fi
fi

# Networking-related overrides
if [ "$ENABLE_NET_ETH" = true ]; then
    # Ensure NET_PCMCIA is enabled NET_ETH and PCMCIA
    if [ "$ENABLE_PCMCIA" = true ]; then
        ENABLE_NET_PCMCIA=true
    fi
    # Ensure MODULES is enabled NET_ETH 
    ENABLE_MODULES=true
else
    # If networking support is disabled, make sure networking-based programs
    # and features are also disabled
    ENABLE_NET_PCMCIA=false
    INCLUDE_BIND9_DNSUTILS=false
    INCLUDE_CHRONY=false
    INCLUDE_CURL=false
    INCLUDE_DROPBEAR=false
    INCLUDE_GIT=false
    INCLUDE_MIDNIGHT_CMDR=false
    INCLUDE_LYNX=false
    INCLUDE_TCPDUMP=false
    INCLUDE_TN5250=false
    INCLUDE_TNFTP=false
fi

# Ensure M4 and PERL are included with AUTOCONF
if [ "$INCLUDE_AUTOCONF" = true ]; then
    INCLUDE_M4=true
    INCLUDE_PERL=true
fi

# Ensure EPOLL is enabled with BIND9_DNSUTILS and MICRO
if [ "$INCLUDE_BIND9_DNSUTILS" = true ] || [ "$INCLUDE_MICRO" = true ]; then
    ENABLE_EPOLL=true
fi

# Ensure EVDEV and FB are enabled with GUI
if [ "$INCLUDE_SHORKGUI" = true ]; then
    ENABLE_EVDEV=true
    ENABLE_FB=true
fi

# Ensure VM86 is enabled with FB
if [ "$ENABLE_FB" = true ]; then
    ENABLE_VM86=true
fi

# Ensure FREEDOS is excluded without DOSEMU2
if [ "$INCLUDE_DOSEMU2" = false ] && [ "$INCLUDE_FREEDOS" = true ]; then
    INCLUDE_FREEDOS=false
fi

# Ensure MODULES, SOUND and SYSVIPC are enabled with MPG321
if [ "$INCLUDE_MPG321" = true ]; then
    ENABLE_MODULES=true
    ENABLE_SOUND=true
    ENABLE_SYSVIPC=true
fi

# Ensure MOUSE is enabled with GPM or SHORKGUI
if [ "$INCLUDE_GPM" = true ] || [ "$INCLUDE_SHORKGUI" = true ]; then
    ENABLE_MOUSE=true
fi

# Ensure MODULES is enabled with MOUSE, PCMCIA or SOUND
if [ "$ENABLE_MOUSE" = true ] || [ "$ENABLE_PCMCIA" = true ] ||
    [ "$ENABLE_SOUND" = true ]; then
    ENABLE_MODULES=true
fi

# Ensure NFS is enabled with NFS_UTILS
if [ "$INCLUDE_NFS_UTILS" = true ]; then
    ENABLE_NFS=true
fi

# Ensure MULTIUSER_KRN is enabled with MULTIUSER_REAL or NFS
if [ "$ENABLE_MULTIUSER_REAL" = true ] || [ "$ENABLE_NFS" = true ]; then
    ENABLE_MULTIUSER_KRN=true
fi

# Ensure MULTIUSER_KRN and TASKSTATS are enabled with HTOP
if [ "$INCLUDE_HTOP" = true ]; then
    ENABLE_MULTIUSER_KRN=true
    ENABLE_TASKSTATS=true
fi

# Ensure MULTIUSER_KRN and VM86 is enabled with DOSEMU2
if [ "$INCLUDE_DOSEMU2" = true ]; then
    ENABLE_MULTIUSER_KRN=true
    ENABLE_VM86=true
fi

# Ensure NET_BASE is enabled with BTRFS_PROGS, DOSEMU2, GNUPG, GPM, HTOP,
# NET_ETH, SHORKGUI, SUDO or TMUX
if [ "$INCLUDE_BTRFS_PROGS" = true ] || [ "$INCLUDE_DOSEMU2" = true ] ||
    [ "$INCLUDE_GNUPG" = true ] || [ "$INCLUDE_GPM" = true ] ||
    [ "$INCLUDE_HTOP" = true ] || [ "$INCLUDE_SHORKGUI" = true ] ||
    [ "$INCLUDE_SUDO" = true ] || [ "$INCLUDE_TMUX" = true ] ||
    [ "$ENABLE_NET_ETH" = true ]; then
    ENABLE_NET_BASE=true
fi

# Ensure PERL is included with AUTOMAKE
if [ "$INCLUDE_AUTOMAKE" = true ]; then
    INCLUDE_PERL=true
fi

# Ensure PREEMPT_FULL is included with SMP
if [ "$ENABLE_SMP" = true ]; then
    ENABLE_PREEMPT_FULL=true
fi

# Ensure SCSI_EXT is enabled with MT_ST
if [ "$INCLUDE_MT_ST" = true ]; then
    ENABLE_SCSI_EXP=true
fi

# Ensure UTIL_LINUX is included with XFSPROGS
if [ "$INCLUDE_XFSPROGS" = true ]; then
    INCLUDE_UTIL_LINUX=true
fi

# Ensure USE_GRUB is disabled with FIX_EXTLINUX
if [ "$FIX_EXTLINUX" = true ]; then
    USE_GRUB=false
fi

# Ensure BOOT_PART_GRUB_MULTI is applied to BOOT_PART_SIZE if USE_GRUB
if [ "$USE_GRUB" = true ]; then
    BOOT_PART_SIZE=$(( BOOT_PART_SIZE * BOOT_PART_GRUB_MULTI ))
fi



######################################################
## Input validation & parameter conflict checks     ##
######################################################

# Convert physical start MiB to hex
if [ -n "$PHYSICAL_START" ]; then
    if [[ "$PHYSICAL_START" != 0x* ]]; then
        BYTES=$(echo "$PHYSICAL_START * 1048576" | bc)
        BYTES=${BYTES%.*}
    else
        BYTES=$((PHYSICAL_START))
    fi
    CLEAN_ALIGN=${PHYSICAL_ALIGN#0x}
    ALIGN_DEC=$((16#$CLEAN_ALIGN))
    PHYSICAL_START=$(((BYTES + ALIGN_DEC - 1) / ALIGN_DEC * ALIGN_DEC))
    PHYSICAL_START=$(printf "0x%X" "$PHYSICAL_START")
fi

# Target disk integer check
if [ -n "$TARGET_DISK" ] && [ "$TARGET_DISK" -ne 0 ]; then
    TARGET_DISK="$(echo "$TARGET_DISK" | tr -d '[:space:]')"
    if ! [[ "$TARGET_DISK" =~ ^[0-9]+$ ]]; then
        echo -e "${RED}ERROR: the target disk value must be an integer (whole number)${RESET}"
        exit 1
    fi
    TARGET_DISK=$((TARGET_DISK))
else
    TARGET_DISK=$DEFAULT_TARGET_DISK
fi

# Target swap integer and range check
if [ -n "$TARGET_SWAP" ] || [ "$TARGET_SWAP" -ne 0 ]; then
    TARGET_SWAP="$(echo "$TARGET_SWAP" | tr -d '[:space:]')"
    if ! [[ "$TARGET_SWAP" =~ ^[0-9]+$ ]]; then
        echo -e "${RED}ERROR: the target swap value must be an integer (whole number)${RESET}"
        exit 1
    fi
    if [ "$TARGET_SWAP" -lt 0 ]; then
        echo -e "${RED}ERROR: the target swap value must more than 0${RESET}"
        exit 1
    fi
    TARGET_SWAP=$((TARGET_SWAP))
else
    TARGET_SWAP=$DEFAULT_TARGET_SWAP
fi



# Host prerequisite packages
PKGS_ARCH="autoconf base-devel bc bison bzip2 ca-certificates cdrtools \
    cmake cpio dosfstools e2fsprogs file flex fontconfig gettext git gperf \
    grub libffi libtool make meson multipath-tools nasm ncurses ninja \
    pciutils pkgconf python qemu-img syslinux systemd texinfo unzip \
    util-linux wget xorg-bdftopcf xorg-font-util xorg-mkfontscale xz"
PKGS_DEB="autoconf autopoint bc bison bzip2 cmake e2fsprogs extlinux fdisk \
    file flex fontconfig gawk genisoimage gettext gettext-base git gperf \
    isolinux kpartx libffi-dev libncurses-dev libtool libtool-bin \
    libxcb1-dev make meson nasm ninja-build pciutils pkg-config \
    python-is-python3 python3 qemu-utils syslinux texinfo unzip uuid-dev \
    wget xfonts-utils xz-utils"
PKGS_RPM="autoconf automake bc bdftopcf bison byacc cmake dialog \
    docbook-utils-pdf docbook2X dosfstools e2fsprogs file flex fontconfig \
    gawk gcc genisoimage gettext git gperf kpartx \
    libffi-devel libtool libuuid-devel make meson mkfontscale nasm \
    ncurses-devel ninja-build patch perl pciutils python3 qemu-img sudo \
    syslinux-extlinux syslinux-nonlinux texinfo util-linux \
    xorg-x11-font-utils"



# Check what other prerequisites we need
NEED_BROTLI=false
NEED_CARES=false
NEED_CURL=false
NEED_GCCGO=false
NEED_GLIB=false
NEED_GMP=false
NEED_GNUTLS=false
NEED_KRB5=false
NEED_ICU=false
NEED_INIH=false
NEED_LIBAO=false
NEED_LIBASSUAN=false
NEED_LIBB64=false
NEED_LIBBLKID=false
NEED_LIBCAP=false
NEED_LIBEDIT=false
NEED_LIBEVENT=false
NEED_LIBEXT2FS_LIBCOM_ERR=false
NEED_LIBFFI=false
NEED_LIBGCRYPT=false
NEED_LIBGPG_ERROR=false
NEED_LIBID3TAG=false
NEED_LIBIDN2=false
NEED_LIBKSBA=false
NEED_LIBLUA=false
NEED_LIBMAD=false
NEED_LIBMOUNT=false
NEED_LIBNL=false
NEED_LIBPCAP=false
NEED_LIBPOPT=false
NEED_LIBSMI=false
NEED_LIBSOFTFP=false
NEED_LIBSSH=false
NEED_LIBSSH2=false
NEED_LIBSYSFS=false
NEED_LIBT3CONFIG=false
NEED_LIBT3HIGHLIGHT=false
NEED_LIBT3KEY=false
NEED_LIBT3WIDGET=false
NEED_LIBT3WINDOW=false
NEED_LIBTASN1=false
NEED_LIBTIRPC=false
NEED_LIBTOOL=false
NEED_LIBTRANSCRIPT=false
NEED_LIBUNISTRING=false
NEED_LIBURCU=false
NEED_LIBUUID=false
NEED_LIBUV=false
NEED_LIBXLSXWRITER=false
NEED_LIBXML2=false
NEED_LIBZIP=false
NEED_LOADKEYS=false
NEED_LZ4=false
NEED_MUSL_FTS=false
NEED_NETTLE=false
NEED_NPTH=false
NEED_OPENSSL=false
NEED_PCRE2=false
NEED_RUST=false
NEED_SLANG=false
NEED_SNAPPY=false
NEED_SQLITE=false
NEED_X86EMU=false
NEED_XXHASH=false
NEED_ZLIB=false
NEED_ZSTD=false

if $INCLUDE_BIND9_DNSUTILS; then
    NEED_LIBCAP=true
    NEED_LIBIDN2=true
    NEED_LIBURCU=true
    NEED_LIBUV=true
    NEED_OPENSSL=true
    NEED_ZLIB=true
fi

if $INCLUDE_BTRFS_PROGS; then
    NEED_LIBBLKID=true
    NEED_LIBEXT2FS_LIBCOM_ERR=true
    NEED_ZLIB=true
    NEED_ZSTD=true
fi

if $INCLUDE_CHRONY; then
    NEED_GNUTLS=true
    NEED_NETTLE=true
fi

if $INCLUDE_CTAGS; then
    NEED_LIBXML2=true
fi

if $INCLUDE_CURL || $INCLUDE_GIT; then
    NEED_OPENSSL=true
    NEED_ZLIB=true
    NEED_CURL=true
fi

if $INCLUDE_DOSEMU2; then
    NEED_LIBB64=true
    NEED_SLANG=true
fi

if $INCLUDE_EMACS; then
    NEED_LIBXML2=true
fi

if $INCLUDE_EXFATPROGS; then
    NEED_LIBBLKID=true
    NEED_MUSL_FTS=true
fi

if $INCLUDE_GNUPG; then
    NEED_ZLIB=true
    NEED_NPTH=true
    NEED_LIBGPG_ERROR=true
    NEED_LIBGCRYPT=true
    NEED_LIBASSUAN=true
    NEED_LIBKSBA=true
fi

if $INCLUDE_GPTFDISK; then
    NEED_LIBPOPT=true
    NEED_LIBUUID=true
fi

if $INCLUDE_HWINFO; then
    NEED_LIBUUID=true
    NEED_X86EMU=true
fi

if $INCLUDE_LYNX || $INCLUDE_TN5250; then
    NEED_OPENSSL=true
fi

if $INCLUDE_KEYMAPS; then
    NEED_LOADKEYS=true
fi

if $INCLUDE_MICRO; then
    NEED_GCCGO=true
fi

if $INCLUDE_MIDNIGHT_CMDR; then
    NEED_GLIB=true
    NEED_LIBSSH2=true
    NEED_LIBZIP=true
fi

if $INCLUDE_MPG321; then
    NEED_ZLIB=true
    NEED_LIBID3TAG=true
    NEED_LIBMAD=true
    NEED_LIBAO=true
fi

if $INCLUDE_NFS_UTILS; then
    NEED_LIBEVENT=true
    NEED_LIBMOUNT=true
    NEED_LIBNL=true
    NEED_LIBTIRPC=true
    NEED_LIBXML2=true
    NEED_SQLITE=true
fi

if $INCLUDE_NTFSPROGS_PLUS; then
    NEED_LIBGCRYPT=true
    NEED_LIBGPG_ERROR=true
    NEED_LIBUUID=true
fi

if $INCLUDE_PCMCIAUTILS; then
    NEED_LIBSYSFS=true
fi

if $INCLUDE_RUSTID; then
    NEED_RUST=true
fi

if $INCLUDE_SC_IM; then
    NEED_LIBXLSXWRITER=true
    NEED_LIBXML2=true
    NEED_LIBZIP=true
    NEED_ZLIB=true
fi

if $INCLUDE_TCPDUMP; then
    NEED_LIBPCAP=true
    NEED_OPENSSL=true
    NEED_LIBSMI=true
fi

if $INCLUDE_TILDE; then
    NEED_LIBT3CONFIG=true
    NEED_LIBT3HIGHLIGHT=true
    NEED_LIBT3KEY=true
    NEED_LIBT3WIDGET=true
    NEED_LIBT3WINDOW=true
    NEED_LIBTOOL=true
    NEED_LIBTRANSCRIPT=true
    NEED_LIBUNISTRING=true
    NEED_PCRE2=true
fi

if $INCLUDE_TMUX; then
    NEED_LIBEVENT=true
fi

if $INCLUDE_TSHARK; then
    NEED_GLIB=true
    NEED_LIBGCRYPT=true
    NEED_LIBGPG_ERROR=true
    NEED_CARES=true
    NEED_LIBXML2=true
    NEED_LIBSSH=true
    NEED_LIBPCAP=true
    NEED_LIBSMI=true
    NEED_GNUTLS=true
    NEED_KRB5=true
    NEED_XXHASH=true
    NEED_LZ4=true
    NEED_SNAPPY=true
    NEED_LIBLUA=true
    NEED_LIBNL=true
    NEED_LIBCAP=true
fi

if $INCLUDE_XFSPROGS; then
    NEED_INIH=true
    NEED_LIBBLKID=true
    NEED_LIBEDIT=true
    NEED_LIBURCU=true
    NEED_LIBUUID=true
fi

if [ -n "$USED_WM" ]; then
    NEED_ZLIB=true
fi

# Check what prerequisites the prerequisites need
if $NEED_GLIB; then
    NEED_LIBFFI=true
    NEED_PCRE2=true
    NEED_ZLIB=true
fi

if $NEED_GNUTLS; then
    NEED_GMP=true
    NEED_LIBUNISTRING=true
    NEED_NETTLE=true
    NEED_LIBTASN1=true
    NEED_BROTLI=true
    NEED_ZSTD=true
    NEED_LIBIDN2=true
fi

if $NEED_LIBMOUNT; then
    NEED_LIBBLKID=true
fi

if $NEED_LIBSSH; then
    NEED_ZLIB=true
    NEED_LIBGCRYPT=true
fi

if $NEED_LIBSSH2; then
    NEED_OPENSSL=true
fi



# Use commit ID-based versioning is VER is not numeric 
if [[ ! "$VERSION" =~ [0-9] ]]; then
    if [ -n "$IN_DOCKER" ]; then
        git config --global --add safe.directory "/var/shork-486"
    fi
    if git rev-parse --is-inside-work-tree >/dev/null 2>&1; then
        COMMIT=$(git rev-parse --short=7 HEAD)
        VERSION="$VERSION $COMMIT"
    fi
fi



######################################################
## House keeping                                    ##
######################################################

# Makes sure sudo remains 'alive' for the entire build process to avoid the
# user needing to reenter their password several times
get_sudo()
{
    # Nothing to do in Docker or when already root
    if [ -n "$IN_DOCKER" ] || [ "$(id -u)" -eq 0 ]; then
        return
    fi

    sudo -v || exit 1
    ( while true; do
        sudo -n true 2>/dev/null
        sleep 60
        kill -0 "$$" 2>/dev/null || exit
    done ) &
    SUDO_PID=$!
    trap 'kill "$SUDO_PID" 2>/dev/null' EXIT
}

# Fixes directory and file permissions after root build
fix_perms()
{
    echo -e "${GREEN}Tidying up and fixing directory and file permissions... (may take a minute or two)${RESET}"

    HOST_GID=${HOST_GID:-1000}
    HOST_UID=${HOST_UID:-1000}

    if [ -d "${CURR_DIR}/build" ]; then
        sudo chown -R "$HOST_UID:$HOST_GID" "${CURR_DIR}"/build || true
        sudo chmod 755 "${CURR_DIR}"/build || true
    fi

    if [ -d "${CURR_DIR}/images" ]; then
        sudo chown -R "$HOST_UID:$HOST_GID" "${CURR_DIR}"/images || true
        sudo chmod 755 "${CURR_DIR}"/images || true
    fi

    for f in "${CURR_DIR}/images/"*; do
        [ -f "$f" ] || continue
        sudo chown "$HOST_UID:$HOST_GID" "$f"
        sudo chmod 644 "$f"
    done

    if [ -d "${CURR_DIR}/__pycache__" ]; then
        sudo chown -R "$HOST_UID:$HOST_GID" "${CURR_DIR}/__pycache__" || true
        sudo chmod 755 "${CURR_DIR}/__pycache__" || true
    fi

    chmod +x "${CURR_DIR}/compilation/"*
}

# Deletes root directory
delete_root_dir()
{
    if [ -n "${CURR_DIR}" ] && [ -d "${DESTDIR}" ]; then
        echo -e "${GREEN}Deleting existing ${DIST} root directory to ensure fresh changes can be made...${RESET}"
        sudo rm -rf "${DESTDIR}"
    fi
}

# Cleans up any stale mounts and block-device mappings left by image builds
clean_stale_mounts()
{
    echo -e "${GREEN}Cleaning up any stale mounts and block-device mappings left by image builds...${RESET}"
    sudo umount -lf /mnt/$ID 2>/dev/null || true
    sudo losetup -a | grep $ID | cut -d: -f1 | xargs -r sudo losetup -d || true
    sudo dmsetup remove_all 2>/dev/null || true
}



######################################################
## Download helpers                                 ##
######################################################

# Prints a random user agent string
random_ua()
{
    local uas=(
        "Wget/1.25"
        "Mozilla/5.0 (X11; Linux x86_64; rv:153.0) Gecko/20100101 Firefox/153.0"
        "Mozilla/5.0 (X11; Linux x86_64) AppleWebKit/537.36 (KHTML, like Gecko) QtWebEngine/6.8.2 Chrome/122.0.6261.171 Safari/537.36"
        "Mozilla/5.0 (X11; Linux x86_64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/156.0.0.0 Safari/537.36"
    )
    printf '%s\n' "${uas[RANDOM % ${#uas[@]}]}"
}

# Validates if a given downloaded file's MIME type matches what its
# extension suggests.
# $1 - file to check
# Returns: 1 if valid; 0 if not
validate_download()
{
    local file="$1"
    local mime
    mime="$(file -b --mime-type "$file" 2>/dev/null)"
    local valid=0

    case "$file" in
        *.tar.bz2|*.tbz2|*.tbz)
            if [ "$mime" = "application/x-bzip2" ]; then
                valid=1
            fi
            ;;
        *.tar.gz|*.tgz)
            if [ "$mime" = "application/gzip" ] ||
               [ "$mime" = "application/x-gzip" ]; then
                valid=1
            fi
            ;;
        *.tar.xz|*.txz)
            if [ "$mime" = "application/x-xz" ]; then
                valid=1
            fi
            ;;
        *.html|*.htm)
            valid=1
            ;;
        *)
            # If file isn't HTML but contains HTML, likely a bot challenge
            # or landing page
            if [ "$mime" != "text/html" ]; then
                valid=1
            fi
            ;;
    esac

    if [ "$valid" -eq 1 ]; then
        return 1
    fi
    return 0
}

# Clone something with git. If already present at the given version tag, it
# will be reset and cleaned. If already present yet the given and current
# version tags differ, it will be recloned. It will use a random user-agent
# string and retry cloning up to 3 times.
# $1 - version tag
# $2.. - URLs to try
git_clone()
{
    local tag="$1"
    shift

    local urls=("$@")
    if [ "${#urls[@]}" -eq 0 ]; then
        echo -e "${RED}ERROR: no/invalid URLs given${RESET}" >&2
        exit 2
    fi

    local out
    out="$(basename "${urls[0]}" .git)"
    if [ -d "$out" ]; then
        local git_cmd=(git -c safe.directory="$PWD/$out" -C "$out")
        local current
        current="$("${git_cmd[@]}" describe --tags --exact-match 2>/dev/null)"
        if [ "$current" = "$tag" ]; then
            echo -e "${GREEN}Resetting & cleaning ${out}...${RESET}" >&2
            "${git_cmd[@]}" reset --hard
            "${git_cmd[@]}" clean -fdx
            return 0
        fi

        echo -e "${LIGHT_RED}${out} git version tags do not match, recloning...${RESET}" >&2
        rm -rf "$out"
    fi

    local try url ua
    local start=$((RANDOM % ${#urls[@]}))
    for try in 1 2 3; do
        url="${urls[(start + try - 1) % ${#urls[@]}]}"
        ua="$(random_ua)"

        if [ "$try" -eq 1 ]; then
            echo -e "${GREEN}Cloning $out (attempt $try/3)...${RESET}" >&2
        else
            echo -e "${YELLOW}Cloning $out (attempt $try/3)...${RESET}" >&2
            sleep 2
        fi

        if git -c http.userAgent="$ua" clone --depth=1 --branch "$tag" "$url"; then
            return 0
        fi
        rm -rf "$(basename "$url" .git)"
    done

    echo -e "${RED}ERROR: failed to clone $out after $try tries${RESET}" >&2
    exit 1
}

# Download something with wget if not already present. It will use a random
# user-agent string and retry downloading up to 3 times.
# $1 - output file; "" to use filename from first URL
# $2.. - URLs to try
wget_download()
{
    local out="$1"
    shift

    local urls=("$@")
    if [ "${#urls[@]}" -eq 0 ]; then
        echo -e "${RED}ERROR: no/invalid URLs given${RESET}" >&2
        exit 2
    fi

    out="${out:-${urls[0]##*/}}"
    if [ -s "$out" ]; then
        echo -e "${LIGHT_RED}${out} already downloaded, skipping...${RESET}" >&2
        return 0
    fi

    local try url ua
    local start=$((RANDOM % ${#urls[@]}))
    for try in 1 2 3; do
        url="${urls[(start + try - 1) % ${#urls[@]}]}"

        # Catch if SourceForge since they serve an interstitial HTML page
        # if using browser UAs, rather than what we want
        if [[ "$url" == *sourceforge* ]]; then
            ua="Wget/1.25"
        else
            ua="$(random_ua)"
        fi

        if [ "$try" -eq 1 ]; then
            echo -e "${GREEN}Downloading $url (attempt $try/3)...${RESET}" >&2
        else
            echo -e "${YELLOW}Downloading $url (attempt $try/3)...${RESET}" >&2
            sleep 2
        fi

        if wget --timeout=10 --tries=1 -U "$ua" -O "$out" "$url"; then
            if validate_download "$out"; then
                echo -e "${LIGHT_RED}WARNING: downloaded file is invalid${RESET}" >&2
            else
                return 0
            fi
        fi
        rm -f "$out"
    done

    echo -e "${RED}ERROR: failed to download $url after $try tries${RESET}" >&2
    exit 1
}



######################################################
## Copy functions                                   ##
######################################################

# Copies a config file to a destination and makes sure any @AR@, @ARCH@,
# @CC@, @CC_STATIC@, @CXX_STATIC@, @PREFIX@, @STRIP@ or @SYSROOT@
# placeholders are replaced
copy_config()
{
    # Input parameters
    SRC="$1"
    DST="$2"
    VER="$3"

    # Ensure source exists
    [ -f "$SRC" ] || return 1

    # Copy file
    cp "$SRC" "$DST"

    # Replace all placeholders with their respective values
    sed -i -e "s|@CC@|$CC|g" \
        -e "s|@CC_STATIC@|$CC_STATIC|g" \
        -e "s|@AR@|$AR|g" \
        -e "s|@ARCH@|$ARCH|g" \
        -e "s|@CXX_STATIC@|$CXX_STATIC|g" \
        -e "s|@PREFIX@|$PREFIX|g" \
        -e "s|@SYSROOT@|$SYSROOT|g" \
        -e "s|@STRIP@|$STRIP|g" \
        "$DST"

    # Replace @VER@ only if a version was provided
    if [ -n "$VER" ]; then
        sed -i -e "s|@VER@|$VER|g" "$DST"
    fi
}

# Copies a sysfile to a destination and makes sure any @ARCH@,
# @BUG_REPORT_URL@, @DIST@, @ID@, @HOSTNAME@, @HOME_URL@, @NAME@,
# @SUPPORT_URL@, @VERSION@ ,@VERSION_CODENAME@ and/or @VERSION_ID@
# placeholders are replaced
copy_sysfile()
{
    # Input parameters
    local SRC="$1"
    local DST="$2"
    local USE_SUDO="${3:-false}"

    # Ensure source exists
    [ -f "$SRC" ] || return 1

    local CMD=()
    if [ "$USE_SUDO" = "true" ]; then
        CMD=(sudo)
    fi

    # Ensure the destination is writable if it exists
    if [ -e "$DST" ]; then
        "${CMD[@]}" chmod u+w "$DST" 2>/dev/null || true
    fi

    # Copy file
    "${CMD[@]}" cp "$SRC" "$DST"

    # Replace all placeholders with their respective values
    "${CMD[@]}" sed -i \
        -e "s|@ARCH@|$ARCH|g" \
        -e "s|@BUG_REPORT_URL@|$BUG_REPORT_URL|g" \
        -e "s|@DIST@|$DIST|g" \
        -e "s|@ID@|$ID|g" \
        -e "s|@HOSTNAME@|$HOSTNAME|g" \
        -e "s|@HOME_URL@|$HOME_URL|g" \
        -e "s|@NAME@|$NAME|g" \
        -e "s|@SUPPORT_URL@|$SUPPORT_URL|g" \
        -e "s|@VERSION@|$VERSION|g" \
        -e "s|@VERSION_CODENAME@|$VERSION_CODENAME|g" \
        -e "s|@VERSION_ID@|$VERSION_ID|g" \
        "$DST"
}

make_pkg()
{
    local NAME="$1"
    local SRC="$2"
    local DESC="$3"
    local LICENCE="$4"
    local VERSION="$5"
    local VERSION_DATE="$6"
    local NON_ESSENTIAL="$7"

    local NAME_LOW="${NAME,,}"
    NAME_LOW="${NAME_LOW// /-}"

    # Clean up permissions
    HOST_GID=${HOST_GID:-1000}
    HOST_UID=${HOST_UID:-1000}
    if [ -d "${STAGE_DIR}" ]; then
        sudo chown -R "$HOST_UID:$HOST_GID" "${STAGE_DIR}" || true
        sudo chmod 755 "${STAGE_DIR}" || true
    fi

    # TODO: copy licence file

    COMPILE_DATETIME="$(date +"%Y-%m-%d %H:%M:%S")"
    SIZE="$(du -sb "${STAGE_DIR}" | awk '{print $1}')"
    FILES=""
    HASHES=""

    local REL_FILES
    mapfile -d '' REL_FILES < <(cd "${STAGE_DIR}" && find . -type f ! -name manifest -print0 | sort -z)
    if [ "${#REL_FILES[@]}" -gt 0 ]; then
        FILES=$(printf '/%s\n' "${REL_FILES[@]#./}")
    fi
    FILES="${FILES//$'\n'/\\$'\n'}"

    # Copy manifest template
    cp "${CURR_DIR}/sysfiles/manifest" "${STAGE_DIR}/manifest"

    # Fill out manifest
    sed -i \
        -e "s|@ARCH@|$TARGET_ARCH|g" \
        -e "s|@NAME@|$NAME|g" \
        -e "s|@SRC@|$SRC|g" \
        -e "s|@DESC@|$DESC|g" \
        -e "s|@LICENCE@|$LICENCE|g" \
        -e "s|@VERSION@|$VERSION|g" \
        -e "s|@VERSION_DATE@|$VERSION_DATE|g" \
        -e "s|@COMPILE_DATETIME@|$COMPILE_DATETIME|g" \
        -e "s|@SIZE@|$SIZE|g" \
        -e "s|@FILES@|$FILES|g" \
        -e "s|@NON_ESSENTIAL@|$NON_ESSENTIAL|g" \
        "${STAGE_DIR}/manifest"

    # Compress into package
    #COMPILE_DATETIME="$(date +"%Y-%m-%d %H:%M:%S")"
    tar -C "${STAGE_DIR}" -czf "${CURR_DIR}/packages/${TARGET_ARCH}-${NAME_LOW}-${VERSION}.tar.gz" .

    # Recreate an empty STAGE_DIR
    #rm -rf "${STAGE_DIR}"
    #mkdir -p "${STAGE_DIR}"
}



######################################################
## Host environment prerequisites                   ##
######################################################

install_arch_prerequisites()
{
    PACKAGES="${PKGS_ARCH}"
    if $USE_GRUB; then
        PACKAGES+=" grub"
    fi
    if $INCLUDE_MICRO; then
        PACKAGES+=" go"
    fi

    # Get missing packages
    local MISSING=()
    mapfile -t MISSING < <(pacman -T $PACKAGES)

    if [ ${#MISSING[@]} -eq 0 ]; then
        # All required packages are installed
        return
    fi

    echo -e "${YELLOW}The following packages may be required for building SHORK 486/586 and must be installed before proceeding:${RESET}"
    echo "${MISSING[*]}"
    echo -e "${YELLOW}You can allow this build script to install them, or quit if you wish to review and install them yourself.${RESET}"
    select CHOICE in "Install" "Quit"; do
        case $CHOICE in
            "Install")
                break ;;
            "Quit")
                echo -e "${RED}Exiting... Please review and install the packages manually.${RESET}"
                exit 1;;
            *)
        esac
    done

    sudo pacman -S --noconfirm --needed "${MISSING[@]}"
}

install_debian_prerequisites()
{
    PACKAGES="${PKGS_DEB}"
    if $USE_GRUB; then
        PACKAGES+=" grub-common grub-pc"
    fi
    if $INCLUDE_MICRO; then
        PACKAGES+=" golang-go"
    fi

    # Get missing packages
    local MISSING=()
    local PKG
    for PKG in $PACKAGES; do
        if ! dpkg-query -W -f='${db:Status-Status}\n' "$PKG" 2>/dev/null \
            | grep -qx installed; then
            MISSING+=("$PKG")
        fi
    done

    if [ ${#MISSING[@]} -eq 0 ]; then
        # All required packages are installed
        return
    fi

    echo -e "${YELLOW}The following packages may be required for building SHORK 486/586 and must be installed before proceeding:${RESET}"
    echo "${MISSING[*]}"
    echo -e "${YELLOW}You can allow this build script to install them, or quit if you wish to review and install them yourself.${RESET}"
    select CHOICE in "Install" "Quit"; do
        case $CHOICE in
            "Install")
                break ;;
            "Quit")
                echo -e "${RED}Exiting... Please review and install the packages manually.${RESET}"
                exit 1;;
            *)
        esac
    done

    sudo apt-get update
    sudo apt-get install -y $PACKAGES
    export PATH="$PATH:/usr/sbin:/sbin"
}

install_fedora_prerequisites()
{
    PACKAGES="${PKGS_RPM}"
    if $USE_GRUB; then
        PACKAGES+=" grub2-common grub2-pc"
    fi
    if $INCLUDE_MICRO; then
        PACKAGES+=" golang"
    fi

    # Get missing packages
    local MISSING=()
    local PKG
    for PKG in $PACKAGES; do
        if ! rpm -q --quiet --whatprovides "$PKG"; then
            MISSING+=("$PKG")
        fi
    done

    if [ ${#MISSING[@]} -eq 0 ]; then
        # All required packages are installed
        return
    fi

    echo -e "${YELLOW}The following packages may be required for building SHORK 486/586 and must be installed before proceeding:${RESET}"
    echo "${MISSING[*]}"
    echo -e "${YELLOW}You can allow this build script to install them, or quit if you wish to review and install them yourself.${RESET}"
    select CHOICE in "Install" "Quit"; do
        case $CHOICE in
            "Install")
                break ;;
            "Quit")
                echo -e "${RED}Exiting... Please review and install the packages manually.${RESET}"
                exit 1;;
            *)
        esac
    done

    sudo dnf -y --setopt=install_weak_deps=False install $PACKAGES || true
}

# Installs needed packages to host computer
get_prerequisites()
{
    if [ -z "$IN_DOCKER" ]; then
        if $IS_ARCH; then
            install_arch_prerequisites
        elif $IS_DEBIAN; then
            install_debian_prerequisites
        elif $IS_FEDORA; then
            install_fedora_prerequisites
        else
            echo -e "${YELLOW}Select host Linux distribution:${RESET}"
            select host in "Arch based" "Debian based" "Fedora based"; do
                case $host in
                    "Arch based")
                        install_arch_prerequisites
                        break ;;
                    "Debian based")
                        install_debian_prerequisites
                        break ;;
                    "Fedora based")
                        install_fedora_prerequisites
                        break ;;
                    *)
                esac
            done
        fi
    else
        # Skip if inside Docker as Dockerfile already installs prerequisites
        echo -e "${LIGHT_RED}Running inside Docker, skipping installing prerequisite packages...${RESET}"
    fi
}

# Checks host-based toolchain component versions and exits if one is too old
check_host_tc_versions()
{
    # Check for component existence
    if ! command -v meson >/dev/null 2>&1; then
        echo -e "${RED}ERROR: need Meson >= ${NEEDED_MESON} (none found)${RESET}"
        exit 1
    fi

    # Get component current version
    MESON_VER=$(meson --version 2>/dev/null)
    if [ -z "$MESON_VER" ]; then
        echo -e "${RED}ERROR: could not determine Meson version${RESET}"
        exit 1
    fi

    # Compare needed and current versions by sorting the vars and seeing
    # which is the lowest
    if [ "$(printf '%s\n%s\n' "$NEEDED_MESON" "$MESON_VER" | sort -V | \
        head -n1)" != "$NEEDED_MESON" ]; then
        echo -e "${RED}ERROR: need Meson >= ${NEEDED_MESON} (${MESON_VER} found)${RESET}"
        exit 1
    fi
}



######################################################
## Compiled software toolchains & prerequisites     ##
######################################################

# Download and extract BSD's queue.h from Alpine's aports
get_bsd_compat_headers()
{
    cd "${CURR_DIR}/build"

    if [ -f "${SYSROOT}/usr/include/sys/queue.h" ]; then
        echo -e "${LIGHT_RED}BSD queue.h already copied, skipping...${RESET}" >&2
        return
    fi

    # Download source
    if [ -d "aports" ]; then
        echo -e "${YELLOW}aports source already present, resetting & cleaning...${RESET}"
        cd "aports"
        git config --global --add safe.directory "${CURR_DIR}/build/aports"
        git reset --hard
        git clean -fdx
    else
        echo -e "${GREEN}Downloading aports...${RESET}"
        git clone --depth=1 --branch "v$APORTS_VER" "$APORTS_SRC"
        cd "aports"
    fi

    # Copy just queue.h
    mkdir -p "${SYSROOT}/usr/include/sys"
    cp -f "main/bsd-compat-headers/queue.h" \
        "${SYSROOT}/usr/include/sys/queue.h"
}

# Download and extract the required GCC+musl cross-compiler
get_musl_cross()
{
    cd "${CURR_DIR}/build"

    # Download cross
    if [ ! -f "${CROSS}.tgz" ]; then
        echo -e "${GREEN}Downloading ${CROSS}...${RESET}"
        wget_download "" "https://musl.cc/${CROSS}.tgz"
    fi

    # Look for SYSROOT path stamp to see if this project has changed
    # directories and thus SYSROOT needs regenerating
    if [ -d "${CROSS}" ]; then
        if [ ! -f "${CROSS}/.sysroot-path" ] ||
            [ "$(cat "${CROSS}/.sysroot-path")" != "${SYSROOT}" ]; then
            echo -e "${YELLOW}WARNING: existing toolchain was configured for a different path - regenerating...${RESET}"
            rm -rf "${CROSS}" 2>/dev/null || sudo rm -rf "${CROSS}"
        elif [ ! -f "${CROSS}/.target-arch" ] ||
            [ "$(cat "${CROSS}/.target-arch")" != "${TARGET_ARCH}" ]; then
            echo -e "${YELLOW}WARNING: existing toolchain was configured for a different target architecture - regenerating...${RESET}"
            rm -rf "${CROSS}" 2>/dev/null || sudo rm -rf "${CROSS}"
        fi
    fi

    # Extract cross
    if [ ! -d "${CROSS}" ]; then
        echo -e "${GREEN}Extracting ${CROSS}...${RESET}"
        tar xvf "${CROSS}.tgz"
        echo "${SYSROOT}" > "${CROSS}/.sysroot-path"
        echo "${TARGET_ARCH}" > "${CROSS}/.target-arch"
    fi

    # Fix libatomic.la was moved (etc.)
    find "${PREFIX}" -name '*.la' -print0 | while IFS= read -r -d '' la; do
        ACTUAL_DIR="$(dirname "$la")"
        sed -i "s#^libdir=.*#libdir='${ACTUAL_DIR}'#" "$la"
    done

    # We don't need a shared libatomic
    rm -f "${SYSROOT}/lib/libatomic.so"
    ln -sf libatomic.a "${SYSROOT}/lib/libatomic.so"

    # Needed for Rust build-std
    cp -f "${CURR_DIR}/compilation/libunwind.a" "${SYSROOT}/lib/libunwind.a"

    # Get Alpine's bsd-compat-headers
    get_bsd_compat_headers
}

# Download and compile gpm for ncurses mouse support
get_gpm()
{
    cd "${CURR_DIR}/build"

    # Skip if already compiled
    if [ "$INCLUDE_GPM" = true ] && [ -f "${DESTDIR}/usr/sbin/gpm" ] && [ -f "${PREFIX}/include/gpm.h" ]; then
        echo -e "${LIGHT_RED}gpm already compiled, skipping...${RESET}"
        return
    elif [ "$INCLUDE_GPM" = false ] && [ -f "${PREFIX}/include/gpm.h" ]; then
        echo -e "${LIGHT_RED}gpm already compiled, skipping...${RESET}"
        return
    fi

    # Download source
    if [ -d "gpm" ]; then
        echo -e "${YELLOW}gpm source already present, resetting & cleaning...${RESET}"
        cd "gpm"
        git config --global --add safe.directory "${CURR_DIR}/build/gpm"
        git reset --hard
        git clean -fdx
    else
        echo -e "${GREEN}Downloading gpm...${RESET}"
        git clone --branch "$GPM_VER" "$GPM_SRC"
        cd "gpm"
    fi

    patch -p1 < "${PATCHES_DIR}/gpm/1.20.7_static_posix_headers.patch"
    export ac_cv_path_emacs=no
    ./autogen.sh

    # Compile program
    echo -e "${GREEN}Compiling gpm...${RESET}"
    ./configure \
        --host="${HOST}" \
        --prefix=/usr \
        CC="${CC_STATIC}" \
        AR="${AR}" \
        AS="${AS}" \
        RANLIB="${RANLIB}" \
        STRIP="${STRIP}" \
        CFLAGS="${CFLAGS_NOPIE} -fcommon" \
        CPPFLAGS="-I${SYSROOT}/include -I${PREFIX}/include -DHAVE_FORKPTY" \
        LDFLAGS="-static -Wl,--gc-sections -s -L${PREFIX}/lib"
    make -j"$JOBS"
    if $INCLUDE_GPM; then
        make DESTDIR="$DESTDIR" install
    fi

    cp "${CURR_DIR}/build/gpm/src/headers/gpm.h" "${PREFIX}/include/gpm.h"
    cp "${CURR_DIR}/build/gpm/src/lib/libgpm.a" "${PREFIX}/lib/libgpm.a"
    fix_perms
}

# Download and compile ncurses
get_ncurses()
{
    cd "${CURR_DIR}/build"

    # Skip if already compiled
    if [ -f "${PREFIX}/lib/libncursesw.a" ]; then
        echo -e "${LIGHT_RED}ncurses already compiled, skipping...${RESET}"
    else
        echo -e "${GREEN}Downloading ncurses...${RESET}"
        DIR="ncurses-${NCURSES_VER}"
        ARC="${DIR}.tar.gz"
        URI="${NCURSES_SRC}/${ARC}"

        # Download source
        wget_download "" "$URI"

        # Extract source
        if [ -d $DIR ]; then
            echo -e "${YELLOW}ncurses' source archive is already present, re-extracting before proceeding...${RESET}"
            rm -rf $DIR
        fi
        tar xf $ARC
        cd "${DIR}"

        # Compile and install
        echo -e "${GREEN}Compiling ncurses...${RESET}"
        ./configure \
            --host="${HOST}" \
            --build=$(./config.guess) \
            --prefix="${PREFIX}" \
            --with-normal \
            --without-shared \
            --without-debug \
            --without-cxx \
            --without-ada \
            --enable-widec \
            --enable-pc-files \
            --without-dlsym \
            --enable-gpm \
            --with-gpm \
            --with-default-terminfo-dir=/usr/share/terminfo \
            --with-terminfo-dirs=/usr/share/terminfo \
            --with-pkg-config-libdir="${SYSROOT}/lib/pkgconfig" \
            CC="${CC_STATIC}" \
            CFLAGS="-fPIC" \
            CPPFLAGS="-D_XOPEN_SOURCE=600 -I${PREFIX}/include" \
            LDFLAGS="-static -L${PREFIX}/lib"
        make -j"$JOBS"
        make install.libs install.includes
    fi

    ln -sf "${PREFIX}/include/ncursesw/curses.h" "${PREFIX}/include/curses.h"
    ln -sf "${PREFIX}/include/ncursesw/ncurses.h" "${PREFIX}/include/ncurses.h"
    ln -sf "${PREFIX}/include/ncursesw/panel.h" "${PREFIX}/include/panel.h"
    ln -sf "${PREFIX}/include/ncursesw/menu.h" "${PREFIX}/include/menu.h"
    ln -sf "${PREFIX}/include/ncursesw/form.h" "${PREFIX}/include/form.h"
    ln -sf "${PREFIX}/include/ncursesw/term.h" "${PREFIX}/include/term.h"

    ln -sf "${PREFIX}/lib/libncursesw.a" "${PREFIX}/lib/libncurses.a"
    ln -sf "${PREFIX}/lib/libncursesw.a" "${PREFIX}/lib/libtinfo.a"
    ln -sf "${PREFIX}/lib/libncursesw.a" "${PREFIX}/lib/libcurses.a"
}

# Compile tic
get_tic()
{
    cd "${CURR_DIR}/build/ncurses-${NCURSES_VER}"

    # Skip if already compiled
    if [ -f "${DESTDIR}/usr/bin/tic" ]; then
        echo -e "${LIGHT_RED}tic already compiled, skipping...${RESET}"
        return
    fi

    # Compile and install
    echo -e "${GREEN}Compiling tic...${RESET}"
    ./configure \
        --host="${HOST}" \
        --prefix=/usr \
        --with-normal \
        --without-shared \
        --without-debug \
        --without-cxx \
        --enable-widec \
        CC="${CC_STATIC}" \
        CFLAGS="${CFLAGS_NOPIE}"
    make -C progs tic -j"$JOBS"
    install -D progs/tic "${DESTDIR}/usr/bin/tic"
}

# Download and compile Brotli
get_brotli()
{
    cd "${CURR_DIR}/build"

    # Skip if already compiled
    if [ -f "$SYSROOT/usr/lib/libbrotlicommon.a" ]; then
        echo -e "${LIGHT_RED}Brotli already compiled, skipping...${RESET}"
        return
    fi

    # Download source
    if [ -d brotli ]; then
        echo -e "${YELLOW}Brotli source already present, resetting...${RESET}"
        cd brotli
        git config --global --add safe.directory "${CURR_DIR}"/build/brotli
        git reset --hard
        git clean -fdx
    else
        echo -e "${GREEN}Downloading Brotli...${RESET}"
        git clone --depth=1 --branch "v$BROTLI_VER" "$BROTLI_SRC"
        cd brotli
    fi

    # Compile and install
    echo -e "${GREEN}Compiling Brotli...${RESET}"
    cmake -B build -S . \
        -DCMAKE_SYSTEM_NAME=Linux \
        -DCMAKE_SYSTEM_PROCESSOR=x86 \
        -DCMAKE_C_COMPILER="${CC_STATIC}" \
        -DCMAKE_AR="${AR}" \
        -DCMAKE_RANLIB="${RANLIB}" \
        -DCMAKE_STRIP="${STRIP}" \
        -DCMAKE_C_FLAGS="-Os -march=${ARCH}" \
        -DCMAKE_BUILD_TYPE=MinSizeRel \
        -DCMAKE_INSTALL_PREFIX="${SYSROOT}/usr" \
        -DBUILD_SHARED_LIBS=OFF \
        -DBROTLI_DISABLE_TESTS=ON
    cmake --build build -j"$JOBS"
    cmake --install build --prefix "${SYSROOT}/usr"
}

# Download and compile c-ares 
get_cares()
{
    cd "${CURR_DIR}/build"

    # Skip if already compiled
    if [ -f "$SYSROOT/usr/lib/libcares.a" ]; then
        echo -e "${LIGHT_RED}c-ares already compiled, skipping...${RESET}"
        return
    fi

    # Download source
    if [ -d c-ares ]; then
        echo -e "${YELLOW}c-ares source already present, resetting...${RESET}"
        cd c-ares
        git config --global --add safe.directory "${CURR_DIR}"/build/c-ares
        git reset --hard
        git clean -fdx
    else
        echo -e "${GREEN}Downloading c-ares...${RESET}"
        git clone --depth=1 --branch "v$CARES_VER" "$CARES_SRC"
        cd c-ares
    fi

    autoreconf -fi

    # Compile and install
    echo -e "${GREEN}Compiling c-ares...${RESET}"
    ./configure \
        --host="$HOST" \
        --prefix="${SYSROOT}/usr" \
        --enable-static \
        --disable-shared \
        CC="$CC_STATIC" \
        AR="$AR" \
        RANLIB="$RANLIB" \
        CFLAGS="${CFLAGS_NOPIE}" \
        LDFLAGS="-static -L${SYSROOT}/lib"
    make -j"$JOBS"
    make install
}

# Download and compile cURL
get_curl()
{
    cd "${CURR_DIR}/build"

    # Skip if already compiled
    if [ ! -f "$SYSROOT/lib/libcurl.a" ]; then
        echo -e "${GREEN}Downloading cURL...${RESET}"
        
        CURL="curl-${CURL_VER}"
        CURL_ARC="${CURL}.tar.xz"
        CURL_URI="${CURL_SRC}/${CURL_ARC}"

        # Download source
        wget_download "" "$CURL_URI"

        # Extract source
        if [ -d $CURL ]; then
            echo -e "${YELLOW}cURL's source archive is already present, re-extracting before proceeding...${RESET}"
            sudo rm -rf $CURL
        fi
        tar xf $CURL_ARC
        cd $CURL

        # Compile and install
        echo -e "${GREEN}Compiling cURL...${RESET}"
        CPPFLAGS="-I$SYSROOT/include" \
        LDFLAGS="-L$SYSROOT/lib -static" \
        LIBS="-lssl -lcrypto -lpthread -ldl -latomic" \
        CC="${CC_STATIC}" \
        CFLAGS="${CFLAGS_NOPIE}" \
        ./configure \
            --build="$(gcc -dumpmachine)" \
            --host="${HOST}" \
            --prefix="$SYSROOT" \
            --with-openssl="$SYSROOT" \
            --with-ca-bundle=/etc/ssl/cert.pem \
            --without-libpsl \
            --without-libidn2 \
            --without-brotli \
            --without-zstd \
            --disable-shared
        make -j"$JOBS" LDFLAGS="${LDFLAGS_COMMON}"
        echo -e "${GREEN}Installing cURL for toolchain...${RESET}"
        make install
    else
        echo -e "${LIGHT_RED}cURL already compiled, skipping...${RESET}"
    fi

    if $INCLUDE_CURL && [ ! -f "${DESTDIR}/usr/bin/curl" ]; then
        echo -e "${GREEN}Installing cURL for system...${RESET}"
        install -D -m 755 "$SYSROOT/bin/curl" "${DESTDIR}/usr/bin/curl"
    fi
}

# Download and compile GNU Binutils and GCC for Go
get_gccgo()
{
    cd "${CURR_DIR}/build"

    TARGET=i486-linux-gnu
    GCCGO_PREFIX="${CURR_DIR}/build/i486-gccgo"
    GCCGO_SYSROOT="$GCCGO_PREFIX/$TARGET"

    if [ -f "$GCCGO_PREFIX/bin/${TARGET}-gccgo" ]; then
        echo -e "${LIGHT_RED}i486 gccgo toolchain already built, skipping...${RESET}"
        return
    fi

    mkdir -p "$GCCGO_PREFIX"
    export PATH="$GCCGO_PREFIX/bin:$PATH"



    # Download GNU Binutils source
    echo -e "${GREEN}Downloading GNU Binutils...${RESET}"
    BINUTILS_TEST_DIR="binutils-${BINUTILS_TEST_VER}"
    ARC="${BINUTILS_TEST_DIR}.tar.xz"
    URI="${BINUTILS_TEST_SRC}/${ARC}"
    wget_download "" "$URI"

    # Extract GNU Binutils source
    if [ -d $BINUTILS_TEST_DIR ]; then
        echo -e "${YELLOW}GNU Binutils' source archive is already present, re-extracting before proceeding...${RESET}"
        rm -rf $BINUTILS_TEST_DIR
    fi
    tar xf $ARC
    cd $BINUTILS_TEST_DIR

    # Compile and install GNU Binutils
    echo -e "${GREEN}Compiling GNU Binutils...${RESET}"
    CFLAGS="-m32 -march=i486 -mtune=i486 -mno-sse -mno-mmx -mno-sse2 -O2" \
    CXXFLAGS="-m32 -march=i486 -mtune=i486 -mno-sse -mno-mmx -mno-sse2 -O2" \
    ./configure \
        --target=$TARGET \
        --prefix="$GCCGO_PREFIX" \
        --with-sysroot="$GCCGO_SYSROOT" \
        --disable-multilib
    make -j"$JOBS"
    make install
    cd "${CURR_DIR}/build"



    # Install Linux kernel headers
    echo -e "${GREEN}Installing Linux kernel headers...${RESET}"
    if [ ! -d "${CURR_DIR}/build/linux" ]; then
        echo -e "${RED}ERROR: Linux kernel source not found - compile the kernel first${RESET}"
        return 1
    fi
    cd "${CURR_DIR}/build/linux"
    make ARCH=x86 INSTALL_HDR_PATH="$GCCGO_SYSROOT"/usr headers_install
    cd "${CURR_DIR}/build"



    # Download GCC source
    echo -e "${GREEN}Downloading GCC...${RESET}"
    GCC_DIR="gcc-${GCCGO_VER}"
    ARC="${GCC_DIR}.tar.xz"
    URI="${GCCGO_SRC}/${GCC_DIR}/${ARC}"
    wget_download "" "$URI"

    # Extract GCC source
    if [ -d $GCC_DIR ]; then
        echo -e "${YELLOW}GCC's source archive is already present, re-extracting before proceeding...${RESET}"
        rm -rf $GCC_DIR
    fi
    tar xf $ARC
    cd $GCC_DIR

    # Download GCC prerequisites
    echo -e "${GREEN}Downloading GCC prerequisites...${RESET}"
    ./contrib/download_prerequisites
    cd "${CURR_DIR}/build"



    # Compile GCC for C
    echo -e "${GREEN}Compiling GCC for C...${RESET}"
    mkdir -p $GCC_DIR/build-c
    cd $GCC_DIR/build-c
    CFLAGS="-m32 -march=i486 -mtune=i486 -mno-sse -mno-mmx -mno-sse2 -O2" \
    CXXFLAGS="-m32 -march=i486 -mtune=i486 -mno-sse -mno-mmx -mno-sse2 -O2" \
    ../configure \
        --target=$TARGET \
        --prefix="$GCCGO_PREFIX" \
        --with-sysroot="$GCCGO_SYSROOT" \
        --with-arch=i486 \
        --with-tune=i486 \
        --disable-multilib \
        --enable-languages=c \
        --without-headers \
        --disable-shared \
        --disable-threads \
        --disable-libgcov
    make -j"$JOBS" all-gcc
    make install-gcc
    cd "${CURR_DIR}/build"



    # Install glibc source
    echo -e "${GREEN}Downloading glibc...${RESET}"
    GLIBC_DIR="glibc-${GLIBC_VER}"
    ARC="${GLIBC_DIR}.tar.xz"
    URI="${GLIBC_SRC}/${ARC}"
    wget_download "" "$URI"

    # Extract glibc source
    if [ -d $GLIBC_DIR ]; then
        echo -e "${YELLOW}glibc's source archive is already present, re-extracting before proceeding...${RESET}"
        rm -rf $GLIBC_DIR
    fi
    tar xf $ARC

    # Install glibc headers
    echo -e "${GREEN}Installing glibc headers...${RESET}"
    mkdir -p $GLIBC_DIR/build
    cd $GLIBC_DIR/build
    CC="$GCCGO_PREFIX/bin/$TARGET-gcc" \
    AR="$GCCGO_PREFIX/bin/$TARGET-ar" \
    RANLIB="$GCCGO_PREFIX/bin/$TARGET-ranlib" \
    CFLAGS="-m32 -march=i486 -mtune=i486 -mno-sse -mno-mmx -mno-sse2 -O2" \
    CXXFLAGS="-m32 -march=i486 -mtune=i486 -mno-sse -mno-mmx -mno-sse2 -O2" \
    ../configure \
        --prefix=/usr \
        --host=$TARGET \
        --target=$TARGET \
        --with-headers="$GCCGO_SYSROOT"/usr/include \
        --disable-multilib \
        --disable-shared
    make install-headers install_root="$GCCGO_SYSROOT"
    mkdir -p "$GCCGO_SYSROOT"/usr/lib
    touch "$GCCGO_SYSROOT"/usr/include/gnu/stubs.h
    cd "${CURR_DIR}/build"



    # Compile GCC for C, C++ and Go
    echo -e "${GREEN}Compiling GCC for C, C++ and Go...${RESET}"
    mkdir -p $GCC_DIR/build-go
    cd $GCC_DIR/build-go
    CFLAGS="-m32 -march=i486 -mtune=i486 -mno-sse -mno-mmx -mno-sse2 -O2" \
    CXXFLAGS="-m32 -march=i486 -mtune=i486 -mno-sse -mno-mmx -mno-sse2 -O2" \
    ../configure \
        --target=$TARGET \
        --prefix="$GCCGO_PREFIX" \
        --with-sysroot="$GCCGO_SYSROOT" \
        --with-arch=i486 \
        --with-tune=i486 \
        --disable-multilib \
        --enable-languages=go \
        --disable-bootstrap
    make -j"$JOBS" all-gcc
    make install-gcc
    cd "${CURR_DIR}/build"
}

# Download and compile GLib
get_glib()
{
    cd "${CURR_DIR}/build"

    # Skip if already compiled
    if [ -f "$SYSROOT/usr/lib/libglib-2.0.a" ]; then
        echo -e "${LIGHT_RED}GLib already compiled, skipping...${RESET}"
        return
    fi

    echo -e "${GREEN}Downloading GLib...${RESET}"
    DIR="glib-${GLIB_VER}"
    ARC="${DIR}.tar.xz"
    URI="${GLIB_SRC}/${GLIB_DIST}/${ARC}"

    # Download source
    wget_download "" "$URI"

    # Extract source
    if [ -d $DIR ]; then
        echo -e "${YELLOW}GLib's source archive is already present, re-extracting before proceeding...${RESET}"
        rm -rf $DIR
    fi
    tar xf $ARC
    cd $DIR

    copy_config "${CURR_DIR}/compilation/meson-cross.ini" "${CURR_DIR}/build/${DIR}/meson-cross.ini"
    export PKG_CONFIG_LIBDIR="${SYSROOT}/usr/lib/pkgconfig"
    export PKG_CONFIG_PATH="${SYSROOT}/usr/lib/pkgconfig"
    export PKG_CONFIG_SYSROOT_DIR="${SYSROOT}"

    # Compile and install
    echo -e "${GREEN}Compiling GLib...${RESET}"
    meson setup _build \
        --prefix="${SYSROOT}/usr" \
        --cross-file meson-cross.ini \
        --default-library=static \
        -Dtests=false \
        -Dintrospection=disabled \
        -Dman-pages=disabled \
        -Dselinux=disabled \
        -Dlibelf=disabled \
        -Dsysprof=disabled
    ninja -C _build
    ninja -C _build install
}

# Download and compile GMP
get_gmp()
{
    cd "${CURR_DIR}/build"

    # Skip if already compiled
    if [ -f "$SYSROOT/usr/lib/libgmp.a" ]; then
        echo -e "${LIGHT_RED}GMP already compiled, skipping...${RESET}"
        return
    fi

    echo -e "${GREEN}Downloading GMP...${RESET}"
    DIR="gmp-${GMP_VER}"
    ARC="${DIR}.tar.xz"

    # Download source
    wget_download "" "${GMP_SRC_1}/${ARC}" "${GMP_SRC_2}/${ARC}"

    # Extract source
    if [ -d $DIR ]; then
        echo -e "${YELLOW}GMP's source archive is already present, re-extracting before proceeding...${RESET}"
        rm -rf $DIR
    fi
    tar xf $ARC
    cd $DIR

    # Compile and install
    echo -e "${GREEN}Compiling GMP...${RESET}"
    ./configure \
        --host="$HOST" \
        --prefix="${SYSROOT}/usr" \
        --enable-static \
        --disable-shared \
        CC="$CC_STATIC" \
        AR="$AR" \
        RANLIB="$RANLIB" \
        CFLAGS="${CFLAGS_NOPIE}" \
        LDFLAGS="-static -L${SYSROOT}/lib"
    make -j"$JOBS"
    make install
}

# Download and compile GnuTLS
get_gnutls()
{
    cd "${CURR_DIR}/build"

    # Skip if already compiled
    if [ -f "$SYSROOT/usr/lib/libgnutls.a" ]; then
        echo -e "${LIGHT_RED}GnuTLS already compiled, skipping...${RESET}"
        return
    fi

    echo -e "${GREEN}Downloading GnuTLS...${RESET}"
    DIR="gnutls-${GNUTLS_VER}"
    ARC="${DIR}.tar.xz"
    URI="${GNUTLS_SRC}/${GNUTLS_DIST}/${ARC}"

    # Download source
    wget_download "" "$URI"

    # Extract source
    if [ -d $DIR ]; then
        echo -e "${YELLOW}GnuTLS' source archive is already present, re-extracting before proceeding...${RESET}"
        rm -rf $DIR
    fi
    tar xf $ARC
    cd $DIR

    export PKG_CONFIG_PATH=""
    export PKG_CONFIG_LIBDIR="${SYSROOT}/usr/lib/pkgconfig:${SYSROOT}/usr/share/pkgconfig"
    export PKG_CONFIG_SYSROOT_DIR="${SYSROOT}"
    export PKG_CONFIG="pkg-config --static"

    # Compile and install
    echo -e "${GREEN}Compiling GnuTLS...${RESET}"
    ./configure \
        --host="$HOST" \
        --prefix="${SYSROOT}/usr" \
        --enable-static \
        --disable-shared \
        --without-p11-kit \
        CC="$CC_STATIC" \
        AR="$AR" \
        RANLIB="$RANLIB" \
        CFLAGS="${CFLAGS_NOPIE}" \
        LDFLAGS="-static -L${SYSROOT}/lib -L${SYSROOT}/usr/lib"
    make -j"$JOBS"
    make install
}

# Download and compile loadkeys
get_kbd()
{
    cd "${CURR_DIR}"/build

    # Look for SYSROOT path stamp to see if this project has changed
    # directories and thus kbd needs recompiling
    if [ -d "kbd" ]; then
        if [ ! -f "kbd/.sysroot-path" ] ||
            [ "$(cat "kbd/.sysroot-path")" != "${SYSROOT}" ]; then
            echo -e "${YELLOW}WARNING: existing kbd was configured for a different path - rebuilding...${RESET}"
            rm -rf "kbd"
        fi
    fi

    # Skip if already compiled
    if [ -f "${CURR_DIR}/build/kbd/src/loadkeys" ]; then
        echo -e "${LIGHT_RED}loadkeys already compiled, skipping...${RESET}"
        return
    fi

    # Download source
    if [ ! -d "kbd" ]; then
        echo -e "${GREEN}Downloading kbd...${RESET}"
        git clone --branch "v$KBD_VER" "$KBD_SRC"
        git config --global --add safe.directory "${CURR_DIR}/build/kbd"
        echo "${SYSROOT}" > "kbd/.sysroot-path"
    fi
    cd "kbd"

    # Compile loadkeys
    echo -e "${GREEN}Compiling loadkeys...${RESET}"
    ./autogen.sh
    ./configure \
        --disable-nls \
        --disable-vlock \
        --disable-tests
    make -j"$(nproc)" -C src
}

# Download and compile Kerberos
get_krb5()
{
    cd "${CURR_DIR}/build"

    # Skip if already compiled
    if [ -f "$SYSROOT/usr/lib/libkrb5.a" ]; then
        echo -e "${LIGHT_RED}Kerberos already compiled, skipping...${RESET}"
        return
    fi

    echo -e "${GREEN}Downloading Kerberos...${RESET}"
    DIR="krb5-${KRB5_VER}"
    ARC="${DIR}.tar.gz"
    URI="${KRB5_SRC}/${KRB5_DIST}/${ARC}"

    # Download source
    wget_download "" "$URI"

    # Extract source
    if [ -d $DIR ]; then
        echo -e "${YELLOW}Kerberos' source archive is already present, re-extracting before proceeding...${RESET}"
        rm -rf $DIR
    fi
    tar xf $ARC
    cd "${DIR}/src"

    # Compile and install
    echo -e "${GREEN}Compiling Kerberos...${RESET}"
    ./configure \
        --host="$HOST" \
        --prefix="${SYSROOT}/usr" \
        --enable-static \
        --disable-shared \
        --without-tcl \
        --without-ldap \
        CC="$CC_STATIC" \
        AR="$AR" \
        RANLIB="$RANLIB" \
        CFLAGS="${CFLAGS_NOPIE}" \
        LDFLAGS="-static -L${SYSROOT}/lib"
    make -j"$JOBS"
    make install

    sed -i '/# linking, we would output "-lkrb5support \$LIBS \$DL_LIB" here\./a\    lib_flags="$lib_flags -lkrb5support $LIBS $DL_LIB"' "${SYSROOT}/usr/bin/krb5-config"
}

# Download and compile ICU
get_icu()
{
    cd "${CURR_DIR}/build"

    # Skip if already compiled
    if [ -f "${SYSROOT}/usr/lib/libicuuc.a" ] &&
       [ -f "${SYSROOT}/usr/lib/libicui18n.a" ] &&
       [ -f "${SYSROOT}/usr/lib/libicudata.a" ]; then
        echo -e "${LIGHT_RED}ICU already compiled, skipping...${RESET}"
        return
    fi

    echo -e "${GREEN}Downloading ICU...${RESET}"
    ARC="icu4c-${ICU_VER}-sources.tgz"
    URI="${ICU_SRC}/release-${ICU_VER}/${ARC}"

    # Download source
    wget_download "" "$URI"

    # Extract source
    if [ -d icu ]; then
        echo -e "${YELLOW}ICU's source archive is already present, re-extracting before proceeding...${RESET}"
        rm -rf icu
    fi
    tar xf $ARC
    cd icu/source

    # Compile and install native version
    NATIVE_DIR="${CURR_DIR}/build/icu-${ICU_VER}-native"
    if [ ! -x "${NATIVE_DIR}/bin/icupkg" ]; then
        mkdir -p "$NATIVE_DIR"
        (
            cd "$NATIVE_DIR"
            echo -e "${GREEN}Compiling ICU (native)...${RESET}"
            env CC=gcc CXX=g++ CFLAGS= CXXFLAGS= CPPFLAGS= LDFLAGS= LIBS= \
            "${CURR_DIR}/build/icu/source/configure" \
                --disable-tests \
                --disable-samples \
                --disable-extras
            make -j"$JOBS"
        )
    fi

    # Compile and install $ARCH version
    echo -e "${GREEN}Compiling ICU ($ARCH)...${RESET}"
    mkdir -p cross
    cd cross
    ../configure \
        --build="$(gcc -dumpmachine)" \
        --host="$HOST" \
        --prefix="${SYSROOT}/usr" \
        --with-cross-build="$NATIVE_DIR" \
        --enable-static \
        --disable-shared \
        --with-data-packaging=static \
        --disable-tools \
        --disable-extras \
        --disable-icuio \
        --disable-tests \
        --disable-samples \
        CC="$CC_STATIC" \
        CXX="$CXX_STATIC" \
        AR="$AR" \
        RANLIB="$RANLIB" \
        CFLAGS="${CFLAGS_NOPIE} -ffunction-sections -fdata-sections" \
        CXXFLAGS="${CFLAGS_NOPIE} -ffunction-sections -fdata-sections" \
        LDFLAGS="-static -L${SYSROOT}/usr/lib"
    make -j"$JOBS"
    make install
}

# Download and compile inih
get_inih()
{
    cd "${CURR_DIR}/build"

    # Skip if already compiled
    if [ -f "${SYSROOT}/usr/lib/libinih.a" ]; then
        echo -e "${LIGHT_RED}inih already compiled, skipping...${RESET}"
        return
    fi

    # Download source
    if [ -d inih ]; then
        echo -e "${YELLOW}inih source already present, resetting...${RESET}"
        cd inih
        git config --global --add safe.directory "${CURR_DIR}"/build/inih
        git reset --hard
        git clean -fdx
    else
        echo -e "${GREEN}Downloading inih...${RESET}"
        git clone --depth=1 --branch "$INIH_VER" "$INIH_SRC"
        cd inih
    fi

    # Compile and install
    echo -e "${GREEN}Compiling inih...${RESET}"
    $CC_STATIC \
        $CFLAGS_NOPIE -ffunction-sections -fdata-sections -c ini.c -o ini.o
    $AR rcs libinih.a ini.o
    $RANLIB libinih.a
    mkdir -p "${SYSROOT}/usr/lib/pkgconfig" "${SYSROOT}/usr/include"
    cp libinih.a "${SYSROOT}/usr/lib/"
    cp ini.h "${SYSROOT}/usr/include/"
    copy_config "${CURR_DIR}/configs/inih.pc" \
        "${SYSROOT}/usr/lib/pkgconfig/inih.pc" "$INIH_VER"
}

# Download and compile libao
get_libao()
{
    cd "${CURR_DIR}/build"

    # Skip if already compiled
    if [ -f "$SYSROOT/usr/lib/libao.a" ]; then
        echo -e "${LIGHT_RED}libao already compiled, skipping...${RESET}"
        return
    fi

    # Download source
    if [ -d libao ]; then
        echo -e "${YELLOW}libao source already present, resetting...${RESET}"
        cd libao
        git config --global --add safe.directory "${CURR_DIR}"/build/libao
        git reset --hard
        git clean -fdx
    else
        echo -e "${GREEN}Downloading libao...${RESET}"
        git clone $LIBAO_SRC
        cd libao
        git checkout $LIBAO_VER
    fi

    # Compile and install
    echo -e "${GREEN}Compiling libao...${RESET}"
    ./autogen.sh
    ./configure \
        --host="$HOST" \
        --build=x86_64-linux-gnu \
        --prefix="${SYSROOT}/usr" \
        --disable-shared \
        --enable-static \
        --disable-alsa \
        --disable-esd \
        --disable-arts \
        --disable-pulse \
        AR="$AR" \
        CC="$CC" \
        RANLIB="$RANLIB" \
        CPPFLAGS="-I$SYSROOT/usr/include" \
        CFLAGS="${CFLAGS_NOPIE}" \
        LDFLAGS="-L$SYSROOT/usr/lib"
    make -j"$JOBS"
    make install

    # FOLLOWING NO LONGER NEEDED SINCE MPG321 PATCHES OUT REAL LIBAO USAGE
    #mkdir -p "${DESTDIR}"/lib
    #mkdir -p "${DESTDIR}"/usr/lib/ao/plugins-4/
    #cp $SYSROOT/lib/libc.so "${DESTDIR}"/lib/
    #cp $SYSROOT/usr/lib/libao.so* "${DESTDIR}"/usr/lib/
    #cp $SYSROOT/usr/lib/ao/plugins-4/liboss.so "${DESTDIR}"/usr/lib/ao/plugins-4/
    #ln -sf libc.so "${DESTDIR}"/lib/ld-musl-i386.so.1
}

# Download and compile libassuan
get_libassuan()
{
    cd "${CURR_DIR}/build"

    # Skip if already compiled
    if [ -f "$SYSROOT/usr/lib/libassuan.a" ]; then
        echo -e "${LIGHT_RED}libassuan already compiled, skipping...${RESET}"
        return
    fi

    echo -e "${GREEN}Downloading libassuan...${RESET}"
    DIR="libassuan-${LIBASSUAN_VER}"
    ARC="${DIR}.tar.bz2"
    URI="${LIBASSUAN_SRC}/${ARC}"

    # Download source
    wget_download "" "$URI"

    # Extract source
    if [ -d $DIR ]; then
        echo -e "${YELLOW}libassuan's source archive is already present, re-extracting before proceeding...${RESET}"
        rm -rf $DIR
    fi
    tar xjf $ARC
    cd $DIR

    # Compile and install
    echo -e "${GREEN}Compiling libassuan...${RESET}"
    ./configure \
        --host="${CROSS_ARCH}"-linux-musl \
        --prefix="${SYSROOT}/usr" \
        --enable-static \
        --disable-shared \
        CC="${CC_STATIC}" \
        CXX="${CXX_STATIC}" \
        AR="${AR}" \
        LD="${LD}" \
        RANLIB="${RANLIB}" \
        GPG_ERROR_CONFIG="${SYSROOT}/usr/bin/gpg-error-config" \
        GPGRT_CONFIG="${SYSROOT}/usr/bin/gpgrt-config" \
        CFLAGS="${CFLAGS_NOPIE}" \
        LDFLAGS="-static -static-libgcc -no-pie -Wl,-static -L${PREFIX}/lib -L${SYSROOT}/lib -L${SYSROOT}/usr/lib" \
        LIBS="-lgcc"
    make -j"$JOBS"
    make install
}

# Download and compile libb64
get_libb64()
{
    cd "${CURR_DIR}/build"

    # Skip if already compiled
    if [ -f "$SYSROOT/usr/lib/libb64.a" ]; then
        echo -e "${LIGHT_RED}libb64 already compiled, skipping...${RESET}"
        return
    fi

    # Download source
    if [ -d libb64 ]; then
        echo -e "${YELLOW}libb64 source already present, resetting...${RESET}"
        cd libb64
        git config --global --add safe.directory "${CURR_DIR}"/build/libb64
        git reset --hard
        git clean -fdx
    else
        echo -e "${GREEN}Downloading libb64...${RESET}"
        git clone --depth=1 --branch "v$LIBB64_VER" "$LIBB64_SRC"
        cd libb64
    fi

    # libb64 2.0.0.1 has "#elseif" (invalid) in ccommon.h, so the preprocessor
    # always falls through to its own "typedef unsigned long size_t", which
    # conflicts with musl's size_t
    sed -i 's/#elseif/#elif/' include/b64/ccommon.h

    # Compile and install
    echo -e "${GREEN}Compiling libb64...${RESET}"
    $CC_STATIC $CFLAGS_NOPIE -Iinclude -c src/cencode.c -o cencode.o
    $CC_STATIC $CFLAGS_NOPIE -Iinclude -c src/cdecode.c -o cdecode.o
    $AR rcs libb64.a cencode.o cdecode.o
    $RANLIB libb64.a
    mkdir -p "${SYSROOT}/usr/lib" "${SYSROOT}/usr/include/b64"
    cp libb64.a "${SYSROOT}/usr/lib/"
    cp include/b64/*.h "${SYSROOT}/usr/include/b64/"
}

# Download and compile util-linux for libblkid
get_libblkid()
{
    mkdir -p "${CURR_DIR}/build/libblkid"
    cd "${CURR_DIR}/build/libblkid"

    # Skip if already compiled
    if [ -f "${SYSROOT}/usr/lib/libblkid.a" ] &&
       [ -f "${SYSROOT}/usr/include/blkid/blkid.h" ]; then
        echo -e "${LIGHT_RED}util-linux for libblkid already compiled, skipping...${RESET}"
        return
    fi

    # Download source
    if [ -d util-linux ]; then
        echo -e "${YELLOW}util-linux for libblkid source already present, resetting...${RESET}"
        cd util-linux
        git config --global --add safe.directory "${CURR_DIR}"/build/libblkid/util-linux
        git reset --hard
        git clean -fdx
    else
        echo -e "${GREEN}Downloading util-linux for libblkid...${RESET}"
        git clone --depth=1 --branch v$UTIL_LINUX_VER $UTIL_LINUX_SRC
        cd util-linux
    fi

    # Compile and install
    echo -e "${GREEN}Compiling util-linux for libblkid...${RESET}"
    ./autogen.sh
    ./configure \
        --host="${HOST}" \
        --prefix="${SYSROOT}/usr" \
        --disable-all-programs \
        --enable-libblkid \
        --enable-libuuid \
        --disable-shared \
        --enable-static \
        --without-python \
        --disable-nls \
        CC="${CC_STATIC}" \
        CFLAGS="${CFLAGS_NOPIE}" \
        CPPFLAGS="-I${PREFIX}/include" \
        LDFLAGS="-L${PREFIX}/lib -static" \
        PKG_CONFIG_PATH="${PREFIX}/lib/pkgconfig"
    make TINFO_LIBS="" -j"$JOBS"
    make install
}

# Download and compile libcap
get_libcap()
{
    cd "${CURR_DIR}/build"

    # Skip if already compiled
    if [ -f "$SYSROOT/usr/lib/libcap.a" ]; then
        echo -e "${LIGHT_RED}libcap already compiled, skipping...${RESET}"
        return
    fi

    # Download source
    if [ -d libcap ]; then
        echo -e "${YELLOW}libcap source already present, resetting...${RESET}"
        cd libcap
        git config --global --add safe.directory "${CURR_DIR}"/build/libcap
        git reset --hard
        git clean -fdx
    else
        echo -e "${GREEN}Downloading libcap...${RESET}"
        git clone --depth=1 --branch "v$LIBCAP_VER" "$LIBCAP_SRC"
        cd libcap
    fi

    # Compile and install
    echo -e "${GREEN}Compiling libcap...${RESET}"
    make -j"$JOBS" \
        CC="${CC_STATIC}" \
        AR="${AR}" \
        RANLIB="${RANLIB}" \
        CFLAGS="${CFLAGS_NOPIE}" \
        BUILD_CC=cc \
        lib=lib \
        SHARED=no \
        -C libcap
    make \
        DESTDIR="${SYSROOT}" \
        prefix=/usr \
        lib=lib \
        SHARED=no \
        -C libcap \
        install
}

# Download and compile libedit
get_libedit()
{
    cd "${CURR_DIR}/build"

    # Skip if already compiled
    if [ -f "${SYSROOT}/usr/lib/libedit.a" ]; then
        echo -e "${LIGHT_RED}libedit already compiled, skipping...${RESET}"
        return
    fi

    echo -e "${GREEN}Downloading libedit...${RESET}"
    DIR="libedit-${LIBEDIT_VER}"
    ARC="${DIR}.tar.gz"

    # Download source
    wget_download "" "${LIBEDIT_SRC_1}/${ARC}" \
        "${LIBEDIT_SRC_2}/libedit-${LIBEDIT_DIST}/${ARC}"

    # Extract source
    if [ -d $DIR ]; then
        echo -e "${YELLOW}libedit's source archive is already present, re-extracting before proceeding...${RESET}"
        rm -rf $DIR
    fi
    tar xf $ARC
    cd $DIR

    # Compile and install
    echo -e "${GREEN}Compiling libedit...${RESET}"
    ./configure \
        --host="$HOST" \
        --prefix="${SYSROOT}/usr" \
        --enable-static \
        --disable-shared \
        --disable-examples \
        CC="$CC_STATIC" \
        AR="$AR" \
        RANLIB="$RANLIB" \
        CFLAGS="${CFLAGS_NOPIE} -ffunction-sections -fdata-sections" \
        CPPFLAGS="-I${PREFIX}/include -I${PREFIX}/include/ncursesw" \
        LDFLAGS="-static -L${PREFIX}/lib -L${SYSROOT}/usr/lib" \
        LIBS="-lncursesw"
    make -j"$JOBS"
    make install
}

# Download and compile libevent
get_libevent()
{
    cd "${CURR_DIR}/build"

    # Skip if already compiled
    if [ -f "${PREFIX}/lib/libevent.a" ]; then
        echo -e "${LIGHT_RED}libevent already compiled, skipping...${RESET}"
        return
    fi

    # Download source
    if [ -d libevent ]; then
        echo -e "${YELLOW}libevent source already present, resetting...${RESET}"
        cd libevent
        git config --global --add safe.directory "${CURR_DIR}"/build/libevent
        git reset --hard
        git clean -fdx
    else
        echo -e "${GREEN}Downloading libevent...${RESET}"
        git clone --branch ${LIBEVENT_VER} $LIBEVENT_SRC
        cd libevent
    fi

    # Compile and install
    echo -e "${GREEN}Compiling libevent...${RESET}"
    ./autogen.sh
    ./configure --host="${HOST}" --prefix="${PREFIX}" --disable-shared  --enable-static --disable-samples --disable-openssl CC="${CC}"
    make -j"$JOBS"
    make install
}

# Download and compile libext2fs and libcom_err
get_libext2fs_libcom_err()
{
    cd "${CURR_DIR}/build"

    # Skip if already compiled
    if [ -f "${SYSROOT}/usr/lib/libext2fs.a" ] &&
       [ -f "${SYSROOT}/usr/lib/libcom_err.a" ]; then
        echo -e "${LIGHT_RED}libext2fs and libcom_err libraries already compiled, skipping...${RESET}"
        return
    fi

    echo -e "${GREEN}Downloading e2fsprogs...${RESET}"

    # Download source
    DIR="e2fsprogs-${E2FSPROGS_VER}"
    ARC="${DIR}.tar.xz"
    wget_download "" "${E2FSPROGS_SRC}/v${E2FSPROGS_VER}/${ARC}"

    # Extract source
    if [ -d $DIR ]; then
        echo -e "${YELLOW}e2fsprogs' source archive is already present, re-extracting before proceeding...${RESET}"
        rm -rf $DIR
    fi
    tar xf $ARC
    cd $DIR

    # Compile and install
    echo -e "${GREEN}Compiling libext2fs and libcom_err...${RESET}"
    ./configure \
        --build="$("${HOST_CC}" -dumpmachine)" \
        --host="$HOST" \
        --prefix="${SYSROOT}/usr" \
        --disable-nls \
        --disable-libuuid \
        --disable-libblkid \
        --disable-fuse2fs \
        --disable-uuidd \
        --disable-debugfs \
        --disable-imager \
        --disable-resizer \
        --disable-defrag \
        BUILD_CC="${HOST_CC}" \
        BUILD_CFLAGS=-O2 \
        BUILD_LDFLAGS= \
        CC="$CC_STATIC" \
        AR="$AR" \
        RANLIB="$RANLIB" \
        CFLAGS="${CFLAGS_NOPIE} -ffunction-sections -fdata-sections" \
        LDFLAGS="-static -L${SYSROOT}/usr/lib"
    make -j"$JOBS" libs
    make install-libs
}

# Download and compile libffi
get_libffi()
{
    cd "${CURR_DIR}/build"

    # Skip if already compiled
    if [ -f "$SYSROOT/usr/lib/libffi.a" ]; then
        echo -e "${LIGHT_RED}libffi already compiled, skipping...${RESET}"
        return
    fi

    # Download source
    if [ -d libffi ]; then
        echo -e "${YELLOW}libffi source already present, resetting...${RESET}"
        cd libffi
        git config --global --add safe.directory "${CURR_DIR}"/build/libffi
        git reset --hard
        git clean -fdx
    else
        echo -e "${GREEN}Downloading libffi...${RESET}"
        git clone --depth=1 --branch "v$LIBFFI_VER" "$LIBFFI_SRC"
        cd libffi
    fi

    ./autogen.sh

    # Compile and install
    echo -e "${GREEN}Compiling libffi...${RESET}"
    ./configure \
        --host="$HOST" \
        --prefix="${SYSROOT}/usr" \
        --enable-static \
        --disable-shared \
        CC="$CC_STATIC" \
        AR="$AR" \
        RANLIB="$RANLIB" \
        CFLAGS="${CFLAGS_NOPIE}" \
        LDFLAGS="-static -L${SYSROOT}/lib"
    make -j"$JOBS"
    make install
}

# Download and compile libgcrypt
get_libgcrypt()
{
    cd "${CURR_DIR}/build"

    # Skip if already compiled
    if [ -f "$SYSROOT/usr/lib/libgcrypt.a" ]; then
        echo -e "${LIGHT_RED}libgcrypt already compiled, skipping...${RESET}"
        return
    fi

    echo -e "${GREEN}Downloading libgcrypt...${RESET}"
    DIR="libgcrypt-${LIBGCRYPT_VER}"
    ARC="${DIR}.tar.bz2"
    URI="${LIBGCRYPT_SRC}/${ARC}"

    # Download source
    wget_download "" "$URI"

    # Extract source
    if [ -d $DIR ]; then
        echo -e "${YELLOW}libgcrypt's source archive is already present, re-extracting before proceeding...${RESET}"
        rm -rf $DIR
    fi
    tar xjf $ARC
    cd $DIR

    # Compile and install
    echo -e "${GREEN}Compiling libgcrypt...${RESET}"
    ./configure \
        --host="${CROSS_ARCH}"-linux-musl \
        --prefix="${SYSROOT}/usr" \
        --enable-static \
        --disable-shared \
        CC="${CC_STATIC}" \
        CXX="${CXX_STATIC}" \
        AR="${AR}" \
        LD="${LD}" \
        RANLIB="${RANLIB}" \
        GPG_ERROR_CONFIG="${SYSROOT}/usr/bin/gpg-error-config" \
        GPGRT_CONFIG="${SYSROOT}/usr/bin/gpgrt-config" \
        CFLAGS="${CFLAGS_NOPIE}" \
        LDFLAGS="-static -static-libgcc -no-pie -Wl,-static -L${PREFIX}/lib -L${SYSROOT}/lib -L${SYSROOT}/usr/lib" \
        LIBS="-lgcc"
    make -j"$JOBS"
    make install
}

# Download and compile libgpg-error
get_libgpg_error()
{
    cd "${CURR_DIR}/build"

    # Skip if already compiled
    if [ -f "$SYSROOT/usr/lib/libgpg-error.a" ]; then
        echo -e "${LIGHT_RED}libgpg-error already compiled, skipping...${RESET}"
        return
    fi

    echo -e "${GREEN}Downloading libgpg-error...${RESET}"
    DIR="libgpg-error-${LIBGPG_ERROR_VER}"
    ARC="${DIR}.tar.bz2"
    URI="${LIBGPG_ERROR_SRC}/${ARC}"

    # Download source
    wget_download "" "$URI"

    # Extract source
    if [ -d $DIR ]; then
        echo -e "${YELLOW}libgpg-error's source archive is already present, re-extracting before proceeding...${RESET}"
        rm -rf $DIR
    fi
    tar xjf $ARC
    cd $DIR

    # Compile and install
    echo -e "${GREEN}Compiling libgpg-error...${RESET}"
    ./configure \
        --host="${CROSS_ARCH}"-linux-musl \
        --prefix="${SYSROOT}/usr" \
        --enable-static \
        --disable-shared \
        CC="${CC_STATIC}" \
        CXX="${CXX_STATIC}" \
        AR="${AR}" \
        LD="${LD}" \
        RANLIB="${RANLIB}" \
        CFLAGS="${CFLAGS_NOPIE}" \
        LDFLAGS="-static -static-libgcc -no-pie -Wl,-static -L${PREFIX}/lib -L${SYSROOT}/lib -L${SYSROOT}/usr/lib" \
        LIBS="-lgcc"
    make -j"$JOBS"
    make install
}

# Download and compile libid3tag
get_libid3tag()
{
    cd "${CURR_DIR}/build"

    # Skip if already compiled
    if [ -f "$SYSROOT/usr/lib/libid3tag.a" ]; then
        echo -e "${LIGHT_RED}libid3tag already compiled, skipping...${RESET}"
        return
    fi

    # Download source
    if [ -d libid3tag ]; then
        echo -e "${YELLOW}libid3tag source already present, resetting...${RESET}"
        cd libid3tag
        git config --global --add safe.directory "${CURR_DIR}"/build/libid3tag
        git reset --hard
        git clean -fdx
    else
        echo -e "${GREEN}Downloading libid3tag...${RESET}"
        git clone $LIBID3TAG_SRC libid3tag
        cd libid3tag
        git checkout $LIBID3TAG_VER
    fi

    # Its config.sub is too old to recognise musl
    cp "${CURR_DIR}/compilation/config.guess" config.guess
    cp "${CURR_DIR}/compilation/config.sub" config.sub

    # Compile and install
    echo -e "${GREEN}Compiling libid3tag...${RESET}"
    ./configure \
        --host="$HOST" \
        --prefix="${SYSROOT}/usr" \
        --enable-static \
        --disable-shared \
        AR="$AR" \
        CC="$CC_STATIC" \
        RANLIB="$RANLIB" \
        CFLAGS="${CFLAGS_NOPIE}" \
        LDFLAGS="-static -L$SYSROOT/usr/lib"
    make -j"$JOBS"
    make install
}

# Download and compile libidn2
get_libidn2()
{
    cd "${CURR_DIR}/build"

    # Skip if already compiled
    if [ -f "$SYSROOT/usr/lib/libidn2.a" ]; then
        echo -e "${LIGHT_RED}libidn2 already compiled, skipping...${RESET}"
        return
    fi

    echo -e "${GREEN}Downloading libidn2...${RESET}"
    DIR="libidn2-${LIBIDN2_VER}"
    ARC="${DIR}.tar.gz"
    URI="${LIBIDN2_SRC}/${ARC}"

    # Download source
    wget_download "" "$URI"

    # Extract source
    if [ -d $DIR ]; then
        echo -e "${YELLOW}libidn2's source archive is already present, re-extracting before proceeding...${RESET}"
        rm -rf $DIR
    fi
    tar xf $ARC
    cd $DIR

    # Compile and install
    echo -e "${GREEN}Compiling libidn2...${RESET}"
    ./configure \
        --host="$HOST" \
        --prefix="${SYSROOT}/usr" \
        --enable-static \
        --disable-shared \
        CC="$CC_STATIC" \
        AR="$AR" \
        RANLIB="$RANLIB" \
        CFLAGS="${CFLAGS_NOPIE}" \
        LDFLAGS="-static -L${SYSROOT}/lib"
    make -j"$JOBS"
    make install
}

# Download and compile libksba
get_libksba()
{
    cd "${CURR_DIR}/build"

    # Skip if already compiled
    if [ -f "$SYSROOT/usr/lib/libksba.a" ]; then
        echo -e "${LIGHT_RED}libksba already compiled, skipping...${RESET}"
        return
    fi

    echo -e "${GREEN}Downloading libksba...${RESET}"
    DIR="libksba-${LIBKSBA_VER}"
    ARC="${DIR}.tar.bz2"
    URI="${LIBKSBA_SRC}/${ARC}"

    # Download source
    wget_download "" "$URI"

    # Extract source
    if [ -d $DIR ]; then
        echo -e "${YELLOW}libksba's source archive is already present, re-extracting before proceeding...${RESET}"
        rm -rf $DIR
    fi
    tar xjf $ARC
    cd $DIR

    # Compile and install
    echo -e "${GREEN}Compiling libksba...${RESET}"
    ./configure \
        --host="${CROSS_ARCH}"-linux-musl \
        --prefix="${SYSROOT}/usr" \
        --enable-static \
        --disable-shared \
        CC="${CC_STATIC}" \
        CXX="${CXX_STATIC}" \
        AR="${AR}" \
        LD="${LD}" \
        RANLIB="${RANLIB}" \
        GPG_ERROR_CONFIG="${SYSROOT}/usr/bin/gpg-error-config" \
        GPGRT_CONFIG="${SYSROOT}/usr/bin/gpgrt-config" \
        CFLAGS="${CFLAGS_NOPIE}" \
        LDFLAGS="-static -static-libgcc -no-pie -Wl,-static -L${PREFIX}/lib -L${SYSROOT}/lib -L${SYSROOT}/usr/lib" \
        LIBS="-lgcc"
    make -j"$JOBS"
    make install
}

# Download and compile liblua
get_liblua()
{
    cd "${CURR_DIR}/build"

    # Skip if already compiled
    if [ -f "$SYSROOT/usr/lib/liblua.a" ]; then
        echo -e "${LIGHT_RED}liblua already compiled, skipping...${RESET}"
        return
    fi

    echo -e "${GREEN}Downloading liblua...${RESET}"
    DIR="lua-${LIBLUA_VER}"
    ARC="${DIR}.tar.gz"
    URI="${LIBLUA_SRC}/${ARC}"

    # Download source
    wget_download "" "$URI"

    # Extract source
    if [ -d $DIR ]; then
        echo -e "${YELLOW}liblua's source archive is already present, re-extracting before proceeding...${RESET}"
        rm -rf $DIR
    fi
    tar xf $ARC
    cd $DIR

    # Compile and install
    echo -e "${GREEN}Compiling liblua...${RESET}"
    make -j"$JOBS" linux \
        CC="${CC_STATIC}" \
        AR="${AR} rcu" \
        RANLIB="${RANLIB}" \
        MYCFLAGS="${CFLAGS_NOPIE}"
    make INSTALL_TOP="${SYSROOT}/usr" install
}

# Download and compile libmad
get_libmad()
{
    cd "${CURR_DIR}/build"

    # Skip if already compiled
    if [ -f "$SYSROOT/usr/lib/libmad.a" ]; then
        echo -e "${LIGHT_RED}libmad already compiled, skipping...${RESET}"
        return
    fi

    # Download source
    if [ -d libmad ]; then
        echo -e "${YELLOW}libmad source already present, resetting...${RESET}"
        cd libmad
        git config --global --add safe.directory "${CURR_DIR}"/build/libmad
        git reset --hard
        git clean -fdx
    else
        echo -e "${GREEN}Downloading libmad...${RESET}"
        git clone $LIBMAD_SRC libmad
        cd libmad
        git checkout $LIBMAD_VER
    fi

    # Its config.sub is too old to recognise musl
    cp "${CURR_DIR}/compilation/config.guess" config.guess
    cp "${CURR_DIR}/compilation/config.sub" config.sub

    local CFLAGS="${CFLAGS_NOPIE}"

    # Compile and install
    echo -e "${GREEN}Compiling libmad...${RESET}"
    ./configure \
        --host="$HOST" \
        --prefix="${SYSROOT}/usr" \
        --enable-static \
        --disable-shared \
        AR="$AR" \
        CC="$CC_STATIC" \
        RANLIB="$RANLIB" \
        CFLAGS="${CFLAGS}" \
        LDFLAGS="-static -L$SYSROOT/usr/lib"
    make CFLAGS="${CFLAGS}" -j"$JOBS"
    make install
}

# Download and compile util-linux for libmount
get_libmount()
{
    mkdir -p "${CURR_DIR}/build/libmount"
    cd "${CURR_DIR}/build/libmount"

    # Skip if already compiled
    if [ -f "${SYSROOT}/usr/lib/libmount.a" ] &&
       [ -f "${SYSROOT}/usr/include/libmount/libmount.h" ]; then
        echo -e "${LIGHT_RED}util-linux for libmount already compiled, skipping...${RESET}"
        return
    fi

    # Download source
    if [ -d util-linux ]; then
        echo -e "${YELLOW}util-linux for libmount source already present, resetting...${RESET}"
        cd util-linux
        git config --global --add safe.directory "${CURR_DIR}"/build/libmount/util-linux
        git reset --hard
        git clean -fdx
    else
        echo -e "${GREEN}Downloading util-linux for libmount...${RESET}"
        git clone --depth=1 --branch v$UTIL_LINUX_VER $UTIL_LINUX_SRC
        cd util-linux
    fi

    # Compile and install
    echo -e "${GREEN}Compiling util-linux for libmount...${RESET}"
    ./autogen.sh
    ./configure \
        --host="${HOST}" \
        --prefix="${SYSROOT}/usr" \
        --disable-all-programs \
        --enable-libmount \
        --enable-libblkid \
        --enable-libuuid \
        --disable-shared \
        --enable-static \
        --without-python \
        --disable-nls \
        CC="${CC_STATIC}" \
        CFLAGS="${CFLAGS_NOPIE}" \
        CPPFLAGS="-I${PREFIX}/include" \
        LDFLAGS="-L${PREFIX}/lib -static" \
        PKG_CONFIG_PATH="${PREFIX}/lib/pkgconfig"
    make TINFO_LIBS="" -j"$JOBS"
    make install
}

# Download and compile libnl
get_libnl()
{
    cd "${CURR_DIR}/build"

    # Skip if already compiled
    if [ -f "$SYSROOT/usr/lib/libnl-3.a" ]; then
        echo -e "${LIGHT_RED}libnl already compiled, skipping...${RESET}"
        return
    fi

    # Download source
    if [ -d libnl ]; then
        echo -e "${YELLOW}libnl source already present, resetting...${RESET}"
        cd libnl
        git config --global --add safe.directory "${CURR_DIR}"/build/libnl
        git reset --hard
        git clean -fdx
    else
        echo -e "${GREEN}Downloading libnl...${RESET}"
        LIBNL_TAG="libnl${LIBNL_VER//./_}"
        git clone --depth=1 --branch "$LIBNL_TAG" "$LIBNL_SRC"
        cd libnl
    fi

    ./autogen.sh

    # Compile and install
    echo -e "${GREEN}Compiling libnl...${RESET}"
    ./configure \
        --host="${HOST}" \
        --prefix="${SYSROOT}/usr" \
        --enable-static \
        --disable-shared \
        CC="${CC_STATIC}" \
        AR="${AR}" \
        RANLIB="${RANLIB}" \
        CFLAGS="${CFLAGS_NOPIE}"
    make -j"$JOBS"
    make install
}

# Download and compile libpcap
get_libpcap()
{
    cd "${CURR_DIR}/build"

    # Skip if already compiled
    if [ -f "$SYSROOT/usr/lib/libpcap.a" ]; then
        echo -e "${LIGHT_RED}libpcap already compiled, skipping...${RESET}"
        return
    fi

    echo -e "${GREEN}Downloading libpcap...${RESET}"
    DIR="libpcap-${LIBPCAP_VER}"
    ARC="${DIR}.tar.xz"
    URI="${LIBPCAP_SRC}/${ARC}"

    # Download source
    wget_download "" "$URI"

    # Extract source
    if [ -d $DIR ]; then
        echo -e "${YELLOW}libpcap's source archive is already present, re-extracting before proceeding...${RESET}"
        rm -rf $DIR
    fi
    tar xf $ARC
    cd $DIR

    # Compile and install
    echo -e "${GREEN}Compiling libpcap...${RESET}"
    ./configure \
        --host="$HOST" \
        --prefix="${SYSROOT}/usr" \
        --enable-static \
        --disable-shared \
        --without-libnl \
        --disable-dbus \
        --disable-bluetooth \
        --disable-rdma \
        --disable-netmap \
        --disable-usb \
        CC="$CC_STATIC" \
        AR="$AR" \
        RANLIB="$RANLIB" \
        CFLAGS="${CFLAGS_NOPIE}" \
        LDFLAGS="-static -L${SYSROOT}/lib"
    make -j"$JOBS"
    make install
}

# Download and compile libpopt
get_libpopt()
{
    cd "${CURR_DIR}/build"

    # Skip if already compiled
    if [ -f "${SYSROOT}/usr/lib/libpopt.a" ]; then
        echo -e "${LIGHT_RED}libpopt already compiled, skipping...${RESET}"
        return
    fi

    echo -e "${GREEN}Downloading libpopt...${RESET}"
    DIR="popt-popt-${LIBPOPT_VER}-release"
    ARC="popt-${LIBPOPT_VER}-release.tar.gz"

    # Download source
    wget_download "$ARC" "${LIBPOPT_SRC}/archive/refs/tags/${ARC}"

    # Extract source
    if [ -d $DIR ]; then
        echo -e "${YELLOW}libpopt's source archive is already present, re-extracting before proceeding...${RESET}"
        rm -rf $DIR
    fi
    tar xzf $ARC
    cd $DIR

    # Compile and install
    echo -e "${GREEN}Compiling libpopt...${RESET}"
    ./autogen.sh
    ./configure \
        --host="$HOST" \
        --prefix="${SYSROOT}/usr" \
        --enable-static \
        --disable-shared \
        --disable-nls \
        --disable-rpath \
        CC="$CC_STATIC" \
        AR="$AR" \
        RANLIB="$RANLIB" \
        CFLAGS="${CFLAGS_NOPIE} -ffunction-sections -fdata-sections" \
        LDFLAGS="-static -L${SYSROOT}/usr/lib"
    make -j"$JOBS"
    make install
}

# Download and compile libsmi
get_libsmi()
{
    cd "${CURR_DIR}/build"

    # Skip if already compiled
    if [ -f "$SYSROOT/usr/lib/libsmi.a" ]; then
        echo -e "${LIGHT_RED}libsmi already compiled, skipping...${RESET}"
        return
    fi

    # Download source
    if [ -d libsmi ]; then
        echo -e "${YELLOW}libsmi source already present, resetting...${RESET}"
        cd libsmi
        git config --global --add safe.directory "${CURR_DIR}"/build/libsmi
        git reset --hard
        git clean -fdx
    else
        echo -e "${GREEN}Downloading libsmi...${RESET}"
        git clone --depth=1 --branch "$LIBSMI_VER" "$LIBSMI_SRC"
        cd libsmi
    fi

    # Its config.sub is too old to recognise musl
    cp "${CURR_DIR}/compilation/config.guess" config.guess
    cp "${CURR_DIR}/compilation/config.sub" config.sub

    # Patch support for Bison 3.x.x
    patch -p1 < "${PATCHES_DIR}/libsmi/0.4.8_bison_3.patch"
    
    # flex ~2.6.5+ emits a 'yybuffer' typedef that collides with libsmi's
    # yybuffer array
    sed -i 's/\byybuffer\b/smi_lex_buffer/g' \
        lib/scanner-smi.l \
        lib/scanner-sming.l

    # Compile and install
    echo -e "${GREEN}Compiling libsmi...${RESET}"
    ./configure \
        --host="$HOST" \
        --prefix="${SYSROOT}/usr" \
        --enable-static \
        --disable-shared \
        --disable-examples-build \
        --with-crypto=openssl \
        --with-libssl-prefix=${SYSROOT} \
        CC="$CC_STATIC" \
        AR="$AR" \
        RANLIB="$RANLIB" \
        CFLAGS="${CFLAGS_NOPIE}" \
        LDFLAGS="-static -L${SYSROOT}/lib" \
        YACC="bison -y"
    make -j"$JOBS"
    make install
}

# Compile our own static library of C software floating-point routines from
# LLVM (NO LONGER NEEDED)
get_libsoftfp()
{
    # Skip if already built and installed
    if [ -f "${PREFIX}/lib/libsoftfp.a" ]; then
        echo -e "${LIGHT_RED}libsoftfp already compiled, skipping...${RESET}"
        return
    fi

    mkdir -p "${CURR_DIR}"/build/libsoftfp
    cd "${CURR_DIR}"/build/libsoftfp

    # Download source
    if [ -d llvm-project ]; then
        echo -e "${YELLOW}LLVM source already present, resetting...${RESET}"
        cd llvm-project
        git config --global --add safe.directory "${CURR_DIR}/build/llvm-project"
        git reset --hard
    else
        echo -e "${GREEN}Downloading LLVM...${RESET}"
        git clone --branch "llvmorg-${LLVM_VER}" --depth 1 --filter=blob:none --sparse $LLVM_SRC
        cd llvm-project
    fi

    git sparse-checkout set compiler-rt/lib/builtins
    cd ..

    cp llvm-project/compiler-rt/lib/builtins/*.h .
    cp llvm-project/compiler-rt/lib/builtins/*.inc .
    cp llvm-project/compiler-rt/lib/builtins/adddf3.c \
        llvm-project/compiler-rt/lib/builtins/subdf3.c \
        llvm-project/compiler-rt/lib/builtins/muldf3.c \
        llvm-project/compiler-rt/lib/builtins/divdf3.c \
        llvm-project/compiler-rt/lib/builtins/negdf2.c \
        llvm-project/compiler-rt/lib/builtins/floatsidf.c \
        llvm-project/compiler-rt/lib/builtins/floatunsidf.c \
        llvm-project/compiler-rt/lib/builtins/fixdfsi.c \
        llvm-project/compiler-rt/lib/builtins/fixunsdfsi.c \
        llvm-project/compiler-rt/lib/builtins/extendsfdf2.c \
        llvm-project/compiler-rt/lib/builtins/truncdfsf2.c \
        llvm-project/compiler-rt/lib/builtins/comparedf2.c \
        llvm-project/compiler-rt/lib/builtins/int_util.c \
        llvm-project/compiler-rt/lib/builtins/addsf3.c \
        llvm-project/compiler-rt/lib/builtins/subsf3.c \
        llvm-project/compiler-rt/lib/builtins/mulsf3.c \
        llvm-project/compiler-rt/lib/builtins/divsf3.c \
        llvm-project/compiler-rt/lib/builtins/negsf2.c \
        llvm-project/compiler-rt/lib/builtins/floatsisf.c \
        llvm-project/compiler-rt/lib/builtins/floatunsisf.c \
        llvm-project/compiler-rt/lib/builtins/fixsfsi.c \
        llvm-project/compiler-rt/lib/builtins/fixunssfsi.c \
        llvm-project/compiler-rt/lib/builtins/comparesf2.c \
        .

    cp "${CURR_DIR}"/compilation/fp_mode_shim.c .

    echo -e "${GREEN}Compile libsoftfp...${RESET}"
    for f in adddf3 subdf3 muldf3 divdf3 negdf2 floatsidf floatunsidf \
        fixdfsi fixunsdfsi extendsfdf2 truncdfsf2 comparedf2 int_util \
        addsf3 subsf3 mulsf3 divsf3 negsf2 floatsisf floatunsisf fixsfsi \
        fixunssfsi comparesf2 fp_mode_shim; do
        ${CC_STATIC} -c -Os -march="${ARCH}" -msoft-float -mno-80387 -mno-fp-ret-in-387 -I. -o ${f}.o ${f}.c
    done

    ${AR} rcs libsoftfp.a *.o
    ${RANLIB} libsoftfp.a
    install -m644 libsoftfp.a "${PREFIX}"/lib/
}

# Download and compile libssh
get_libssh()
{
    cd "${CURR_DIR}/build"

    # Skip if already compiled
    if [ -f "$SYSROOT/usr/lib/libssh.a" ]; then
        echo -e "${LIGHT_RED}libssh already compiled, skipping...${RESET}"
        return
    fi

    # Download source
    if [ -d libssh-mirror ]; then
        echo -e "${YELLOW}libssh source already present, resetting...${RESET}"
        cd libssh-mirror
        git config --global --add safe.directory "${CURR_DIR}"/build/libssh-mirror
        git reset --hard
        git clean -fdx
    else
        echo -e "${GREEN}Downloading libssh...${RESET}"
        git clone --depth=1 --branch "libssh-$LIBSSH_VER" "$LIBSSH_SRC"
        cd libssh-mirror
    fi

    # Compile and install
    echo -e "${GREEN}Compiling libssh...${RESET}"
        cmake -B build -S . \
        -DCMAKE_SYSTEM_NAME=Linux \
        -DCMAKE_SYSTEM_PROCESSOR=x86 \
        -DCMAKE_C_COMPILER="${CC_STATIC}" \
        -DCMAKE_AR="${AR}" \
        -DCMAKE_RANLIB="${RANLIB}" \
        -DCMAKE_STRIP="${STRIP}" \
        -DCMAKE_FIND_ROOT_PATH="${SYSROOT}" \
        -DCMAKE_FIND_ROOT_PATH_MODE_PROGRAM=NEVER \
        -DCMAKE_FIND_ROOT_PATH_MODE_LIBRARY=ONLY \
        -DCMAKE_FIND_ROOT_PATH_MODE_INCLUDE=ONLY \
        -DCMAKE_FIND_ROOT_PATH_MODE_PACKAGE=ONLY \
        -DCMAKE_C_FLAGS="-Os -march=${ARCH}" \
        -DCMAKE_BUILD_TYPE=MinSizeRel \
        -DCMAKE_INSTALL_PREFIX="${SYSROOT}/usr" \
        -DBUILD_SHARED_LIBS=OFF \
        -DWITH_STATIC_LIB=ON \
        -DWITH_EXAMPLES=OFF \
        -DUNIT_TESTING=OFF \
        -DWITH_SERVER=OFF \
        -DWITH_GSSAPI=OFF \
        -DWITH_ZLIB=ON \
        -DWITH_GCRYPT=ON \
        -DWITH_SFTP=ON
    cmake --build build -j"$JOBS"
    cmake --install build --prefix "${SYSROOT}/usr"
}

# Download and compile libssh2
get_libssh2()
{
    cd "${CURR_DIR}/build"

    # Skip if already compiled
    if [ -f "$SYSROOT/usr/lib/libssh2.a" ]; then
        echo -e "${LIGHT_RED}libssh2 already compiled, skipping...${RESET}"
        return
    fi

    # Download source
    if [ -d libssh2 ]; then
        echo -e "${YELLOW}libssh2 source already present, resetting...${RESET}"
        cd libssh2
        git config --global --add safe.directory "${CURR_DIR}"/build/libssh2
        git reset --hard
        git clean -fdx
    else
        echo -e "${GREEN}Downloading libssh2...${RESET}"
        git clone --depth=1 --branch "libssh2-$LIBSSH2_VER" "$LIBSSH2_SRC"
        cd libssh2
    fi

    autoreconf -fi

    # Compile and install
    echo -e "${GREEN}Compiling libssh2...${RESET}"
    ./configure \
        --host="$HOST" \
        --prefix="${SYSROOT}/usr" \
        --enable-static \
        --disable-shared \
        --disable-examples-build \
        --with-crypto=openssl \
        --with-libssl-prefix=${SYSROOT} \
        CC="$CC_STATIC" \
        AR="$AR" \
        RANLIB="$RANLIB" \
        CFLAGS="${CFLAGS_NOPIE}" \
        LDFLAGS="-static -L${SYSROOT}/lib" \
        LIBS="-lssl -lcrypto"
    make -j"$JOBS"
    make install

    # Fix "library was moved" error
    find "$SYSROOT/usr/lib" -name "*.la" -exec sed -i "s|^libdir=.*|libdir='${SYSROOT}/usr/lib'|" {} \;
}

# Download and compile libt3config
get_libt3config()
{
    cd "${CURR_DIR}/build"

    # Skip if already compiled
    if [ -f "$SYSROOT/usr/lib/libt3config.a" ]; then
        echo -e "${LIGHT_RED}libt3config already compiled, skipping...${RESET}"
        return
    fi

    echo -e "${GREEN}Downloading libt3config...${RESET}"
    DIR="libt3config-${LIBT3CONFIG_VER}"
    ARC="${DIR}.tar.bz2"

    # Download source
    wget_download "" "${LIBT3_SRC_1}/${ARC}" "${LIBT3_SRC_2}/${DIR}/${ARC}"

    # Extract source
    if [ -d $DIR ]; then
        echo -e "${YELLOW}libt3config's source archive is already present, re-extracting before proceeding...${RESET}"
        rm -rf $DIR
    fi
    tar xjf $ARC
    cd $DIR

    # Compile and install native version
    if [ ! -f "${CURR_DIR}/build/native-tools/lib/libt3config.la" ]; then
        NATIVE_DIR="${CURR_DIR}/build/libt3config-${LIBT3CONFIG_VER}-native"
        cp -r "${CURR_DIR}/build/$DIR" "$NATIVE_DIR"
        (
            cd "$NATIVE_DIR"
            echo -e "${GREEN}Compiling libt3config (native)...${RESET}"
            ./configure \
                --prefix="${CURR_DIR}/build/native-tools"
            make -j"$JOBS"
            make install
        )
    fi

    # Compile and install $ARCH version
    echo -e "${GREEN}Compiling libt3config ($ARCH)...${RESET}"
    ./configure \
        --prefix="${SYSROOT}/usr" \
        CC="${CC}" \
        CXX="${CXX}" \
        AR="${AR}" \
        LD="${LD}" \
        RANLIB="${RANLIB}" \
        LIBTOOL="${PREFIX}/bin/${CROSS_ARCH}-linux-musl-libtool" \
        CFLAGS="${CFLAGS_COMMON}" \
        LDFLAGS="--sysroot=${SYSROOT} -L${SYSROOT}/usr/lib"
    make -j"$JOBS"
    make install

    # Modify libtool archive's libdir to target the cross-compiler's, and not
    # the host's
    sed -i "s|^libdir='/usr/lib'|libdir='${SYSROOT}/usr/lib'|" "$SYSROOT/usr/lib/libt3config.la"

    # Need to assemble our own archive to produce a usable static library
    OBJS=$(find ./src/.libs -maxdepth 1 -name '*.o')
    "${AR}" rcs "$SYSROOT/usr/lib/libt3config.a" $OBJS
    "${RANLIB}" "$SYSROOT/usr/lib/libt3config.a"
}

# Download and compile libt3highlight
get_libt3highlight()
{
    cd "${CURR_DIR}/build"

    # Skip if already compiled
    if [ -f "$SYSROOT/usr/lib/libt3highlight.a" ]; then
        echo -e "${LIGHT_RED}libt3highlight already compiled, skipping...${RESET}"
        return
    fi

    echo -e "${GREEN}Downloading libt3highlight...${RESET}"
    DIR="libt3highlight-${LIBT3HIGHLIGHT_VER}"
    ARC="${DIR}.tar.bz2"

    # Download source
    wget_download "" "${LIBT3_SRC_1}/${ARC}" "${LIBT3_SRC_2}/${DIR}/${ARC}"

    # Extract source
    if [ -d $DIR ]; then
        echo -e "${YELLOW}libt3highlight's source archive is already present, re-extracting before proceeding...${RESET}"
        rm -rf $DIR
    fi
    tar xjf $ARC
    cd $DIR

    export PKG_CONFIG_PATH="$SYSROOT/usr/lib/pkgconfig"
    export PKG_CONFIG_LIBDIR="$SYSROOT/usr/lib/pkgconfig"
    export PKG_CONFIG_SYSROOT_DIR="$SYSROOT"

    # Compile and install
    echo -e "${GREEN}Compiling libt3highlight...${RESET}"
    ./configure \
        --prefix="${SYSROOT}/usr" \
        CC="${CC}" \
        CXX="${CXX}" \
        AR="${AR}" \
        LD="${LD}" \
        RANLIB="${RANLIB}" \
        LIBTOOL="${PREFIX}/bin/${CROSS_ARCH}-linux-musl-libtool" \
        CFLAGS="${CFLAGS_COMMON}" \
        LDFLAGS="--sysroot=${SYSROOT} -L${SYSROOT}/usr/lib -L${PREFIX}/lib"
    make -j"$JOBS"
    make install

    # Modify libtool archive's libdir to target the cross-compiler's, and not
    # the host's
    sed -i "s|^libdir='/usr/lib'|libdir='${SYSROOT}/usr/lib'|" "$SYSROOT/usr/lib/libt3highlight.la"

    # Need to assemble our own archive to produce a usable static library
    OBJS=$(find ./src/.libs -maxdepth 1 -name '*.o')
    "${AR}" rcs "$SYSROOT/usr/lib/libt3highlight.a" $OBJS
    "${RANLIB}" "$SYSROOT/usr/lib/libt3highlight.a"
}

# Download and compile libt3key
get_libt3key()
{
    cd "${CURR_DIR}/build"

    # Skip if already compiled
    if [ -f "$SYSROOT/usr/lib/libt3key.a" ]; then
        echo -e "${LIGHT_RED}libt3key already compiled, skipping...${RESET}"
        return
    fi

    echo -e "${GREEN}Downloading libt3key...${RESET}"
    DIR="libt3key-${LIBT3KEY_VER}"
    ARC="${DIR}.tar.bz2"

    # Download source
    wget_download "" "${LIBT3_SRC_1}/${ARC}" "${LIBT3_SRC_2}/${DIR}/${ARC}"

    # Extract source
    if [ -d $DIR ]; then
        echo -e "${YELLOW}libt3key's source archive is already present, re-extracting before proceeding...${RESET}"
        rm -rf $DIR
    fi
    tar xjf $ARC
    cd $DIR

    # Compile and install native t3keyc
    if [ ! -x "${CURR_DIR}/build/native-tools/bin/t3keyc" ]; then
        NATIVE_DIR="${CURR_DIR}/build/libt3key-${LIBT3KEY_VER}-native"
        cp -r "${CURR_DIR}/build/$DIR" "$NATIVE_DIR"
        (
            export PKG_CONFIG_PATH="${CURR_DIR}/build/native-tools/lib/pkgconfig"
            export PKG_CONFIG_LIBDIR="${CURR_DIR}/build/native-tools/lib/pkgconfig"
            export LD_LIBRARY_PATH="${CURR_DIR}/build/native-tools/lib:$LD_LIBRARY_PATH"
            cd "$NATIVE_DIR"
            unset PKG_CONFIG_SYSROOT_DIR
            echo -e "${GREEN}Compiling t3keyc...${RESET}"
            ./configure \
                --prefix="${CURR_DIR}/build/native-tools"
            make -j"$JOBS"
            make install
        )
    fi

    export PATH="${CURR_DIR}/build/native-tools/bin:$PATH"
    export PKG_CONFIG_PATH="$SYSROOT/usr/lib/pkgconfig"
    export PKG_CONFIG_LIBDIR="$SYSROOT/usr/lib/pkgconfig"
    export PKG_CONFIG_SYSROOT_DIR="$SYSROOT"

    # Compile and install libt3key
    echo -e "${GREEN}Compiling libt3key...${RESET}"
    ./configure \
        --prefix="${SYSROOT}/usr" \
        CC="${CC}" \
        CXX="${CXX}" \
        AR="${AR}" \
        LD="${LD}" \
        RANLIB="${RANLIB}" \
        LIBTOOL="${PREFIX}/bin/${CROSS_ARCH}-linux-musl-libtool" \
        CFLAGS="${CFLAGS_COMMON}" \
        LDFLAGS="--sysroot=${SYSROOT} -L${SYSROOT}/usr/lib -L${PREFIX}/lib"
    make -j"$JOBS"
    make install || true

    # Modify libtool archive's libdir to target the cross-compiler's, and not
    # the host's
    sed -i "s|^libdir='/usr/lib'|libdir='${SYSROOT}/usr/lib'|" "$SYSROOT/usr/lib/libt3key.la"

    # We need to use the native t3keyc, not the cross-compiled one, to process
    # the keymap files
    CROSS_T3KEYC="$SYSROOT/usr/bin/t3keyc"
    if [ -f "$CROSS_T3KEYC" ]; then
        cp "$CROSS_T3KEYC" "${CROSS_T3KEYC}.cross-backup"
        cp "${CURR_DIR}/build/native-tools/bin/t3keyc" "$CROSS_T3KEYC"

        mkdir -p "$SYSROOT/usr/share/libt3key1"
        export LD_LIBRARY_PATH="${CURR_DIR}/build/native-tools/lib:$LD_LIBRARY_PATH"
        find src/database -type f | while read KEYMAP; do
            install -m0644 "$KEYMAP" "$SYSROOT/usr/share/libt3key1"
            "$CROSS_T3KEYC" -l "$SYSROOT/usr/share/libt3key1/${KEYMAP##*/}"
        done

        mv "${CROSS_T3KEYC}.cross-backup" "$CROSS_T3KEYC"
    fi

    # Need to assemble our own archive to produce a usable static library
    OBJS=$(find ./src/.libs -maxdepth 1 -name '*.o')
    "${AR}" rcs "$SYSROOT/usr/lib/libt3key.a" $OBJS
    "${RANLIB}" "$SYSROOT/usr/lib/libt3key.a"
}

# Download and compile libt3widget
get_libt3widget()
{
    cd "${CURR_DIR}/build"

    # Skip if already compiled
    if [ -f "$SYSROOT/usr/lib/libt3widget.a" ]; then
        echo -e "${LIGHT_RED}libt3widget already compiled, skipping...${RESET}"
        return
    fi

    echo -e "${GREEN}Downloading libt3widget...${RESET}"
    DIR="libt3widget-${LIBT3WIDGET_VER}"
    ARC="${DIR}.tar.bz2"

    # Download source
    wget_download "" "${LIBT3_SRC_1}/${ARC}" "${LIBT3_SRC_2}/${DIR}/${ARC}"

    # Extract source
    if [ -d $DIR ]; then
        echo -e "${YELLOW}libt3widget's source archive is already present, re-extracting before proceeding...${RESET}"
        rm -rf $DIR
    fi
    tar xjf $ARC
    cd $DIR

    export PKG_CONFIG_PATH="$SYSROOT/usr/lib/pkgconfig"
    export PKG_CONFIG_LIBDIR="$SYSROOT/usr/lib/pkgconfig"
    export PKG_CONFIG_SYSROOT_DIR="$SYSROOT"

    # Compile and install
    echo -e "${GREEN}Compiling libt3widget...${RESET}"
    ./configure \
        --prefix="${SYSROOT}/usr" \
        CC="${CC}" \
        CXX="${CXX}" \
        AR="${AR}" \
        LD="${LD}" \
        RANLIB="${RANLIB}" \
        LIBTOOL="${PREFIX}/bin/${CROSS_ARCH}-linux-musl-libtool" \
        CFLAGS="${CFLAGS_COMMON}" \
        CXXFLAGS="-I${PREFIX}/include -I${SYSROOT}/usr/include" \
        LDFLAGS="--sysroot=${SYSROOT} -L${SYSROOT}/usr/lib -L${PREFIX}/lib"

    # Fix "library was moved" error on Arch
    if $IS_ARCH; then
        find "$SYSROOT/usr/lib" -name "*.la" -exec sed -i "s|^libdir=.*|libdir='${SYSROOT}/usr/lib'|" {} \;
    fi

    make -j"$JOBS"
    make install

    # Modify libtool archive's libdir to target the cross-compiler's, and not
    # the host's
    sed -i "s|^libdir='/usr/lib'|libdir='${SYSROOT}/usr/lib'|" "$SYSROOT/usr/lib/libt3widget.la"

    # Need to assemble our own archive to produce a usable static library
    OBJS=$(find ./src -path '*/.libs/*.o')
    "${AR}" rcs "$SYSROOT/usr/lib/libt3widget.a" $OBJS
    "${RANLIB}" "$SYSROOT/usr/lib/libt3widget.a"
}

# Download and compile libt3window
get_libt3window()
{
    cd "${CURR_DIR}/build"

    # Skip if already compiled
    if [ -f "$SYSROOT/usr/lib/libt3window.a" ]; then
        echo -e "${LIGHT_RED}libt3window already compiled, skipping...${RESET}"
        return
    fi

    echo -e "${GREEN}Downloading libt3window...${RESET}"
    DIR="libt3window-${LIBT3WINDOW_VER}"
    ARC="${DIR}.tar.bz2"

    # Download source
    wget_download "" "${LIBT3_SRC_1}/${ARC}" "${LIBT3_SRC_2}/${DIR}/${ARC}"

    # Extract source
    if [ -d $DIR ]; then
        echo -e "${YELLOW}libt3window's source archive is already present, re-extracting before proceeding...${RESET}"
        rm -rf $DIR
    fi
    tar xjf $ARC
    cd $DIR

    # Quick patch libt3window to not crash when smso is missing from terminfo
    sed -i  -e 's/if (streq(smso, _t3_rev)) {/if (smso != NULL \&\& streq(smso, _t3_rev)) {/' -e 's/if (streq(rmso, "\\033\[27m")) {/if (rmso != NULL \&\& streq(rmso, "\\033[27m")) {/' src/terminal_init.c

    export PKG_CONFIG_PATH="$SYSROOT/usr/lib/pkgconfig"
    export PKG_CONFIG_LIBDIR="$SYSROOT/usr/lib/pkgconfig"
    export PKG_CONFIG_SYSROOT_DIR="$SYSROOT"

    # Compile and install
    echo -e "${GREEN}Compiling libt3window...${RESET}"
    ./configure \
        --prefix="${SYSROOT}/usr" \
        CC="${CC}" \
        CXX="${CXX}" \
        AR="${AR}" \
        LD="${LD}" \
        RANLIB="${RANLIB}" \
        LIBTOOL="${PREFIX}/bin/${CROSS_ARCH}-linux-musl-libtool" \
        CFLAGS="${CFLAGS_COMMON}" \
        LDFLAGS="--sysroot=${SYSROOT} -L${SYSROOT}/usr/lib -L${PREFIX}/lib"
    make -j"$JOBS"
    make install

    # Modify libtool archive's libdir to target the cross-compiler's, and not
    # the host's
    sed -i "s|^libdir='/usr/lib'|libdir='${SYSROOT}/usr/lib'|" "$SYSROOT/usr/lib/libt3window.la"

    # Need to assemble our own archive to produce a usable static library
    OBJS=$(find ./src -path '*/.libs/*.o')
    "${AR}" rcs "$SYSROOT/usr/lib/libt3window.a" $OBJS
    "${RANLIB}" "$SYSROOT/usr/lib/libt3window.a"
}

# Download and compile libtasn1
get_libtasn1()
{
    cd "${CURR_DIR}/build"

    # Skip if already compiled
    if [ -f "$SYSROOT/usr/lib/libtasn1.a" ]; then
        echo -e "${LIGHT_RED}libtasn1 already compiled, skipping...${RESET}"
        return
    fi

    echo -e "${GREEN}Downloading libtasn1...${RESET}"
    DIR="libtasn1-${LIBTASN1_VER}"
    ARC="${DIR}.tar.gz"
    URI="${LIBTASN1_SRC}/${ARC}"

    # Download source
    wget_download "" "$URI"

    # Extract source
    if [ -d $DIR ]; then
        echo -e "${YELLOW}libtasn1's source archive is already present, re-extracting before proceeding...${RESET}"
        rm -rf $DIR
    fi
    tar xf $ARC
    cd $DIR

    # Compile and install
    echo -e "${GREEN}Compiling libtasn1...${RESET}"
    ./configure \
        --host="$HOST" \
        --prefix="${SYSROOT}/usr" \
        --enable-static \
        --disable-shared \
        CC="$CC_STATIC" \
        AR="$AR" \
        RANLIB="$RANLIB" \
        CFLAGS="${CFLAGS_NOPIE}" \
        LDFLAGS="-static -L${SYSROOT}/lib"
    make -j"$JOBS"
    make install
}

# Download and compile libtirpc
get_libtirpc()
{
    cd "${CURR_DIR}/build"

    # Skip if already compiled
    if [ -f "${SYSROOT}/usr/lib/libtirpc.a" ]; then
        echo -e "${LIGHT_RED}libtirpc already compiled, skipping...${RESET}"
        return
    fi

    # Download source
    if [ -d libtirpc ]; then
        echo -e "${YELLOW}libtirpc source already present, resetting...${RESET}"
        cd libtirpc
        git config --global --add safe.directory "${CURR_DIR}"/build/libtirpc
        git reset --hard
        git clean -fdx
    else
        echo -e "${GREEN}Downloading libtirpc...${RESET}"
        git clone --depth=1 --branch "libtirpc-${LIBTIRPC_VER}" "$LIBTIRPC_SRC"
        cd libtirpc
    fi

    # Compile and install
    echo -e "${GREEN}Compiling libtirpc...${RESET}"
    autoreconf -fi
    ./configure \
        --host="${HOST}" \
        --prefix="${SYSROOT}/usr" \
        --disable-shared \
        --enable-static \
        --disable-gssapi \
        --disable-ipv6 \
        --enable-rpcdb \
        CC="${CC_STATIC}" \
        CFLAGS="${CFLAGS_NOPIE} -ffunction-sections -fdata-sections" \
        CPPFLAGS="-I${PREFIX}/include" \
        LDFLAGS="-L${PREFIX}/lib -static" \
        PKG_CONFIG_PATH="${PREFIX}/lib/pkgconfig"
    make -j"$JOBS"
    make install
}

# Download and compile libtool and libltdl
get_libtool_tilde()
{
    cd "${CURR_DIR}/build"

    # Skip if already compiled
    if [ -f "$SYSROOT/usr/lib/libltdl.a" ]  && [ -f "${PREFIX}/bin/${CROSS_ARCH}-linux-musl-libtool" ]; then
        echo -e "${LIGHT_RED}libtool already compiled, skipping...${RESET}"
        return
    fi

    echo -e "${GREEN}Downloading libtool...${RESET}"
    DIR="libtool-${LIBTOOL_VER}"
    ARC="${DIR}.tar.gz"
    URI="${LIBTOOL_SRC}/${ARC}"

    # Download source
    wget_download "" "$URI"

    # Extract source
    if [ -d $DIR ]; then
        rm -rf $DIR
    fi
    tar xzf $ARC
    cd "$DIR"

    # Compile and install libtool
    echo -e "${GREEN}Compiling libtool...${RESET}"
    ./configure \
        --host="${CROSS_ARCH}"-linux-musl \
        --prefix=/usr \
        CC="${CC}" \
        AR="${AR}" \
        LD="${LD}" \
        RANLIB="${RANLIB}"
    mkdir -p "${PREFIX}/bin"
    cp ./libtool "${PREFIX}/bin/${CROSS_ARCH}-linux-musl-libtool"
    chmod +x "${PREFIX}/bin/${CROSS_ARCH}-linux-musl-libtool"

    # Compile and install libltdl
    cd "libltdl"
    echo -e "${GREEN}Compiling libltdl...${RESET}"
    ./configure \
        --host="${CROSS_ARCH}"-linux-musl \
        --prefix="${SYSROOT}/usr" \
        --enable-static \
        --disable-shared \
        --enable-ltdl-install \
        CC="${CC}" \
        AR="${AR}" \
        LD="${LD}" \
        RANLIB="${RANLIB}" \
        CFLAGS="${CFLAGS_NOPIE}" \
        LDFLAGS="--sysroot=${SYSROOT} -L${SYSROOT}/lib"
    make -j"$JOBS"
    make install
}

# Download and compile libtranscript
get_libtranscript()
{
    cd "${CURR_DIR}/build"

    # Skip if already compiled
    if [ ! -f "$SYSROOT/usr/lib/libtranscript.a" ]; then
        echo -e "${GREEN}Downloading libtranscript...${RESET}"
        DIR="libtranscript-${LIBTRANSCRIPT_VER}"
        ARC="${DIR}.tar.bz2"

        # Download source
        wget_download "" "${LIBT3_SRC_1}/${ARC}" \
            "${LIBT3_SRC_2}/${DIR}/${ARC}"

        # Extract source
        if [ -d $DIR ]; then
            echo -e "${YELLOW}libtranscript's source archive is already present, re-extracting before proceeding...${RESET}"
            rm -rf $DIR
        fi
        tar xjf $ARC
        cd $DIR

        # Force real libltdl usage instead of the raw-dlfcn shim
        sed -i 's/#ifdef HAS_DLFCN/#if 0/' src/transcript_dlfcn.h

        unset LTSHARED

        # Compile and install libtranscript library
        echo -e "${GREEN}Compiling libtranscript library...${RESET}"
        ./configure \
            --host="${CROSS_ARCH}"-linux-musl \
            --prefix=/usr \
            CC="${CC}" \
            CXX="${CXX}" \
            AR="${AR}" \
            LD="${LD}" \
            RANLIB="${RANLIB}" \
            CFLAGS="${CFLAGS_COMMON}" \
            LDFLAGS="--sysroot=${SYSROOT} -L${SYSROOT}/usr/lib -lltdl"
        make -j"$JOBS"
        rm -rf "$SYSROOT/usr/lib/transcript1"
        mkdir -p "$SYSROOT/usr/lib/transcript1"
        make install DESTDIR="${SYSROOT}"

        # Modify libtool archive's libdir to target the cross-compiler's, and not
        # the host's
        sed -i "s|^libdir='/usr/lib'|libdir='${SYSROOT}/usr/lib'|" "$SYSROOT/usr/lib/libtranscript.la"
        # Add -lltdl to Libs.private since libtranscript now links against real
        # libltdl
        sed -i '/^Libs.private:/s/$/ -lltdl/' "$SYSROOT/usr/lib/pkgconfig/libtranscript.pc"

        # Need to assemble our own archive to produce a usable static library
        OBJS=$(find src/.libs -maxdepth 1 -name '*.o')
        "${AR}" rcs "$SYSROOT/usr/lib/libtranscript.a" $OBJS
        
        # Compile and install libtranscript codec modules
        echo -e "${GREEN}Compiling libtranscript codec modules...${RESET}"
        make -f mk/libtranscript -j"$JOBS" modules tables
        mkdir -p "$SYSROOT/usr/lib/transcript1"
        find src/modules src/tables -maxdepth 1 -name '*.ltc' -exec cp {} "$SYSROOT/usr/lib/transcript1/" \;
    else
        echo -e "${LIGHT_RED}libtranscript already compiled, skipping...${RESET}"
    fi

    # Copy needed .ltc codec plugins
    mkdir -p "${DESTDIR}/usr/lib/transcript1"
    for CODEC in ascii.ltc iso88591.ltc utf8.ltc iso885921999.ltc iso8859131998.ltc iso8859151999.ltc; do
        cp "$SYSROOT/usr/lib/transcript1/$CODEC" "${DESTDIR}/usr/lib/transcript1/"
    done
}

# Download and compile libunistring
get_libunistring()
{
    cd "${CURR_DIR}/build"

    # Skip if already compiled
    if [ -f "$SYSROOT/usr/lib/libunistring.a" ]; then
        echo -e "${LIGHT_RED}libunistring already compiled, skipping...${RESET}"
        return
    fi

    echo -e "${GREEN}Downloading libunistring...${RESET}"
    DIR="libunistring-${LIBUNISTRING_VER}"
    ARC="${DIR}.tar.xz"
    URI="${LIBUNISTRING_SRC}/${ARC}"

    # Download source
    wget_download "" "$URI"

    # Extract source
    if [ -d $DIR ]; then
        echo -e "${YELLOW}libunistring's source archive is already present, re-extracting before proceeding...${RESET}"
        rm -rf $DIR
    fi
    tar xf $ARC
    cd $DIR

    # Compile and install
    echo -e "${GREEN}Compiling libunistring...${RESET}"
    ./configure \
        --host="${CROSS_ARCH}"-linux-musl \
        --prefix="${SYSROOT}/usr" \
        --enable-static \
        --disable-shared \
        CC="${CC_STATIC}" \
        CXX="${CXX_STATIC}" \
        AR="${AR}" \
        LD="${LD}" \
        RANLIB="${RANLIB}" \
        CFLAGS="${CFLAGS_NOPIE}" \
        LDFLAGS="-static -static-libgcc -no-pie -Wl,-static -L${PREFIX}/lib -L${SYSROOT}/lib"
    make -j"$JOBS"
    make install
}

# Download and compile liburcu
get_liburcu()
{
    cd "${CURR_DIR}/build"

    # Skip if already compiled
    if [ -f "$SYSROOT/usr/lib/liburcu.a" ]; then
        echo -e "${LIGHT_RED}liburcu already compiled, skipping...${RESET}"
        return
    fi

    # Download source
    if [ -d userspace-rcu ]; then
        echo -e "${YELLOW}liburcu source already present, resetting...${RESET}"
        cd userspace-rcu
        git config --global --add safe.directory "${CURR_DIR}"/build/userspace-rcu
        git reset --hard
        git clean -fdx
    else
        echo -e "${GREEN}Downloading liburcu...${RESET}"
        git clone --depth=1 --branch "v$LIBURCU_VER" "$LIBURCU_SRC"
        cd userspace-rcu
    fi

    # Compile and install
    echo -e "${GREEN}Compiling liburcu...${RESET}"
    ./bootstrap
    ./configure \
        --host="$HOST" \
        --prefix="${SYSROOT}/usr" \
        --enable-static \
        --disable-shared \
        CC="$CC_STATIC" \
        AR="$AR" \
        RANLIB="$RANLIB" \
        CFLAGS="${CFLAGS_NOPIE}" \
        LDFLAGS="-static -L${SYSROOT}/lib"
    make -j"$JOBS"
    make install
}

# Download and compile util-linux for libuuid
get_libuuid()
{
    mkdir -p "${CURR_DIR}/build/libuuid"
    cd "${CURR_DIR}/build/libuuid"

    # Skip if already compiled
    if [ -f "${SYSROOT}/usr/lib/libuuid.a" ] &&
       [ -f "${SYSROOT}/usr/include/uuid/uuid.h" ]; then
        echo -e "${LIGHT_RED}util-linux for libuuid already compiled, skipping...${RESET}"
        return
    fi

    # Download source
    if [ -d util-linux ]; then
        echo -e "${YELLOW}util-linux for libuuid source already present, resetting...${RESET}"
        cd util-linux
        git config --global --add safe.directory "${CURR_DIR}"/build/libuuid/util-linux
        git reset --hard
        git clean -fdx
    else
        echo -e "${GREEN}Downloading util-linux for libuuid...${RESET}"
        git clone --depth=1 --branch v$UTIL_LINUX_VER $UTIL_LINUX_SRC
        cd util-linux
    fi

    # Compile and install
    echo -e "${GREEN}Compiling util-linux for libuuid...${RESET}"
    ./autogen.sh
    ./configure \
        --host="${HOST}" \
        --prefix="${SYSROOT}/usr" \
        --disable-all-programs \
        --enable-libuuid \
        --disable-shared \
        --enable-static \
        --without-python \
        --disable-nls \
        CC="${CC_STATIC}" \
        CFLAGS="${CFLAGS_NOPIE}" \
        CPPFLAGS="-I${PREFIX}/include" \
        LDFLAGS="-L${PREFIX}/lib -static" \
        PKG_CONFIG_PATH="${PREFIX}/lib/pkgconfig"
    make TINFO_LIBS="" -j"$JOBS"
    make install
}

# Download and compile libuv
get_libuv()
{
    cd "${CURR_DIR}/build"

    # Skip if already compiled
    if [ -f "$SYSROOT/usr/lib/libuv.a" ]; then
        echo -e "${LIGHT_RED}libuv already compiled, skipping...${RESET}"
        return
    fi

    # Download source
    if [ -d libuv ]; then
        echo -e "${YELLOW}libuv source already present, resetting...${RESET}"
        cd libuv
        git config --global --add safe.directory "${CURR_DIR}"/build/libuv
        git reset --hard
        git clean -fdx
    else
        echo -e "${GREEN}Downloading libuv...${RESET}"
        git clone --depth=1 --branch "v$LIBUV_VER" "$LIBUV_SRC"
        cd libuv
    fi

    # Compile and install
    echo -e "${GREEN}Compiling libuv...${RESET}"
    cmake -B build -S . \
        -DCMAKE_SYSTEM_NAME=Linux \
        -DCMAKE_SYSTEM_PROCESSOR=x86 \
        -DCMAKE_C_COMPILER="${CC_STATIC}" \
        -DCMAKE_AR="${AR}" \
        -DCMAKE_RANLIB="${RANLIB}" \
        -DCMAKE_STRIP="${STRIP}" \
        -DCMAKE_C_FLAGS="-Os -march=${ARCH}" \
        -DCMAKE_BUILD_TYPE=MinSizeRel \
        -DCMAKE_INSTALL_PREFIX="${SYSROOT}/usr" \
        -DBUILD_SHARED_LIBS=OFF \
        -DLIBUV_BUILD_TESTS=OFF \
        -DLIBUV_BUILD_BENCH=OFF
    cmake --build build -j"$JOBS"
    cmake --install build --prefix "${SYSROOT}/usr"
}

# Download and compile libxlsxwriter
get_libxlsxwriter()
{
    cd "${CURR_DIR}/build"

    # Skip if already compiled
    if [ -f "${PREFIX}/lib/libxlsxwriter.a" ]; then
        echo -e "${LIGHT_RED}libxlsxwriter already compiled, skipping...${RESET}"
        return
    fi

    # Download source
    if [ -d libxlsxwriter ]; then
        echo -e "${YELLOW}libxlsxwriter source already present, resetting...${RESET}"
        cd libxlsxwriter
        git config --global --add safe.directory "${CURR_DIR}/build/libxlsxwriter"
        git reset --hard
    else
        echo -e "${GREEN}Downloading libxlsxwriter...${RESET}"
        git clone --branch v${LIBXLSXWRITER_VER} $LIBXLSXWRITER_SRC
        cd libxlsxwriter
    fi

    # Compile and install
    echo -e "${GREEN}Compiling libxlsxwriter...${RESET}"
    make \
        CC="$CC_STATIC" \
        AR="$AR" \
        RANLIB="$RANLIB" \
        CFLAGS="${CFLAGS_NOPIE}" \
        LDFLAGS="-static -L$PREFIX/lib -L$SYSROOT/usr/lib" \
        MINIZIP=1 \
        -j"$JOBS"
    cp -r include/* "$PREFIX/include/"
    cp src/libxlsxwriter.a "$PREFIX/lib/"
}

# Download and compile libxml2
get_libxml2()
{
    cd "${CURR_DIR}/build"

    # Skip if already compiled
    if [ -f "${PREFIX}/lib/libxml2.a" ]; then
        echo -e "${LIGHT_RED}libxml2 already compiled, skipping...${RESET}"
        return
    fi

    # Download source
    if [ -d libxml2 ]; then
        echo -e "${YELLOW}libxml2 source already present, resetting...${RESET}"
        cd libxml2
        git config --global --add safe.directory "${CURR_DIR}"/build/libxml2
        git reset --hard
    else
        echo -e "${GREEN}Downloading libxml2...${RESET}"
        git clone --branch v${LIBXML2_VER} $LIBXML2_SRC
        cd libxml2
    fi

    # Compile and install
    echo -e "${GREEN}Compiling libxml2...${RESET}"
    ./autogen.sh
    ./configure \
        --host="${HOST}" \
        --prefix="${PREFIX}" \
        --disable-shared \
        --enable-static \
        CC="${CC_STATIC}"
    make -j"$JOBS"
    make install

    mkdir -p "${SYSROOT}/usr/lib/pkgconfig" "${SYSROOT}/usr/include"
    ln -sf "${PREFIX}/lib/libxml2.a" "${SYSROOT}/usr/lib/libxml2.a"
    ln -sf "${PREFIX}/include/libxml2" "${SYSROOT}/usr/include/libxml2"
    ln -sf "${PREFIX}/lib/pkgconfig/libxml-2.0.pc" "${SYSROOT}/usr/lib/pkgconfig/libxml-2.0.pc"
}

# Download and compile libzip
get_libzip()
{
    cd "${CURR_DIR}/build"

    # Skip if already compiled
    if [ -f "$PREFIX/lib/libzip.a" ]; then
        echo -e "${LIGHT_RED}libzip already compiled, skipping...${RESET}"
        return
    fi

    # Download source
    if [ -d libzip ]; then
        echo -e "${YELLOW}libzip source already present, resetting...${RESET}"
        cd libzip
        git config --global --add safe.directory "${CURR_DIR}"/build/libzip
        git reset --hard
        git clean -fdx
    else
        echo -e "${GREEN}Downloading libzip...${RESET}"
        git clone --branch v${LIBZIP_VER} $LIBZIP_SRC
        cd libzip
    fi

    # Compile and install
    echo -e "${GREEN}Compiling libzip...${RESET}"
    cmake -DCMAKE_INSTALL_PREFIX="${SYSROOT}/usr" \
        -DCMAKE_C_COMPILER="$CC_STATIC" \
        -DCMAKE_SYSTEM_NAME=Linux \
        -DCMAKE_SYSTEM_PROCESSOR="${ARCH}" \
        -DBUILD_SHARED_LIBS=OFF \
        -DENABLE_GNUTLS=OFF \
        -DENABLE_MBEDTLS=OFF \
        -DENABLE_OPENSSL=OFF \
        -DENABLE_ZSTD=OFF \
        -DENABLE_BZIP2=OFF \
        -DENABLE_LZMA=OFF \
        -DZLIB_LIBRARY="$PREFIX/lib/libz.a" \
        -DZLIB_INCLUDE_DIR="$PREFIX/include" \
        -DBUILD_TOOLS=OFF \
        -DBUILD_EXAMPLES=OFF \
        -DBUILD_DOC=OFF \
        -DBUILD_REGRESS=OFF \
        -DBUILD_FUZZERS=OFF
    make zip -j"$JOBS"
    cp lib/libzip.a "${PREFIX}/lib/"
    cp zipconf.h "${PREFIX}/include/"
    cp lib/zip.h "${PREFIX}/include/"
}

# Download and compile LZ4
get_lz4()
{
    cd "${CURR_DIR}/build"

    # Skip if already compiled
    if [ -f "$SYSROOT/usr/lib/liblz4.a" ]; then
        echo -e "${LIGHT_RED}LZ4 already compiled, skipping...${RESET}"
        return
    fi

    # Download source
    if [ -d lz4 ]; then
        echo -e "${YELLOW}LZ4 source already present, resetting...${RESET}"
        cd lz4
        git config --global --add safe.directory "${CURR_DIR}"/build/lz4
        git reset --hard
        git clean -fdx
    else
        echo -e "${GREEN}Downloading LZ4...${RESET}"
        git clone --depth=1 --branch "v$LZ4_VER" "$LZ4_SRC"
        cd lz4
    fi

    # Compile and install
    echo -e "${GREEN}Compiling LZ4...${RESET}"
    make -j"$JOBS" \
        CC="${CC_STATIC}" \
        AR="${AR}" \
        RANLIB="${RANLIB}" \
        CFLAGS="${CFLAGS_NOPIE}" \
        BUILD_SHARED=no \
        BUILD_STATIC=yes \
        lib
    make DESTDIR="${SYSROOT}" PREFIX=/usr \
        CC="${CC_STATIC}" \
        AR="${AR}" \
        RANLIB="${RANLIB}" \
        CFLAGS="${CFLAGS_NOPIE}" \
        BUILD_SHARED=no \
        BUILD_STATIC=yes \
        -C lib install
}

# Download and compile musl-fts
get_musl_fts()
{
    cd "${CURR_DIR}/build"

    # Skip if already compiled
    if [ -f "${SYSROOT}/usr/lib/libfts.a" ] &&
       [ -f "${SYSROOT}/usr/include/fts.h" ]; then
        echo -e "${LIGHT_RED}musl-fts already compiled, skipping...${RESET}"
        return
    fi

    # Download source
    if [ -d musl-fts ]; then
        echo -e "${YELLOW}musl-fts source already present, resetting...${RESET}"
        cd musl-fts
        git config --global --add safe.directory "${CURR_DIR}/build/musl-fts"
        git reset --hard
        git clean -fdx
    else
        echo -e "${GREEN}Downloading musl-fts...${RESET}"
        git clone --depth=1 --branch "v${MUSL_FTS_VER}" "${MUSL_FTS_SRC}"
        cd musl-fts
    fi

    # Compile and install
    echo -e "${GREEN}Compiling musl-fts...${RESET}"
    ./bootstrap.sh
    ./configure \
        --host="$HOST" \
        --prefix="${SYSROOT}/usr" \
        --enable-static \
        --disable-shared \
        CC="$CC_STATIC" \
        AR="$AR" \
        RANLIB="$RANLIB" \
        CFLAGS="${CFLAGS_NOPIE}" \
        LDFLAGS="-static -L${SYSROOT}/lib"
    make -j"$JOBS"
    make install
}

# Download and compile Nettle
get_nettle()
{
    cd "${CURR_DIR}/build"

    # Skip if already compiled
    if [ -f "$SYSROOT/usr/lib/libnettle.a" ]; then
        echo -e "${LIGHT_RED}Nettle already compiled, skipping...${RESET}"
        return
    fi

    echo -e "${GREEN}Downloading Nettle...${RESET}"
    DIR="nettle-${NETTLE_VER}"
    ARC="${DIR}.tar.gz"
    URI="${NETTLE_SRC}/${ARC}"

    # Download source
    wget_download "" "$URI"

    # Extract source
    if [ -d $DIR ]; then
        echo -e "${YELLOW}Nettle's source archive is already present, re-extracting before proceeding...${RESET}"
        rm -rf $DIR
    fi
    tar xf $ARC
    cd $DIR

    # Compile and install
    echo -e "${GREEN}Compiling Nettle...${RESET}"
    ./configure \
        --host="$HOST" \
        --prefix="${SYSROOT}/usr" \
        --enable-static \
        --disable-shared \
        CC="$CC_STATIC" \
        AR="$AR" \
        RANLIB="$RANLIB" \
        CFLAGS="${CFLAGS_NOPIE}" \
        LDFLAGS="-static -L${SYSROOT}/lib"
    make -j"$JOBS"
    make install
}

# Download and compile nPth
get_npth()
{
    cd "${CURR_DIR}/build"

    # Skip if already compiled
    if [ -f "$SYSROOT/usr/lib/libnpth.a" ]; then
        echo -e "${LIGHT_RED}nPth already compiled, skipping...${RESET}"
        return
    fi

    echo -e "${GREEN}Downloading nPth...${RESET}"
    DIR="npth-${NPTH_VER}"
    ARC="${DIR}.tar.bz2"
    URI="${NPTH_SRC}/${ARC}"

    # Download source
    wget_download "" "$URI"

    # Extract source
    if [ -d $DIR ]; then
        echo -e "${YELLOW}nPth's source archive is already present, re-extracting before proceeding...${RESET}"
        rm -rf $DIR
    fi
    tar xjf $ARC
    cd $DIR

    # Compile and install
    echo -e "${GREEN}Compiling nPth...${RESET}"
    ./configure \
        --host="${CROSS_ARCH}"-linux-musl \
        --prefix="${SYSROOT}/usr" \
        --enable-static \
        --disable-shared \
        CC="${CC_STATIC}" \
        CXX="${CXX_STATIC}" \
        AR="${AR}" \
        LD="${LD}" \
        RANLIB="${RANLIB}" \
        CFLAGS="${CFLAGS_NOPIE}" \
        LDFLAGS="-static -static-libgcc -no-pie -Wl,-static -L${PREFIX}/lib -L${SYSROOT}/lib -L${SYSROOT}/usr/lib" \
        LIBS="-lgcc"
    make -j"$JOBS"
    make install
}

# Download and compile OpenSSL
get_openssl()
{
    cd "${CURR_DIR}/build"

    # Skip if already compiled
    if [ -f "$SYSROOT/lib/libssl.a" ]; then
        echo -e "${LIGHT_RED}OpenSSL already compiled, skipping...${RESET}"
        return
    fi

    # Download source
    if [ -d openssl ]; then
        echo -e "${YELLOW}OpenSSL source already present, resetting...${RESET}"
        cd openssl
        git config --global --add safe.directory "${CURR_DIR}"/build/openssl
        git reset --hard
        git clean -fdx
    else
        echo -e "${GREEN}Downloading OpenSSL...${RESET}"
        git clone --branch openssl-${OPENSSL_VER} $OPENSSL_SRC
        cd openssl
    fi

    # Compile and install
    echo -e "${GREEN}Compiling OpenSSL...${RESET}"
    ./Configure \
        linux-generic32 no-shared no-tests no-dso no-engine no-comp no-idea no-mdc2 no-rc5 no-camellia no-cast no-seed no-whirlpool no-ssl3 no-weak-ssl-ciphers no-srp no-psk no-nextprotoneg no-docs no-apps no-quic no-sctp no-srtp no-dtls no-dtls1 no-dtls1-method no-dtls1_2 no-dtls1_2-method no-ktls no-gost no-sm2 no-sm3 no-sm4 \
        --prefix="$SYSROOT" --openssldir=/etc/ssl \
        CC="${CC} -latomic" \
        AR="${AR}" \
        RANLIB="${RANLIB}"
    make -j"$JOBS"
    make install_sw
}

# Download and compile PCRE2
get_pcre2()
{
    cd "${CURR_DIR}/build"

    # Skip if already compiled
    if [ -f "$SYSROOT/usr/include/pcre2.h" ]; then
        echo -e "${LIGHT_RED}PCRE2 already compiled, skipping...${RESET}"
        return
    fi

    echo -e "${GREEN}Downloading PCRE2...${RESET}"
    DIR="pcre2-${PCRE2_VER}"
    ARC="${DIR}.tar.gz"
    URI="${PCRE2_SRC}/${DIR}/${ARC}"

    # Download source
    wget_download "" "$URI"

    # Extract source
    if [ -d $DIR ]; then
        echo -e "${YELLOW}PCRE2's source archive is already present, re-extracting before proceeding...${RESET}"
        rm -rf $DIR
    fi
    tar xf $ARC
    cd $DIR

    # Compile and install
    echo -e "${GREEN}Compiling PCRE2...${RESET}"
    ./configure \
        --host="${CROSS_ARCH}"-linux-musl \
        --prefix="${SYSROOT}/usr" \
        --enable-static \
        --disable-shared \
        CC="${CC_STATIC}" \
        CXX="${CXX_STATIC}" \
        AR="${AR}" \
        LD="${LD}" \
        RANLIB="${RANLIB}" \
        CFLAGS="${CFLAGS_NOPIE}" \
        LDFLAGS="-static -static-libgcc -no-pie -Wl,-static -L${PREFIX}/lib -L${SYSROOT}/lib"
    make -j"$JOBS"
    make install
}

# Download and compile a Rust nightly toolchain
get_rust()
{
    cd "${CURR_DIR}/build"

    # Skip if already compiled
    if [ -x "${CARGO_HOME}/bin/rustup" ]; then
        echo -e "${LIGHT_RED}Rust toolchain already installed, skipping...${RESET}"
        return
    fi

    # Download
    echo -e "${GREEN}Downloading rustup...${RESET}"
    curl --proto '=https' --tlsv1.2 -sSf https://sh.rustup.rs \
        | RUSTUP_HOME="${RUSTUP_HOME}" CARGO_HOME="${CARGO_HOME}" \
        sh -s -- -y --no-modify-path --profile minimal --default-toolchain \
        none

    # Compile and install
    echo -e "${GREEN}Installing Rust nightly...${RESET}"
    RUSTUP_HOME="${RUSTUP_HOME}" CARGO_HOME="${CARGO_HOME}" \
        "${CARGO_HOME}/bin/rustup" toolchain install nightly \
        --profile minimal
    RUSTUP_HOME="${RUSTUP_HOME}" CARGO_HOME="${CARGO_HOME}" \
        "${CARGO_HOME}/bin/rustup" component add rust-src \
        --toolchain nightly
}

# Download and compile S-Lang
get_slang()
{
    cd "${CURR_DIR}/build"

    # Skip if already compiled
    if [ -f "$SYSROOT/usr/lib/libslang.a" ]; then
        echo -e "${LIGHT_RED}S-Lang already compiled, skipping...${RESET}"
        return
    fi

    echo -e "${GREEN}Downloading S-Lang...${RESET}"
    DIR="slang-${SLANG_VER}"
    ARC="${DIR}.tar.bz2"
    URI="${SLANG_SRC}/${ARC}"

    # Download source
    wget_download "" "$URI"

    # Extract source
    if [ -d $DIR ]; then
        echo -e "${YELLOW}S-Lang's source archive is already present, re-extracting before proceeding...${RESET}"
        rm -rf $DIR
    fi
    tar xf $ARC
    cd $DIR

    # Compile and install
    echo -e "${GREEN}Compiling S-Lang...${RESET}"
    ./configure \
        --host="$HOST" \
        --prefix="${SYSROOT}/usr" \
        --without-png \
        --without-pcre \
        --without-onig \
        --without-z \
        --without-iconv \
        CC="$CC_STATIC" \
        AR="$AR" \
        RANLIB="$RANLIB" \
        CFLAGS="${CFLAGS_NOPIE}" \
        LDFLAGS="-static -L${SYSROOT}/lib -L${SYSROOT}/usr/lib"
    make static
    make install-static
}

# Download and compile Snappy
get_snappy()
{
    cd "${CURR_DIR}/build"

    # Skip if already compiled
    if [ -f "$SYSROOT/usr/lib/libsnappy.a" ]; then
        echo -e "${LIGHT_RED}Snappy already compiled, skipping...${RESET}"
        return
    fi

    # Download source
    if [ -d snappy ]; then
        echo -e "${YELLOW}Snappy source already present, resetting...${RESET}"
        cd snappy
        git config --global --add safe.directory "${CURR_DIR}"/build/snappy
        git reset --hard
        git clean -fdx
    else
        echo -e "${GREEN}Downloading Snappy...${RESET}"
        git clone --depth=1 --branch "$SNAPPY_VER" "$SNAPPY_SRC"
        cd snappy
    fi

    # Compile and install
    echo -e "${GREEN}Compiling Snappy...${RESET}"
    cmake -B build -S . \
        -DCMAKE_SYSTEM_NAME=Linux \
        -DCMAKE_SYSTEM_PROCESSOR=x86 \
        -DCMAKE_C_COMPILER="${CC_STATIC}" \
        -DCMAKE_CXX_COMPILER="${CXX_STATIC}" \
        -DCMAKE_AR="${AR}" \
        -DCMAKE_RANLIB="${RANLIB}" \
        -DCMAKE_STRIP="${STRIP}" \
        -DCMAKE_C_FLAGS="-Os -march=${ARCH}" \
        -DCMAKE_CXX_FLAGS="-Os -march=${ARCH}" \
        -DCMAKE_BUILD_TYPE=MinSizeRel \
        -DCMAKE_INSTALL_PREFIX="${SYSROOT}/usr" \
        -DBUILD_SHARED_LIBS=OFF \
        -DSNAPPY_BUILD_TESTS=OFF \
        -DSNAPPY_BUILD_BENCHMARKS=OFF
    cmake --build build -j"$JOBS"
    cmake --install build --prefix "${SYSROOT}/usr"
}

# Download and compile SQLite
get_sqlite()
{
    cd "${CURR_DIR}/build"

    # Skip if already compiled
    if [ -f "${SYSROOT}/usr/lib/libsqlite3.a" ]; then
        echo -e "${LIGHT_RED}SQLite already compiled, skipping...${RESET}"
        return
    fi

    DIR="sqlite-autoconf-${SQLITE_VER}"
    ARC="${DIR}.tar.gz"

    # Download source
    wget_download "" "${SQLITE_SRC}/${ARC}"

    # Extract source
    if [ -d $DIR ]; then
        echo -e "${YELLOW}SQLite source already present, re-extracting before proceeding...${RESET}"
        rm -rf $DIR
    fi
    tar xzf $ARC
    cd $DIR

    # Compile and install
    echo -e "${GREEN}Compiling SQLite...${RESET}"
    ./configure \
        --host="${HOST}" \
        --prefix="${SYSROOT}/usr" \
        --disable-shared \
        --enable-static \
        --disable-readline \
        CC="${CC_STATIC}" \
        CFLAGS="${CFLAGS_NOPIE} -Os -ffunction-sections -fdata-sections" \
        LDFLAGS="-static"
    make -j"$JOBS"
    make install
}

# Download and compile libsysfs
get_libsysfs()
{
    cd "${CURR_DIR}/build"

    # Skip if already compiled
    if [ -f "$SYSROOT/usr/lib/libsysfs.a" ]; then
        echo -e "${LIGHT_RED}libsysfs already compiled, skipping...${RESET}"
        return
    fi

    # Download source
    if [ -d sysfsutils ]; then
        echo -e "${YELLOW}libsysfs source already present, resetting...${RESET}"
        cd sysfsutils
        git config --global --add safe.directory "${CURR_DIR}"/build/sysfsutils
        git reset --hard
        git clean -fdx
    else
        echo -e "${GREEN}Downloading libsysfs...${RESET}"
        git clone --depth=1 --branch "v$SYSFSUTILS_VER" "$SYSFSUTILS_SRC"
        cd sysfsutils
    fi

    # Compile and install
    echo -e "${GREEN}Compiling libsysfs...${RESET}"
    autoreconf -fi
    ./configure \
        --host="${HOST}" \
        --prefix=/usr \
        --enable-static \
        --disable-shared \
        CC="${CC_STATIC}" \
        AR="${AR}" \
        RANLIB="${RANLIB}" \
        STRIP="${STRIP}" \
        CFLAGS="${CFLAGS_NOPIE} -ffunction-sections -fdata-sections" \
        CPPFLAGS="-I${SYSROOT}/include -I${PREFIX}/include" \
        LDFLAGS="-static -Wl,--gc-sections -L${PREFIX}/lib"
    make -j"$JOBS"
    make DESTDIR="$SYSROOT" install
}

# Download and compile xxHash
get_xxhash()
{
    cd "${CURR_DIR}/build"

    # Skip if already compiled
    if [ -f "$SYSROOT/usr/lib/libxxhash.a" ]; then
        echo -e "${LIGHT_RED}xxHash already compiled, skipping...${RESET}"
        return
    fi

    # Download source
    if [ -d xxHash ]; then
        echo -e "${YELLOW}xxHash source already present, resetting...${RESET}"
        cd xxHash
        git config --global --add safe.directory "${CURR_DIR}"/build/xxHash
        git reset --hard
        git clean -fdx
    else
        echo -e "${GREEN}Downloading xxHash...${RESET}"
        git clone --depth=1 --branch "v$XXHASH_VER" "$XXHASH_SRC"
        cd xxHash
    fi

    # Compile and install
    echo -e "${GREEN}Compiling xxHash...${RESET}"
    make -j"$JOBS" \
        CC="${CC_STATIC}" \
        AR="${AR}" \
        CFLAGS="${CFLAGS_NOPIE}" \
        libxxhash.a
    make DESTDIR="${SYSROOT}" PREFIX=/usr \
        CC="${CC_STATIC}" \
        AR="${AR}" \
        CFLAGS="${CFLAGS_NOPIE}" \
        install
}

# Download and compile zlib and minizip
get_zlib()
{
    cd "${CURR_DIR}/build"

    # Skip if already compiled
    if [ -f "$SYSROOT/usr/lib/libz.a" ] && [ -f "$SYSROOT/usr/lib/libminizip.a" ]; then
        echo -e "${LIGHT_RED}zlib/minizip already compiled, skipping...${RESET}"
        return
    fi

    # Download source
    if [ -d zlib ]; then
        echo -e "${YELLOW}zlib source already present, resetting...${RESET}"
        cd zlib
        git config --global --add safe.directory "${CURR_DIR}"/build/zlib
        git reset --hard
        git clean -fdx
    else
        echo -e "${GREEN}Downloading zlib...${RESET}"
        git clone --branch v${ZLIB_VER} $ZLIB_SRC
        cd zlib
    fi

    echo -e "${GREEN}Compiling zlib...${RESET}"
    CC="$CC_STATIC" \
    CFLAGS="${CFLAGS_NOPIE}" \
    ./configure \
        --static \
        --prefix="${SYSROOT}/usr" \
    make -j"$JOBS"
    make install

    echo -e "${GREEN}Compiling minizip...${RESET}"
    cd contrib/minizip
    autoreconf -fi
    CC="$CC_STATIC" \
    CFLAGS="${CFLAGS_NOPIE}" \
    LDFLAGS="-L${SYSROOT}/usr/lib" \
    ./configure \
        --host="${HOST}" \
        --prefix="${SYSROOT}/usr" \
        --disable-shared \
        --enable-static
    make -j"$JOBS"
    make install
}

# Download and compile Zstandard
get_zstd()
{
    cd "${CURR_DIR}/build"

    # Skip if already compiled
    if [ -f "$SYSROOT/usr/lib/libzstd.a" ]; then
        echo -e "${LIGHT_RED}Zstandard already compiled, skipping...${RESET}"
        return
    fi

    # Download source
    if [ -d zstd ]; then
        echo -e "${YELLOW}Zstandard source already present, resetting...${RESET}"
        cd zstd
        git config --global --add safe.directory "${CURR_DIR}"/build/zstd
        git reset --hard
        git clean -fdx
    else
        echo -e "${GREEN}Downloading Zstandard...${RESET}"
        git clone --depth=1 --branch "v$ZSTD_VER" "$ZSTD_SRC"
        cd zstd
    fi

    # Compile and install
    echo -e "${GREEN}Compiling Zstandard...${RESET}"
    cmake -B build -S build/cmake \
        -DCMAKE_SYSTEM_NAME=Linux \
        -DCMAKE_SYSTEM_PROCESSOR=x86 \
        -DCMAKE_C_COMPILER="${CC_STATIC}" \
        -DCMAKE_AR="${AR}" \
        -DCMAKE_RANLIB="${RANLIB}" \
        -DCMAKE_STRIP="${STRIP}" \
        -DCMAKE_C_FLAGS="-Os -march=${ARCH}" \
        -DCMAKE_BUILD_TYPE=MinSizeRel \
        -DCMAKE_INSTALL_PREFIX="${SYSROOT}/usr" \
        -DZSTD_BUILD_SHARED=OFF \
        -DZSTD_BUILD_STATIC=ON \
        -DZSTD_BUILD_PROGRAMS=OFF \
        -DZSTD_BUILD_TESTS=OFF
    cmake --build build -j"$JOBS"
    cmake --install build --prefix "${SYSROOT}/usr"
}

# Download and compile x86emu
get_x86emu()
{
    cd "${CURR_DIR}/build"

    # Skip if already compiled
    if [ -f "$SYSROOT/usr/lib/libx86emu.a" ]; then
        echo -e "${LIGHT_RED}x86emu already compiled, skipping...${RESET}"
        return
    fi

    # Download source
    if [ -d libx86emu ]; then
        echo -e "${YELLOW}x86emu source already present, resetting...${RESET}"
        cd libx86emu
        git config --global --add safe.directory "${CURR_DIR}"/build/libx86emu
        git reset --hard
        git clean -fdx
    else
        echo -e "${GREEN}Downloading x86emu...${RESET}"
        git clone --branch $X86EMU_VER $X86EMU_SRC
        cd libx86emu
    fi

    echo -e "${GREEN}Compiling x86emu...${RESET}"
    for f in *.c; do
        "$CC_STATIC" -c -Os -march="${ARCH}" -static --sysroot="$SYSROOT" -I include -o "${f%.c}.o" "$f"
    done
    "$AR" rcs libx86emu.a *.o
    "$RANLIB" libx86emu.a
    install -D -m644 libx86emu.a "$SYSROOT/usr/lib/libx86emu.a"
    install -D -m644 include/x86emu.h "$SYSROOT/usr/include/x86emu.h"
}

# Download and build our forked ISOLINUX/EXTLINUX/SYSLINUX
get_patched_xlinux()
{
    cd "${CURR_DIR}/build"

    # Skip if already compiled
    if [ -f "${CURR_DIR}/build/syslinux/bios/extlinux/extlinux" ]; then
        echo -e "${LIGHT_RED}ISOLINUX/EXTLINUX/SYSLINUX already compiled, skipping...${RESET}"
        return
    fi

    # Download source
    if [ -d syslinux ]; then
        echo -e "${YELLOW}ISOLINUX/EXTLINUX/SYSLINUX source already present, resetting...${RESET}"
        cd syslinux
        git config --global --add safe.directory "${CURR_DIR}"/build/syslinux
        git reset --hard
        make clean || true
    else
        echo -e "${GREEN}Downloading ISOLINUX/EXTLINUX/SYSLINUX...${RESET}"
        git clone https://github.com/SharktasticA/syslinux.git
        cd syslinux
    fi

    # Patches for fixing "x.bin: too big (y > z)" issues
    sed -i 's/\$maxsize = \$padsize = 440;/\$maxsize = \$padsize = 500;/' mbr/checksize.pl
    sed -i 's/\$maxsize = \$padsize = 432;/\$maxsize = \$padsize = 500;/' mbr/checksize.pl
    sed -i 's/\$maxsize = \$padsize = 439;/\$maxsize = \$padsize = 500;/' mbr/checksize.pl

    # Fedora 44+ seems to need this specific patch...
    if $IS_FEDORA; then
        sed -i 's/-pie//g' core/Makefile
    fi

    # Compile and install
    echo -e "${GREEN}Compiling ISOLINUX/EXTLINUX/SYSLINUX...${RESET}"
    env -u LDFLAGS -u CPPFLAGS -u CC -u AR -u RANLIB -u STRIP -u LD \
        CFLAGS="-fcommon" make bios
}



######################################################
## BusyBox & core utilities building                ##
######################################################

# Disables the given boolean BusyBox feature (from =y)
disable_bb_feat()
{
    sed -i "s/^${1}=y\$/# ${1} is not set/" .config
}

# Enables the given boolean BusyBox feature (to =y)
enable_bb_feat()
{
    sed -i "s/^# ${1} is not set\$/${1}=y/" .config
}

# Merges a BusyBox .config fragment into .config
merge_bb_frag()
{
    local FRAG="$1"
    while IFS= read -r line; do
        case "$line" in
            CONFIG_*=*)
                local NAME="${line%%=*}"
                local VAL="${line#*=}"
                local ESC_VAL=$(printf '%s' "$VAL" | sed -e 's/[\&|]/\\&/g')

                if grep -q "^# $NAME is not set" .config; then
                    # Currently disabled: turn into a value
                    sed -i "s|^# $NAME is not set|$NAME=$ESC_VAL|" .config
                elif grep -q "^$NAME=" .config; then
                    # Already has a value: overwrite the value
                    sed -i "s|^$NAME=.*|$NAME=$ESC_VAL|" .config
                else
                    # Not present: append
                    echo "$NAME=$value" >> .config
                fi
                ;;
        esac
    done < "$FRAG"
}

# Download and compile BusyBox
get_busybox()
{
    cd "${CURR_DIR}/build"

    BUSYBOX="busybox-${BUSYBOX_VER}"
    BUSYBOX_ARC="${BUSYBOX}.tar.bz2"
    BUSYBOX_URI="${BUSYBOX_SRC}/${BUSYBOX_ARC}"

    # Download source
    echo -e "${GREEN}Downloading BusyBox...${RESET}"
    wget_download "" "$BUSYBOX_URI"

    # Extract source
    if [ -d $BUSYBOX ]; then
        echo -e "${YELLOW}BusyBox's source archive is already present, re-extracting before proceeding...${RESET}"
        rm -rf $BUSYBOX
    fi
    tar -xjf $BUSYBOX_ARC
    cd $BUSYBOX

    # Patch to fix error with running menuconfig
    sed -i 's/main() {}/int main() {}/' \
        scripts/kconfig/lxdialog/check-lxdialog.sh

    # Patch BusyBox's eject and volname to default to /dev/sr0 not
    # /dev/cdrom
    sed -i 's|"/dev/cdrom"|"/dev/sr0"|' util-linux/eject.c
    sed -i 's|"/dev/cdrom"|"/dev/sr0"|' miscutils/volname.c

    # Patch login timeout to 0
    sed -i 's/getenv("LOGIN_TIMEOUT") ? : "60"/getenv("LOGIN_TIMEOUT") ? : "0"/' loginutils/login.c

    # Patch "Please press Enter to activate this console" message to not
    # include a prefixing new line
    sed -i 's|\\nPlease|Please|' init/init.c

    echo -e "${GREEN}Copying base ${DIST} BusyBox .config file...${RESET}"
    if [[ "$ID" == "shork-"*86 ]]; then
        cp "$CONFIGS_DIR"/busybox/busybox.config.base .config
    elif [ "$ID" == "shork-disc" ]; then
        cp "$CONFIGS_DIR"/busybox/busybox.config.base.disc .config
    elif [ "$ID" == "shork-diskette" ]; then
        cp "$CONFIGS_DIR"/busybox/busybox.config.base.diskette .config
    fi

    # Ensure BusyBox behaves with our toolchain
    sed -i "s|^CONFIG_CROSS_COMPILER_PREFIX=.*|CONFIG_CROSS_COMPILER_PREFIX=\"${PREFIX}/bin/${CROSS_ARCH}-linux-musl-\"|" .config
    sed -i "s|^CONFIG_SYSROOT=.*|CONFIG_SYSROOT=\"${SYSROOT}\"|" .config
    sed -i "s|^CONFIG_EXTRA_CFLAGS=.*|CONFIG_EXTRA_CFLAGS=\"${CFLAGS_NOPIE}\"|" .config
    sed -i "s|^CONFIG_EXTRA_LDFLAGS=.*|CONFIG_EXTRA_LDFLAGS=\"-no-pie -static -L${PREFIX}/lib\"|" .config
    sed -i "s|^CONFIG_EXTRA_LDLIBS=.*|CONFIG_EXTRA_LDLIBS=\"${LDLIBS_COMMON}\"|" .config

    # Patch in swap partition identification in lsblk implementation
    echo -e "${GREEN}Applying 1.38.0_lsblk_swap patch...${RESET}"
    patch -p1 < "${PATCHES_DIR}/busybox/1.38.0_lsblk_swap.patch"

    if [ "$BUILD_TYPE" != "micro" ]; then
        if [ "$ID" == "shork-diskette" ] && 
             "$ENABLE_CDROM" == true ]; then
            echo -e "${GREEN}Enabling BusyBox's filesystem utilities...${RESET}"
            merge_bb_frag "${CONFIGS_DIR}/busybox/busybox.config.fs.frag"
        fi

        if $ENABLE_FB; then
            echo -e "${GREEN}Enabling BusyBox's fbset and fbsplash utilities...${RESET}"
            merge_bb_frag "${CONFIGS_DIR}/busybox/busybox.config.fb.frag"
        fi

        if $ENABLE_HELP_VERBOSE; then
            echo -e "${GREEN}Enabling BusyBox's verbose --help...${RESET}"
            merge_bb_frag "${CONFIGS_DIR}/busybox/busybox.config.help.frag"
        fi
        
        if $ENABLE_LOOP; then
            echo -e "${GREEN}Enabling BusyBox's losetup utility...${RESET}"
            merge_bb_frag "${CONFIGS_DIR}/busybox/busybox.config.loop.frag"
        fi
        
        if $ENABLE_MODULES; then
            echo -e "${GREEN}Enabling BusyBox's Linux kernel modules utilities...${RESET}"
            merge_bb_frag "${CONFIGS_DIR}/busybox/busybox.config.modules.frag"
        fi

        if $ENABLE_MULTIUSER_REAL; then
            echo -e "${GREEN}Enabling BusyBox's multi-user utilities...${RESET}"
            merge_bb_frag "${CONFIGS_DIR}/busybox/busybox.config.multiuser.frag"
            
            echo -e "${GREEN}Applying 1.37.0-1.38.0_musl_utmp patch...${RESET}"
            patch -p1 < "${PATCHES_DIR}/busybox/1.37.0-1.38.0_musl_utmp.patch"
        fi
        
        if $ENABLE_NET_ETH; then
            echo -e "${GREEN}Enabling BusyBox's networking utilities...${RESET}"
            merge_bb_frag "${CONFIGS_DIR}/busybox/busybox.config.net.frag"
            if ! $ENABLE_MULTIUSER_REAL; then
                disable_bb_feat "CONFIG_FEATURE_FTPD_AUTHENTICATION"
            fi
        fi

        if $ENABLE_USB; then
            echo -e "${GREEN}Enabling BusyBox's USB-related utilities...${RESET}"
            merge_bb_frag "${CONFIGS_DIR}/busybox/busybox.config.usb.frag"
            yes | make oldconfig
        fi

        if $INCLUDE_BIND9_DNSUTILS; then
            echo -e "${GREEN}Disabling BusyBox's nslookup implementation in favour of BIND9's...${RESET}"
            disable_bb_feat "CONFIG_NSLOOKUP"
            disable_bb_feat "CONFIG_FEATURE_NSLOOKUP_BIG"
            disable_bb_feat "CONFIG_FEATURE_NSLOOKUP_LONG_OPTIONS"
        fi

        if $INCLUDE_DOSFSTOOLS; then
            echo -e "${GREEN}Disabling BusyBox's mkdosfs/mkfs.vfat implementation in favour of dosfstools'...${RESET}"
            disable_bb_feat "CONFIG_MKDOSFS"
            disable_bb_feat "CONFIG_MKFS_VFAT"
        fi

        if $INCLUDE_E2FSPROGS; then
            echo -e "${GREEN}Disabling BusyBox's blkid, chattr, fsck, lsattr, mke2fs/mkfs.ext2, tune2fs and uuidgen implementations in favour of e2fsprogs'...${RESET}"
            disable_bb_feat "CONFIG_BLKID"
            disable_bb_feat "CONFIG_CHATTR"
            disable_bb_feat "CONFIG_FEATURE_BLKID_TYPE"
            disable_bb_feat "CONFIG_FSCK"
            disable_bb_feat "CONFIG_LSATTR"
            disable_bb_feat "CONFIG_MKE2FS"
            disable_bb_feat "CONFIG_MKFS_EXT2"
            disable_bb_feat "CONFIG_TUNE2FS"
            disable_bb_feat "CONFIG_UUIDGEN"
        fi

        if $INCLUDE_GCC; then
            echo -e "${GREEN}Disabling BusyBox's ar and strings implementations in favour of GNU Bintuils'...${RESET}"
            disable_bb_feat "CONFIG_AR"
            disable_bb_feat "CONFIG_FEATURE_AR_LONG_FILENAMES"
            disable_bb_feat "CONFIG_FEATURE_AR_CREATE"
            disable_bb_feat "CONFIG_STRINGS"
        fi

        if $INCLUDE_PCIUTILS; then
            echo -e "${GREEN}Disabling BusyBox's lspci implementation in favour of pciutils'...${RESET}"
            disable_bb_feat "CONFIG_LSPCI"
        fi

        if $INCLUDE_UTIL_LINUX; then
            echo -e "${GREEN}Disabling BusyBox's fdisk implementation in favour of util-linux's...${RESET}"
            disable_bb_feat "CONFIG_FDISK"
            disable_bb_feat "CONFIG_FEATURE_FDISK_BLKSIZE"
            disable_bb_feat "CONFIG_FEATURE_FDISK_WRITABLE"
            disable_bb_feat "CONFIG_FEATURE_FDISK_ADVANCED"
        fi

        if $INCLUDE_VIM; then
            echo -e "${GREEN}Disabling BusyBox's xxd implementation in favour of Vim's...${RESET}"
            disable_bb_feat "CONFIG_XXD"
        fi
    else
        echo -e "${GREEN}Enabling SHORK 486/586 Micro BusyBox tweaks...${RESET}"
        merge_bb_frag "${CONFIGS_DIR}/busybox/busybox.config.micro.frag"
    fi

    # Compile and install
    echo -e "${GREEN}Compiling BusyBox...${RESET}"
    make ARCH=x86 -j"$JOBS"
    make ARCH=x86 install

    echo -e "${GREEN}Installing BusyBox as the basis of our root filesystem...${RESET}"
    if [ -d "${DESTDIR}" ]; then
        sudo rm -r "${DESTDIR}"
    fi
    mv _install "${DESTDIR}"

    # Create symlinks needed for some programs
    [ ! -e "${DESTDIR}"/usr/bin/sed ]  && ln -s /bin/sed  "${DESTDIR}"/usr/bin/sed
    [ ! -e "${DESTDIR}"/usr/bin/grep ] && ln -s /bin/grep "${DESTDIR}"/usr/bin/grep
    [ ! -e "${DESTDIR}"/usr/bin/dd ]   && ln -s /bin/dd   "${DESTDIR}"/usr/bin/dd
}

# Download and compile strace
get_strace()
{
    cd "${CURR_DIR}/build"

    # Skip if already compiled
    if [ -f "${DESTDIR}/usr/bin/strace" ]; then
        echo -e "${LIGHT_RED}strace already compiled, skipping...${RESET}"
        return
    fi

    # Download source
    if [ -d strace ]; then
        echo -e "${YELLOW}strace source already present, resetting...${RESET}"
        cd strace
        git config --global --add safe.directory "${CURR_DIR}"/build/strace
        git reset --hard
    else
        echo -e "${GREEN}Downloading strace...${RESET}"
        git clone --branch v$STRACE_VER $STRACE_SRC
        cd strace
    fi

    # Compile and install
    echo -e "${GREEN}Compiling strace...${RESET}"
    ./bootstrap
    ./configure \
        --host="${HOST}" \
        --prefix=/usr \
        --disable-shared \
        --enable-static \
        CC="${CC_STATIC} " \
        CFLAGS="${CFLAGS_NOPIE} -ffunction-sections -fdata-sections" \
        LDFLAGS="-static -Wl,--gc-sections"
    make -j"$JOBS"
    make install DESTDIR="${DESTDIR}"
}

# Download and compile util-linux (cfdisk, fdisk, findmnt, lscpu, partx,
# sfdisk and whereis)
get_util_linux()
{
    cd "${CURR_DIR}/build"

    # Skip if already compiled
    if [ -f "${DESTDIR}/usr/sbin/cfdisk" ] &&
       [ -f "${DESTDIR}/usr/sbin/fdisk" ] &&
       [ -f "${DESTDIR}/usr/bin/findmnt" ] &&
       [ -f "${DESTDIR}/usr/bin/lscpu" ] &&
       [ -f "${DESTDIR}/usr/bin/partx" ] &&
       [ -f "${DESTDIR}/usr/sbin/sfdisk" ] &&
       [ -f "${DESTDIR}/usr/bin/whereis" ]; then
        echo -e "${LIGHT_RED}cfdisk, fdisk, findmnt, lscpu, partx, sfdisk and whereis from util-linux already compiled, skipping...${RESET}"
        return
    fi

    # Download source
    if [ -d util-linux ]; then
        echo -e "${YELLOW}util-linux source already present, resetting...${RESET}"
        cd util-linux
        git config --global --add safe.directory "${CURR_DIR}"/build/util-linux
        git reset --hard
        git clean -fdx
    else
        echo -e "${GREEN}Downloading util-linux...${RESET}"
        git clone --depth=1 --branch v$UTIL_LINUX_VER $UTIL_LINUX_SRC
        cd util-linux
    fi

    # Compile and install
    echo -e "${GREEN}Compiling util-linux...${RESET}"

    # In case "cannot find -ltinfo" error 
    export ac_cv_search_tigetstr='-lncursesw'
    export ac_cv_lib_tinfo_tigetstr='no'
    export LIBS="-lncursesw -lgpm"

    ./autogen.sh
    ./configure \
        --host="${HOST}" \
        --prefix=/usr \
        --disable-all-programs \
        --enable-fdisks \
        --enable-lsblk \
        --enable-partx \
        --enable-whereis \
        --enable-lscpu \
        --enable-libblkid \
        --enable-libfdisk \
        --enable-libmount \
        --enable-libsmartcols \
        --enable-libuuid \
        --disable-shared \
        --enable-static \
        --without-python \
        --without-tinfo \
        --disable-nls \
        --disable-widechar \
        CC="${CC_STATIC}" \
        CFLAGS="${CFLAGS_NOPIE}" \
        CPPFLAGS="-I${PREFIX}/include" \
        LDFLAGS="-L${PREFIX}/lib -static" \
        PKG_CONFIG_PATH="${PREFIX}/lib/pkgconfig"

    # Force findmnt to build
    sed -i 's/^S\["BUILD_FINDMNT_TRUE"\]="#"/S["BUILD_FINDMNT_TRUE"]=""/; s/^S\["BUILD_FINDMNT_FALSE"\]=""/S["BUILD_FINDMNT_FALSE"]="#"/' config.status
    ./config.status

    # In case "cannot find -ltinfo" error 
    for mf in Makefile libfdisk/Makefile disk-utils/Makefile misc-utils/Makefile libmount/Makefile libsmartcols/Makefile libuuid/Makefile libblkid/Makefile
    do
        [ -f "$mf" ] || continue
        sed -i 's/-ltinfo//g' "$mf"
        sed -i 's/^TINFO_LIBS *=.*/TINFO_LIBS = /' "$mf"
    done

    # Inject -lgpm flag into Makefile
    sed -i 's/^LIBS = /LIBS = -lgpm /' Makefile
   
    make TINFO_LIBS="" -j"$JOBS"
    for BIN in findmnt lscpu partx whereis; do
        install -D -m 755 "${BIN}" "${DESTDIR}/usr/bin/${BIN}"
    done
    for BIN in cfdisk fdisk sfdisk; do
        install -D -m 755 "${BIN}" "${DESTDIR}/usr/sbin/${BIN}"
    done

    # Fix potential linking issues with ncurses
    unset LIBS
    unset CFLAGS
    unset CPPFLAGS
    unset LDFLAGS
}



######################################################
## Kernel building                                  ##
######################################################

download_kernel()
{
    cd "${CURR_DIR}/build"
    if [ ! -d "linux" ]; then
        if [[ "$USE_TORVALDS" = true || "$LINUX_VER" == *-rc* ||
            "$LINUX_VER" =~ ^[0-9]+\.[0-9]+(\.0)?$ ]]; then
            git_clone "v$LINUX_VER" \
                "$LINUX_TORVALDS_SRC_1" \
                "$LINUX_TORVALDS_SRC_2"
        else
            git_clone "v$LINUX_VER" \
                "$LINUX_STABLE_SRC_1" \
                "$LINUX_STABLE_SRC_2"
        fi
        cd "${CURR_DIR}/build/linux"
        configure_kernel
    fi
}

configure_kernel()
{
    echo -e "${GREEN}Copying base ${DIST} kernel configuration file...${RESET}"

    if [[ "$ID" == "shork-"*86 ]] || [ "$ID" == "shork-disc" ]; then
        if [ "$BUILD_TYPE" = "micro" ]; then
            cp "$CONFIGS_DIR"/linux/linux.config.base.micro .config
        else
            cp "$CONFIGS_DIR"/linux/linux.config.base .config
        fi
    elif [ "$ID" == "shork-diskette" ]; then
        cp "$CONFIGS_DIR"/linux/linux.config.base.diskette .config
    fi

    FRAGS=""

    if [ "$TARGET_ARCH" = "486DX" ]; then
        echo -e "${GREEN}Configuring kernel for Intel 486DX/487SX + compatible...${RESET}"
        FRAGS+="${CONFIGS_DIR}/linux/linux.config.486dx.frag "
    elif [ "$TARGET_ARCH" = "586" ]; then
        echo -e "${GREEN}Configuring kernel for AMD K5 & Cyrix 5x86 (\"586\" w/o TSC)...${RESET}"
        FRAGS+="${CONFIGS_DIR}/linux/linux.config.586.frag "
    elif [ "$TARGET_ARCH" = "586TSC" ]; then
        echo -e "${GREEN}Configuring kernel for Intel Pentium (586 w/ TSC)...${RESET}"
        FRAGS+="${CONFIGS_DIR}/linux/linux.config.586-tsc.frag "
    elif [ "$TARGET_ARCH" = "586MMX" ]; then
        echo -e "${GREEN}Configuring kernel for Intel Pentium MMX (586 w/ TSC & MMX) or newer...${RESET}"
        FRAGS+="${CONFIGS_DIR}/linux/linux.config.586-mxx.frag "
    fi

    if [ "$BUILD_TYPE" != "micro" ]; then
        if $ENABLE_BTRFS; then
            echo -e "${GREEN}Enabling kernel-level Btrfs filesystem support...${RESET}"
            FRAGS+="${CONFIGS_DIR}/linux/linux.config.btrfs.frag "
        fi

        if $ENABLE_CDROM; then
            if [[ "$ID" == "shork-"*86 ]] || [ "$ID" == "shork-disc" ]; then
                echo -e "${GREEN}Enabling kernel-level CD-ROM & DVD-ROM support...${RESET}"
                FRAGS+="${CONFIGS_DIR}/linux/linux.config.cdrom.frag "
            elif [ "$ID" == "shork-diskette" ]; then
                echo -e "${GREEN}Enabling kernel-level block device support...${RESET}"
                FRAGS+="${CONFIGS_DIR}/linux/linux.config.block.frag "
            fi
        fi
        
        if $ENABLE_DMI; then
            echo -e "${GREEN}Enabling kernel-level DMI support...${RESET}"
            FRAGS+="${CONFIGS_DIR}/linux/linux.config.dmi.frag "
        fi

        if $ENABLE_EPOLL; then
            echo -e "${GREEN}Enabling kernel-level eventpoll support...${RESET}"
            FRAGS+="${CONFIGS_DIR}/linux/linux.config.epoll.frag "
        fi

        if $ENABLE_EVDEV; then
            echo -e "${GREEN}Enabling kernel-level event interface support...${RESET}"
            FRAGS+="${CONFIGS_DIR}/linux/linux.config.evdev.frag "
        fi

        if $ENABLE_EXFAT; then
            echo -e "${GREEN}Enabling kernel-level exFAT filesystem support...${RESET}"
            FRAGS+="${CONFIGS_DIR}/linux/linux.config.exfat.frag "
        fi
        
        if $ENABLE_FB; then
            echo -e "${GREEN}Enabling vesafb & vga16fb framebuffer support...${RESET}"
            FRAGS+="${CONFIGS_DIR}/linux/linux.config.fb.frag "
        fi

        if $ENABLE_HIGHMEM; then
            echo -e "${GREEN}Enabling kernel-level high memory support...${RESET}"
            FRAGS+="${CONFIGS_DIR}/linux/linux.config.highmem.frag "
        fi

        if $ENABLE_LOOP; then
            echo -e "${GREEN}Enabling kernel-level loopback device support...${RESET}"
            FRAGS+="${CONFIGS_DIR}/linux/linux.config.loop.frag "
        fi

        if $ENABLE_MODULES; then
            echo -e "${GREEN}Enabling loadable kernel module support...${RESET}"
            FRAGS+="${CONFIGS_DIR}/linux/linux.config.modules.frag "
        fi

        if $ENABLE_MOUSE; then
            echo -e "${GREEN}Enabling kernel-level mouse support...${RESET}"
            FRAGS+="${CONFIGS_DIR}/linux/linux.config.mouse.frag "
        fi

        if $ENABLE_MULTIUSER_KRN; then
            echo -e "${GREEN}Enabling kernel-level multi-user support...${RESET}"
            FRAGS+="${CONFIGS_DIR}/linux/linux.config.multiuser.frag "
        fi

        if $ENABLE_NET_BASE; then
            echo -e "${GREEN}Enabling kernel-level networking support (base)...${RESET}"
            FRAGS+="${CONFIGS_DIR}/linux/linux.config.net.base.frag "
        fi

        if $ENABLE_NET_ETH; then
            echo -e "${GREEN}Enabling kernel-level networking support (ethernet)...${RESET}"
            FRAGS+="${CONFIGS_DIR}/linux/linux.config.net.eth.frag "
        fi

        if $ENABLE_NET_PCMCIA; then
            echo -e "${GREEN}Enabling kernel-level networking support (PCMCIA)...${RESET}"
            FRAGS+="${CONFIGS_DIR}/linux/linux.config.net.pcmcia.frag "
        fi

        if $ENABLE_NFS; then
            echo -e "${GREEN}Enabling kernel-level NFS support...${RESET}"
            FRAGS+="${CONFIGS_DIR}/linux/linux.config.nfs.frag "
        fi

        if $ENABLE_NTFS; then
            echo -e "${GREEN}Enabling kernel-level NTFS filesystem support...${RESET}"
            FRAGS+="${CONFIGS_DIR}/linux/linux.config.ntfs.frag "
        fi

        if $ENABLE_PCMCIA; then
            echo -e "${GREEN}Enabling kernel-level PCMCIA support...${RESET}"
            FRAGS+="${CONFIGS_DIR}/linux/linux.config.pcmcia.frag "
        fi

        if $ENABLE_PREEMPT_FULL; then
            echo -e "${GREEN}Enabling full kernel preemption model...${RESET}"
            FRAGS+="${CONFIGS_DIR}/linux/linux.config.preempt-full.frag "
        fi

        if $ENABLE_SATA; then
            echo -e "${GREEN}Enabling kernel-level SATA support...${RESET}"
            FRAGS+="${CONFIGS_DIR}/linux/linux.config.sata.frag "
        fi

        if $ENABLE_SCSI_EXP; then
            echo -e "${GREEN}Enabling kernel-level SCSI media changer & tape drive support...${RESET}"
            FRAGS+="${CONFIGS_DIR}/linux/linux.config.scsi.exp.frag "
        fi

        if $ENABLE_SMP; then
            echo -e "${GREEN}Enabling kernel-level symmetric multiprocessing (SMP) support...${RESET}"
            FRAGS+="${CONFIGS_DIR}/linux/linux.config.smp.frag "
        fi

        if $ENABLE_SOUND; then
            echo -e "${GREEN}Enabling kernel-level sound support...${RESET}"
            FRAGS+="${CONFIGS_DIR}/linux/linux.config.sound.frag "
        fi

        if $ENABLE_SYSVIPC; then
            echo -e "${GREEN}Enabling kernel-level System V IPC support...${RESET}"
            FRAGS+="${CONFIGS_DIR}/linux/linux.config.sysvipc.frag "
        fi

        if $ENABLE_TASKSTATS; then
            echo -e "${GREEN}Enabling kernel-level taskstats support...${RESET}"
            FRAGS+="${CONFIGS_DIR}/linux/linux.config.taskstats.frag "
        fi

        if $ENABLE_UNICODE_CF; then
            echo -e "${GREEN}Enabling kernel-level Unicode casefolding support...${RESET}"
            FRAGS+="${CONFIGS_DIR}/linux/linux.config.unicode-cf.frag "
        fi

        if $ENABLE_USB; then
            echo -e "${GREEN}Enabling kernel-level USB & HID support...${RESET}"
            FRAGS+="${CONFIGS_DIR}/linux/linux.config.usb.frag "
        fi

        if $ENABLE_VM86; then
            echo -e "${GREEN}Enabling kernel-level VM86 support...${RESET}"
            FRAGS+="${CONFIGS_DIR}/linux/linux.config.vm86.frag "
        fi

        if $ENABLE_XFS; then
            echo -e "${GREEN}Enabling kernel-level XFS filesystem support...${RESET}"
            FRAGS+="${CONFIGS_DIR}/linux/linux.config.xfs.frag "
        fi

        if $ENABLE_ZSWAP; then
            echo -e "${GREEN}Enabling kernel-level zswap support...${RESET}"
            FRAGS+="${CONFIGS_DIR}/linux/linux.config.zswap.frag "
        fi
    fi

    if $PATCH_TEST; then
        echo -e "${GREEN}Enabling SHORK 486/586 kernel patch test...${RESET}"
        FRAGS+="${CONFIGS_DIR}/linux/linux.config.patchtest.frag "
    fi

    if [ -n "$PHYSICAL_START" ]; then
        echo -e "${GREEN}Setting custom Linux kernel physical address start...${RESET}"
        sed -i "s/CONFIG_PHYSICAL_START=0x100000/CONFIG_PHYSICAL_START=$PHYSICAL_START/" .config
    fi
    
    if [ -n "$FRAGS" ]; then
        ./scripts/kconfig/merge_config.sh -m .config "$FRAGS"
    fi
}

reset_kernel()
{
    cd "${CURR_DIR}/build/linux"

    CURR_TAG=$(git describe --tags --exact-match 2>/dev/null || echo "")
    if [ -n "$CURR_TAG" ] && [ "$CURR_TAG" != "v${LINUX_VER}" ]; then
        echo -e "${GREEN}Switching kernel version from ${CURR_TAG} to v${LINUX_VER}...${RESET}"
        reclone_kernel
        return
    fi

    echo -e "${GREEN}Resetting and cleaning Linux kernel...${RESET}"
    git config --global --add safe.directory "${CURR_DIR}"/build/linux || true
    git reset --hard || true
    git clean -fdx || true
    make clean
    git checkout "v${LINUX_VER}"

    configure_kernel
}

reclone_kernel()
{
    cd "${CURR_DIR}/build"
    echo -e "${GREEN}Recloning Linux kernel...${RESET}"
    sudo rm -r linux
    download_kernel
}

compile_kernel()
{   
    cd "${CURR_DIR}/build/linux/"

    # Remove "-dirty" suffix until I can clone the kernel to my own repo
    sed -i "s/printf '%s' -dirty/printf '%s'/" scripts/setlocalversion

    # Apply our patches
    if [[ "$LINUX_VER" == 7.3* ]] || [[ "$LINUX_VER" == 7.4* ]]; then
        echo -e "${GREEN}Applying 7.3.x_restore-387-586-elan-gx1-rdc321x-umc-winchip...${RESET}"
        patch -p1 < "${PATCHES_DIR}/linux/7.3.x/7.3.x_restore-387-586-elan-gx1-rdc321x-umc-winchip.patch"

        echo -e "${GREEN}Applying 7.1.x_restore-M486-M486SX-ELAN patch...${RESET}"
        patch -p1 < "${PATCHES_DIR}/linux/7.1.x/7.1.x_restore-M486-M486SX-ELAN.patch"

        echo -e "${GREEN}Applying 7.1.x_restore-pcmcia-hosts patch...${RESET}"
        patch -p1 < "${PATCHES_DIR}/linux/7.1.x/7.1.x_restore-pcmcia-hosts.patch"

        echo -e "${GREEN}Applying 7.1.x_restore-no-pci-devices patch...${RESET}"
        patch -p1 < "${PATCHES_DIR}/linux/7.1.x/7.1.x_restore-no-pci-devices.patch"

        echo -e "${GREEN}Applying 7.1.x_restore-pc110pad patch...${RESET}"
        patch -p1 < "${PATCHES_DIR}/linux/7.1.x/7.1.x_restore-pc110pad.patch"

        echo -e "${GREEN}Applying 7.2.x_restore-isa-pcmcia-net patch...${RESET}"
        patch -p1 < "${PATCHES_DIR}/linux/7.2.x/7.2.x_restore-isa-pcmcia-net.patch"

        echo -e "${GREEN}Applying 7.2.x_restore-arcnet-isa-pcmcia patch...${RESET}"
        patch -p1 < "${PATCHES_DIR}/linux/7.2.x/7.2.x_restore-arcnet-isa-pcmcia.patch"

        echo -e "${GREEN}Applying 7.2.x_restore-pcmcia-bt patch...${RESET}"
        patch -p1 < "${PATCHES_DIR}/linux/7.2.x/7.2.x_restore-pcmcia-bt.patch"

        echo -e "${GREEN}Applying 7.2.x_restore-mdacon patch...${RESET}"
        patch -p1 < "${PATCHES_DIR}/linux/7.2.x/7.2.x_restore-mdacon.patch"

        echo -e "${GREEN}Applying 7.2.x_restore-hgafb patch...${RESET}"
        patch -p1 < "${PATCHES_DIR}/linux/7.2.x/7.2.x_restore-hgafb.patch"

        echo -e "${GREEN}Applying 7.3.x_restore-doubletalk-pc patch...${RESET}"
        patch -p1 < "${PATCHES_DIR}/linux/7.3.x/7.3.x_restore-doubletalk-pc.patch"
    
        echo -e "${GREEN}Applying 7.3.x_restore-xircom-cardbus patch...${RESET}"
        patch -p1 < "${PATCHES_DIR}/linux/7.3.x/7.3.x_restore-xircom-cardbus.patch"
    elif [[ "$LINUX_VER" == 7.2* ]]; then
        echo -e "${GREEN}Applying 7.2.x_restore-387-586-elan-gx1-rdc321x-umc-winchip...${RESET}"
        patch -p1 < "${PATCHES_DIR}/linux/7.2.x/7.2.x_restore-387-586-elan-gx1-rdc321x-umc-winchip.patch"

        echo -e "${GREEN}Applying 7.1.x_restore-M486-M486SX-ELAN patch...${RESET}"
        patch -p1 < "${PATCHES_DIR}/linux/7.1.x/7.1.x_restore-M486-M486SX-ELAN.patch"

        echo -e "${GREEN}Applying 7.1.x_restore-pcmcia-hosts patch...${RESET}"
        patch -p1 < "${PATCHES_DIR}/linux/7.1.x/7.1.x_restore-pcmcia-hosts.patch"

        echo -e "${GREEN}Applying 7.1.x_restore-no-pci-devices patch...${RESET}"
        patch -p1 < "${PATCHES_DIR}/linux/7.1.x/7.1.x_restore-no-pci-devices.patch"

        echo -e "${GREEN}Applying 7.1.x_restore-pc110pad patch...${RESET}"
        patch -p1 < "${PATCHES_DIR}/linux/7.1.x/7.1.x_restore-pc110pad.patch"

        echo -e "${GREEN}Applying 7.2.x_restore-isa-pcmcia-net patch...${RESET}"
        patch -p1 < "${PATCHES_DIR}/linux/7.2.x/7.2.x_restore-isa-pcmcia-net.patch"

        echo -e "${GREEN}Applying 7.2.x_restore-arcnet-isa-pcmcia patch...${RESET}"
        patch -p1 < "${PATCHES_DIR}/linux/7.2.x/7.2.x_restore-arcnet-isa-pcmcia.patch"

        echo -e "${GREEN}Applying 7.2.x_restore-pcmcia-bt patch...${RESET}"
        patch -p1 < "${PATCHES_DIR}/linux/7.2.x/7.2.x_restore-pcmcia-bt.patch"

        echo -e "${GREEN}Applying 7.2.x_restore-doubletalk-pc patch...${RESET}"
        patch -p1 < "${PATCHES_DIR}/linux/7.2.x/7.2.x_restore-doubletalk-pc.patch"

        echo -e "${GREEN}Applying 7.2.x_restore-mdacon patch...${RESET}"
        patch -p1 < "${PATCHES_DIR}/linux/7.2.x/7.2.x_restore-mdacon.patch"

        echo -e "${GREEN}Applying 7.2.x_restore-hgafb patch...${RESET}"
        patch -p1 < "${PATCHES_DIR}/linux/7.2.x/7.2.x_restore-hgafb.patch"
    elif [[ "$LINUX_VER" == 7.1* ]]; then
        echo -e "${GREEN}Applying 7.1.x_restore-M486-M486SX-ELAN patch...${RESET}"
        patch -p1 < "${PATCHES_DIR}/linux/7.1.x/7.1.x_restore-M486-M486SX-ELAN.patch"

        echo -e "${GREEN}Applying 7.1.x_restore-pcmcia-hosts patch...${RESET}"
        patch -p1 < "${PATCHES_DIR}/linux/7.1.x/7.1.x_restore-pcmcia-hosts.patch"

        echo -e "${GREEN}Applying 7.1.x_restore-no-pci-devices patch...${RESET}"
        patch -p1 < "${PATCHES_DIR}/linux/7.1.x/7.1.x_restore-no-pci-devices.patch"

        echo -e "${GREEN}Applying 7.1.x_restore-pc110pad patch...${RESET}"
        patch -p1 < "${PATCHES_DIR}/linux/7.1.x/7.1.x_restore-pc110pad.patch"

        echo -e "${GREEN}Applying 7.1.x_restore-isa-pcmcia-net patch...${RESET}"
        patch -p1 < "${PATCHES_DIR}/linux/7.1.x/7.1.x_restore-isa-pcmcia-net.patch"
    fi

    if [[ "$LINUX_VER" == 7.4* ]]; then
        echo -e "${GREEN}Applying 7.4.x_fix-387-fpu-clone-sigfpe patch...${RESET}"
        patch -p1 < "${PATCHES_DIR}/linux/7.4.x/7.4.x_fix-387-fpu-clone-sigfpe.patch"

        echo -e "${GREEN}Applying 7.4.x_restore-cr4-read-fault-handler patch...${RESET}"
        patch -p1 < "${PATCHES_DIR}/linux/7.4.x/7.4.x_restore-fpu-emu-hooks.patch"

        echo -e "${GREEN}Applying 7.4.x_restore-cr4-read-fault-handler patch...${RESET}"
        patch -p1 < "${PATCHES_DIR}/linux/7.4.x/7.4.x_restore-cr4-read-fault-handler.patch"
    else
        echo -e "${GREEN}Applying 7.0.x_fix-387-fpu-clone-sigfpe patch...${RESET}"
        patch -p1 < "${PATCHES_DIR}/linux/7.0.x/7.0.x_fix-387-fpu-clone-sigfpe.patch"
    fi

    echo -e "${GREEN}Applying 7.0.x_force-486-fpu-check patch...${RESET}"
    patch -p1 < "${PATCHES_DIR}/linux/7.0.x/7.0.x_force-486-fpu-check.patch"

    echo -e "${GREEN}Applying 7.0.x_unsupported-486-586-msgs patch...${RESET}"
    patch -p1 < "${PATCHES_DIR}/linux/7.0.x/7.0.x_unsupported-486-586-msgs.patch"

    echo -e "${GREEN}Applying 7.0.x_vga16fb-force-ega-fix patch...${RESET}"
    patch -p1 < "${PATCHES_DIR}/linux/7.0.x/7.0.x_vga16fb-force-ega-fix.patch"

    echo -e "${GREEN}Applying 7.0.x_allow-preempt-none patch...${RESET}"
    patch -p1 < "${PATCHES_DIR}/linux/7.0.x/7.0.x_allow-preempt-none.patch"

    if [[ "$LINUX_VER" == 7.4* ]]; then
        echo -e "${GREEN}Applying 7.4.x_vgacon-noblink patch...${RESET}"
        patch -p1 < "${PATCHES_DIR}/linux/7.4.x/7.4.x_vgacon-noblink.patch"
    else
        patch -p1 < "${PATCHES_DIR}/linux/7.0.x/7.0.x_vgacon-noblink.patch"
    fi

    echo -e "${GREEN}Compiling Linux kernel...${RESET}"
    make ARCH=x86 olddefconfig
    make ARCH=x86 bzImage -j"$JOBS"
    $STRIP vmlinux

    echo -e "${GREEN}Installing Linux kernel image...${RESET}"
    mv arch/x86/boot/bzImage "${CURR_DIR}/build" || true

    sudo rm -rf "${CURR_DIR}/build/modules/"*
    if $ENABLE_MODULES; then
        KRN_BUILT_VER=$(make ARCH=x86 -s kernelrelease)
        echo -e "${GREEN}Compiling Linux kernel modules...${RESET}"
        make ARCH=x86 modules -j"$JOBS"

        echo -e "${GREEN}Installing Linux kernel modules...${RESET}"
        make ARCH=x86 modules_install \
            INSTALL_MOD_PATH="${CURR_DIR}/build/modules"
        "${DESTDIR}/sbin/depmod" -b "${CURR_DIR}/build/modules" \
            "$KRN_BUILT_VER"
    fi
}

# Download and compile Linux kernel
get_kernel()
{
    cd "${CURR_DIR}/build"

    if $ALWAYS_BUILD; then
        if [ ! -d "linux" ]; then
            download_kernel
        else
            reset_kernel
        fi
    else
        if [ ! -d "linux" ]; then
            download_kernel
        else
            echo -e "${YELLOW}A Linux kernel has already been downloaded and potentially compiled. Select action:${RESET}"
            select action in "Proceed with current kernel" "Reset & clean" "Delete & reclone"; do
                case $action in
                    "Proceed with current kernel")
                        echo -e "${GREEN}Proceeding with the current kernel...${RESET}"
                        return
                        break ;;
                    "Reset & clean")
                        reset_kernel
                        break ;;
                    "Delete & reclone")
                        reclone_kernel
                        break ;;
                    *)
                esac
            done
        fi
    fi

    compile_kernel
}

# Copies potential Linux modules from their temporary install dir to DESTDIR
copy_modules()
{
    if [ -d "${CURR_DIR}/build/modules" ] && 
        [ -n "$(ls -A "${CURR_DIR}/build/modules" 2>/dev/null)" ]; then
        echo -e "${GREEN}Copying Linux kernel modules...${RESET}"
        cp -a --remove-destination "${CURR_DIR}/build/modules/." \
            "${DESTDIR}/"
    fi
}

# Download and compile v86d (needed for uvesafb, NOT PRESENTLY USED)
get_v86d()
{
    cd "${CURR_DIR}/build"

    # Skip if already compiled
    if [ -f "${DESTDIR}/sbin/v86d" ]; then
        echo -e "${LIGHT_RED}v86d already compiled, skipping...${RESET}"
        return
    fi

    # Download source
    if [ -d v86d ]; then
        echo -e "${YELLOW}v86d source already present, resetting...${RESET}"
        cd v86d
        git config --global --add safe.directory "${CURR_DIR}"/build/v86d
        git reset --hard
        git clean -fdx
    else
        echo -e "${GREEN}Downloading v86d...${RESET}"
        git clone https://salsa.debian.org/debian/v86d.git
        cd v86d
    fi

    # Compile and install
    echo -e "${GREEN}Compiling v86d...${RESET}"
    cp "$CONFIGS_DIR"/v86d.config.h config.h
    make clean >/dev/null 2>&1
    make CC="$CC -m32 -static -no-pie" v86d
    install -Dm755 v86d "${DESTDIR}/sbin/v86d"
    $STRIP "${DESTDIR}/sbin/v86d"
}



######################################################
## X11/window manager building                      ##
######################################################

get_xorgproto()
{
    cd "${CURR_DIR}/build"

    # Skip if already built
    if [ -f "$SYSROOT/usr/include/X11/Xproto.h" ]; then
        echo -e "${LIGHT_RED}xorgproto already compiled, skipping...${RESET}"
        return
    fi

    echo -e "${GREEN}Downloading xorgproto...${RESET}"

    XORGPROTO="xorgproto-2025.1"
    XORGPROTO_ARC="${XORGPROTO}.tar.xz"
    XORGPROTO_URI="https://xorg.freedesktop.org/archive/individual/proto/${XORGPROTO_ARC}"

    # Download source
    wget_download "" "$XORGPROTO_URI"

    # Extract source
    if [ -d $XORGPROTO ]; then
        echo -e "${YELLOW}xorgproto's source archive is already present, re-extracting before proceeding...${RESET}"
        rm -rf $XORGPROTO
    fi
    tar xf $XORGPROTO_ARC
    cd $XORGPROTO

    # Compile and install
    echo -e "${GREEN}Compiling xorgproto...${RESET}"
    ./configure --host="$HOST" --prefix="${SYSROOT}/usr" --enable-legacy --with-sysroot="$SYSROOT" CC="$CC" AR="$AR" RANLIB="$RANLIB" STRIP="$STRIP"
    make -j"$JOBS"
    make install
}

get_libxdmcp()
{
    # Prevent hard-coded paths poisoning the cross-compilation linker
    find "$SYSROOT/usr/lib" -name "*.la" -delete

    cd "${CURR_DIR}/build"

    # Skip if already built
    if [ -f "$SYSROOT/usr/lib/libXdmcp.a" ]; then
        echo -e "${LIGHT_RED}libXdmcp already compiled, skipping...${RESET}"
        return
    fi

    echo -e "${GREEN}Downloading libXdmcp...${RESET}"
 
    LIBXDMCP="libXdmcp-1.1.5"
    LIBXDMCP_ARC="${LIBXDMCP}.tar.xz"
    LIBXDMCP_URI="https://xorg.freedesktop.org/archive/individual/lib/${LIBXDMCP_ARC}"

    # Download source
    wget_download "" "$LIBXDMCP_URI"

    # Extract source
    if [ -d $LIBXDMCP ]; then
        echo -e "${YELLOW}libXdmcp's source archive is already present, re-extracting before proceeding...${RESET}"
        rm -r $LIBXDMCP
    fi
    tar xf $LIBXDMCP_ARC
    cd $LIBXDMCP

    # Compile and install
    echo -e "${GREEN}Compiling libXdmcp...${RESET}"
    ./configure \
        --host="$HOST" \
        --prefix="${SYSROOT}/usr" \
        --disable-shared \
        --enable-static \
        CC="$CC_STATIC" \
        AR="$AR" \
        RANLIB="$RANLIB" \
        STRIP="$STRIP"
    make -j"$JOBS"
    make install
}

get_libxau()
{
    # Prevent hard-coded paths poisoning the cross-compilation linker
    find "$SYSROOT/usr/lib" -name "*.la" -delete

    cd "${CURR_DIR}/build"

    # Skip if already built
    if [ -f "$SYSROOT/usr/lib/libXau.a" ]; then
        echo -e "${LIGHT_RED}libXau already compiled, skipping...${RESET}"
        return
    fi

    echo -e "${GREEN}Downloading libXau...${RESET}"

    LIBXAU="libXau-1.0.12"
    LIBXAU_ARC="${LIBXAU}.tar.xz"
    LIBXAU_URI="https://xorg.freedesktop.org/archive/individual/lib/${LIBXAU_ARC}"

    # Download source
    wget_download "" "$LIBXAU_URI"

    # Extract source
    if [ -d $LIBXAU ]; then
        echo -e "${YELLOW}libXau's source archive is already present, re-extracting before proceeding...${RESET}"
        rm -r $LIBXAU
    fi
    tar xf $LIBXAU_ARC
    cd $LIBXAU

    # Compile and install
    echo -e "${GREEN}Compiling libXau...${RESET}"
    ./configure --host="$HOST" --prefix="${SYSROOT}/usr" --disable-shared --enable-static CC="$CC_STATIC" AR="$AR" RANLIB="$RANLIB" STRIP="$STRIP"
    make -j"$JOBS"
    make install
}

get_xcbproto()
{
    # Prevent hard-coded paths poisoning the cross-compilation linker
    find "$SYSROOT/usr/lib" -name "*.la" -delete

    cd "${CURR_DIR}/build"

    # Skip if already built
    if [ -f "$SYSROOT/usr/share/xcb/xproto.xml" ]; then
        echo -e "${LIGHT_RED}xcb-proto already compiled, skipping...${RESET}"
        return
    fi

    echo -e "${GREEN}Downloading xcb-proto...${RESET}"

    LIBXCBPROTO="xcb-proto-1.17.0"
    LIBXCBPROTO_ARC="${LIBXCBPROTO}.tar.xz"
    LIBXCBPROTO_URI="https://xorg.freedesktop.org/archive/individual/proto/${LIBXCBPROTO_ARC}"

    # Download source
    wget_download "" "$LIBXCBPROTO_URI"

    # Extract source
    if [ -d $LIBXCBPROTO ]; then
        echo -e "${YELLOW}xcb-proto's source archive is already present, re-extracting before proceeding...${RESET}"
        rm -r $LIBXCBPROTO
    fi
    tar xf $LIBXCBPROTO_ARC
    cd $LIBXCBPROTO

    # Compile and install
    echo -e "${GREEN}Compiling xcb-proto...${RESET}"
    ./configure \
        --host="$HOST" \
        --prefix="${SYSROOT}/usr" \
        --disable-shared \
        --enable-static \
        CC="$CC_STATIC" \
        AR="$AR" \
        RANLIB="$RANLIB" \
        STRIP="$STRIP"
    make -j"$JOBS"
    make install

    # Prevent doubled SYSROOT
    sed -i 's|\${pc_sysrootdir}||g' "$SYSROOT/usr/share/pkgconfig/xcb-proto.pc"
}

get_libxcb()
{
    # Prevent hard-coded paths poisoning the cross-compilation linker
    find "$SYSROOT/usr/lib" -name "*.la" -delete

    cd "${CURR_DIR}/build"

    # Skip if already built
    if [ -f "$SYSROOT/usr/lib/libxcb.a" ]; then
        echo -e "${LIGHT_RED}libxcb already compiled, skipping...${RESET}"
        return
    fi

    echo -e "${GREEN}Downloading libxcb...${RESET}"

    LIBXCB="libxcb-1.17.0"
    LIBXCB_ARC="${LIBXCB}.tar.xz"
    LIBXCB_URI="https://xorg.freedesktop.org/archive/individual/lib/${LIBXCB_ARC}"

    # Download source
    wget_download "" "$LIBXCB_URI"

    # Extract source
    if [ -d $LIBXCB ]; then
        echo -e "${YELLOW}libxcb's source archive is already present, re-extracting before proceeding...${RESET}"
        rm -r $LIBXCB
    fi
    tar xf $LIBXCB_ARC
    cd $LIBXCB

    # Compile and install
    echo -e "${GREEN}Compiling libxcb...${RESET}"
    ./configure \
        --host="$HOST" \
        --prefix="${SYSROOT}/usr" \
        --disable-shared \
        --enable-static \
        CC="$CC_STATIC" \
        AR="$AR" \
        RANLIB="$RANLIB" \
        STRIP="$STRIP"
    make -j"$JOBS"
    make install
}

get_xtrans()
{
    # Prevent hard-coded paths poisoning the cross-compilation linker
    find "$SYSROOT/usr/lib" -name "*.la" -delete

    cd "${CURR_DIR}/build"

    # Skip if already built
    if [ -f "$SYSROOT/usr/include/X11/Xtrans/Xtrans.h" ]; then
        echo -e "${LIGHT_RED}xtrans already compiled, skipping...${RESET}"
        return
    fi

    echo -e "${GREEN}Downloading xtrans...${RESET}"

    XTRANS="xtrans-1.6.0"
    XTRANS_ARC="${XTRANS}.tar.xz"
    XTRANS_URI="https://xorg.freedesktop.org/archive/individual/lib/${XTRANS_ARC}"

    # Download source
    wget_download "" "$XTRANS_URI"

    # Extract source
    if [ -d $XTRANS ]; then
        echo -e "${YELLOW}xtrans' source archive is already present, re-extracting before proceeding...${RESET}"
        rm -r $XTRANS
    fi
    tar xf $XTRANS_ARC
    cd $XTRANS

    # Compile and install
    echo -e "${GREEN}Compiling xtrans...${RESET}"
    ./configure --host="$HOST" --prefix="${SYSROOT}/usr" --disable-shared --enable-static CC="$CC_STATIC" AR="$AR" RANLIB="$RANLIB" STRIP="$STRIP"
    make -j"$JOBS"
    make install
}

get_libx11()
{
    # Prevent hard-coded paths poisoning the cross-compilation linker
    find "$SYSROOT/usr/lib" -name "*.la" -delete

    cd "${CURR_DIR}/build"

    # Skip if already built
    if [ -f "$SYSROOT/usr/lib/libX11.a" ]; then
        echo -e "${LIGHT_RED}libX11 already compiled, skipping...${RESET}"
        return
    fi

    echo -e "${GREEN}Downloading libX11...${RESET}"

    LIBX11="libX11-1.8.12"
    LIBX11_ARC="${LIBX11}.tar.xz"
    LIBX11_URI="https://xorg.freedesktop.org/archive/individual/lib/${LIBX11_ARC}"

    # Download source
    wget_download "" "$LIBX11_URI"

    # Extract source
    if [ -d $LIBX11 ]; then
        echo -e "${YELLOW}libX11's source archive is already present, re-extracting before proceeding...${RESET}"
        rm -r $LIBX11
    fi
    tar xf $LIBX11_ARC
    cd $LIBX11

    # Compile and install
    echo -e "${GREEN}Compiling libX11...${RESET}"
    ./configure \
        --host="$HOST" \
        --prefix="${SYSROOT}/usr" \
        --disable-shared \
        --enable-static \
        --disable-loadable-i18n \
        --with-sysroot="$SYSROOT" \
        CC="$CC_STATIC" \
        AR="$AR" \
        RANLIB="$RANLIB" \
        STRIP="$STRIP"

    # Replace host sysroot paths with runtime paths
    sed -i \
        -e "s|${SYSROOT}/usr/share/X11|/usr/share/X11|g" \
        -e "s|${SYSROOT}/usr/lib/X11|/usr/lib/X11|g" \
        src/config.h src/xlibi18n/Makefile

    make -j"$JOBS"
    make install
}

get_libxext()
{
    # Prevent hard-coded paths poisoning the cross-compilation linker
    find "$SYSROOT/usr/lib" -name "*.la" -delete

    cd "${CURR_DIR}/build"

    # Skip if already built
    if [ -f "$SYSROOT/usr/lib/libXext.a" ]; then
        echo -e "${LIGHT_RED}libXext already compiled, skipping...${RESET}"
        return
    fi

    echo -e "${GREEN}Downloading libXext...${RESET}"

    LIBXEXT="libXext-1.3.7"
    LIBXEXT_ARC="${LIBXEXT}.tar.xz"
    LIBXEXT_URI="https://xorg.freedesktop.org/archive/individual/lib//${LIBXEXT_ARC}"

    # Download source
    wget_download "" "$LIBXEXT_URI"

    # Extract source
    if [ -d $LIBXEXT ]; then
        echo -e "${YELLOW}libXext's source archive is already present, re-extracting before proceeding...${RESET}"
        rm -rf $LIBXEXT
    fi
    tar xf $LIBXEXT_ARC
    cd $LIBXEXT

    # Compile and install
    echo -e "${GREEN}Compiling libXext...${RESET}"
    ./configure --host="$HOST" --prefix="${SYSROOT}/usr" --disable-shared --enable-static CC="$CC_STATIC" AR="$AR" RANLIB="$RANLIB" STRIP="$STRIP"
    make -j"$JOBS"
    make install
}

get_libxfixes()
{
    # Prevent hard-coded paths poisoning the cross-compilation linker
    find "$SYSROOT/usr/lib" -name "*.la" -delete

    cd "${CURR_DIR}/build"

    # Skip if already built
    if [ -f "$SYSROOT/usr/lib/libXfixes.a" ]; then
        echo -e "${LIGHT_RED}libXfixes already compiled, skipping...${RESET}"
        return
    fi

    echo -e "${GREEN}Downloading libXfixes...${RESET}"

    LIBXFIXES="libXfixes-6.0.2"
    LIBXFIXES_ARC="${LIBXFIXES}.tar.xz"
    LIBXFIXES_URI="https://xorg.freedesktop.org/archive/individual/lib/${LIBXFIXES_ARC}"

    # Download source
    wget_download "" "$LIBXFIXES_URI"

    # Extract source
    if [ -d $LIBXFIXES ]; then
        echo -e "${YELLOW}libXfixes' source archive is already present, re-extracting before proceeding...${RESET}"
        rm -rf $LIBXFIXES
    fi
    tar xf $LIBXFIXES_ARC
    cd $LIBXFIXES

    # Compile and install
    echo -e "${GREEN}Compiling libXfixes...${RESET}"
    ./configure --host="$HOST" --prefix="${SYSROOT}/usr" --disable-shared --enable-static CC="$CC_STATIC" AR="$AR" RANLIB="$RANLIB" STRIP="$STRIP"
    make -j"$JOBS"
    make install
}

get_libxi()
{
    # Prevent hard-coded paths poisoning the cross-compilation linker
    find "$SYSROOT/usr/lib" -name "*.la" -delete

    cd "${CURR_DIR}/build"

    # Skip if already built
    if [ -f "$SYSROOT/usr/lib/libXi.a" ]; then
        echo -e "${LIGHT_RED}libXi already compiled, skipping...${RESET}"
        return
    fi

    echo -e "${GREEN}Downloading libXi...${RESET}"

    LIBXI="libXi-1.8.2"
    LIBXI_ARC="${LIBXI}.tar.xz"
    LIBXI_URI="https://xorg.freedesktop.org/archive/individual/lib/${LIBXI_ARC}"

    # Download source
    wget_download "" "$LIBXI_URI"

    # Extract source
    if [ -d $LIBXI ]; then
        echo -e "${YELLOW}libXi's source archive is already present, re-extracting before proceeding...${RESET}"
        rm -rf $LIBXI
    fi
    tar xf $LIBXI_ARC
    cd $LIBXI

    # Compile and install
    echo -e "${GREEN}Compiling libXi...${RESET}"
    ./configure --host="$HOST" --prefix="${SYSROOT}/usr" --disable-shared --enable-static CC="$CC_STATIC" AR="$AR" RANLIB="$RANLIB" STRIP="$STRIP"
    make -j"$JOBS"
    make install
}

get_libxtst()
{
    # Prevent hard-coded paths poisoning the cross-compilation linker
    find "$SYSROOT/usr/lib" -name "*.la" -delete

    cd "${CURR_DIR}/build"

    # Skip if already built
    if [ -f "$SYSROOT/usr/lib/libXtst.a" ]; then
        echo -e "${LIGHT_RED}libXtst already compiled, skipping...${RESET}"
        return
    fi

    echo -e "${GREEN}Downloading libXtst...${RESET}"

    LIBXTST="libXtst-1.2.5"
    LIBXTST_ARC="${LIBXTST}.tar.xz"
    LIBXTST_URI="https://xorg.freedesktop.org/archive/individual/lib/${LIBXTST_ARC}"

    # Download source
    wget_download "" "$LIBXTST_URI"

    # Extract source
    if [ -d $LIBXTST ]; then
        echo -e "${YELLOW}libXtst's source archive is already present, re-extracting before proceeding...${RESET}"
        rm -rf $LIBXTST
    fi
    tar xf $LIBXTST_ARC
    cd $LIBXTST

    # Compile and install
    echo -e "${GREEN}Compiling libXtst...${RESET}"
    ./configure --host="$HOST" --prefix="${SYSROOT}/usr" --disable-shared --enable-static CC="$CC_STATIC" AR="$AR" RANLIB="$RANLIB" STRIP="$STRIP"
    make -j"$JOBS"
    make install
}

get_libice()
{
    # Prevent hard-coded paths poisoning the cross-compilation linker
    find "$SYSROOT/usr/lib" -name "*.la" -delete

    cd "${CURR_DIR}/build"

    # Skip if already built
    if [ -f "$SYSROOT/usr/lib/libICE.a" ]; then
        echo -e "${LIGHT_RED}libICE already compiled, skipping...${RESET}"
        return
    fi

    echo -e "${GREEN}Downloading libICE...${RESET}"

    LIBICE="libICE-1.1.2"
    LIBICE_ARC="${LIBICE}.tar.xz"
    LIBICE_URI="https://xorg.freedesktop.org/archive/individual/lib/${LIBICE_ARC}"

    # Download source
    wget_download "" "$LIBICE_URI"

    # Extract source
    if [ -d $LIBICE ]; then
        echo -e "${YELLOW}libICE's source archive is already present, re-extracting before proceeding...${RESET}"
        rm -rf $LIBICE
    fi
    tar xf $LIBICE_ARC
    cd $LIBICE

    # Compile and install
    echo -e "${GREEN}Compiling libICE...${RESET}"
    ./configure --host="$HOST" --prefix="${SYSROOT}/usr" --disable-shared --enable-static CC="$CC_STATIC" AR="$AR" RANLIB="$RANLIB" STRIP="$STRIP"
    make -j"$JOBS"
    make install
}

get_libsm()
{
    # Prevent hard-coded paths poisoning the cross-compilation linker
    find "$SYSROOT/usr/lib" -name "*.la" -delete

    cd "${CURR_DIR}/build"

    # Skip if already built
    if [ -f "$SYSROOT/usr/lib/libSM.a" ]; then
        echo -e "${LIGHT_RED}libSM already compiled, skipping...${RESET}"
        return
    fi

    echo -e "${GREEN}Downloading libSM...${RESET}"

    LIBSM="libSM-1.2.6"
    LIBSM_ARC="${LIBSM}.tar.xz"
    LIBSM_URI="https://xorg.freedesktop.org/archive/individual/lib/${LIBSM_ARC}"

    # Download source
    wget_download "" "$LIBSM_URI"

    # Extract source
    if [ -d $LIBSM ]; then
        echo -e "${YELLOW}libSM's source archive is already present, re-extracting before proceeding...${RESET}"
        rm -rf $LIBSM
    fi
    tar xf $LIBSM_ARC
    cd $LIBSM

    # Compile and install
    echo -e "${GREEN}Compiling libSM...${RESET}"
    ./configure --host="$HOST" --prefix="${SYSROOT}/usr" --disable-shared --enable-static CC="$CC_STATIC" AR="$AR" RANLIB="$RANLIB" STRIP="$STRIP"
    make -j"$JOBS"
    make install
}

get_libxt()
{
    # Prevent hard-coded paths poisoning the cross-compilation linker
    find "$SYSROOT/usr/lib" -name "*.la" -delete

    cd "${CURR_DIR}/build"

    # Skip if already built
    if [ -f "$SYSROOT/usr/lib/libXt.a" ]; then
        echo -e "${LIGHT_RED}libXt already compiled, skipping...${RESET}"
        return
    fi

    echo -e "${GREEN}Downloading libXt...${RESET}"

    LIBXT="libXt-1.3.1"
    LIBXT_ARC="${LIBXT}.tar.xz"
    LIBXT_URI="https://xorg.freedesktop.org/archive/individual/lib/${LIBXT_ARC}"

    # Download source
    wget_download "" "$LIBXT_URI"

    # Extract source
    if [ -d $LIBXT ]; then
        echo -e "${YELLOW}libXt's source archive is already present, re-extracting before proceeding...${RESET}"
        rm -rf $LIBXT
    fi
    tar xf $LIBXT_ARC
    cd $LIBXT

    # Compile and install
    echo -e "${GREEN}Compiling libXt...${RESET}"
    ./configure \
        --host="$HOST" \
        --prefix="${SYSROOT}/usr" \
        --with-appdefaultdir=/usr/share/X11/app-defaults \
        --with-xfile-search-path="/usr/share/X11/%L/%T/%N%C%S:/usr/share/X11/%l/%T/%N%C%S:/usr/share/X11/%T/%N%C%S:/usr/share/X11/%L/%T/%N%S:/usr/share/X11/%l/%T/%N%S:/usr/share/X11/%T/%N%S" \
        --disable-shared \
        --enable-static \
        CC="$CC_STATIC" \
        AR="$AR" \
        RANLIB="$RANLIB" \
        STRIP="$STRIP"
    make -j"$JOBS"
    make install
}

get_libpng()
{
    # Prevent hard-coded paths poisoning the cross-compilation linker
    find "$SYSROOT/usr/lib" -name "*.la" -delete

    cd "${CURR_DIR}/build"

    # Skip if already built
    if [ -f "$SYSROOT/usr/lib/libpng.a" ]; then
        echo -e "${LIGHT_RED}libpng already compiled, skipping...${RESET}"
        return
    fi

    echo -e "${GREEN}Downloading libpng...${RESET}"

    LIBPNG_VER="1.6.54"
    LIBPNG="libpng-${LIBPNG_VER}"
    LIBPNG_ARC="${LIBPNG}.tar.xz"
    LIBPNG_URI="https://unlimited.dl.sourceforge.net/project/libpng/libpng16/1.6.54/${LIBPNG_ARC}"

    # Download source
    wget_download "" "$LIBPNG_URI"

    # Extract source
    if [ -d $LIBPNG ]; then
        echo -e "${YELLOW}libpng's source archive is already present, re-extracting before proceeding...${RESET}"
        rm -rf $LIBPNG
    fi
    tar xf $LIBPNG_ARC
    cd $LIBPNG

    # Compile and install
    echo -e "${GREEN}Compiling libpng...${RESET}"
    ./configure --host="$HOST" --prefix="${SYSROOT}/usr" --disable-shared --enable-static CC="$CC_STATIC" AR="$AR" RANLIB="$RANLIB" STRIP="$STRIP"
    make -j"$JOBS"
    make install
}

get_libxpm()
{
    # Prevent hard-coded paths poisoning the cross-compilation linker
    find "$SYSROOT/usr/lib" -name "*.la" -delete

    cd "${CURR_DIR}/build"

    # Skip if already built
    if [ -f "$SYSROOT/usr/lib/libXpm.a" ]; then
        echo -e "${LIGHT_RED}libXpm already compiled, skipping...${RESET}"
        return
    fi

    echo -e "${GREEN}Downloading libXpm...${RESET}"

    LIBXPM="libXpm-3.5.18"
    LIBXPM_ARC="${LIBXPM}.tar.xz"
    LIBXPM_URI="https://xorg.freedesktop.org/archive/individual/lib/${LIBXPM_ARC}"

    # Download source
    wget_download "" "$LIBXPM_URI"

    # Extract source
    if [ -d $LIBXPM ]; then
        echo -e "${YELLOW}libXpm's source archive is already present, re-extracting before proceeding...${RESET}"
        rm -rf $LIBXPM
    fi
    tar xf $LIBXPM_ARC
    cd $LIBXPM

    # Compile and install
    echo -e "${GREEN}Compiling libXpm...${RESET}"
    ./configure --host="$HOST" --prefix="${SYSROOT}/usr" --disable-shared --enable-static --with-sysroot="$SYSROOT" CC="$CC_STATIC" AR="$AR" RANLIB="$RANLIB" STRIP="$STRIP" LIBS="-lX11 -lxcb -lXau -lXdmcp -lSM -lICE"
    make -j"$JOBS"
    make install
}

get_libxmu()
{
    # Prevent hard-coded paths poisoning the cross-compilation linker
    find "$SYSROOT/usr/lib" -name "*.la" -delete

    cd "${CURR_DIR}/build"

    # Skip if already built
    if [ -f "$SYSROOT/usr/lib/libXmu.a" ]; then
        echo -e "${LIGHT_RED}libXmu already compiled, skipping...${RESET}"
        return
    fi

    echo -e "${GREEN}Downloading libXmu...${RESET}"

    LIBXMU="libXmu-1.3.1"
    LIBXMU_ARC="${LIBXMU}.tar.xz"
    LIBXMU_URI="https://xorg.freedesktop.org/archive/individual/lib/${LIBXMU_ARC}"

    # Download source
    wget_download "" "$LIBXMU_URI"

    # Extract source
    if [ -d $LIBXMU ]; then
        echo -e "${YELLOW}libXmu's source archive is already present, re-extracting before proceeding...${RESET}"
        rm -rf $LIBXMU
    fi
    tar xf $LIBXMU_ARC
    cd $LIBXMU

    # Compile and install
    echo -e "${GREEN}Compiling libXmu...${RESET}"
    ./configure --host="$HOST" --prefix="${SYSROOT}/usr" --disable-shared --enable-static CC="$CC_STATIC" AR="$AR" RANLIB="$RANLIB" STRIP="$STRIP"
    make -j"$JOBS"
    make install
}

get_utilmacros()
{
    # Prevent hard-coded paths poisoning the cross-compilation linker
    find "$SYSROOT/usr/lib" -name "*.la" -delete

    cd "${CURR_DIR}/build"

    # Skip if already built
    if [ -f "$SYSROOT/usr/share/pkgconfig/xorg-macros.pc" ]; then
        echo -e "${LIGHT_RED}util-macros already compiled, skipping...${RESET}"
        return
    fi

    UTILMACROS="util-macros-1.20.2"
    UTILMACROS_ARC="${UTILMACROS}.tar.xz"
    UTILMACROS_URI="https://xorg.freedesktop.org/archive/individual/util/${UTILMACROS_ARC}"

    echo -e "${GREEN}Downloading util-macros...${RESET}"

    # Download source
    wget_download "" "$UTILMACROS_URI"

    # Extract source
    if [ -d $UTILMACROS ]; then
        echo -e "${YELLOW}util-macros' source archive is already present, re-extracting before proceeding...${RESET}"
        rm -rf $UTILMACROS
    fi
    tar xf $UTILMACROS_ARC
    cd $UTILMACROS

    # Compile and install
    echo -e "${GREEN}Compiling util-macros...${RESET}"
    ./configure --host="$HOST" --prefix="${SYSROOT}/usr" --disable-shared --enable-static CC="$CC_STATIC" AR="$AR" RANLIB="$RANLIB" STRIP="$STRIP"
    make -j"$JOBS"
    make install
}

get_freetype()
{
    # Prevent hard-coded paths poisoning the cross-compilation linker
    find "$SYSROOT/usr/lib" -name "*.la" -delete

    cd "${CURR_DIR}/build"

    # Skip if already built
    if [ -f "$SYSROOT/usr/lib/libfreetype.a" ]; then
        echo -e "${LIGHT_RED}freetype already compiled, skipping...${RESET}"
        return
    fi

    echo -e "${GREEN}Downloading freetype...${RESET}"

    FREETYPE="freetype-2.14.1"
    FREETYPE_ARC="${FREETYPE}.tar.xz"
    FREETYPE_URI="https://download.savannah.gnu.org/releases/freetype/${FREETYPE_ARC}"

    # Download source
    wget_download "" "$FREETYPE_URI"

    # Extract source
    if [ -d $FREETYPE ]; then
        echo -e "${YELLOW}freetype's source archive is already present, re-extracting before proceeding...${RESET}"
        sudo rm -r $FREETYPE
    fi
    tar xf $FREETYPE_ARC
    cd $FREETYPE

    # Compile and install
    echo -e "${GREEN}Compiling freetype...${RESET}"
    ./configure \
        --host="$HOST" \
        --prefix="${SYSROOT}/usr" \
        --disable-shared \
        --enable-static \
        --with-brotli=no \
        CC="$CC_STATIC" \
        AR="$AR" \
        RANLIB="$RANLIB" \
        STRIP="$STRIP"
    make -j"$JOBS"
    make install
}

get_libexpat()
{
    # Prevent hard-coded paths poisoning the cross-compilation linker
    find "$SYSROOT/usr/lib" -name "*.la" -delete

    cd "${CURR_DIR}/build"

    # Skip if already built
    if [ -f "$SYSROOT/usr/lib/libexpat.a" ]; then
        echo -e "${LIGHT_RED}libexpat already compiled, skipping...${RESET}"
        return
    fi

    echo -e "${GREEN}Downloading libexpat...${RESET}"

    LIBEXPAT="expat-2.5.0"
    LIBEXPAT_ARC="${LIBEXPAT}.tar.xz"
    LIBEXPAT_URI="https://github.com/libexpat/libexpat/releases/download/R_2_5_0/${LIBEXPAT_ARC}"

    # Download source
    wget_download "" "$LIBEXPAT_URI"

    # Extract source
    if [ -d $LIBEXPAT ]; then
        echo -e "${YELLOW}libexpat's source archive is already present, re-extracting before proceeding...${RESET}"
        rm -r $LIBEXPAT
    fi
    tar xf $LIBEXPAT_ARC
    cd $LIBEXPAT

    # Compile and install
    echo -e "${GREEN}Compiling libexpat...${RESET}"
    ./configure --host="$HOST" --prefix="${SYSROOT}/usr" --disable-shared --enable-static --without-examples --without-tests CC="$CC_STATIC" AR="$AR" RANLIB="$RANLIB" STRIP="$STRIP"
    make -j"$JOBS"
    make install
}

get_fontconfig()
{
    # Prevent hard-coded paths poisoning the cross-compilation linker
    find "$SYSROOT/usr/lib" -name "*.la" -delete
    
    cd "${CURR_DIR}/build"

    # Skip if already built
    if [ -f "$SYSROOT/usr/lib/libfontconfig.a" ]; then
        echo -e "${LIGHT_RED}fontconfig already compiled, skipping...${RESET}"
        return
    fi

    echo -e "${GREEN}Downloading fontconfig...${RESET}"

    FONTCONFIG="fontconfig-2.16.0"
    FONTCONFIG_ARC="${FONTCONFIG}.tar.xz"
    FONTCONFIG_URI="https://www.freedesktop.org/software/fontconfig/release/${FONTCONFIG_ARC}"

    # Download source
    wget_download "" "$FONTCONFIG_URI"

    # Extract source
    if [ -d $FONTCONFIG ]; then
        echo -e "${YELLOW}fontconfig's source archive is already present, re-extracting before proceeding...${RESET}"
        rm -r $FONTCONFIG
    fi
    tar xf $FONTCONFIG_ARC
    cd $FONTCONFIG

    # Compile and install
    echo -e "${GREEN}Compiling fontconfig...${RESET}"
    ./configure \
        --host="$HOST" \
        --prefix="${SYSROOT}/usr" \
        --disable-shared \
        --enable-static \
        --disable-docs \
        CC="$CC_STATIC" \
        AR="$AR" \
        RANLIB="$RANLIB" \
        STRIP="$STRIP" \
        LIBS="-lz -lm"
    make -j"$JOBS"
    make install
}

get_libxrender()
{
    # Prevent hard-coded paths poisoning the cross-compilation linker
    find "$SYSROOT/usr/lib" -name "*.la" -delete

    cd "${CURR_DIR}/build"

    # Skip if already built
    if [ -f "$SYSROOT/usr/lib/libXrender.a" ]; then
        echo -e "${LIGHT_RED}libXrender already compiled, skipping...${RESET}"
        return
    fi

    echo -e "${GREEN}Downloading libXrender...${RESET}"

    LIBXRENDER="libXrender-0.9.12"
    LIBXRENDER_ARC="${LIBXRENDER}.tar.xz"
    LIBXRENDER_URI="https://xorg.freedesktop.org/archive/individual/lib/${LIBXRENDER_ARC}"

    # Download source
    wget_download "" "$LIBXRENDER_URI"

    # Extract source
    if [ -d $LIBXRENDER ]; then
        echo -e "${YELLOW}libXrender's source archive is already present, re-extracting before proceeding...${RESET}"
        rm -r $LIBXRENDER
    fi
    tar xf $LIBXRENDER_ARC
    cd $LIBXRENDER

    # Compile and install
    echo -e "${GREEN}Compiling libXrender...${RESET}"
    ./configure --host="$HOST" --prefix="${SYSROOT}/usr" --disable-shared --enable-static CC="$CC_STATIC" AR="$AR" RANLIB="$RANLIB" STRIP="$STRIP"
    make -j"$JOBS"
    make install
}

get_libxft()
{
    # Prevent hard-coded paths poisoning the cross-compilation linker
    find "$SYSROOT/usr/lib" -name "*.la" -delete

    cd "${CURR_DIR}/build"

    # Skip if already built
    if [ -f "$SYSROOT/usr/lib/libXft.a" ]; then
        echo -e "${LIGHT_RED}libXft already compiled, skipping...${RESET}"
        return
    fi

    echo -e "${GREEN}Downloading libXft...${RESET}"

    LIBXFT="libXft-2.3.9"
    LIBXFT_ARC="${LIBXFT}.tar.xz"
    LIBXFT_URI="https://xorg.freedesktop.org/archive/individual/lib/${LIBXFT_ARC}"

    # Download source
    wget_download "" "$LIBXFT_URI"

    # Extract source
    if [ -d $LIBXFT ]; then
        echo -e "${YELLOW}libXft's source archive is already present, re-extracting before proceeding...${RESET}"
        rm -r $LIBXFT
    fi
    tar xf $LIBXFT_ARC
    cd $LIBXFT

    # Compile and install
    echo -e "${GREEN}Compiling libXft...${RESET}"
    ./configure --host="$HOST" --prefix="${SYSROOT}/usr" --disable-shared --enable-static CC="$CC_STATIC" AR="$AR" RANLIB="$RANLIB" STRIP="$STRIP"
    make -j"$JOBS"
    make install
}

get_libfontenc()
{
    # Prevent hard-coded paths poisoning the cross-compilation linker
    find "$SYSROOT/usr/lib" -name "*.la" -delete

    cd "${CURR_DIR}/build"

    # Skip if already built
    if [ -f "$SYSROOT/usr/lib/libfontenc.a" ]; then
        echo -e "${LIGHT_RED}libfontenc already compiled, skipping...${RESET}"
        return
    fi

    echo -e "${GREEN}Downloading libfontenc...${RESET}"

    LIBFONTENC="libfontenc-1.1.8"
    LIBFONTENC_ARC="${LIBFONTENC}.tar.xz"
    LIBFONTENC_URI="https://xorg.freedesktop.org/archive/individual/lib/${LIBFONTENC_ARC}"

    # Download source
    wget_download "" "$LIBFONTENC_URI"

    # Extract source
    if [ -d $LIBFONTENC ]; then
        echo -e "${YELLOW}libfontenc's source archive is already present, re-extracting before proceeding...${RESET}"
        rm -r $LIBFONTENC
    fi
    tar xf $LIBFONTENC_ARC
    cd $LIBFONTENC

    # Compile and install
    echo -e "${GREEN}Compiling libfontenc...${RESET}"
    ./configure --host="$HOST" --prefix="${SYSROOT}/usr" --disable-shared --enable-static CC="$CC_STATIC" AR="$AR" RANLIB="$RANLIB" STRIP="$STRIP"
    make -j"$JOBS"
    make install
}

get_libxfont()
{
    # Prevent hard-coded paths poisoning the cross-compilation linker
    find "$SYSROOT/usr/lib" -name "*.la" -delete

    cd "${CURR_DIR}/build"

    # Skip if already built
    if [ -f "$SYSROOT/usr/lib/libXfont.a" ]; then
        echo -e "${LIGHT_RED}libXfont already compiled, skipping...${RESET}"
        return
    fi

    echo -e "${GREEN}Downloading libXfont...${RESET}"

    LIBXFONT="libXfont-1.5.4"
    LIBXFONT_ARC="${LIBXFONT}.tar.gz"
    LIBXFONT_URI="https://xorg.freedesktop.org/archive/individual/lib/${LIBXFONT_ARC}"

    # Download source
    wget_download "" "$LIBXFONT_URI"

    # Extract source
    if [ -d $LIBXFONT ]; then
        echo -e "${YELLOW}libXfont's source archive is already present, re-extracting before proceeding...${RESET}"
        rm -r $LIBXFONT
    fi
    tar xzf $LIBXFONT_ARC
    cd $LIBXFONT

    # Compile and install
    echo -e "${GREEN}Compiling libXfont...${RESET}"
    ./configure \
        --host="$HOST" \
        --prefix="${SYSROOT}/usr" \
        --disable-shared \
        --enable-static \
        CC="$CC_STATIC" \
        AR="$AR" \
        RANLIB="$RANLIB" \
        STRIP="$STRIP"
    make -j"$JOBS"
    make install
}

get_fontutil()
{
    # Prevent hard-coded paths poisoning the cross-compilation linker
    find "$SYSROOT/usr/lib" -name "*.la" -delete

    cd "${CURR_DIR}/build"

    # Skip if already built
    if [ -f "$SYSROOT/usr/share/aclocal/fontutil.m4" ]; then
        echo -e "${LIGHT_RED}font-util already compiled, skipping...${RESET}"
        return
    fi

    echo -e "${GREEN}Downloading font-util...${RESET}"

    FONTUTIL="font-util-1.4.1"
    FONTUTIL_ARC="${FONTUTIL}.tar.xz"
    FONTUTIL_URI="https://xorg.freedesktop.org/archive/individual/font/${FONTUTIL_ARC}"

    # Download source
    wget_download "" "$FONTUTIL_URI"

    # Extract source
    if [ -d $FONTUTIL ]; then
        echo -e "${YELLOW}font-util's source archive is already present, re-extracting before proceeding...${RESET}"
        rm -r $FONTUTIL
    fi
    tar xf $FONTUTIL_ARC
    cd $FONTUTIL

    # Compile and install
    echo -e "${GREEN}Compiling font-util...${RESET}"
    ./configure --host="$HOST" --prefix="${SYSROOT}/usr" --disable-shared --enable-static CC="$CC_STATIC" AR="$AR" RANLIB="$RANLIB" STRIP="$STRIP"
    make -j"$JOBS"
    make install
}

get_fonts()
{
    # Prevent hard-coded paths poisoning the cross-compilation linker
    find "$SYSROOT/usr/lib" -name "*.la" -delete

    cd "${CURR_DIR}/build"

    BIT_FONT_DIR="${DESTDIR}/usr/lib/X11/fonts/misc"
    OTF_FONT_DIR="${DESTDIR}/usr/share/fonts/opentype"

    if [ -f "$BIT_FONT_DIR/fonts.dir" ]; then
        echo -e "${LIGHT_RED}Fonts already installed, skipping...${RESET}"
        return
    fi



    echo -e "${GREEN}Downloading bitmap fonts...${RESET}"
    for FONT in font-misc-misc-1.1.3 font-cursor-misc-1.0.4; do
        echo -e "${GREEN}Building $FONT...${RESET}"
        ARC="${FONT}.tar.xz"
        URI="https://xorg.freedesktop.org/archive/individual/font/${ARC}"
        wget_download "" "$URI"
        tar xf $ARC
        cd $FONT
        ./configure \
            --host="$HOST" \
            --prefix=/usr \
            --with-fontdir=/usr/lib/X11/fonts/misc
        make -j"$JOBS"
        make DESTDIR="${SYSROOT}" install
        cd ..
    done

    echo -e "${GREEN}Installing bitmap fonts...${RESET}"
    mkdir -p "$BIT_FONT_DIR"
    for f in 6x12 6x13 7x14 8x13 9x15; do
        for suffix in "" "-ISO8859-1"; do
            src="$SYSROOT/usr/lib/X11/fonts/misc/${f}${suffix}.pcf.gz"
            [ -f "$src" ] && cp "$src" "$BIT_FONT_DIR"
        done
    done
    cp "$SYSROOT/usr/lib/X11/fonts/misc/cursor.pcf.gz" "$BIT_FONT_DIR"
    {
        echo "fixed -misc-fixed-medium-r-normal--14-130-75-75-c-70-iso10646-1"
        echo "6x12 -misc-fixed-medium-r-semicondensed--12-110-75-75-c-60-iso10646-1"
        echo "6x13 -misc-fixed-medium-r-semicondensed--13-120-75-75-c-60-iso10646-1"
    } > "$BIT_FONT_DIR/fonts.alias"
    cd "${DESTDIR}"/usr/lib/X11/fonts/misc
    sudo rm -f fonts.dir fonts.scale
    mkfontscale .
    mkfontdir .



    cd "${CURR_DIR}/build"

    echo -e "${GREEN}Downloading OTF/TTF fonts...${RESET}"
    IBMPM="ibm-plex-mono"
    IBMPM_ARC="${IBMPM}.zip"
    IBMPM_URI="https://github.com/IBM/plex/releases/download/%40ibm%2Fplex-mono%401.1.0/${IBMPM_ARC}"

    mkdir -p "$OTF_FONT_DIR/$IBMPM"
    wget_download "" "$IBMPM_URI"
    unzip -oj "$IBMPM_ARC" "ibm-plex-mono/fonts/complete/otf/IBMPlexMono-Regular.otf" -d "${CURR_DIR}"/build/plex
    unzip -oj "$IBMPM_ARC" "ibm-plex-mono/LICENSE.txt" -d "${CURR_DIR}"/build/plex
    cd plex
    cp IBMPlexMono-Regular.otf "$OTF_FONT_DIR"/ibm-plex-mono



    mkdir -p "${DESTDIR}"/var/cache/fontconfig
    sudo chmod 777 "${DESTDIR}"/var/cache/fontconfig
    mkdir -p "${DESTDIR}"/etc/fonts
    copy_sysfile "${CURR_DIR}"/sysfiles/fonts.conf "${DESTDIR}"/etc/fonts/fonts.conf
    fc-cache -r "${DESTDIR}/usr/share/fonts"
}

get_libxaw()
{
    # Prevent hard-coded paths poisoning the cross-compilation linker
    find "$SYSROOT/usr/lib" -name "*.la" -delete

    cd "${CURR_DIR}/build"

    # Skip if already built
    if [ -f "$SYSROOT/usr/lib/libXaw7.a" ]; then
        echo -e "${LIGHT_RED}libXaw already compiled, skipping...${RESET}"
        return
    fi

    echo -e "${GREEN}Downloading libXaw...${RESET}"

    LIBXAW="libXaw-1.0.16"
    LIBXAW_ARC="${LIBXAW}.tar.xz"
    LIBXAW_URI="https://xorg.freedesktop.org/archive/individual/lib/${LIBXAW_ARC}"

    # Download source
    wget_download "" "$LIBXAW_URI"

    # Extract source
    if [ -d $LIBXAW ]; then
        echo -e "${YELLOW}libXaw's source archive is already present, re-extracting before proceeding...${RESET}"
        rm -r $LIBXAW
    fi
    tar xf $LIBXAW_ARC
    cd $LIBXAW

    # Compile and install
    echo -e "${GREEN}Compiling libXaw...${RESET}"
    ./configure --host="$HOST" --prefix="${SYSROOT}/usr" --disable-shared --enable-static CC="$CC_STATIC" AR="$AR" RANLIB="$RANLIB" STRIP="$STRIP"
    make -j"$JOBS"
    make install
}

get_libxkbfile()
{
    # Prevent hard-coded paths poisoning the cross-compilation linker
    find "$SYSROOT/usr/lib" -name "*.la" -delete

    cd "${CURR_DIR}/build"

    # Skip if already built
    if [ -f "$SYSROOT/usr/lib/libxkbfile.a" ]; then
        echo -e "${LIGHT_RED}libxkbfile already compiled, skipping...${RESET}"
        return
    fi

    echo -e "${GREEN}Downloading libxkbfile...${RESET}"

    LIBXKBFILE="libxkbfile-1.1.3"
    LIBXKBFILE_ARC="${LIBXKBFILE}.tar.xz"
    LIBXKBFILE_URI="https://xorg.freedesktop.org/archive/individual/lib/${LIBXKBFILE_ARC}"

    # Download source
    wget_download "" "$LIBXKBFILE_URI"

    # Extract source
    if [ -d $LIBXKBFILE ]; then
        echo -e "${YELLOW}libxkbfile's source archive is already present, re-extracting before proceeding...${RESET}"
        rm -r $LIBXKBFILE
    fi
    tar xf $LIBXKBFILE_ARC
    cd $LIBXKBFILE

    # Compile and install
    echo -e "${GREEN}Compiling libxkbfile...${RESET}"
    ./configure --host="$HOST" --prefix="${SYSROOT}/usr" --disable-shared --enable-static CC="$CC_STATIC" AR="$AR" RANLIB="$RANLIB" STRIP="$STRIP"
    make -j"$JOBS"
    make install
}

get_xbitmaps()
{
    # Prevent hard-coded paths poisoning the cross-compilation linker
    find "$SYSROOT/usr/lib" -name "*.la" -delete

    cd "${CURR_DIR}/build"

    # Skip if already built
    if [ -f "$SYSROOT/usr/share/pkgconfig/xbitmaps.pc" ]; then
        echo -e "${LIGHT_RED}xbitmaps already compiled, skipping...${RESET}"
        return
    fi

    echo -e "${GREEN}Downloading xbitmaps...${RESET}"

    XBITMAPS="xbitmaps-1.1.3"
    XBITMAPS_ARC="${XBITMAPS}.tar.xz"
    XBITMAPS_URI="https://xorg.freedesktop.org/archive/individual/data/${XBITMAPS_ARC}"

    # Download source
    wget_download "" "$XBITMAPS_URI"

    # Extract source
    if [ -d $XBITMAPS ]; then
        echo -e "${YELLOW}xbitmaps' source archive is already present, re-extracting before proceeding...${RESET}"
        rm -r $XBITMAPS
    fi
    tar xf $XBITMAPS_ARC
    cd $XBITMAPS

    # Compile and install
    echo -e "${GREEN}Compiling xbitmaps...${RESET}"
    ./configure --host="$HOST" --prefix="${SYSROOT}/usr" --disable-shared --enable-static CC="$CC_STATIC" AR="$AR" RANLIB="$RANLIB" STRIP="$STRIP"
    make -j"$JOBS"
    make install

    # Also install bitmaps to root filesystem
    mkdir -p "${DESTDIR}"/usr/include/X11/bitmaps
    cp "$SYSROOT"/usr/include/X11/bitmaps/* "${DESTDIR}"/usr/include/X11/bitmaps
}

get_openmotif()
{
    # Prevent hard-coded paths poisoning the cross-compilation linker
    find "$SYSROOT/usr/lib" -name "*.la" -delete

    cd "${CURR_DIR}/build"

    # Skip if already built
    if [ -f "$SYSROOT/usr/include/Xm/Xm.h" ]; then
        echo -e "${LIGHT_RED}OpenMotif already compiled, skipping...${RESET}"
        return
    fi

    echo -e "${GREEN}Downloading OpenMotif...${RESET}"

    OPENMOTIF="motif-2.3.8"
    OPENMOTIF_ARC="${OPENMOTIF}.tar.gz"
    OPENMOTIF_URI="https://deac-fra.dl.sourceforge.net/project/motif/Motif%202.3.8%20Source%20Code/${OPENMOTIF_ARC}"

    # Download source
    wget_download "" "$OPENMOTIF_URI"

    # Extract source
    if [ -d $OPENMOTIF ]; then
        echo -e "${YELLOW}OpenMotif's source archive is already present, re-extracting before proceeding...${RESET}"
        rm -r $OPENMOTIF
    fi
    tar xzf $OPENMOTIF_ARC
    cd $OPENMOTIF

    # Compile and install
    echo -e "${GREEN}Compiling OpenMotif...${RESET}"
    ./configure --host="$HOST" \
        --prefix="${SYSROOT}/usr" \
        --with-x \
        --enable-static \
        --disable-shared \
        CC="$CC_STATIC" \
        AR="$AR" \
        RANLIB="$RANLIB" \
        STRIP="$STRIP" \
        CFLAGS="${CFLAGS_COMMON}"

    # Patch for "undefined reference to 'main'"
    sed -i 's/^LEX =.*/LEX = flex/' tools/wml/Makefile
    echo "int main(int argc, char **argv) { return 0; }" | tee -a tools/wml/wmluiltok.l

    make -j"$(nproc)" -C lib
    make -j"$(nproc)" -C include 
    make -C lib install
    make -C include install
}

get_xbiff()
{
    # Prevent hard-coded paths poisoning the cross-compilation linker
    find "$SYSROOT/usr/lib" -name "*.la" -delete

    cd "${CURR_DIR}/build"

    # Skip if already built
    if [ -f "${DESTDIR}/usr/bin/xbiff" ]; then
        echo -e "${LIGHT_RED}xbiff already compiled, skipping...${RESET}"
        return
    fi

    echo -e "${GREEN}Downloading xbiff...${RESET}"

    XBIFF="xbiff-1.0.5"
    XBIFF_ARC="${XBIFF}.tar.gz"
    XBIFF_URI="https://xorg.freedesktop.org/archive/individual/app/${XBIFF_ARC}"

    # Download source
    wget_download "" "$XBIFF_URI"

    # Extract source
    if [ -d $XBIFF ]; then
        echo -e "${YELLOW}xbiff's source archive is already present, re-extracting before proceeding...${RESET}"
        rm -r $XBIFF
    fi
    tar xf $XBIFF_ARC
    cd $XBIFF

    # Compile and install
    echo -e "${GREEN}Compiling xbiff...${RESET}"
    ./configure --host="$HOST" --prefix="${SYSROOT}/usr" --disable-shared --enable-static --x-includes="$SYSROOT/usr/include" --x-libraries="$SYSROOT/usr/lib" CC="$CC_STATIC" LIBS="-lXaw7 -lXmu -lXpm -lXt -lSM -lICE -lXext -lX11 -lxcb -lXau -lXdmcp"
    make -j"$JOBS"
    make DESTDIR="${DESTDIR}" install
}

get_fltk()
{
    # Prevent hard-coded paths poisoning the cross-compilation linker
    find "$SYSROOT/usr/lib" -name "*.la" -delete

    cd "${CURR_DIR}/build"

    # Skip if already built
    if [ -f "$SYSROOT/usr/lib/libfltk.a" ]; then
        echo -e "${LIGHT_RED}FLTK already compiled, skipping...${RESET}"
        return
    fi

    # Download source
    if [ -d fltk ]; then
        echo -e "${YELLOW}FLTK source already present, resetting...${RESET}"
        cd fltk
        git config --global --add safe.directory "${CURR_DIR}/build/fltk"
        git reset --hard
        git clean -fdx
    else
        echo -e "${GREEN}Downloading FLTK...${RESET}"
        git clone --branch "release-${FLTK_VER}" --depth 1 "$FLTK_SRC"
        cd fltk
    fi

    export PKG_CONFIG_SYSROOT_DIR="$SYSROOT"
    export PKG_CONFIG_LIBDIR="$SYSROOT/usr/lib/pkgconfig:$SYSROOT/usr/share/pkgconfig"

    # Compile and install
    echo -e "${GREEN}Compiling and installing FLTK...${RESET}"
    autoconf
    ./configure \
        --host="$HOST" \
        --prefix="${SYSROOT}/usr" \
        --x-includes="${SYSROOT}/usr/include" \
        --x-libraries="${SYSROOT}/usr/lib" \
        --disable-shared \
        --disable-wayland \
        --disable-gl \
        --disable-threads \
        --disable-xinerama \
        --disable-xcursor \
        --disable-xfixes \
        --disable-fluid \
        --disable-test \
        --disable-forms \
        --disable-print \
        --disable-svg \
        --disable-gdiplus \
        --enable-localjpeg \
        --enable-localpng \
        --enable-localzlib \
        --disable-xft \
        CC="$CC_STATIC" \
        CXX="$CXX_STATIC" \
        AR="$AR" \
        RANLIB="$RANLIB" \
        STRIP="$STRIP" \
        CFLAGS="${CFLAGS_COMMON} -ffunction-sections -fdata-sections" \
        CXXFLAGS="${CFLAGS_COMMON} -ffunction-sections -fdata-sections -fno-exceptions -fno-rtti" \
        LDFLAGS="-Wl,--gc-sections" \
        LIBS="${XFT_LIBS} -lX11 -lxcb -lXau -lXdmcp"
    make -j"$JOBS" DIRS="src"
    make -C FL install
    mkdir -p "$SYSROOT/usr/lib" "$SYSROOT/usr/bin"
    cp -a lib/*.a "$SYSROOT/usr/lib/"
    install -m 755 fltk-config "$SYSROOT/usr/bin/fltk-config"
}

prepare_x11()
{
    export PKG_CONFIG_DIR=""
    export PKG_CONFIG_LIBDIR="$SYSROOT/usr/lib/pkgconfig:$SYSROOT/usr/share/pkgconfig"
    export PKG_CONFIG_SYSROOT_DIR="$SYSROOT"

    get_xorgproto
    get_libxdmcp
    get_libxau
    get_xcbproto
    get_libxcb
    get_xtrans
    get_libx11
    get_libxext
    get_libxfixes
    get_libxi
    get_libxtst
    get_libice
    get_libsm
    get_libxt
    get_libpng
    get_libxpm
    get_libxmu
    get_utilmacros
    get_freetype
    get_libexpat
    get_fontconfig
    get_libxrender
    get_libxft
    get_libfontenc
    get_libxfont
    get_fontutil
    get_fonts
    get_libxaw
    get_libxkbfile
    get_xbitmaps
    get_openmotif
    #get_fltk
    #get_xbiff
}

get_tinyx()
{
    cd "${CURR_DIR}/build"

    # Skip if already built
    if [ -f "${DESTDIR}/usr/bin/Xfbdev" ]; then
        echo -e "${LIGHT_RED}TinyX already compiled, skipping...${RESET}"
        return
    fi

    # Prevent hard-coded paths poisoning the cross-compilation linker
    find "$SYSROOT/usr/lib" -name "*.la" -delete

    # Download source
    if [ -d tinyx ]; then
        echo -e "${YELLOW}TinyX source already present, resetting...${RESET}"
        cd tinyx
        git config --global --add safe.directory "${CURR_DIR}/build/tinyx"
        git reset --hard
        git clean -fdx
    else
        echo -e "${GREEN}Downloading TinyX...${RESET}"
        git clone https://github.com/tinycorelinux/tinyx.git
        cd tinyx
    fi

    patch -p1 < "${PATCHES_DIR}/tinyx/vga16fb_support.patch"
    git add .

    export ACLOCAL_PATH="$SYSROOT/usr/share/aclocal"
    LINK_LIBS="-lXtst -lXi -lXext -lXfixes -lXfont -lfontenc -lX11 -lxcb -lXau -lXdmcp -lfreetype -lpng -lz -lm"

    # Compile and install
    echo -e "${GREEN}Compiling TinyX...${RESET}"
    ./autogen.sh
    ./configure \
        --host="${HOST}" \
        --prefix=/usr \
        --disable-shared \
        --enable-static \
        --with-sysroot="$SYSROOT" \
        --disable-xorg \
        --enable-kdrive \
        --enable-xfbdev \
        CC="${CC_STATIC}" \
        CPPFLAGS="-I$SYSROOT/usr/include -I$SYSROOT/usr/include/freetype2" \
        CFLAGS="${CFLAGS_COMMON}" \
        LDFLAGS="-static -L$SYSROOT/usr/lib --sysroot=$SYSROOT" \
        LIBS="$LINK_LIBS" \
        XSERVERCFLAGS_CFLAGS="-I$SYSROOT/usr/include -I$SYSROOT/usr/include/freetype2" XSERVERLIBS_LIBS="$LINK_LIBS"
    make -j"$JOBS"
    make DESTDIR="$DESTDIR" install
}

get_twm()
{
    cd "${CURR_DIR}/build"

    # Skip if already built
    if [ -f "${DESTDIR}/usr/bin/twm" ]; then
        echo -e "${LIGHT_RED}TWM already compiled, skipping...${RESET}"
        return
    fi

    # Download source
    if [ -d twm ]; then
        echo -e "${YELLOW}TWM source already present, resetting...${RESET}"
        cd twm
        git config --global --add safe.directory "${CURR_DIR}/build/twm"
        git reset --hard
        git clean -fdx
    else
        echo -e "${GREEN}Downloading TWM...${RESET}"
        git clone --branch "twm-${TWM_VER}" "$TWM_SRC"
        cd twm
    fi

    export PKG_CONFIG_SYSROOT_DIR="$SYSROOT"
    export PKG_CONFIG_PATH="$SYSROOT/usr/lib/pkgconfig:$SYSROOT/usr/share/pkgconfig"
    export PKG_CONFIG="pkg-config --static"
    export ACLOCAL_PATH="$SYSROOT/usr/share/aclocal"

    # Patch to rename "TWM Icon Manager" to "Tasklist"
    #sed -i 's/"%s Icon Manager"/"Tasklist"/' src/iconmgr.c

    # Compile and install
    echo -e "${GREEN}Compiling TWM...${RESET}"
    ./autogen.sh
    ./configure --host="$HOST" --prefix=/usr \
        CC="$CC_STATIC" AR="$AR" RANLIB="$RANLIB" STRIP="$STRIP" \
        CFLAGS="${CFLAGS_COMMON}" \
        CPPFLAGS="-I$SYSROOT/usr/include" \
        LDFLAGS="-static -L$SYSROOT/usr/lib --sysroot=$SYSROOT"
    make -j"$JOBS"
    make DESTDIR="${DESTDIR}" install
}

get_nedit()
{
    cd "${CURR_DIR}/build"

    # Skip if already built
    if [ -f "${DESTDIR}/usr/bin/nedit" ]; then
        echo -e "${LIGHT_RED}NEdit already compiled, skipping...${RESET}"
        return
    fi

    # Download source
    if [ -d nedit-git ]; then
        echo -e "${YELLOW}NEdit source already present, resetting...${RESET}"
        cd nedit-git
        git config --global --add safe.directory "${CURR_DIR}/build/nedit-git"
        git reset --hard
        git clean -fdx
    else
        echo -e "${GREEN}Downloading NEdit...${RESET}"
        git clone "$NEDIT_SRC" nedit-git
        cd nedit-git
        git checkout "$NEDIT_VER"
    fi

    sed -i 's|-I../Microline||g' makefiles/Makefile.linux
    sed -i 's|../Microline/XmL/libXmL.a||g' makefiles/Makefile.linux

    export CFLAGS="${CFLAGS_COMMON}"
    export LDFLAGS="--sysroot=${SYSROOT} -L${SYSROOT}/usr/lib"

    # Compile and install
    echo -e "${GREEN}Compiling NEdit...${RESET}"

    cp makefiles/Makefile.linux util/Makefile
    cp makefiles/Makefile.linux source/Makefile
    cd util
    make CC="${CC_STATIC}" AR="${AR}" RANLIB="${RANLIB}" STRIP="${STRIP}" CFLAGS="${CFLAGS}" LDFLAGS="${LDFLAGS}"

    cd ../source
    make clean
    make CC="${CC}" AR="${AR}" RANLIB="${RANLIB}" STRIP="${STRIP}" CFLAGS="${CFLAGS}" LDFLAGS="${LDFLAGS}" PREFIX=/usr

    make install PREFIX=/usr
}

get_oneko()
{
    cd "${CURR_DIR}/build"

    # Skip if already built
    if [ -f "${DESTDIR}/usr/bin/oneko" ]; then
        echo -e "${LIGHT_RED}oneko already compiled, skipping...${RESET}"
        return
    fi

    # Download source
    if [ -d oneko ]; then
        echo -e "${YELLOW}oneko source already present, resetting...${RESET}"
        cd oneko
        git config --global --add safe.directory "${CURR_DIR}/build/oneko"
        git reset --hard
        git clean -fdx
    else
        echo -e "${GREEN}Downloading oneko...${RESET}"
        git clone https://github.com/tie/oneko.git
        cd oneko
    fi

    # Compile and install
    echo -e "${GREEN}Compiling oneko...${RESET}"
    "$CC_STATIC" -Wno-parentheses -std=c11 -pedantic -D_DEFAULT_SOURCE -I"$SYSROOT/usr/include" "${CURR_DIR}/build/oneko/oneko.c" -L"$SYSROOT/usr/lib" -lX11 -lxcb -lXau -lXdmcp -lXext -lc -lm -o oneko
    cp oneko "${DESTDIR}"/usr/bin/
}

get_st()
{
    cd "${CURR_DIR}/build"

    # Skip if already built
    if [ -f "${DESTDIR}/usr/bin/st" ]; then
        echo -e "${LIGHT_RED}st already compiled, skipping...${RESET}"
        return
    fi

    # Download source
    if [ -d st ]; then
        echo -e "${YELLOW}st source already present, resetting...${RESET}"
        cd st
        git config --global --add safe.directory "${CURR_DIR}/build/st"
        git reset --hard
        git clean -fdx
    else
        echo -e "${GREEN}Downloading st...${RESET}"
        git clone --branch 0.9.3 --depth 1 git://git.suckless.org/st
        cd st
    fi

    patch -p1 < "${PATCHES_DIR}/st/0.9.3_scrollback.patch"
    patch -p1 < "${PATCHES_DIR}/st/0.9.3_customisations.patch"

    # Compile and install
    echo -e "${GREEN}Compiling st...${RESET}"
    make -j"$JOBS" \
        CC="$CC_STATIC" AR="$AR" RANLIB="$RANLIB" STRIP="$STRIP" \
        CFLAGS="${CFLAGS_COMMON}" \
        CPPFLAGS="-I$SYSROOT/usr/include -I$SYSROOT/usr/include/freetype2" \
        LDFLAGS="-static -L$SYSROOT/usr/lib --sysroot=$SYSROOT" \
        LIBS="-lXft -lfontconfig -lfreetype -lXrender -lX11 -lxcb -lXau -lXdmcp -lexpat -lpng -lz -lm"
    make DESTDIR="${DESTDIR}" PREFIX=/usr install \
        CC="$CC_STATIC" \
        AR="$AR" \
        RANLIB="$RANLIB" \
        STRIP="$STRIP"
}

get_xcalc()
{
    cd "${CURR_DIR}/build"

    # Skip if already built
    if [ -f "${DESTDIR}/usr/bin/xcalc" ]; then
        echo -e "${LIGHT_RED}xcalc already compiled, skipping...${RESET}"
        return
    fi

    echo -e "${GREEN}Downloading xcalc...${RESET}"

    XCALC="xcalc-1.1.2"
    XCALC_ARC="${XCALC}.tar.gz"
    XCALC_URI="https://xorg.freedesktop.org/archive/individual/app/${XCALC_ARC}"

    # Download source
    wget_download "" "$XCALC_URI"

    # Extract source
    if [ -d $XCALC ]; then
        echo -e "${YELLOW}xcalc's source archive is already present, re-extracting before proceeding...${RESET}"
        rm -r $XCALC
    fi
    tar xf $XCALC_ARC
    cd $XCALC

    # Compile and install
    echo -e "${GREEN}Compiling xcalc...${RESET}"
    ./configure \
        --host="$HOST" \
        --prefix=/usr \
        --x-includes="$SYSROOT/usr/include" \
        --x-libraries="$SYSROOT/usr/lib" \
        CC="$CC_STATIC" \
        LIBS="-lXaw7 -lXmu -lXt -lXpm -lXft -lfontconfig -lfreetype -lpng -lexpat -lXrender -lXext -lxcb -lXau -lXdmcp -lSM -lICE -lX11 -lz"
    make -j"$JOBS"
    make DESTDIR="$DESTDIR" install
}

get_xclock()
{
    cd "${CURR_DIR}/build"

    # Skip if already built
    if [ -f "${DESTDIR}/usr/bin/xclock" ]; then
        echo -e "${LIGHT_RED}xclock already compiled, skipping...${RESET}"
        return
    fi

    echo -e "${GREEN}Downloading xclock...${RESET}"

    XCLOCK="xclock-1.1.1"
    XCLOCK_ARC="${XCLOCK}.tar.gz"
    XCLOCK_URI="https://xorg.freedesktop.org/archive/individual/app/${XCLOCK_ARC}"

    # Download source
    wget_download "" "$XCLOCK_URI"

    # Extract source
    if [ -d $XCLOCK ]; then
        echo -e "${YELLOW}xclock's source archive is already present, re-extracting before proceeding...${RESET}"
        rm -r $XCLOCK
    fi
    tar xf $XCLOCK_ARC
    cd $XCLOCK

    # Compile and install
    echo -e "${GREEN}Compiling xclock...${RESET}"
    ./configure --host="$HOST" --prefix=/usr --x-includes="$SYSROOT/usr/include" --x-libraries="$SYSROOT/usr/lib" CC="$CC_STATIC" LIBS="-lXaw7 -lXmu -lXt -lXpm -lXft -lfontconfig -lfreetype -lpng -lexpat -lXrender -lXext -lxcb -lXau -lXdmcp -lSM -lICE -lX11 -lz"
    make -j"$JOBS"
    make DESTDIR="${DESTDIR}" install
}

get_xedit()
{
    cd "${CURR_DIR}/build"

    # Skip if already built
    if [ -f "${DESTDIR}/usr/bin/xedit" ]; then
        echo -e "${LIGHT_RED}xedit already compiled, skipping...${RESET}"
        return
    fi

    echo -e "${GREEN}Downloading xedit...${RESET}"

    XEDIT="xedit-1.2.4"
    XEDIT_ARC="${XEDIT}.tar.gz"
    XEDIT_URI="https://xorg.freedesktop.org/archive/individual/app/${XEDIT_ARC}"

    # Download source
    wget_download "" "$XEDIT_URI"

    # Extract source
    if [ -d $XEDIT ]; then
        echo -e "${YELLOW}xedit's source archive is already present, re-extracting before proceeding...${RESET}"
        rm -r $XEDIT
    fi
    tar xf $XEDIT_ARC
    cd $XEDIT

    # Compile and install
    echo -e "${GREEN}Compiling xedit...${RESET}"
    ./configure --host="$HOST" --prefix=/usr --disable-shared --enable-static --x-includes="$SYSROOT/usr/include" --x-libraries="$SYSROOT/usr/lib" CC="$CC_STATIC" LIBS="-lXaw7 -lXmu -lXt -lXpm -lXext -lSM -lICE -lX11 -lxcb -lXau -lXdmcp"
    make -j"$JOBS"
    make DESTDIR="${DESTDIR}" install
}

get_xeyes()
{
    cd "${CURR_DIR}/build"

    # Skip if already built
    if [ -f "${DESTDIR}/usr/bin/xeyes" ]; then
        echo -e "${LIGHT_RED}xeyes already compiled, skipping...${RESET}"
        return
    fi

    echo -e "${GREEN}Downloading xeyes...${RESET}"

    XEYES="xeyes-1.3.1"
    XEYES_ARC="${XEYES}.tar.gz"
    XEYES_URI="https://xorg.freedesktop.org/archive/individual/app/${XEYES_ARC}"

    # Download source
    wget_download "" "$XEYES_URI"

    # Extract source
    if [ -d $XEYES ]; then
        echo -e "${YELLOW}xeyes' source archive is already present, re-extracting before proceeding...${RESET}"
        rm -r $XEYES
    fi
    tar xf $XEYES_ARC
    cd $XEYES

    # Compile and install
    echo -e "${GREEN}Compiling xeyes...${RESET}"
    ./configure --host="$HOST" --prefix=/usr --x-includes="$SYSROOT/usr/include" --x-libraries="$SYSROOT/usr/lib" CC="$CC_STATIC" LIBS="-lXaw7 -lXmu -lXpm -lXt -lSM -lICE -lXext -lX11 -lxcb -lXau -lXdmcp"
    make -j"$JOBS"
    make DESTDIR="${DESTDIR}" install
}

get_xli()
{
    cd "${CURR_DIR}/build"

    # Skip if already built
    if [ -f "${DESTDIR}/usr/bin/xli" ]; then
        echo -e "${LIGHT_RED}xli already compiled, skipping...${RESET}"
        return
    fi

    # Download source
    if [ -d xli ]; then
        echo -e "${YELLOW}xli source already present, resetting...${RESET}"
        cd xli
        git config --global --add safe.directory "${CURR_DIR}/build/xli"
        git reset --hard
        git clean -fdx
    else
        echo -e "${GREEN}Downloading xli...${RESET}"
        git clone https://github.com/openSUSE/xli.git
        cd xli
    fi

    # Patch to remove JPEG support
    sed -i -e 's/jpeg\.c//g' -e 's/jpeg\.o//g' -e 's/rle\.c//g' -e 's/rle\.o//g' -e 's/rlelib\.c//g' -e 's/rlelib\.o//g' Makefile.std
    sed -i '/jpegIdent/d' imagetypes.c
    sed -i '/jpegLoad/d' imagetypes.c
    sed -i '/rleIdent/d' imagetypes.c
    sed -i '/rleLoad/d' imagetypes.c

    # Patch to add missing string.h headers in various files
    sed -i '1i #include <string.h>' ddxli.c pcd.c png.c zoom.c

    # Patch to disable gamma correction logic
    sed -i 's/make_gamma(/ \/\/ make_gamma(/g' bright.c send.c
    sed -i 's/gammacorrect(/ \/\/ gammacorrect(/g' xli.c

    # Patch to add explicit linking of X11 components
    sed -i -e 's/^LIBS=.*/LIBS= -lX11 -lXext -lxcb -lXau -lXdmcp -lpng -lz -lm/' Makefile.std
    sed -i -e 's/^\t$(MAKE) all CC=/\t$(MAKE) CC=/' Makefile.std
  
    # Compile and install
    echo -e "${GREEN}Compiling xli...${RESET}"
    make -f Makefile.std all CC="${CC_STATIC}" CFLAGS="-I${PREFIX}/include -DSYSPATHFILE=\\\"/usr/lib/X11/Xli\\\" -DNO_JPEG" LDFLAGS="-L${PREFIX}/lib"
    install -Dm755 xli "${DESTDIR}/usr/bin/xli"
}

get_xload()
{
    cd "${CURR_DIR}/build"

    # Skip if already built
    if [ -f "${DESTDIR}/usr/bin/xload" ]; then
        echo -e "${LIGHT_RED}xload already compiled, skipping...${RESET}"
        return
    fi

    echo -e "${GREEN}Downloading xload...${RESET}"

    XLOAD="xload-1.2.0"
    XLOAD_ARC="${XLOAD}.tar.gz"
    XLOAD_URI="https://xorg.freedesktop.org/archive/individual/app/${XLOAD_ARC}"

    # Download source
    wget_download "" "$XLOAD_URI"

    # Extract source
    if [ -d $XLOAD ]; then
        echo -e "${YELLOW}xload's source archive is already present, re-extracting before proceeding...${RESET}"
        rm -r $XLOAD
    fi
    tar xf $XLOAD_ARC
    cd $XLOAD

    # Patch to avoid "setgid failed: function not implemented" error
    sed -i '/^#if !defined(_WIN32) || defined(__CYGWIN__)/,/^#endif/d' xload.c

    # Compile and install
    echo -e "${GREEN}Compiling xload...${RESET}"
    ./configure --host="$HOST" --prefix=/usr --disable-shared --enable-static --x-includes="$SYSROOT/usr/include" --x-libraries="$SYSROOT/usr/lib" CC="$CC_STATIC" LIBS="-lXaw7 -lXmu -lXpm -lXt -lSM -lICE -lXext -lX11 -lxcb -lXau -lXdmcp"
    make -j"$JOBS"
    make DESTDIR="${DESTDIR}" install
}

get_xset()
{
    cd "${CURR_DIR}/build"

    # Skip if already built
    if [ -f "${DESTDIR}/usr/bin/xset" ]; then
        echo -e "${LIGHT_RED}xset already compiled, skipping...${RESET}"
        return
    fi

    echo -e "${GREEN}Downloading xset...${RESET}"

    XSET="xset-1.2.5"
    XSET_ARC="${XSET}.tar.gz"
    XSET_URI="https://xorg.freedesktop.org/archive/individual/app/${XSET_ARC}"

    # Download source
    wget_download "" "$XSET_URI"

    # Extract source
    if [ -d $XSET ]; then
        echo -e "${YELLOW}xset' source archive is already present, re-extracting before proceeding...${RESET}"
        rm -r $XSET
    fi
    tar xf $XSET_ARC
    cd $XSET

    # Compile and install
    echo -e "${GREEN}Compiling xset...${RESET}"
    ./configure --host="$HOST" --prefix=/usr --x-includes="$SYSROOT/usr/include" --x-libraries="$SYSROOT/usr/lib" CC="$CC_STATIC" LIBS="-lxcb -lXau -lXdmcp"
    make -j"$JOBS"
    make DESTDIR="${DESTDIR}" install
}



######################################################
## Locale                                           ##
######################################################

# Download and install console fonts
get_console_fonts()
{
    cd "${CURR_DIR}"/build

    # Skip if all fonts are already compiled
    EXPECTED_CON_FONTS=106
    CON_FONTS_COUNT=$(find "${DESTDIR}/usr/share/consolefonts" -maxdepth 1 -type f -name '*.psf' 2>/dev/null | wc -l)
    if [ "$CON_FONTS_COUNT" -eq $EXPECTED_CON_FONTS ]; then
        echo -e "${LIGHT_RED}All $EXPECTED_CON_FONTS console fonts are already installed, skipping...${RESET}"
        return
    fi

    echo -e "${GREEN}Downloading console-setup...${RESET}"
    DIR="console-setup-${CON_SETUP_VER}"
    ARC="console-setup_${CON_SETUP_VER}.tar.xz"
    URI="${CON_SETUP_SRC}/${ARC}"

    # Download source
    wget_download "" "$URI"

    # Extract source
    [ -d $DIR ] || tar xf $ARC
    cd $DIR

    cp "${CONFIGS_DIR}/console-setup.Makefile" Makefile

    echo -e "${GREEN}Compiling console-setup fonts...${RESET}"
    make
    echo -e "${GREEN}Installing console-setup fonts...${RESET}"
    make DESTDIR="$DESTDIR" install

    # Normalise their names
    echo -e "${YELLOW}Normalising console-setup font names...${RESET}"
    for PSF in "${DESTDIR}"/usr/share/consolefonts/*.psf; do
        BASE=$(basename "$PSF" .psf)
        if [[ "$BASE" =~ -[0-9]+$ ]]; then
            continue
        fi
        NEW=$(echo "$BASE" | sed -E 's/([0-9]+)$/-\1/')
        if [[ "$NEW" == "$BASE" ]] || [[ -e "${DESTDIR}/usr/share/consolefonts/${NEW}.psf" ]]; then
            continue
        fi
        mv "$PSF" "${DESTDIR}/usr/share/consolefonts/${NEW}.psf"
    done
    cd "${CURR_DIR}"/build

    # Download Terminus' licence file
    wget_download "" \
        "https://altushost-bul.dl.sourceforge.net/project/terminus-font/terminus-font-4.49/terminus-font-4.49.1.tar.gz" \
        "https://altushost-swe.dl.sourceforge.net/project/terminus-font/terminus-font-4.49/terminus-font-4.49.1.tar.gz" \
        "https://sf-eu-introserv-3.dl.sourceforge.net/project/terminus-font/terminus-font-4.49/terminus-font-4.49.1.tar.gz"

    # Download IBM3161-font
    if [ -d "IBM3161-font" ]; then
        echo -e "${YELLOW}IBM3161-font already present...${RESET}"
        cd "IBM3161-font"
        git config --global --add safe.directory "${CURR_DIR}/build/IBM3161-font"
    else
        echo -e "${GREEN}Downloading IBM3161-font...${RESET}"
        git clone --branch "$IBM3161_FONT_VER" "$IBM3161_FONT_SRC"
        cd "IBM3161-font"
    fi
    echo -e "${GREEN}Installing IBM3161-font...${RESET}"
    cp linux-console/IBM3161.psf "${DESTDIR}/usr/share/consolefonts/Uni-IBM3161-16.psf"

    # Download IBM3161-font's licence file
    wget_download "" "https://unifoundry.com/LICENSE.txt"
    cd ..

    # Download Inconsolata-psf
    if [ -d "Inconsolata-psf" ]; then
        echo -e "${YELLOW}Inconsolata-psf already present...${RESET}"
        cd "Inconsolata-psf"
        git config --global --add safe.directory "${CURR_DIR}/build/IBM3161-font"
    else
        echo -e "${GREEN}Downloading Inconsolata-psf...${RESET}"
        git clone $INCONSOLATA_SRC
        cd "Inconsolata-psf"
    fi
    echo -e "${GREEN}Installing Inconsolata-psf...${RESET}"
    cp Inconsolata-16b.psf "${DESTDIR}/usr/share/consolefonts/CP1252-InconsolataBold-16.psf"
    cp Inconsolata-16r.psf "${DESTDIR}/usr/share/consolefonts/CP1252-Inconsolata-16.psf"

    cd "${DESTDIR}"
}

# Download and install keymaps from kbd
get_keymaps()
{
    KEYMAPS+=(
        "azerty/be-latin1"                  "azerty_be"
        #"azerty/fr-afnor"                   "azerty_fr_afnor"
        "azerty/fr-latin1"                  "azerty_fr_lat1"
        "azerty/fr-latin9"                  "azerty_fr_lat9"

        "dvorak/dvorak-uk"                  "dvorak_en_gb"
        "dvorak/ANSI-dvorak"                "dvorak_en_us"

        "qwerty/by"                         "qwerty_be"
        "qwerty/bg"                         "qwerty_bg"
        "qwerty/bg-cp1251"                  "qwerty_bg_cp1251"
        "qwerty/ca-multi"                   "qwerty_ca_multi"
        "qwerty/cz-lat2"                    "qwerty_cz"
        "qwerty/cz-lat2-prog"               "qwerty_cz_prog"
        "qwerty/dk-latin1"                  "qwerty_dk"
        "qwerty/gr"                         "qwerty_el"
        "qwerty/uk"                         "qwerty_en_gb"
        "qwerty/us"                         "qwerty_en_us"
        "qwerty/es"                         "qwerty_es"
        "qwerty/la-latin1"                  "qwerty_es_la"
        "qwerty/et"                         "qwerty_et"
        "qwerty/fa"                         "qwerty_fa"
        "qwerty/fi"                         "qwerty_fi"
        "qwerty/cf"                         "qwerty_fr_ca"
        "qwerty/il"                         "qwerty_he"
        #"qwerty/ie"                         "qwerty_ie"
        "qwerty/is-latin1"                  "qwerty_is"
        "qwerty/it"                         "qwerty_it"
        "qwerty/jp106"                      "qwerty_jp"
        "qwerty/pc110"                      "qwerty_jp_pc110"
        #"qwerty/ge"                         "qwerty_ka"
        #"qwerty/kazakh"                     "qwerty_kk"
        #"qwerty/kyrgyz"                     "qwerty_ky"
        "qwerty/lt"                         "qwerty_lt"
        "qwerty/lv-latin4"                  "qwerty_lv_lat4"
        "qwerty/lv-latin7"                  "qwerty_lv_lat7"
        "qwerty/mk"                         "qwerty_mk"
        "qwerty/nl"                         "qwerty_nl"
        "qwerty/no-latin1"                  "qwerty_no"
        "qwerty/pl1"                        "qwerty_pl"
        "qwerty/pt-latin1"                  "qwerty_pt"
        #"qwerty/pt-latin9"                  "qwerty_pt_lat9"
        "qwerty/br-abnt2"                   "qwerty_pt_br"
        "qwerty/ro"                         "qwerty_ro"
        "qwerty/ru-cp1251"                  "qwerty_ru_cp1251"
        "qwerty/ru1"                        "qwerty_ru_koi-8"
        #"qwerty/sv-latin1"                  "qwerty_sv"
        "fgGIod/trf"                        "qwerty_tr_f"
        "qwerty/tr_q-latin5"                "qwerty_tr_q"
        #"qwerty/ua-cp1251"                  "qwerty_ua_cp1251"
        "qwerty/ua"                         "qwerty_ua_koi-8"

        #"qwertz/cz"                         "qwertz_cz"
        #"qwertz/de_CH-latin1"               "qwertz_de_ch"
        "qwertz/de-latin1"                  "qwertz_de"
        "qwertz/de-latin1-nodeadkeys"       "qwertz_de_prog"
        "qwertz/fr_CH-latin1"               "qwertz_fr_ch"
        "qwertz/croat"                      "qwertz_hr"
        "qwertz/hu"                         "qwertz_hu"
        "qwertz/pl-qwertz"                  "qwertz_pl"
        "qwertz/sk-qwertz"                  "qwertz_sk"
        "qwertz/sk-prog-qwertz"             "qwertz_sk_prog"
        "qwertz/slovene"                    "qwertz_sl"
        "qwertz/sr"                         "qwertz_sr"
        #"qwertz/sr-latin"                   "qwertz_sr_lat"
    )

    cd "${CURR_DIR}"/build

    echo -e "${GREEN}Downloading console-data...${RESET}"
    DIR="console-data-${CON_DATA_VER}"
    ARC="console-data_${CON_DATA_VER}.orig.tar.bz2"
    URI="${CON_DATA_SRC}/${ARC}"

    # Download source
    wget_download "" "$URI"

    # Extract source
    [ -d $DIR ] || tar xjf $ARC
    cd $DIR

    # Replace unsupported unicode keysyms
    find "${CURR_DIR}/build/${DIR}/keymaps" -type f -name '*.kmap' -print0 | xargs -0 sed -i -E \
        -e 's/U\+201[0-9A-Fa-f]/VoidSymbol/g' \
        -e 's/U\+00A0/VoidSymbol/g' \
        -e 's/U\+00AD/VoidSymbol/g' \
        -e 's/U\+FDFC/VoidSymbol/Ig' \
        -e 's/U\+[0-9A-F]{4,}/VoidSymbol/g' \
        -e 's/\bquotedblbase\b/VoidSymbol/g' \
        -e 's/\bquotesinglbase\b/VoidSymbol/g'

    # Copy keymaps
    mkdir -p "${DESTDIR}"/usr/share/keymaps/
    for ((i=0; i<${#KEYMAPS[@]}; i+=2)); do
        DST="${DESTDIR}/usr/share/keymaps/${KEYMAPS[i+1]}.kmap.bin"
        if [ ! -f "$DST" ]; then
            echo -e "${GREEN}Copying keymap ${KEYMAPS[i+1]}...${RESET}"
            SRC="${CURR_DIR}/build/${DIR}/keymaps/i386/${KEYMAPS[i]}.kmap"
            "${CURR_DIR}/build/kbd/src/loadkeys" -b "$SRC" | tee "$DST" > /dev/null
        else
            echo -e "${LIGHT_RED}${KEYMAPS[i+1]} keymap already installed, skipping...${RESET}"
        fi
    done
    sudo chmod 644 "${DESTDIR}/usr/share/keymaps/"*.kmap.bin
}



######################################################
## Bundled software building                        ##
######################################################

# Download a program from a Git repository and compile with configure
get_prog_git()
{
    cd "${CURR_DIR}/build"

    local BIN_DIR="$1"
    local TEST_BIN="$2"
    local NAME="$3"
    local GIT_DIR="$4"
    local SRC="$5"
    local VER="$6"
    local PATCH_FILE="$7"
    local AUTOGEN=$8
    local AUTORECONF=$9
    local REPLACE_CONFIG_GUESS="${10}" 
    local CONFIGURE_PREFIX="${11}" 
    local CONFIGURE="${12}"
    local EXTRA_CFLAGS="${13}"
    local EXTRA_LDFLAGS="${14}"
    local EXTRA_LIBS="${15}"

    if [ -n "$CONFIGURE_PREFIX" ]; then
        CONFIGURE_PREFIX=("--prefix=${CONFIGURE_PREFIX}")
    fi

    local CONFIGURE_ARR=()
    eval "CONFIGURE_ARR=($CONFIGURE)"

    # Skip if already compiled
    if [ -f "${DESTDIR}/$BIN_DIR/$TEST_BIN" ]; then
        echo -e "${LIGHT_RED}$NAME already compiled, skipping...${RESET}"
        return
    fi

    # Download source
    if [ -d "$GIT_DIR" ]; then
        echo -e "${YELLOW}$NAME source already present, resetting & cleaning...${RESET}"
        cd "$GIT_DIR"
        git config --global --add safe.directory "${CURR_DIR}/build/$GIT_DIR"
        git reset --hard
        git clean -fdx
    else
        echo -e "${GREEN}Downloading $NAME...${RESET}"
        git clone --branch "$VER" $SRC
        cd "$GIT_DIR"
    fi
    git submodule update --init || true



    # Apply any desired patches
    if [ -n "$PATCH_FILE" ]; then
        patch -p1 < "${PATCHES_DIR}/${PATCH_FILE}"
    fi

    if [ "$NAME" = "ntfsprogs-plus" ]; then
        sed -i 's/^install-exec-hook:/install-exec-hook-disabled:/' \
            libntfs/Makefile.am
    fi



    local MAKE_VARS=()
    export PKG_CONFIG_LIBDIR="${SYSROOT}/usr/lib/pkgconfig:${SYSROOT}/lib/pkgconfig"
    export PKG_CONFIG_PATH=""
    export PKG_CONFIG_SYSROOT_DIR="${SYSROOT}"
    export CONFIG_SHELL="/bin/sh"

    # Compile program
    echo -e "${GREEN}Compiling $NAME...${RESET}"
    if $AUTOGEN; then
        ./autogen.sh
    fi
    if $AUTORECONF; then
        autoreconf -fi
    fi
    if [ -f ./bootstrap.sh ]; then
        ./bootstrap.sh
    fi
    if [ -x ./configure ] || [ -f ./configure ]; then
        if $REPLACE_CONFIG_GUESS; then
            cp "${CURR_DIR}/compilation/config.guess" config.guess
            cp "${CURR_DIR}/compilation/config.sub" config.sub
        fi

        CC="${CC_STATIC}" \
        CFLAGS="${CFLAGS_NOPIE} ${EXTRA_CFLAGS} -ffunction-sections -fdata-sections" \
        LDFLAGS="-static -Wl,--gc-sections -s -L${PREFIX}/lib ${EXTRA_LDFLAGS}" \
        LIBS="-Wl,--start-group ${EXTRA_LIBS} -Wl,--end-group" \
        ./configure \
            --host="${HOST}" \
            "${CONFIGURE_PREFIX}" \
            "${CONFIGURE_ARR[@]}" \
            --with-curses-dir="${PREFIX}" \
            --with-ncursesw \
            CC="${CC_STATIC}" \
            AR="${AR}" \
            AS="${AS}" \
            RANLIB="${RANLIB}" \
            STRIP="${STRIP}" \
            CFLAGS="${CFLAGS_NOPIE} ${EXTRA_CFLAGS} -ffunction-sections -fdata-sections" \
            CPPFLAGS="-I${SYSROOT}/include -I${PREFIX}/include -I${PREFIX}/include/ncursesw -DHAVE_FORKPTY" \
            LDFLAGS="-static -Wl,--gc-sections -s -L${PREFIX}/lib ${EXTRA_LDFLAGS}" \
            LIBS="-Wl,--start-group ${EXTRA_LIBS} -Wl,--end-group" \
            LIBEVENT_CFLAGS="${CFLAGS_NOPIE}" \
            LIBEVENT_LIBS="-L${PREFIX}/lib -levent" \
            CURSES_CFLAGS="${CFLAGS_NOPIE} -I${PREFIX}/include" \
            CURSES_LIBS="-L${PREFIX}/lib -lncursesw -Wl,--end-group"
    else
        MAKE_VARS=(
            CC="${CC_STATIC}"
            AR="${AR}"
            AS="${AS}"
            RANLIB="${RANLIB}"
            STRIP="${STRIP}"
            CFLAGS="${CFLAGS_NOPIE} ${EXTRA_CFLAGS} -ffunction-sections -fdata-sections"
            CPPFLAGS="-I${SYSROOT}/include -I${PREFIX}/include"
            LDFLAGS="-static -Wl,--gc-sections -s -L${PREFIX}/lib ${EXTRA_LDFLAGS}"
            LDLIBS="${EXTRA_LIBS}"
        )
    fi

    make -j"$JOBS" "${MAKE_VARS[@]}"
    make DESTDIR="$DESTDIR" INSTALL_OWNER= install
}

# Download a program from a tarball source and compile with configure
get_prog_tar()
{
    cd "${CURR_DIR}/build"

    local BIN_DIR="$1"
    local TEST_BIN="$2"
    local NAME="$3"
    local VER="$4"
    local SRC_DIR="$5"
    local ARC_EXT="$6"
    local SRC_URI="$7"
    local TAR_CMD="$8"
    local AUTOGEN=$9
    local AUTORECONF=${10}
    local CONFIGURE_PREFIX="${11}" 
    local CONFIGURE="${12}"
    local EXTRA_CFLAGS="${13}"
    local EXTRA_LDFLAGS="${14}"
    local EXTRA_LIBS="${15}"

    if [ -n "$CONFIGURE_PREFIX" ]; then
        CONFIGURE_PREFIX=("--prefix=${CONFIGURE_PREFIX}")
    fi

    local CONFIGURE_ARR=()
    eval "CONFIGURE_ARR=($CONFIGURE)"

    # Skip if already compiled
    if [ -f "${DESTDIR}/$BIN_DIR/$TEST_BIN" ]; then
        echo -e "${LIGHT_RED}$NAME already compiled, skipping...${RESET}"
        return
    fi

    echo -e "${GREEN}Downloading $NAME...${RESET}"

    # Source URIs can be CSV to specify multiple mirrors
    local SRC_URIS=()
    IFS=',' read -r -a SRC_URIS <<< "$SRC_URI"

    local URIS=() BASE_URI URI_ARC
    for BASE_URI in "${SRC_URIS[@]}"; do
        URI_ARC="${SRC_DIR}${ARC_EXT}"
        # Catch if GitHub "archive/refs/tags" link and thus ARC should just
        # be the version number + extension
        if [[ "$BASE_URI" == *"archive/refs/tags"* ]]; then
            URI_ARC="${VER}${ARC_EXT}"
        fi
        URIS+=("${BASE_URI}/${URI_ARC}")
    done
    ARC="${URIS[0]##*/}"

    # Download source
    wget_download "$ARC" "${URIS[@]}"

    # Extract source
    for D in "$SRC_DIR" "${NAME}-${SRC_DIR}"; do
        if [ -d "$D" ]; then
            echo -e "${YELLOW}$NAME's source archive is already present, re-extracting before proceeding...${RESET}"
            sudo rm -rf "$D"
        fi
    done
    tar "$TAR_CMD" "$ARC"
    cd "$SRC_DIR" 2>/dev/null || cd "${NAME}-${SRC_DIR}"



    # Apply any desired patches
    if [ "$NAME" = "dosemu2" ]; then
        patch -p1 < "${PATCHES_DIR}/dosemu2/2.0pre9-2_musl_lowmem.patch"
    elif [ "$NAME" = "tcpdump" ]; then
        sed -i 's/if (setgid(getgid()) != 0 || setuid(getuid()) != 0 *)/if ((getuid() != geteuid() || getgid() != getegid()) \&\& (setgid(getgid()) != 0 || setuid(getuid()) != 0))/' tcpdump.c
    elif [ "$NAME" = "dmidecode" ]; then
        # Install to /usr/sbin instead of /usr/local/sbin
        sed -i 's|^prefix[[:space:]]*=.*|prefix = /usr|' Makefile
    fi



    local MAKE_VARS=()
    export PKG_CONFIG_LIBDIR="${SYSROOT}/usr/lib/pkgconfig:${SYSROOT}/lib/pkgconfig"
    export PKG_CONFIG_PATH=""
    export PKG_CONFIG_SYSROOT_DIR="${SYSROOT}"
    export CONFIG_SHELL="/bin/sh"

    # Compile program
    echo -e "${GREEN}Compiling $NAME...${RESET}"
    if $AUTOGEN; then
        ./autogen.sh
    fi
    if $AUTORECONF; then
        autoreconf -fi
    fi
    if [ -f ./bootstrap.sh ]; then
        ./bootstrap.sh
    fi
    if [ -x ./configure ] || [ -f ./configure ]; then
        CC="${CC_STATIC}" \
        CFLAGS="${CFLAGS_NOPIE} ${EXTRA_CFLAGS} -ffunction-sections -fdata-sections" \
        LDFLAGS="-static -Wl,--gc-sections -s -L${PREFIX}/lib ${EXTRA_LDFLAGS}" \
        LIBS="-Wl,--start-group ${EXTRA_LIBS}" \
        ./configure \
            --host="${HOST}" \
            "${CONFIGURE_PREFIX}" \
            "${CONFIGURE_ARR[@]}" \
            --with-curses-dir="${PREFIX}" \
            --with-ncursesw \
            CC="${CC_STATIC}" \
            AR="${AR}" \
            AS="${AS}" \
            RANLIB="${RANLIB}" \
            STRIP="${STRIP}" \
            CFLAGS="${CFLAGS_NOPIE} ${EXTRA_CFLAGS} -ffunction-sections -fdata-sections" \
            CPPFLAGS="-I${SYSROOT}/include -I${PREFIX}/include -I${PREFIX}/include/ncursesw -DHAVE_FORKPTY" \
            LDFLAGS="-static -Wl,--gc-sections -s -L${PREFIX}/lib ${EXTRA_LDFLAGS}" \
            LIBS="-Wl,--start-group ${EXTRA_LIBS}" \
            LIBEVENT_CFLAGS="${CFLAGS_NOPIE}" \
            LIBEVENT_LIBS="-L${PREFIX}/lib -levent" \
            CURSES_CFLAGS="${CFLAGS_NOPIE} -I${PREFIX}/include" \
            CURSES_LIBS="-L${PREFIX}/lib -lncursesw -Wl,--end-group"
    else
        MAKE_VARS=(
            CC="${CC_STATIC}"
            AR="${AR}"
            AS="${AS}"
            RANLIB="${RANLIB}"
            STRIP="${STRIP}"
            CFLAGS="${CFLAGS_NOPIE} ${EXTRA_CFLAGS} -ffunction-sections -fdata-sections"
            CPPFLAGS="-I${SYSROOT}/include -I${PREFIX}/include"
            LDFLAGS="-static -Wl,--gc-sections -s -L${PREFIX}/lib ${EXTRA_LDFLAGS}"
            LDLIBS="${EXTRA_LIBS}"
        )

        if [ "$NAME" = "pcmciautils" ]; then
            MAKE_VARS+=(LD="${CC_STATIC}" UDEV=false STATIC=true)
        fi
    fi

    # dosemu2: with --disable-dlplugins, configure only links plugins listed in
    # ST_PLUGINSUBDIRS, and it leaves "term" out (its Makefile mentions
    # USE_DL_PLUGINS). Without term there is no video driver (Video_none), so
    # direct writes to B800: such as EDIT's are never drawn.
    if [ "$NAME" = "dosemu2" ]; then
        grep -q '^ST_PLUGINSUBDIRS.*plugin/term' Makefile.conf || \
            sed -i 's|^\(ST_PLUGINSUBDIRS :=.*\)$|\1 plugin/term|' \
            Makefile.conf
        grep -q '^ST_PLUGINSUBDIRS.*plugin/console' Makefile.conf || \
            sed -i 's|^\(ST_PLUGINSUBDIRS :=.*\)$|\1 plugin/console|' \
            Makefile.conf
        # Static link needs S-Lang and libm after the plugin archives
        grep -q 'LIBS += \$(SLANGLIB)' src/plugin/term/Makefile.conf || \
            echo 'LIBS += $(SLANGLIB) -lm' >> src/plugin/term/Makefile.conf

        sed -i 's|^ST_PLUGINSUBDIRS :=.*|& plugin/gpm|' Makefile.conf
        sed -i 's|-Wl,--start-group |-Wl,--start-group -lgpm |' Makefile.conf
    fi

    make -j"$JOBS" "${MAKE_VARS[@]}"
    make DESTDIR="$DESTDIR" INSTALL_OWNER= install
}

# Creates a shell script that takes the place of the given binary and calls
# for /etc/profile's dynamic swap feature when run
init_dyn_swap()
{
    if $SETUP_DYN_SWAP; then
        local BIN_FULL_PATH="$1"
        local BIN_REAL_PATH="${BIN_FULL_PATH#"$DESTDIR"}"

        if [ ! -f "$BIN_FULL_PATH" ] && [ ! -f "$BIN_FULL_PATH.real" ]; then
            return 0
        fi

        local REQ_MIB="$2"
        case "$REQ_MIB" in
            ''|*[!0-9]*) REQ_MIB="" ;;
        esac

        if [ -f "$BIN_FULL_PATH.real" ]; then
            echo -e "${GREEN}Recreating dynamic swap wrapper for $BIN_FULL_PATH...${RESET}"
            if [ -f "$BIN_FULL_PATH" ] &&
                ! grep -qF "${BIN_REAL_PATH}.real" "$BIN_FULL_PATH"; then
                mv -f "$BIN_FULL_PATH" "$BIN_FULL_PATH.real"
            fi
        else
            echo -e "${GREEN}Configuring dynamic swap for $BIN_FULL_PATH...${RESET}"
            mv "$BIN_FULL_PATH" "$BIN_FULL_PATH.real"
        fi

        cp -f "$CURR_DIR/sysfiles/dyn_swap_template" "$BIN_FULL_PATH"
        sed -i \
            -e "s|@BIN_FULL_PATH@|${BIN_REAL_PATH}.real|g" \
            -e "s|@REQ_MIB@|${REQ_MIB}|g" \
            "$BIN_FULL_PATH"
        sudo chmod 755 "$BIN_FULL_PATH"
    fi
}

# Download and compile BIND 9 DNS utilities
get_bind9_dnsutils()
{
    cd "${CURR_DIR}/build"

    # Skip if already compiled
    if [ -f "${DESTDIR}/usr/bin/arpaname" ] &&
        [ -f "${DESTDIR}/usr/bin/delv" ] &&
        [ -f "${DESTDIR}/usr/bin/dig" ] &&
        [ -f "${DESTDIR}/usr/bin/host" ] &&
        [ -f "${DESTDIR}/usr/bin/mdig" ] &&
        [ -f "${DESTDIR}/usr/bin/nslookup" ] &&
        [ -f "${DESTDIR}/usr/bin/nsupdate" ]; then
        echo -e "${LIGHT_RED}BIND 9 DNS utilities already compiled, skipping...${RESET}"
        return
    fi

    echo -e "${GREEN}Downloading BIND 9...${RESET}"
    DIR="bind-${BIND9_VER}"
    ARC="${DIR}.tar.xz"
    URI="${BIND9_SRC}/${BIND9_VER}/${ARC}"

    # Download source
    wget_download "" "$URI"

    # Extract source
    if [ -d $DIR ]; then
        echo -e "${YELLOW}BIND 9's source archive is already present, re-extracting before proceeding...${RESET}"
        rm -rf $DIR
    fi
    tar xf $ARC
    cd $DIR

    export PKG_CONFIG="pkg-config --static"
    export LIBIDN2_LIBS="-lidn2 -lunistring"
    export PKG_CONFIG_PATH=""
    export PKG_CONFIG_LIBDIR="${SYSROOT}/usr/lib/pkgconfig:${SYSROOT}/usr/share/pkgconfig"

    # Compile and install
    echo -e "${GREEN}Configuring BIND 9...${RESET}"
    ./configure \
        --host="${HOST}" \
        --prefix=/usr \
        --enable-static \
        --disable-shared \
        --enable-developer \
        --without-lmdb \
        --without-gssapi \
        --without-maxminddb \
        --without-libnghttp2 \
        --disable-doh \
        --disable-geoip \
        --with-openssl="${SYSROOT}" \
        --with-libidn2 \
        --without-libxml2 \
        --with-zlib \
        --without-json-c \
        --without-readline \
        --with-cmocka=no \
        --with-jemalloc=no \
        --enable-year2038 \
        CC="${CC_STATIC}" \
        AR="${AR}" \
        RANLIB="${RANLIB}" \
        CFLAGS="${CFLAGS_COMMON}" \
        LDFLAGS="-L${SYSROOT}/usr/lib"

    echo -e "${GREEN}Compiling lib prerequisites...${RESET}"
    make -j"$JOBS" -C lib

    echo -e "${GREEN}Compiling arpaname and mdig...${RESET}"
    make -j"$JOBS" -C bin/tools arpaname mdig LDFLAGS="${LDFLAGS_COMMON} -Wl,-u,isc__initialize -L${SYSROOT}/usr/lib"
    install -Dm755 bin/tools/arpaname "${DESTDIR}/usr/bin/arpaname"
    install -Dm755 bin/tools/mdig "${DESTDIR}/usr/bin/mdig"

    echo -e "${GREEN}Compiling delv...${RESET}"
    make bind.keys.h
    make -j"$JOBS" -C bin/delv LDFLAGS="${LDFLAGS_COMMON} -Wl,-u,isc__initialize -L${SYSROOT}/usr/lib"
    install -Dm755 bin/delv/delv "${DESTDIR}/usr/bin/delv"

    echo -e "${GREEN}Compiling dig, host and nslookup...${RESET}"
    make -j"$JOBS" -C bin/dig dig host nslookup LDFLAGS="${LDFLAGS_COMMON} -Wl,-u,isc__initialize -L${SYSROOT}/usr/lib"
    for bin in dig host nslookup; do
        install -Dm755 bin/dig/$bin "${DESTDIR}/usr/bin/$bin"
    done

    echo -e "${GREEN}Compiling nsupdate...${RESET}"
    make -j"$JOBS" -C bin/nsupdate LDFLAGS="${LDFLAGS_COMMON} -Wl,-u,isc__initialize -L${SYSROOT}/usr/lib"
    install -Dm755 bin/nsupdate/nsupdate "${DESTDIR}/usr/bin/nsupdate"
}

# Download and compile Ctris
get_ctris()
{
    cd "${CURR_DIR}/build"

    # Skip if already compiled
    if [ -f "${DESTDIR}/usr/bin/ctris" ]; then
        echo -e "${LIGHT_RED}CTris already compiled, skipping...${RESET}"
        return
    fi

    # Download source
    if [ -d CTris ]; then
        echo -e "${YELLOW}CTris source already present, resetting...${RESET}"
        cd CTris
        git config --global --add safe.directory "${CURR_DIR}/build/CTris"
        git reset --hard
        git clean -fdx
    else
        echo -e "${GREEN}Downloading CTris...${RESET}"
        git clone $CTRIS_SRC
        cd CTris
        git checkout $CTRIS_VER
    fi

    # Patch Makefile to support our cross-compiler and gpm
    sed -i \
        -e "s|CC = g++|CC = ${CXX_STATIC}|g" \
        -e "s|CFLAGS = -lncursesw|CFLAGS = ${CFLAGS_NOPIE} -lncursesw -lgpm|g" \
        makefile

    # Compile and install
    echo -e "${GREEN}Compiling CTris...${RESET}"
    make install DESTDIR="${DESTDIR}/usr/bin"
}

# Download and compile Dropbear
get_dropbear()
{
    cd "${CURR_DIR}/build"

    # Skip if already compiled
    if [ -f "${DESTDIR}/usr/bin/dbclient" ] &&
        [ -f "${DESTDIR}/usr/bin/scp" ] &&
        { [ "$ENABLE_MULTIUSER_REAL" != true ] ||
        { [ -f "${DESTDIR}/usr/bin/dropbearkey" ] &&
        [ -f "${DESTDIR}/usr/sbin/dropbear" ]; }; }; then
        echo -e "${LIGHT_RED}Dropbear already compiled, skipping...${RESET}"
        return
    fi

    # Download source
    if [ -d dropbear ]; then
        echo -e "${YELLOW}Dropbear source already present, resetting...${RESET}"
        cd dropbear
        git config --global --add safe.directory "${CURR_DIR}/build/dropbear"
        git reset --hard
    else
        echo -e "${GREEN}Downloading Dropbear...${RESET}"
        git clone --branch DROPBEAR_${DROPBEAR_VER} $DROPBEAR_SRC
        cd dropbear
    fi

    sed -i \
        -e '/^#define DROPBEAR_SMALL_CODE/c\#define DROPBEAR_SMALL_CODE 0' \
        -e '/^#define DROPBEAR_SNTRUP761/c\#define DROPBEAR_SNTRUP761 0' \
        -e '/^#define DROPBEAR_MLKEM768/c\#define DROPBEAR_MLKEM768 0' \
        -e '/^#define DROPBEAR_CLI_IMMEDIATE_AUTH/c\#define DROPBEAR_CLI_IMMEDIATE_AUTH 1' \
        src/default_options.h

    local DB_PROGRAMS="dbclient scp"
    if $ENABLE_MULTIUSER_REAL; then
        DB_PROGRAMS="dropbear dropbearkey ${DB_PROGRAMS}"
    fi

    # Compile and install
    echo -e "${GREEN}Compiling Dropbear...${RESET}"
    unset LIBS
    ./configure \
        --host="${HOST}" \
        --prefix=/usr \
        --disable-zlib \
        --disable-loginfunc \
        --disable-lastlog \
        --disable-utmp \
        --disable-utmpx \
        --disable-wtmp \
        --disable-wtmpx \
        CC="${CC}" \
        AR="${AR}" \
        RANLIB="${RANLIB}" \
        CFLAGS="${CFLAGS_COMMON}" \
        LDFLAGS="-static"
    make PROGRAMS="${DB_PROGRAMS}" -j$(nproc)
    make DESTDIR="$DESTDIR" install PROGRAMS="${DB_PROGRAMS}"
    ln -sf dbclient "${DESTDIR}/usr/bin/ssh"
    if $ENABLE_MULTIUSER_REAL; then
        ln -sf dropbear "${DESTDIR}/usr/sbin/sshd"
    fi
}

# Download and compile fdutils
get_fdutils()
{
    cd "${CURR_DIR}/build"

    # Skip if already compiled
    if [ -f "${DESTDIR}/usr/bin/superformat" ]; then
        echo -e "${LIGHT_RED}fdutils already compiled, skipping...${RESET}"
        return
    fi

    echo -e "${GREEN}Downloading fdutils...${RESET}"

    FDUTILS="fdutils-${FDUTILS_VER}"
    FDUTILS_ARC="${FDUTILS}.tar.gz"

    # Download source
    wget_download "" "${FDUTILS_SRC}/${FDUTILS_ARC}"

    # Extract source
    if [ -d "$FDUTILS" ]; then
        echo -e "${YELLOW}fdutils' source archive is already present, re-extracting before proceeding...${RESET}"
        sudo rm -rf "$FDUTILS"
    fi
    tar xzf "$FDUTILS_ARC"
    cd "$FDUTILS"

    # musl's O_ACCMODE includes O_PATH which breaks floppy ioctls (EBADF),
    # so use plain 3 instead
    sed -i 's/\bO_ACCMODE\b/3/g' src/*.c

    # fdmount needs struct ext2_super_block
    cp "${PATCHES_DIR}/fdutils/ext2_compat.h" "ext2_compat.h"

    # fdmount calls lock_mtab()/unlock_mtab(), which normally come from
    # util-linux's mount code
    cp "${PATCHES_DIR}/fdutils/mtab_compat.c" mtab_compat.c
    "${CC_STATIC}" ${CFLAGS_NOPIE} -ffunction-sections -fdata-sections \
        -c mtab_compat.c -o "${PWD}/mtab_compat.o"

    # Fix for non-MULTIUSER systems
    patch -p1 < "${PATCHES_DIR}/fdutils/5.6_fix_non-multiuser.patch"

    # Use ioctl-only fd for FDSETPRM
    patch -p1 < "${PATCHES_DIR}/fdutils/5.6_setprm-ioctl.patch"

    export CONFIG_SHELL="/bin/sh"

    echo -e "${GREEN}Compiling fdutils...${RESET}"
    CC="${CC_STATIC}" \
    CFLAGS="${CFLAGS_NOPIE} -fcommon -ffunction-sections -fdata-sections -include ${PWD}/ext2_compat.h" \
    CPPFLAGS="-I${SYSROOT}/include -I${PREFIX}/include" \
    LDFLAGS="-static -Wl,--gc-sections -s -L${PREFIX}/lib" \
    AR="${AR}" \
    AS="${AS}" \
    RANLIB="${RANLIB}" \
    STRIP="${STRIP}" \
    ./configure \
        --build="$(gcc -dumpmachine)" \
        --host="${HOST}" \
        --prefix=/usr \
        --sysconfdir=/etc

    # Must build serially: libfdutils.a is built with archive-member rules 
    # that race otherwise
    make -j1 LOADLIBES="${PWD}/mtab_compat.o"

    # Prevents installing files as directories
    mkdir -p "${DESTDIR}/etc" \
        "${DESTDIR}/usr/bin" \
        "${DESTDIR}/usr/sbin" \
        "${DESTDIR}/usr/share/man/man1" \
        "${DESTDIR}/usr/share/man/man4" \
        "${DESTDIR}/usr/share/man/man8" \
        "${DESTDIR}/usr/share/info"

    make install \
        UID="$(id -u)" GID="$(id -g)" \
        prefix="${DESTDIR}/usr" \
        exec_prefix="${DESTDIR}/usr" \
        bindir="${DESTDIR}/usr/bin" \
        sbindir="${DESTDIR}/usr/sbin" \
        sysconfdir="${DESTDIR}/etc" \
        datadir="${DESTDIR}/usr/share" \
        mandir="${DESTDIR}/usr/share/man" \
        infodir="${DESTDIR}/usr/share/info"
}

# Download and compile file
get_file()
{
    cd "${CURR_DIR}/build"

    # Skip if already compiled
    if [ -f "${DESTDIR}/usr/bin/file" ]; then
        echo -e "${LIGHT_RED}file already compiled, skipping...${RESET}"
        return
    fi

    # Download source
    if [ -d file ]; then
        echo -e "${YELLOW}file source already present, resetting...${RESET}"
        cd file
        git config --global --add safe.directory "${CURR_DIR}"/build/file
        git reset --hard
    else
        echo -e "${GREEN}Downloading file...${RESET}"
        git clone --branch "FILE$FILE_VER" "$FILE_SRC"
        cd file
    fi

    # Prune magic database of "non-essential" categories to save space
    CULL_LIST="acorn adi adventure algol68 amigaos apple aria asf bioinformatics blackberry c64 claris clojure console convex dolby epoc erlang forth frame freebsd games geo hp ispell lif mach macintosh map mathematica mercurial mips nasa netbsd netscape ole2compounddocs pc98 pdp scientific sniffer spectrum statistics sun sysex ti-8x tplink vacuum-cleaner wordpress xenix zyxel"
    for TO_CULL in $CULL_LIST; do
        if [ -f "${CURR_DIR}/build/file/magic/Magdir/$TO_CULL" ]; then
            truncate -s 0 "${CURR_DIR}/build/file/magic/Magdir/$TO_CULL"
        fi
    done

    # Compile and install
    echo -e "${GREEN}Compiling file...${RESET}"
    autoreconf -fiv
    ./configure \
        --host="${HOST}" \
        --prefix=/usr \
        --disable-shared \
        --enable-static \
        CC="${CC_STATIC}" \
        AR="${AR}" \
        RANLIB="${RANLIB}" \
        CFLAGS="${CFLAGS_NOPIE}" \
        LDFLAGS="-static"
    make -j"$JOBS"
    make DESTDIR="$DESTDIR" install
}

# Download FreeDOS for dosemu2
get_freedos()
{
    cd "${CURR_DIR}/build"

    if [ -d "${DESTDIR}/root/.dosemu/drive_c" ] &&
        [ "$(ls -1 "${DESTDIR}/root/.dosemu/drive_c" 2>/dev/null | wc -l)" -eq 10 ]; then
        echo -e "${LIGHT_RED}FreeDOS for dosemu2 already copied, skipping...${RESET}"
        return
    fi

    rm -rf "${DESTDIR}/root/.dosemu/drive_c/"*
    mkdir -p "${CURR_DIR}/build/FreeDOS"
    cd "${CURR_DIR}/build/FreeDOS"

    wget_download "" \
        "https://www.ibiblio.org/pub/micro/pc-stuff/freedos/files/dos/debug/debugx/2.50/DEBUG250.zip" \
        "https://web.archive.org/web/20250916024006/https://www.ibiblio.org/pub/micro/pc-stuff/freedos/files/dos/debug/debugx/2.50/DEBUG250.zip"
    wget_download "" \
        "https://www.ibiblio.org/pub/micro/pc-stuff/freedos/files/dos/edit/0.9/edit09ax.zip" \
        "https://web.archive.org/web/20250916024006/https://www.ibiblio.org/pub/micro/pc-stuff/freedos/files/dos/edit/0.9/edit09ax.zip"
    wget_download "" \
        "https://pushbx.org/ecm/download/fdkernel.zip"
    wget_download "" \
        "https://pushbx.org/ecm/download/freecom.zip"
    wget_download "" \
        "https://www.ibiblio.org/pub/micro/pc-stuff/freedos/files/dos/mem/1.11/mem1_11.zip" \
        "http://ftp.sun.ac.za/ftp/pub/mirrors/freedos/files/dos/mem/mem1_11.zip"
    wget_download "" \
        https://www.ibiblio.org/pub/micro/pc-stuff/freedos/files/dos/more/4.3/more43.zip \
        "http://ftp.sun.ac.za/ftp/pub/mirrors/freedos/files/dos/more/more43.zip"
    wget_download "" \
        "https://www.ibiblio.org/pub/micro/pc-stuff/freedos/files/dos/move/3.4/move34.zip" \
        "https://web.archive.org/web/20250916024006/https://www.ibiblio.org/pub/micro/pc-stuff/freedos/files/dos/move/3.4/move34.zip"
    wget_download "" \
        "https://www.ibiblio.org/pub/micro/pc-stuff/freedos/files/dos/xcopy/1.8/xcopy18b.zip" \
        "https://web.archive.org/web/20250916024006/https://www.ibiblio.org/pub/micro/pc-stuff/freedos/files/dos/xcopy/1.8/xcopy18b.zip"

    # The core essentials
    unzip -o -j freecom.zip command.com -d "${DESTDIR}/root/.dosemu/drive_c"
    unzip -o -j fdkernel.zip bin/kernel.sys -d "${DESTDIR}/root/.dosemu/drive_c"
    unzip -o -j fdkernel.zip bin/sys.com -d "${DESTDIR}/root/.dosemu/drive_c"

    # Nice to haves
    unzip -o -j DEBUG250.zip DEBUG.COM -d "${DESTDIR}/root/.dosemu/drive_c"
    unzip -o -j edit09ax.zip BIN/EDIT.EXE -d "${DESTDIR}/root/.dosemu/drive_c"
    unzip -o -j mem1_11.zip bin/mem.exe -d "${DESTDIR}/root/.dosemu/drive_c"
    unzip -o -j more43.zip bin/MORE.EXE -d "${DESTDIR}/root/.dosemu/drive_c"
    unzip -o -j move34.zip move/bin/move.exe -d "${DESTDIR}/root/.dosemu/drive_c"
    unzip -o -j xcopy18b.zip xcopy/BIN/xcopy.exe -d "${DESTDIR}/root/.dosemu/drive_c"

    for f in "${DESTDIR}/root/.dosemu/drive_c/"*; do
        [ -f "$f" ] || continue
        BASE="${f##*/}"
        UPPER="${BASE^^}"
        if [ "$BASE" != "$UPPER" ]; then
            mv -f "$f" "${DESTDIR}/root/.dosemu/drive_c/${UPPER}"
        fi
    done

    # Minimal AUTOEXEC.BAT so exitemu works
    printf '@echo off\r\nPATH C:\\;D:\\DOSEMU\r\n' \
        > "${DESTDIR}/root/.dosemu/drive_c/AUTOEXEC.BAT"
}

# Download and extract GCC + musl
get_gcc()
{
    cd "${CURR_DIR}/build"

    # Skip if already extracted
    if [ ! -d "${DESTDIR}/opt/${CROSS_ARCH}-linux-musl-native" ]; then
        echo -e "${GREEN}Downloading ${CROSS_ARCH}-linux-musl-native...${RESET}"

        DIR="${CROSS_ARCH}-linux-musl-native"
        ARC="${DIR}.tgz"
        URI="${GCC_SRC}/${ARC}"

        # Download
        wget_download "" "$URI"

        # Extract
        if [ -d "${DESTDIR}/opt/$DIR" ]; then
            echo -e "${YELLOW}${CROSS_ARCH}-linux-musl-native's archive is already present, re-extracting...${RESET}"
            sudo rm -rf "${DESTDIR}/opt/$DIR"
        fi
        mkdir -p "${DESTDIR}"/opt
        tar xzf "$ARC" -C "${DESTDIR}"/opt

        # Symlink all shared libraries so they're discoverable without needing a
        # custom library path
        mkdir -p "${DESTDIR}"/lib
        for LIB in "${DESTDIR}/opt/${CROSS_ARCH}-linux-musl-native/lib/"*.so*; do
            [ -e "$LIB" ] || continue
            TARGET="${LIB#"$DESTDIR"}"
            ln -sf "$TARGET" "${DESTDIR}/lib/"
        done
        ln -sf /opt/${CROSS_ARCH}-linux-musl-native/lib/libc.so "${DESTDIR}/lib/ld-musl-i386.so.1"
    else
        echo -e "${LIGHT_RED}${CROSS_ARCH}-linux-musl-native already extracted, skipping...${RESET}"
    fi

    GCC_SYSROOT="${DESTDIR}/opt/${CROSS_ARCH}-linux-musl-native"
}

# Download and compile hdparm
get_hdparm()
{
    cd "${CURR_DIR}/build"

    # Skip if already compiled
    if [ -f "${DESTDIR}/sbin/hdparm" ]; then
        echo -e "${LIGHT_RED}hdparm already compiled, skipping...${RESET}"
        return
    fi

    echo -e "${GREEN}Downloading hdparm...${RESET}"

    HDPARM="hdparm-${HDPARM_VER}"
    HDPARM_ARC="${HDPARM}.tar.gz"
    HDPARM_URI=

    # Download source 
    wget_download "$HDPARM_ARC" "${HDPARM_SRC}/${HDPARM_ARC}/download"

    # Extract source
    if [ -d $HDPARM ]; then
        echo -e "${YELLOW}hdparm's source archive is already present, re-extracting before proceeding...${RESET}"
        sudo rm -rf $HDPARM
    fi
    tar xzf $HDPARM_ARC
    cd $HDPARM

    # Compile and install
    echo -e "${GREEN}Compiling hdparm...${RESET}"
    make -j"$JOBS" \
        CC="${CC_STATIC}" \
        STRIP="${STRIP}" \
        CFLAGS="${CFLAGS_NOPIE} -D_FILE_OFFSET_BITS=64 -ffunction-sections -fdata-sections" \
        LDFLAGS="-static -Wl,--gc-sections -s"
    make DESTDIR="$DESTDIR" install \
        CC="${CC_STATIC}" \
        STRIP="${STRIP}" \
        CFLAGS="${CFLAGS_NOPIE} -D_FILE_OFFSET_BITS=64 -ffunction-sections -fdata-sections" \
        LDFLAGS="-static -Wl,--gc-sections -s"
}

# Download and compile Git
get_git()
{
    cd "${CURR_DIR}/build"

    # Skip if already compiled
    if [ -f "${DESTDIR}/usr/bin/git" ]; then
        echo -e "${LIGHT_RED}Git already compiled, skipping...${RESET}"
        return
    fi

    # Download source
    if [ -d git ]; then
        echo -e "${YELLOW}Git source already present, resetting...${RESET}"
        cd git
        git config --global --add safe.directory "${CURR_DIR}/build/git"
        git reset --hard
    else
        echo -e "${GREEN}Downloading Git...${RESET}"
        git clone --branch "v${GIT_VER}" "$GIT_SRC"
        cd git
    fi

    # Compile and install
    echo -e "${GREEN}Compiling Git...${RESET}"
    make configure
    ./configure \
        --host="${HOST}" \
        --prefix=/usr \
        CC="${CC_STATIC}" \
        AR="${AR}" \
        RANLIB="${RANLIB}" \
        CFLAGS="${CFLAGS_NOPIE}" \
        LDFLAGS="-static -L${PREFIX}/lib"
    cp "$CONFIGS_DIR"/git.config.mak config.mak
    make NO_RUST=1 -j"$JOBS"
    if $BUILD_PKGS; then
        make NO_RUST=1 DESTDIR="$STAGE_DIR" install
        make_pkg \
            "Git" \
            "$GIT_SRC" \
            "TODO" \
            "$GIT_LICENCE" \
            "$GIT_VER" \
            "$GIT_VER_DATE" \
            "TODO"
    else
        make NO_RUST=1 DESTDIR="$DESTDIR" install
    fi
}

# Download and compile GPT fdisk
get_gptfdisk()
{
    cd "${CURR_DIR}/build"

    # Skip if already compiled
    if [ -f "${DESTDIR}/usr/sbin/gdisk" ]; then
        echo -e "${LIGHT_RED}gptfdisk already compiled, skipping...${RESET}"
        return
    fi

    echo -e "${GREEN}Downloading gptfdisk...${RESET}"

    GPTFDISK="gptfdisk-${GPTFDISK_VER}"
    GPTFDISK_ARC="${GPTFDISK}.tar.gz"

    # Download source
    wget_download "$GPTFDISK_ARC" \
        "${GPTFDISK_SRC}/${GPTFDISK_VER}/${GPTFDISK_ARC}/download"

    # Extract source
    if [ -d $GPTFDISK ]; then
        echo -e "${YELLOW}gptfdisk's source archive is already present, re-extracting before proceeding...${RESET}"
        sudo rm -rf $GPTFDISK
    fi
    tar xzf $GPTFDISK_ARC
    cd $GPTFDISK

    # Make sure cgdisk can link against ncursesw w/ lgpm
    sed -i 's/-lncursesw/-lncursesw -lgpm/' Makefile

    # Compile and install
    echo -e "${GREEN}Compiling gptfdisk...${RESET}"
    make -j"$JOBS" gdisk cgdisk fixparts sgdisk \
        CXX="${CXX_STATIC}" \
        CXXFLAGS="${CFLAGS_NOPIE} -D_FILE_OFFSET_BITS=64 -ffunction-sections -fdata-sections" \
        LDFLAGS="-static -Wl,--gc-sections -s -L${PREFIX}/lib -L${SYSROOT}/usr/lib"
    for BIN in gdisk cgdisk fixparts sgdisk; do
        install -D -m 755 "${BIN}" "${DESTDIR}/usr/sbin/${BIN}"
    done
}

# Download and compile htop
get_htop()
{
    cd "${CURR_DIR}/build"

    # Skip if already compiled
    if [ -f "${DESTDIR}/usr/bin/htop" ]; then
        echo -e "${LIGHT_RED}htop already compiled, skipping...${RESET}"
        return
    fi

    # Download source
    if [ -d htop ]; then
        echo -e "${YELLOW}htop source already present, resetting...${RESET}"
        cd htop
        git config --global --add safe.directory "${CURR_DIR}/build/htop"
        git reset --hard
    else
        echo -e "${GREEN}Downloading htop...${RESET}"
        git clone --branch "${HTOP_VER}" "$HTOP_SRC"
        cd htop
    fi

    # Compile and install
    echo -e "${GREEN}Compiling htop...${RESET}"
    ./autogen.sh
    ./configure \
        --host="${HOST}" \
        --prefix=/usr \
        CC="${CC_STATIC}" \
        AR="${AR}" \
        RANLIB="${RANLIB}" \
        CFLAGS="${CFLAGS_NOPIE}" \
        LDFLAGS="-static -L${PREFIX}/lib" \
        LIBS="-lgpm"
    make -j"$JOBS"
    cp htop "${DESTDIR}"/usr/bin
}

# Download and compile hwinfo
get_hwinfo()
{
    cd "${CURR_DIR}/build"

    # Skip if already compiled
    if [ -f "${DESTDIR}/usr/bin/hwinfo" ]; then
        echo -e "${LIGHT_RED}hwinfo already compiled, skipping...${RESET}"
        return
    fi

    # Download source
    if [ -d hwinfo ]; then
        echo -e "${YELLOW}hwinfo source already present, resetting...${RESET}"
        cd hwinfo
        git config --global --add safe.directory "${CURR_DIR}/build/hwinfo"
        git reset --hard
    else
        echo -e "${GREEN}Downloading hwinfo...${RESET}"
        git clone --branch "${HWINFO_VER}" "$HWINFO_SRC"
        cd hwinfo
    fi

    # Compile and install
    echo -e "${GREEN}Compiling hwinfo...${RESET}"
    make \
        CC="${CC_STATIC}" \
        AR="${AR}" \
        RANLIB="${RANLIB}" \
        STRIP="${STRIP}" \
        SYSROOT="${SYSROOT}" \
        ENABLE_ISDN=0 \
        ENABLE_HAL=1 \
        ENABLE_SYSFS=1 \
        ENABLE_UDEV=1 \
        ENABLE_X86EMU=1
        -j"$JOBS"
    make DESTDIR="$DESTDIR" install
}

# Download and compile JOE
get_joe()
{
    cd "${CURR_DIR}/build"

    # Skip if already compiled
    if [ -f "${DESTDIR}/usr/bin/joe" ]; then
        echo -e "${LIGHT_RED}JOE already compiled, skipping...${RESET}"
        return
    fi

    # Download source
    if [ -d joe ]; then
        echo -e "${YELLOW}JOE source already present, resetting...${RESET}"
        cd joe
        git config --global --add safe.directory "${CURR_DIR}/build/joe"
        git reset --hard
    else
        echo -e "${GREEN}Downloading JOE...${RESET}"
        git clone --branch "releases/joe-${JOE_VER}" "$JOE_SRC"
        cd joe
    fi

    # Use freopen instead of fclose on stdin since the latter is not compatible
    # with musl
    sed -i '/fclose(stdin);/!b;n;s/stdin = fopen/freopen/;s/);/, stdin);/' joe/main.c

    # Compile and install
    echo -e "${GREEN}Compiling JOE...${RESET}"
    autoreconf -fiv
    ./configure \
        --host="${HOST}" \
        --prefix=/usr \
        --sysconfdir=/etc \
        CC="${CC_STATIC}"
    make -j"$JOBS"
    make DESTDIR="$DESTDIR" install
}

# Download and compile lapifetch
get_lapifetch()
{
    cd "${CURR_DIR}/build"

    # Skip if already compiled
    if [ -f "${DESTDIR}/usr/local/bin/lapifetch" ]; then
        echo -e "${LIGHT_RED}lapifetch already compiled, skipping...${RESET}"
        return
    fi

    # Download source
    if [ -d lapifetch ]; then
        echo -e "${YELLOW}lapifetch source already present, resetting...${RESET}"
        cd lapifetch
        git config --global --add safe.directory "${CURR_DIR}/build/lapifetch"
        git reset --hard
    else
        echo -e "${GREEN}Downloading lapifetch...${RESET}"
        git clone https://github.com/asunyan-dev/lapifetch.git
        cd lapifetch
    fi

    sed -i 's/^install: all$/install:/' Makefile
    sed -i '1s/^/DESTDIR =\n\n/' Makefile
    sed -i 's|cp $(TARGET) /usr/local/bin|cp $(TARGET) $(DESTDIR)/usr/local/bin|' Makefile
    sed -i 's|rm -f /usr/local/bin/$(TARGET)|rm -f $(DESTDIR)/usr/local/bin/$(TARGET)|' Makefile

    # Compile and install
    echo -e "${GREEN}Compiling lapifetch...${RESET}"
    make -j"$JOBS" CXX="${CXX_STATIC}"
    make DESTDIR="$DESTDIR" install
}

# Download and copy lsb-release-minimal
get_lsb_release_minimal()
{
    cd "${CURR_DIR}/build"

    # Skip if already copied
    if [ -f "${DESTDIR}/usr/bin/lsb_release" ]; then
        echo -e "${LIGHT_RED}lsb-release-minimal already copied, skipping...${RESET}"
        return
    fi

    # Download source
    if [ -d lsb-release-minimal ]; then
        echo -e "${YELLOW}lsb-release-minimal source already present, resetting...${RESET}"
        cd lsb-release-minimal
        git config --global --add safe.directory "${CURR_DIR}/build/lsb-release-minimal"
        git reset --hard
    else
        echo -e "${GREEN}Downloading lsb-release-minimal...${RESET}"
        git clone --branch "${LSB_RELEASE_MIN_VER}" "$LSB_RELEASE_MIN_SRC"
        cd lsb-release-minimal
    fi

    # Compile and install
    echo -e "${GREEN}Copying lsb-release-minimal...${RESET}"
    cp lsb_release "${DESTDIR}"/usr/bin/lsb_release
    sudo chmod +x "${DESTDIR}"/usr/bin/lsb_release
}

# Download and compile lshw
get_lshw()
{
    cd "${CURR_DIR}/build"

    # Skip if already compiled
    if [ -f "${DESTDIR}/usr/sbin/lshw" ]; then
        echo -e "${LIGHT_RED}lshw already compiled, skipping...${RESET}"
        return
    fi

    # Download source
    if [ -d lshw ]; then
        echo -e "${YELLOW}lshw source already present, resetting & cleaning...${RESET}"
        cd lshw
        git config --global --add safe.directory "${CURR_DIR}/build/lshw"
        git reset --hard
        git clean -fdx
    else
        echo -e "${GREEN}Downloading lshw...${RESET}"
        git clone --branch "${LSHW_VER}" "$LSHW_SRC"
        cd lshw
    fi

    patch -p1 < "${PATCHES_DIR}/lshw/B.02.20_handle_no_cpuid.patch"

    # Compile and install
    echo -e "${GREEN}Compiling lshw...${RESET}"
    make -C src static \
        CXX="${CXX_STATIC}" \
        CC="${CC_STATIC}" \
        AR="${AR}" \
        RANLIB="${RANLIB}" \
        STRIP="${STRIP}" \
        NO_VERSION_CHECK=1 \
        RPM_OPT_FLAGS="${CFLAGS_NOPIE} -D_GNU_SOURCE -ffunction-sections -fdata-sections"
    install -D -m 755 src/lshw-static "${DESTDIR}/usr/sbin/lshw"
}

# Download and compile Lua
get_lua()
{
    cd "${CURR_DIR}/build"

    # Skip if already compiled
    if [ -f "${DESTDIR}/usr/bin/lua" ]; then
        echo -e "${LIGHT_RED}Lua already compiled, skipping...${RESET}"
        return
    fi

    # Download source
    if [ -d lua ]; then
        echo -e "${YELLOW}Lua source already present, resetting & cleaning...${RESET}"
        cd lua
        git config --global --add safe.directory "${CURR_DIR}/build/lua"
        git reset --hard
        git clean -fdx
    else
        echo -e "${GREEN}Downloading Lua...${RESET}"
        git clone --branch "v${LUA_VER}" "$LUA_SRC"
        cd lua
    fi

    # Compile and install
    echo -e "${GREEN}Compiling Lua...${RESET}"
    make -j"$JOBS" \
        CC="${CC_STATIC}" \
        AR="${AR} rcu" \
        RANLIB="${RANLIB}" \
        STRIP="${STRIP}"
    install -m755 lua "${DESTDIR}/usr/bin/lua"
}

# Download and compile memtester
get_memtester()
{
    cd "${CURR_DIR}/build"

    # Skip if already compiled
    if [ -f "${DESTDIR}/usr/bin/memtester" ]; then
        echo -e "${LIGHT_RED}memtester already compiled, skipping...${RESET}"
        return
    fi

    echo -e "${GREEN}Downloading memtester...${RESET}"
    
    DIR="memtester-${MEMTESTER_VER}"
    ARC="${DIR}.tar.gz"

    # Download source
    wget_download "" "${MEMTESTER_SRC_1}/${ARC}" \
        "${MEMTESTER_SRC_2}/${ARC}" "${MEMTESTER_SRC_3}/${ARC}"

    # Extract source
    if [ -d $DIR ]; then
        echo -e "${YELLOW}memtester's source archive is already present, re-extracting before proceeding...${RESET}"
        sudo rm -rf $DIR
    fi
    tar xzf $ARC
    cd $DIR

    # Patch relevant build files to support 486 building, our cross-compiler
    # and our DESTDIR
    sed -i "1s|^cc |${CC_STATIC} -m32 ${CFLAGS_NOPIE} |" conf-cc
    sed -i "1s|^cc -s|${CC_STATIC} -m32 -static -s|" conf-ld
    sed -i "s|^INSTALLPATH\t= /usr/local|INSTALLPATH\t= ${DESTDIR}/usr|" Makefile

    # Compile program
    echo -e "${GREEN}Compiling memtester...${RESET}"
    make install
}

# Download and compile Mg
get_mg()
{
    cd "${CURR_DIR}/build"

    # Skip if already compiled
    if [ -f "${DESTDIR}/usr/bin/mg" ]; then
        echo -e "${LIGHT_RED}Mg already compiled, skipping...${RESET}"
        return
    fi

    # Download source
    if [ -d mg ]; then
        echo -e "${YELLOW}Mg source already present, resetting...${RESET}"
        cd mg
        git config --global --add safe.directory "${CURR_DIR}"/build/mg
        git reset --hard
        git clean -fdx
    else
        echo -e "${GREEN}Downloading Mg...${RESET}"
        git clone --branch "v${MG_VER}" "$MG_SRC"
        cd mg
    fi

    # Patch to prevent "~" backup files from spawning after saving
    sed -i 's/int	  	 nobackups = 0;/int	  	 nobackups = 1;/g' src/main.c

    # Remove tutorial hint as we will delete the docs later to save space
    sed -i 's/| C-h t  tutorial//g' src/help.c

    # Compile and install
    echo -e "${GREEN}Compiling Mg...${RESET}"
    ./autogen.sh
    ./configure --host="${HOST}" \
        --prefix=/usr \
        CC="${CC_STATIC}" \
        AR="${AR}" \
        RANLIB="${RANLIB}" \
        CFLAGS="${CFLAGS_NOPIE}"
    make -j"$JOBS"
    make DESTDIR="$DESTDIR" install

    # Symlink emacs to mg if GNU Emacs isn't included
    if [ "$INCLUDE_EMACS" = false ]; then
        ln -sf mg "${DESTDIR}/usr/bin/emacs"
    fi
}

# Download and compile micro
# FIX: micro version 0-unknown
get_micro()
{
    cd "${CURR_DIR}/build"

    # Skip if already compiled
    if [ -f "${DESTDIR}/usr/bin/micro" ]; then
        echo -e "${LIGHT_RED}micro already compiled, skipping...${RESET}"
        return
    fi

    # Download source
    if [ -d MICRO ]; then
        echo -e "${YELLOW}micro source already present, resetting...${RESET}"
        cd MICRO
        git config --global --add safe.directory "${CURR_DIR}"/build/MICRO
        git reset --hard
        git clean -fdx
    else
        echo -e "${GREEN}Downloading micro...${RESET}"
        git clone --branch "v${MICRO_VER}" "$MICRO_SRC"
        cd MICRO
    fi
    
    # Generate runtime assets
    echo -e "${GREEN}Generating micro's runtime assets...${RESET}"
    make generate

    # gccgo doesn't use fmt.Append from Go 1.19+, so replace with Sprintf
    sed -i -e 's/return fmt\.Append(nil, s\.FindOpt(string(option)))/return []byte(fmt.Sprintf("%v", s.FindOpt(string(option))))/' internal/display/statusline.go

    # Make sure we also use a golang.org/x/sys that plays nicely with < Go 1.19
    go mod edit -replace golang.org/x/sys=golang.org/x/sys@v0.15.0
    go mod download golang.org/x/sys

    TARGET=i486-linux-gnu
    GCCGO_PREFIX="${CURR_DIR}/build/i486-gccgo"
    GCCGO_SYSROOT="$GCCGO_PREFIX/$TARGET"

    export CGO_ENABLED=1
    export GOOS=linux
    export GOARCH=386
    export CC="$GCCGO_PREFIX/bin/$TARGET-gcc"
    export CGO_CFLAGS="-I$GCCGO_SYSROOT/usr/include"
    export CGO_LDFLAGS="-L$GCCGO_SYSROOT/usr/lib -Wl,-rpath,$GCCGO_SYSROOT/usr/lib"

    # Compile and install
    echo -e "${GREEN}Compiling micro...${RESET}"
    go build \
        -compiler=gccgo \
        -tags osusergo,netgo \
        -gccgoflags="-m32 -march=i486 -mtune=i486 -static -fno-if-conversion -fno-if-conversion2 -fno-tree-loop-if-convert" \
        -o micro \
        ./cmd/micro
    install -d "${DESTDIR}/usr/bin"
    install -m755 micro "${DESTDIR}/usr/bin/micro"
    unset GOOS GOARCH CGO_ENABLED CC CGO_CFLAGS CGO_LDFLAGS
}

# Download and compile MicroPython
get_micropython()
{
    cd "${CURR_DIR}/build"

    # Skip if already compiled
    if [ -f "${DESTDIR}/usr/bin/micropython" ]; then
        echo -e "${LIGHT_RED}MicroPython already compiled, skipping...${RESET}"
        return
    fi

    # Download source
    if [ -d micropython ]; then
        echo -e "${YELLOW}MicroPython source already present, resetting...${RESET}"
        cd micropython
        git config --global --add safe.directory "${CURR_DIR}"/build/micropython
        git reset --hard
        git clean -fdx
    else
        echo -e "${GREEN}Downloading MicroPython...${RESET}"
        git clone --branch "v${MICROPYTHON_VER}" "$MICROPYTHON_SRC"
        cd micropython
    fi
    
    # Build prerequisites
    echo -e "${GREEN}Compiling mpy-cross...${RESET}"
    make -C mpy-cross

    # Compile and install
    echo -e "${GREEN}Compiling MicroPython...${RESET}"
    cd ports/unix
    make submodules
    make \
        CC="${CC_STATIC}" \
        AR="${AR}" \
        RANLIB="${RANLIB}" \
        STRIP="${STRIP}" \
        CFLAGS_EXTRA="${CFLAGS_NOPIE}" \
        LDFLAGS_EXTRA="-static --sysroot=${SYSROOT}" \
        MICROPY_PY_SSL=1 \
        MICROPY_SSL_MBEDTLS=1 \
        MICROPY_PY_ZLIB=1 \
        MICROPY_PY_THREAD=1 \
        MICROPY_PY_SOCKET=1 \
        MICROPY_PY_TERMIOS=1 \
        MICROPY_PY_FFI=0 \
        MICROPY_PY_BTREE=0 \
        VARIANT=standard
    install -d "${DESTDIR}/usr/bin"
    install -m 755 build-standard/micropython "${DESTDIR}/usr/bin/micropython"

    # Symlink python to micropython
    ln -sf micropython "${DESTDIR}/usr/bin/python"
}

# Download and compile mpg321
get_mpg321()
{
    cd "${CURR_DIR}/build"

    # Skip if already compiled
    if [ -f "${DESTDIR}/usr/bin/mpg321" ]; then
        echo -e "${LIGHT_RED}mpg321 already compiled, skipping...${RESET}"
        return
    fi

    # Download source
    if [ -d mpg321 ]; then
        echo -e "${YELLOW}mpg321 source already present, resetting...${RESET}"
        cd mpg321
        git config --global --add safe.directory "${CURR_DIR}"/build/mpg321
        git reset --hard
        git clean -fdx
    else
        echo -e "${GREEN}Downloading mpg321...${RESET}"
        git clone $MPG321_SRC
        cd mpg321
        git checkout $MPG321_VER
    fi

    # Its config.sub is too old to recognise musl
    cp "${CURR_DIR}/compilation/config.guess" config.guess
    cp "${CURR_DIR}/compilation/config.sub" config.sub

    # Prevent make from trying to regenerate autotools files
    touch aclocal.m4 configure config.h.in Makefile.in

    # Patch out need for libao
    patch -p1 < "${PATCHES_DIR}/mpg321/0.3.2-1_libao_bypass.patch"

    # Compile and install
    echo -e "${GREEN}Compiling mpg321...${RESET}"
    ./configure \
        --host="$HOST" \
        --build=x86_64-linux-gnu \
        --prefix=/usr \
        --enable-alsa=no \
        --with-default-audio=oss \
        AR="$AR" \
        CC="$CC_STATIC" \
        RANLIB="$RANLIB" \
        CPPFLAGS="-nostdinc -I$SYSROOT/usr/include -I$SYSROOT/include -I${PREFIX}/lib/gcc/${CROSS_ARCH}-linux-musl/11.2.1/include" \
        CFLAGS="${CFLAGS_NOPIE} -std=gnu89 -fcommon" \
        LDFLAGS="-static -L$SYSROOT/usr/lib" \
        LIBAO_LIBS="-L$SYSROOT/usr/lib -lao" \
        LIBAO_CFLAGS="${CFLAGS_NOPIE}" \
        PKG_CONFIG_PATH="$SYSROOT/usr/lib/pkgconfig" \
        PKG_CONFIG_LIBDIR="$SYSROOT/usr/lib/pkgconfig" \
        PKG_CONFIG_SYSROOT_DIR="$SYSROOT" \
        ac_cv_func_malloc_0_nonnull=yes \
        ac_cv_func_realloc_0_nonnull=yes

    sed -i "s|-L/usr/lib -lao|-L${SYSROOT}/usr/lib -lao|g" Makefile

    make -j"$JOBS"
    make DESTDIR="$DESTDIR" install
}

# Download and compile nano
get_nano()
{
    cd "${CURR_DIR}/build"

    # Skip if already compiled
    if [ -f "${DESTDIR}/usr/bin/nano" ]; then
        echo -e "${LIGHT_RED}nano already compiled, skipping...${RESET}"
        return
    fi

    echo -e "${GREEN}Downloading nano...${RESET}"
    
    NANO="nano-${NANO_VER}"
    NANO_ARC="${NANO}.tar.xz"
    NANO_URI="${NANO_SRC}/${NANO_DIST}/${NANO_ARC}"

    # Download source
    wget_download "" "$NANO_URI"

    # Extract source
    if [ -d $NANO ]; then
        echo -e "${YELLOW}nano's source archive is already present, re-extracting before proceeding...${RESET}"
        sudo rm -rf $NANO
    fi
    tar xf $NANO_ARC
    cd $NANO

    # Compile program
    echo -e "${GREEN}Compiling nano...${RESET}"

    # In case "cannot find -ltinfo" error 
    find . -name config.cache -delete
    export ac_cv_search_tigetstr='-lncursesw'
    export ac_cv_lib_tinfo_tigetstr='no'
    export LIBS="-lncursesw -lgpm"

    ./configure \
        --cache-file=/dev/null \
        --host="${HOST}" \
        --prefix=/usr \
        --enable-utf8 \
        --enable-color \
        --disable-nls \
        --disable-speller \
        --disable-browser \
        --disable-libmagic \
        CC="${CC}" \
        CFLAGS="${CFLAGS_NOPIE}" \
        LDFLAGS="-static -L${PREFIX}/lib -fno-pie -no-pie"

    # In case "cannot find -ltinfo" error 
    grep -rl "\-ltinfo" . | xargs -r sed -i 's/-ltinfo//g' 2>/dev/null || true
    grep -rl "TINFO_LIBS" . | xargs -r sed -i 's/TINFO_LIBS.*/TINFO_LIBS = /' 2>/dev/null || true

    make TINFO_LIBS="" LIBS="-lncursesw -lgpm" -j"$JOBS"
    make DESTDIR="$DESTDIR" install
    nm "${DESTDIR}/usr/bin/nano" 2>/dev/null | grep -i gpm
}

# Download and compile NASM
get_nasm()
{
    cd "${CURR_DIR}/build"

    # Skip if already compiled
    if [ -f "${DESTDIR}/usr/bin/nasm" ]; then
        echo -e "${LIGHT_RED}NASM already compiled, skipping...${RESET}"
        return
    fi

    # Download source
    if [ -d nasm ]; then
        echo -e "${YELLOW}NASM source already present, resetting...${RESET}"
        cd nasm
        git config --global --add safe.directory "${CURR_DIR}/build/nasm"
        git reset --hard
    else
        echo -e "${GREEN}Downloading NASM...${RESET}"
        git clone --branch "nasm-${NASM_VER}" "$NASM_SRC"
        cd nasm
    fi

    # Compile and install
    echo -e "${GREEN}Compiling NASM...${RESET}"
    ./autogen.sh
    ./configure \
        --host="${HOST}" \
        --prefix=/usr \
        CC="${CC_STATIC}" \
        CFLAGS="${CFLAGS_NOPIE}" \
        LDFLAGS="-L${PREFIX}/lib -static"
    make -j"$JOBS"
    install -D -m 755 nasm "${DESTDIR}/usr/bin/nasm"
    install -D -m 755 ndisasm "${DESTDIR}/usr/bin/ndisasm"
}

# Download and compile nbsdgames
get_nbsdgames()
{
    cd "${CURR_DIR}/build"

    # Skip if already compiled
    if [ -f "${DESTDIR}/usr/bin/nbsdgames" ]; then
        echo -e "${LIGHT_RED}nbsdgames already compiled, skipping...${RESET}"
        return
    fi

    # Download source
    if [ -d nbsdgames ]; then
        echo -e "${YELLOW}nbsdgames source already present, resetting...${RESET}"
        cd nbsdgames
        git config --global --add safe.directory "${CURR_DIR}/build/nbsdgames"
        git reset --hard
        git clean -fdx
    else
        echo -e "${GREEN}Downloading nbsdgames...${RESET}"
        git clone --depth=1 --branch "v${NBSDGAMES_VER}" "$NBSDGAMES_SRC"
        cd nbsdgames
    fi

    export PKG_CONFIG="pkg-config --static"
    export PKG_CONFIG_LIBDIR="${PREFIX}/lib/pkgconfig"
    export PKG_CONFIG_PATH=""

    # Compile and install
    echo -e "${GREEN}Compiling nbsdgames...${RESET}"
    make install \
        CC="${CC_STATIC}" \
        CFLAGS="${CFLAGS_NOPIE}" \
        LDFLAGS="-static -L${PREFIX}/lib" \
        LIBS="-lncursesw -lgpm" \
        PREFIX= \
        DESTDIR="${DESTDIR}" \
        -C src
}

# Download and compile NetHack
get_nethack()
{
    cd "${CURR_DIR}/build"

    # Skip if already compiled
    if [ -f "${DESTDIR}/usr/bin/nethack" ]; then
        echo -e "${LIGHT_RED}NetHack already compiled, skipping...${RESET}"
        return
    fi

    # Download source
    if [ -d "NetHack" ]; then
        echo -e "${YELLOW}NetHack source already present, resetting & cleaning...${RESET}"
        cd "NetHack"
        git config --global --add safe.directory "${CURR_DIR}/build/NetHack"
        git reset --hard
        git clean -fdx
    else
        echo -e "${GREEN}Downloading NetHack...${RESET}"
        git clone --branch "NetHack-${NETHACK_VER}_Released" "$NETHACK_SRC"
        cd "NetHack"
    fi

    # Add i486 cross-compile recipe
    patch -p1 < "${PATCHES_DIR}/nethack/5.0.0_i486_cc_recipe.patch"

    # Generate top-level Makefiles and Unix hints file
    (cd sys/unix && sh setup.sh hints/linux.500)

    # Get Lua for NetHack
    make fetch-lua

    # Compile
    echo -e "${GREEN}Compiling NetHack...${RESET}"
    make CROSS_TO_I486=1 WANT_WIN_TTY=1 WANT_WIN_CURSES=1 -j"$JOBS" all \
        I486_CC="${CC_STATIC}" \
        I486_CXX="${CXX_STATIC}" \
        I486_AR="${AR}" \
        I486_CFLAGS="${CFLAGS_NOPIE} -ffunction-sections -fdata-sections" \
        I486_NCURSES_INC="-I${PREFIX}/include -I${PREFIX}/include/ncursesw" \
        I486_NCURSES_LIB="${PREFIX}/lib/libncursesw.a ${PREFIX}/lib/libgpm.a" \
        I486_HACKDIR=/usr/games/nethackdir

    echo -e "${GREEN}Assembling NetHack package..${RESET}"
    make CROSS_TO_I486=1 WANT_WIN_TTY=1 WANT_WIN_CURSES=1 -j"$JOBS" package \
        I486_CC="${CC_STATIC}" \
        I486_CXX="${CXX_STATIC}" \
        I486_AR="${AR}" \
        I486_CFLAGS="${CFLAGS_NOPIE} -ffunction-sections -fdata-sections" \
        I486_NCURSES_INC="-I${PREFIX}/include -I${PREFIX}/include/ncursesw" \
        I486_NCURSES_LIB="${PREFIX}/lib/libncursesw.a ${PREFIX}/lib/libgpm.a" \
        I486_HACKDIR=/usr/games/nethackdir

    # Install
    echo -e "${GREEN}Installing NetHack...${RESET}"
    HACKDIR_DEST="${DESTDIR}/usr/games/lib/nethackdir"
    install -D -m 755 "targets/i486/pkg/nethack" "${DESTDIR}/usr/bin/nethack"
    install -D -m 644 "targets/i486/pkg/.nethackrc" "${DESTDIR}/root/.nethackrc"
    echo "OPTIONS=windowtype:curses" >> "${DESTDIR}/root/.nethackrc"
    echo "OPTIONS=mouse_support:1" >> "${DESTDIR}/root/.nethackrc"
    install -D -m 666 "targets/i486/pkg/record" "${HACKDIR_DEST}/record"
    install -D -m 755 "targets/i486/pkg/recover" "${HACKDIR_DEST}/recover"
    for f in nhdat symbols sysconf; do
        install -D -m 644 "targets/i486/pkg/${f}" "${HACKDIR_DEST}/${f}"
    done
    mkdir -p "${HACKDIR_DEST}/save"
    chmod 777 "${HACKDIR_DEST}" "${HACKDIR_DEST}/save"
    : > "${HACKDIR_DEST}/perm"; chmod 666 "${HACKDIR_DEST}/perm"
    : > "${HACKDIR_DEST}/logfile"; chmod 666 "${HACKDIR_DEST}/logfile"
    : > "${HACKDIR_DEST}/xlogfile"; chmod 666 "${HACKDIR_DEST}/xlogfile"
}

# Download and compile pciutils
get_pciutils()
{
    cd "${CURR_DIR}/build"

    # Skip if already compiled
    if [ -f "${DESTDIR}/usr/sbin/setpci" ]; then
        echo -e "${LIGHT_RED}pciutils already compiled, skipping...${RESET}"
        return
    fi

    # Download source
    if [ -d "pciutils" ]; then
        echo -e "${YELLOW}pciutils source already present, resetting & cleaning...${RESET}"
        cd "pciutils"
        git config --global --add safe.directory "${CURR_DIR}/build/pciutils"
        git reset --hard
        git clean -fdx
    else
        echo -e "${GREEN}Downloading pciutils...${RESET}"
        git clone --branch "v${PCIUTILS_VER}" "$PCIUTILS_SRC"
        cd "pciutils"
    fi

    patch -p1 < "${PATCHES_DIR}/pciutils/3.15.0_lazy_loading.patch"

    # Compile and install
    echo -e "${GREEN}Compiling pciutils...${RESET}"
    make \
        CROSS_COMPILE="${PREFIX}/bin/${CROSS_ARCH}-linux-musl-" \
        CC="${CC_STATIC}" \
        HOST="${CROSS_ARCH}-linux" \
        OPT="${CFLAGS_NOPIE} -ffunction-sections -fdata-sections" \
        LDFLAGS="-static -Wl,--gc-sections -s" \
        PREFIX="/usr" \
        SHARED=no \
        ZLIB=no \
        DNS=no \
        LIBKMOD=no \
        HWDB=no \
        IDSDIR="/usr/share/misc" \
        -j"$JOBS"

    install -d "${DESTDIR}/usr/sbin"
    install -m 755 lspci setpci "${DESTDIR}/usr/sbin/"
    if $ENABLE_NET_ETH; then
        install -m 755 update-pciids "${DESTDIR}/usr/sbin/"
    fi
    if $INCLUDE_PCI_IDS; then
        install -d "${DESTDIR}/usr/share/misc"
        grep -Ev '^[[:space:]]*(#|$)' pci.ids > \
            "${DESTDIR}/usr/share/misc/pci.ids"
        chmod 644 "${DESTDIR}/usr/share/misc/pci.ids"
        sed -n \
            '/^C 00  Unclassified device/,$p' \
            "${DESTDIR}/usr/share/misc/pci.ids" > \
            "${DESTDIR}/usr/share/misc/pci.classes"
    fi

    if $ENABLE_NET_ETH; then
        # BusyBox's wget doesn't have --no-timestamping
        sed -i 's/--no-timestamping//' "${DESTDIR}/usr/sbin/update-pciids"
        # Use gzip instead of xz as BusyBox's implementation things the archive
        # update-pciids downloads is corrupt
        sed -i \
            's/\.xz/.gz/g; s/\bxz -d\b/gzip -d/g; s/\bunxz\b/gunzip/g; s/\bxz\b/gzip/g' \
            "${DESTDIR}/usr/sbin/update-pciids"
    fi
}

# Download and compile Perl
get_perl()
{
    cd "${CURR_DIR}/build"

    # Skip if already compiled
    if [ -f "${DESTDIR}/usr/bin/perl" ]; then
        echo -e "${LIGHT_RED}perl already compiled, skipping...${RESET}"
        return
    fi

    DIR="perl-${PERL_VER}"
    ARC="${DIR}.tar.gz"
    URI="${PERL_SRC}/${ARC}"

    # Download source (Perl)
    echo -e "${GREEN}Downloading Perl...${RESET}"
    wget_download "" "$URI"

    # Extract source (Perl)
    if [ -d $DIR ]; then
        echo -e "${YELLOW}Perl's source archive is already present, re-extracting before proceeding...${RESET}"
        sudo rm -rf $DIR
    fi
    tar xzf $ARC

    # Download source (perl-cross)
    if [ -d perl-cross ]; then
        echo -e "${YELLOW}perl-cross source already present, resetting & cleaning...${RESET}"
        cd perl-cross
        git config --global --add safe.directory "${CURR_DIR}/build/perl-cross"
        git reset --hard
        git clean -fdx
        cd ..
    else
        echo -e "${GREEN}Downloading perl-cross...${RESET}"
        git clone --depth 1 --branch "${PERL_CROSS_VER}" "$PERL_CROSS_SRC"
    fi

    # Copy perl-cross over Perl source
    cp -rf perl-cross/* "${DIR}/"
    cd "$DIR"

    export PKG_CONFIG_LIBDIR="${SYSROOT}/usr/lib/pkgconfig:${SYSROOT}/lib/pkgconfig"
    export PKG_CONFIG_PATH=""
    export PKG_CONFIG_SYSROOT_DIR="${SYSROOT}"

    # Compile and install
    echo -e "${GREEN}Compiling Perl...${RESET}"
    ./configure \
        --target="${HOST}" \
        -Dcc="${CC_STATIC}" \
        -Dar="${AR}" \
        -Dranlib="${RANLIB}" \
        -Dprefix="/usr" \
        -Dccflags="-Os -march=${ARCH}" \
        -Dldflags="-static" \
        -Uusedl \
        -Dman1dir=none \
        -Dman3dir=none \
        -Uusethreads \
        -Uuseithreads \
        --disable-mod=re \
        -Dnoextensions="threads threads/shared Socket IPC/SysV Sys/Syslog Time/HiRes I18N/Langinfo Digest/MD5 MIME/Base64 Unicode/Normalize Compress/Raw/Zlib Compress/Raw/Bzip2 XS/APItest XS/Typemap"
    make -j"$JOBS"
    make DESTDIR="$DESTDIR" install

    # Make sure we have all the .pm files we need
    PERL_LIBDIR="${DESTDIR}/usr/lib/perl5/${PERL_VER}"
    for PM_SRC in $(find ext dist cpan -name "*.pm" 2>/dev/null); do
        PKG=$(grep -m1 -E '^\s*package\s+[A-Za-z0-9_:]+' "$PM_SRC" | \
            sed -E 's/^\s*package\s+([A-Za-z0-9_:]+).*/\1/')
        [ -z "$PKG" ] && continue
        rel="$(echo "$PKG" | sed 's/::/\//g').pm"
        DEST="${PERL_LIBDIR}/${rel}"
        if [ ! -f "$DEST" ]; then
            mkdir -p "$(dirname "$DEST")"
            cp "$PM_SRC" "$DEST"
            echo "Copying: $rel"
        fi
    done
}

# Download and compile rustid
get_rustid()
{
    cd "${CURR_DIR}/build"

    # Skip if already compiled
    if [ -f "${DESTDIR}/usr/bin/rustid" ]; then
        echo -e "${LIGHT_RED}rustid already compiled, skipping...${RESET}"
        return
    fi

    # Download source
    if [ -d rustid ]; then
        echo -e "${YELLOW}rustid source already present, resetting...${RESET}"
        cd rustid
        git config --global --add safe.directory "${CURR_DIR}/build/rustid"
        git reset --hard
        git clean -fdx
    else
        echo -e "${GREEN}Downloading rustid...${RESET}"
        git clone --branch "v${RUSTID_VER}" "$RUSTID_SRC"
        cd rustid
    fi

    export CROSS_COMPILER_DIR="${CURR_DIR}/build"

    # Compile and install
    echo -e "${GREEN}Compiling rustid...${RESET}"
    chmod +x build-config/build-486-musl.sh
    RUSTUP_HOME="${RUSTUP_HOME}" \
        CARGO_HOME="${CARGO_HOME}" \
        PATH="${CARGO_HOME}/bin:${PATH}" \
        ./build-config/build-486-musl.sh
    install -Dm755 target/dist/rustid_486 "${DESTDIR}/usr/bin/rustid"
}

# Download and compile sc-im
get_sc_im()
{
    cd "${CURR_DIR}/build"

    # Skip if already compiled
    if [ -f "${DESTDIR}/usr/bin/sc-im" ]; then
        echo -e "${LIGHT_RED}sc-im already compiled, skipping...${RESET}"
        return
    fi

    # Download source
    if [ -d sc-im ]; then
        echo -e "${YELLOW}sc-im source already present, resetting...${RESET}"
        cd sc-im
        git config --global --add safe.directory "${CURR_DIR}"/build/sc-im
        git reset --hard
        git clean -fdx
    else
        echo -e "${GREEN}Downloading sc-im...${RESET}"
        git clone --branch "v${SC_IM_VER}" "$SC_IM_SRC"
        cd sc-im
    fi

    # Compile and install
    echo -e "${GREEN}Compiling sc-im...${RESET}"

    # Compile with necessary include paths and static libraries
    echo 'char *curfile = NULL;' >> src/main.c
    echo "extern char * curfile;" >> src/sc.h

    make -C src \
        CC="$CC_STATIC" \
        CFLAGS="${CFLAGS_NOPIE} -I${PREFIX}/include/libxml2 \
            -DNCURSES -D_XOPEN_SOURCE_EXTENDED -D_GNU_SOURCE \
            -DSNAME=\\\"sc-im\\\" -DHELP_PATH=\\\"/usr/share/sc-im\\\" \
            -DCONFIG_DIR=\\\".config/sc-im\\\" -DCONFIG_FILE=\\\"scimrc\\\" \
            -DHISTORY_DIR=\\\".cache\\\" -DHISTORY_FILE=\\\"sc-iminfo\\\" \
            -DUSECOLORS -DUNDO -DMOUSE -DMAXROWS=65536 \
            -DXLSX -DODS -DXLSX_EXPORT" \
        LDLIBS="-lxlsxwriter -lxml2 -lzip -lz -lm -lncursesw -ltinfo -lpthread -lgpm" \
        LDFLAGS="-static -L${PREFIX}/lib" \
        -j"$JOBS"
    make -C src DESTDIR="${DESTDIR}" prefix=/usr install
}

# Download and compile setserial
get_setserial()
{
    cd "${CURR_DIR}/build"

    # Skip if already compiled
    if [ -f "${DESTDIR}/usr/sbin/setserial" ]; then
        echo -e "${LIGHT_RED}setserial already compiled, skipping...${RESET}"
        return
    fi

    echo -e "${GREEN}Downloading setserial...${RESET}"

    SETSERIAL="setserial-${SETSERIAL_VER}"
    SETSERIAL_ARC="${SETSERIAL}.tar.gz"

    # Download source
    wget_download "$SETSERIAL_ARC" "${SETSERIAL_SRC}/${SETSERIAL_VER}/${SETSERIAL_ARC}/download"

    # Extract source
    if [ -d "$SETSERIAL" ]; then
        echo -e "${YELLOW}setserial's source archive is already present, re-extracting before proceeding...${RESET}"
        sudo rm -rf "$SETSERIAL"
    fi
    tar xzf "$SETSERIAL_ARC"
    cd "$SETSERIAL"

    # Compile
    echo -e "${GREEN}Compiling setserial...${RESET}"
    unset LIBS
    CC="${CC_STATIC}" \
    CFLAGS="${CFLAGS_NOPIE} -ffunction-sections -fdata-sections" \
    LDFLAGS="-static -Wl,--gc-sections -s" \
    ./configure
    make -j"$JOBS" setserial \
        CC="${CC_STATIC}" \
        CFLAGS="${CFLAGS_NOPIE} -ffunction-sections -fdata-sections" \
        LDFLAGS="-static -Wl,--gc-sections -s"
    install -D -m 755 setserial "${DESTDIR}/usr/sbin/setserial"
}

# Download and compile Tiny C Compiler
get_tcc()
{
    cd "${CURR_DIR}/build"

    # Skip if already compiled
    if [ -f "${DESTDIR}/usr/local/bin/i386-tcc" ]; then
        echo -e "${LIGHT_RED}Tiny C Compiler already compiled, skipping...${RESET}"
        return
    fi

    # Download source
    if [ -d tinycc-mirror-repository ]; then
        echo -e "${YELLOW}Tiny C Compiler source already present, resetting...${RESET}"
        cd tinycc-mirror-repository
        git config --global --add safe.directory "${CURR_DIR}/build/tinycc-mirror-repository"
        git reset --hard
    else
        echo -e "${GREEN}Downloading Tiny C Compiler...${RESET}"
        git clone $TCC_SRC
        cd tinycc-mirror-repository
        git checkout $TCC_VER
    fi

    sed -i 's|i386-linux-gnu|local/musl|g' Makefile
    sed -i 's|/lib/ld-linux.so.2|/lib/ld-musl-i386.so.1|g' tcc.h

    # Patch to fix "undefined symbol '__udivmoddi4'" error
    sed -i 's/^static[[:space:]]\+UDWtype __udivmoddi4/UDWtype __udivmoddi4/' lib/libtcc1.c

    # Fix tcc emitting an empty PT_LOAD for empty .data/.bss
    sed -i 's/if (f != f0) \/\*/if (f != f0 \&\& (s->sh_size || !n)) \/*/' tccelf.c
    
    # Compile and install
    echo -e "${GREEN}Compiling Tiny C Compiler...${RESET}"
    ./configure --cpu=i386 --cc="$CC_STATIC" --enable-cross --enable-static
    make cross-i386 -j"$JOBS"
    make DESTDIR="$DESTDIR" install
}

# Download and compile Tilde
get_tilde()
{
    cd "${CURR_DIR}/build"

    # Skip if already compiled
    if [ -f "${DESTDIR}/usr/bin/tilde" ]; then
        echo -e "${LIGHT_RED}tilde already compiled, skipping...${RESET}"
        return
    fi

    echo -e "${GREEN}Downloading tilde...${RESET}"
    DIR="tilde-${TILDE_VER}"
    ARC="${DIR}.tar.bz2"

    # Download source
    wget_download "" "${LIBT3_SRC_1}/${ARC}" "${LIBT3_SRC_2}/${DIR}/${ARC}"

    # Extract source
    if [ -d $DIR ]; then
        echo -e "${YELLOW}tilde's source archive is already present, re-extracting before proceeding...${RESET}"
        rm -rf $DIR
    fi
    tar xjf $ARC
    cd $DIR

    # Copy our hand-written libltdl preload table
    cp "$PATCHES_DIR/tilde/transcript_preload.c" src/transcript_preload.c

    # Patch main.cc to register the aforementioned table before init() runs
    sed -i \
        -e '/#include "tilde\/string_util.h"/a\
    \
    extern "C" {\
    #include <ltdl.h>\
    extern const lt_dlsymlist lt_preloaded_symbols[];\
    }' \
        -e 's/^int main(int argc, char \*argv\[\]) {$/int main(int argc, char *argv[]) {\n  LTDL_SET_PRELOADED_SYMBOLS();/' \
        src/main.cc

    # Copy in the codec object files the aforementioned table points to
    cp "${CURR_DIR}/build/libtranscript-${LIBTRANSCRIPT_VER}/src/modules/.libs/ascii.o" src/preload_ascii.o
    cp "${CURR_DIR}/build/libtranscript-${LIBTRANSCRIPT_VER}/src/modules/.libs/unicode.o" src/preload_unicode.o
    cp "${CURR_DIR}/build/libtranscript-${LIBTRANSCRIPT_VER}/src/modules/.libs/unicode_gb18030.o" src/preload_unicode_gb18030.o
    cp "${CURR_DIR}/build/libtranscript-${LIBTRANSCRIPT_VER}/src/modules/.libs/unicode_utf7.o" src/preload_unicode_utf7.o
    cp "${CURR_DIR}/build/libtranscript-${LIBTRANSCRIPT_VER}/src/tables/.libs/iso8859.o" src/preload_iso8859.o

    export PKG_CONFIG_PATH="$SYSROOT/usr/lib/pkgconfig"
    export PKG_CONFIG_LIBDIR="$SYSROOT/usr/lib/pkgconfig"
    export PKG_CONFIG_SYSROOT_DIR="$SYSROOT"
    export PKG_CONFIG="pkg-config --static"

    # Compile and install
    echo -e "${GREEN}Compiling tilde...${RESET}"
    ./configure \
        --prefix=/usr \
        CC="${CC}" \
        CXX="${CXX}" \
        AR="${AR}" \
        LD="${LD}" \
        RANLIB="${RANLIB}" \
        LIBTOOL="${PREFIX}/bin/${CROSS_ARCH}-linux-musl-libtool" \
        CFLAGS="${CFLAGS_COMMON}" \
        CXXFLAGS="${CFLAGS_NOPIE}" \
        LDFLAGS="--sysroot=${SYSROOT} -static -static-libgcc -static-libstdc++ -no-pie -L${SYSROOT}/usr/lib -L${PREFIX}/lib"

    # Add our extra object files to the OBJECTS list and transcript_preload.o an
    # explicit compile rule since it's C not C++
    sed -i 's|^OBJECTS=|OBJECTS=src/transcript_preload.o src/preload_ascii.o src/preload_unicode.o src/preload_unicode_gb18030.o src/preload_unicode_utf7.o src/preload_iso8859.o |' Makefile
    {
        echo ""
        echo "src/transcript_preload.o: src/transcript_preload.c"
        printf '\t%s $(CFLAGS) -c -o $@ $<\n' "${CC}"
    } >> Makefile

    make -j"$JOBS"
    make DESTDIR="${DESTDIR}" install
}

# Download and compile tn5250
get_tn5250()
{
    cd "${CURR_DIR}/build"

    # Skip if already compiled
    if [ -f "${DESTDIR}/usr/bin/tn5250" ]; then
        echo -e "${LIGHT_RED}tn5250 already compiled, skipping...${RESET}"
        return
    fi

    # Download source
    if [ -d tn5250 ]; then
        echo -e "${YELLOW}tn5250 source already present, resetting & cleaning...${RESET}"
        cd tn5250
        git config --global --add safe.directory "${CURR_DIR}/build/tn5250"
        git reset --hard
        git clean -fdx
    else
        echo -e "${GREEN}Downloading tn5250...${RESET}"
        git clone --branch "v${TN5250_VER}" "$TN5250_SRC"
        cd tn5250
    fi

    INTER_HEADERS="$($CC -print-file-name=include)"

    export CC="$CC"
    export CFLAGS="${CFLAGS_NOPIE} -nostdinc -I${INTER_HEADERS} -I${PREFIX}/${CROSS_ARCH}-linux-musl/include"
    export CPPFLAGS="$CFLAGS"
    export LDFLAGS="-static -static-libgcc -no-pie -Wl,-static -L${PREFIX}/lib -L${SYSROOT}/lib"

    # Compile and install
    ./autogen.sh
    ./configure \
        --host="${CROSS_ARCH}"-linux-musl \
        --prefix=/usr \
        --with-ssl="${SYSROOT}" \
        --disable-shared \
        --enable-static \
        AR="${AR}" \
        RANLIB="${RANLIB}" \
        LIBS="-lssl -lcrypto -lncursesw -latomic -lpthread -ldl -lgpm"
    make -j"$(nproc)" LDFLAGS="${LDFLAGS_COMMON}"
    make DESTDIR="${DESTDIR}" install
}

# Download and compile tnftp
get_tnftp()
{
    cd "${CURR_DIR}/build"

    # Skip if already compiled
    if [ -f "${DESTDIR}/usr/bin/ftp" ]; then
        echo -e "${LIGHT_RED}tnftp already compiled, skipping...${RESET}"
        return
    fi

    echo -e "${GREEN}Downloading tnftp...${RESET}"

    TNFTP="tnftp-${TNFTP_VER}"
    TNFTP_ARC="${TNFTP}.tar.gz"
    TNFTP_URI="${TNFTP_SRC}/${TNFTP_ARC}"

    # Download source
    wget_download "" "$TNFTP_URI"

    # Extract source
    if [ -d $TNFTP ]; then
        echo -e "${YELLOW}tnftp's source archive is already present, re-extracting before proceeding...${RESET}"
        sudo rm -rf $TNFTP
    fi
    tar xzf $TNFTP_ARC
    cd $TNFTP

    # Compile and install
    echo -e "${GREEN}Compiling tnftp...${RESET}"
    unset LIBS
    ./configure \
        --host="${HOST}" \
        --prefix=/usr \
        --disable-editcomplete \
        --disable-shared \
        --enable-static \
        CC="${CC_STATIC}" \
        AR="${AR}" \
        RANLIB="${RANLIB}" \
        STRIP="${STRIP}" \
        CFLAGS="${CFLAGS_NOPIE}" \
        LDFLAGS=""
    make -j"$JOBS"
    make DESTDIR="$DESTDIR" install
    ln -sf tnftp "${DESTDIR}/usr/bin/ftp"
}

# Download and compile trex
get_trex()
{
    cd "${CURR_DIR}/build"

    # Skip if already compiled
    if [ -f "${DESTDIR}/usr/bin/trex" ]; then
        echo -e "${LIGHT_RED}trex already compiled, skipping...${RESET}"
        return
    fi

    # Download source
    if [ -d trex ]; then
        echo -e "${YELLOW}trex source already present, resetting & cleaning...${RESET}"
        cd trex
        git config --global --add safe.directory "${CURR_DIR}/build/trex"
        git reset --hard
        git clean -fdx
    else
        echo -e "${GREEN}Downloading trex...${RESET}"
        git clone $TREX_SRC
        cd trex
        git checkout $TREX_VER
    fi

    # Change colour palette to a SHORK-friendly one & modify Makefile to
    # accept our CFLAGS & 
    patch -p1 < "${PATCHES_DIR}/trex/shork-friendly-cols.patch"

    # Compile and install
    echo -e "${GREEN}Compiling trex...${RESET}"
    make -j"$(nproc)" \
        CC="${CC_STATIC}" \
        CFLAGS="${CFLAGS_NOPIE}"
    install -D -m 755 trex "${DESTDIR}/usr/bin/trex"
}

# Download and compile tshark
get_tshark()
{
    cd "${CURR_DIR}/build"

    # Skip if already compiled
    if [ -f "${DESTDIR}/usr/bin/tshark" ]; then
        echo -e "${LIGHT_RED}tshark already compiled, skipping...${RESET}"
        return
    fi

    echo -e "${GREEN}Downloading Wireshark...${RESET}"
    
    DIR="wireshark-${WIRESHARK_VER}"
    ARC="${DIR}.tar.xz"
    URI="${WIRESHARK_SRC}/${ARC}"

    # Download source
    wget_download "" "$URI"

    # Extract source
    if [ -d $DIR ]; then
        echo -e "${YELLOW}Wireshark's source archive is already present, re-extracting before proceeding...${RESET}"
        sudo rm -rf $DIR
    fi
    tar xf $ARC
    cd $DIR

    export PKG_CONFIG_PATH=""
    export PKG_CONFIG_LIBDIR="${SYSROOT}/usr/lib/pkgconfig:${SYSROOT}/usr/share/pkgconfig"

    # Stops forcing PIC/PIE globally
    sed -i '673s/set(CMAKE_POSITION_INDEPENDENT_CODE ON)/set(CMAKE_POSITION_INDEPENDENT_CODE OFF)/' CMakeLists.txt
    sed -i '1425s/.*/if(FALSE)/' CMakeLists.txt

    # Compile program
    echo -e "${GREEN}Compiling Wireshark...${RESET}"
    cmake -B build -S . \
        -DCMAKE_SYSTEM_NAME=Linux \
        -DCMAKE_SYSTEM_PROCESSOR=x86 \
        -DCMAKE_C_COMPILER="${CC}" \
        -DCMAKE_CXX_COMPILER="${CXX}" \
        -DCMAKE_AR="${AR}" \
        -DCMAKE_RANLIB="${RANLIB}" \
        -DCMAKE_STRIP="${STRIP}" \
        -DCMAKE_FIND_ROOT_PATH="${SYSROOT}" \
        -DCMAKE_FIND_ROOT_PATH_MODE_PROGRAM=NEVER \
        -DCMAKE_FIND_ROOT_PATH_MODE_LIBRARY=ONLY \
        -DCMAKE_FIND_ROOT_PATH_MODE_INCLUDE=ONLY \
        -DCMAKE_FIND_ROOT_PATH_MODE_PACKAGE=ONLY \
        -DCMAKE_C_FLAGS="${CFLAGS_NOPIE}" \
        -DCMAKE_CXX_FLAGS="${CFLAGS_NOPIE}" \
        -DCMAKE_EXE_LINKER_FLAGS="-static -no-pie -Wl,--allow-multiple-definition -L${PREFIX}/lib" \
        -DCMAKE_POSITION_INDEPENDENT_CODE=OFF \
        -DCMAKE_C_STANDARD_LIBRARIES="-lpcre2-8 -lstdc++ -lhogweed -lnettle -lgmp -ltasn1 -lidn2 -lunistring -lbrotlidec -lbrotlienc -lbrotlicommon" \
        -DCMAKE_CXX_STANDARD_LIBRARIES="-lpcre2-8 -lstdc++ -lhogweed -lnettle -lgmp -ltasn1 -lidn2 -lunistring -lbrotlidec -lbrotlienc -lbrotlicommon" \
        -DCMAKE_BUILD_TYPE=MinSizeRel \
        -DCMAKE_INSTALL_PREFIX="${DESTDIR}/usr" \
        -DUSE_STATIC=ON \
        -DBUILD_SHARED_LIBS=OFF \
        -DENABLE_WERROR=OFF \
        -DBUILD_wireshark=OFF \
        -DBUILD_stratoshark=OFF \
        -DBUILD_tshark=ON \
        -DBUILD_dumpcap=ON \
        -DBUILD_editcap=ON \
        -DBUILD_rawshark=ON \
        -DBUILD_text2pcap=ON \
        -DBUILD_mergecap=ON \
        -DBUILD_reordercap=ON \
        -DBUILD_capinfos=ON \
        -DBUILD_captype=ON \
        -DBUILD_randpkt=ON \
        -DBUILD_dftest=ON \
        -DBUILD_dcerpcidl2wrs=OFF \
        -DBUILD_androiddump=OFF \
        -DBUILD_sshdump=ON \
        -DBUILD_ciscodump=ON \
        -DBUILD_dpauxmon=ON \
        -DBUILD_randpktdump=ON \
        -DBUILD_wifidump=OFF \
        -DBUILD_sdjournal=OFF \
        -DBUILD_udpdump=ON \
        -DBUILD_sharkd=OFF \
        -DBUILD_mmdbresolve=OFF \
        -DENABLE_PCAP=ON \
        -DENABLE_CAP=ON \
        -DENABLE_ZLIB=ON \
        -DENABLE_ZLIBNG=OFF \
        -DENABLE_MINIZIP=ON \
        -DENABLE_MINIZIPNG=OFF \
        -DENABLE_XXHASH=ON \
        -DENABLE_LZ4=ON \
        -DENABLE_BROTLI=ON \
        -DENABLE_SNAPPY=ON \
        -DENABLE_ZSTD=ON \
        -DENABLE_NGHTTP2=OFF \
        -DENABLE_NGHTTP3=OFF \
        -DENABLE_LUA=ON \
        -DENABLE_SMI=ON \
        -DENABLE_GNUTLS=ON \
        -DENABLE_PKCS11=OFF \
        -DENABLE_NETLINK=ON \
        -DENABLE_KERBEROS=ON \
        -DENABLE_SBC=OFF \
        -DENABLE_SPANDSP=OFF \
        -DENABLE_BCG729=OFF \
        -DENABLE_AMRNB=OFF \
        -DENABLE_AMRWB=OFF \
        -DENABLE_ILBC=OFF \
        -DENABLE_OPUS=OFF \
        -DENABLE_SINSP=OFF \
        -DENABLE_CPUINFO=OFF \
        -DENABLE_PLUGINS=OFF
    cmake --build build -j"$JOBS"
    cmake --install build
}

# Download and compile Vim
# TODO: consider removing --disable-cscope, --disable-terminal
get_vim()
{
    cd "${CURR_DIR}/build"

    # Skip if already compiled
    if [ -f "${DESTDIR}/usr/bin/vim" ]; then
        echo -e "${LIGHT_RED}Vim already compiled, skipping...${RESET}"
        return
    fi

    # Download source
    if [ -d "vim" ]; then
        echo -e "${YELLOW}Vim source already present, resetting & cleaning...${RESET}"
        cd "vim"
        git config --global --add safe.directory "${CURR_DIR}/build/vim"
        git reset --hard
        git clean -fdx
    else
        echo -e "${GREEN}Downloading Vim...${RESET}"
        git clone --branch "v$VIM_VER" "$VIM_SRC"
        cd "vim"
    fi

    # Forces syntax highlighting on tiny Vim
    #sed -z -i \
    #    -e 's/#if defined(FEAT_NORMAL)\n# define FEAT_SYN_HL\n#endif/#define FEAT_SYN_HL/' \
    #    -e 's/#ifdef FEAT_NORMAL\n# define FEAT_EVAL\n#endif/#define FEAT_EVAL/' \
    #    -e 's/#ifdef FEAT_NORMAL\n# define FEAT_SEARCH_EXTRA\n#endif/#define FEAT_SEARCH_EXTRA/' \
    #    src/feature.h

    while IFS= read -r KEY; do
        sed -i "/\"$KEY\":/d" runtime/autoload/dist/ft.vim
    done < "${PATCHES_DIR}/vim/9.2_ext_feature_culling.patch"

    # Compile program
    echo -e "${GREEN}Compiling Vim...${RESET}"
    PKG_CONFIG=false \
    ./configure \
        --host="${HOST}" \
        --prefix=/usr \
        --with-features=normal \
        --disable-gui \
        --without-x \
        --disable-nls \
        --disable-channel \
        --disable-netbeans \
        --disable-terminal \
        --disable-python3interp \
        --disable-perlinterp \
        --disable-rubyinterp \
        --disable-luainterp \
        --disable-tclinterp \
        --disable-cscope \
        --disable-acl \
        --disable-selinux \
        --disable-canberra \
        --without-wayland \
        --disable-libsodium \
        --disable-smack \
        --disable-print-pango \
        --with-curses-dir="${PREFIX}" \
        --with-ncursesw \
        CC="${CC_STATIC}" \
        AR="${AR}" \
        AS="${AS}" \
        RANLIB="${RANLIB}" \
        STRIP="${STRIP}" \
        CFLAGS="${CFLAGS_NOPIE}" \
        CPPFLAGS="${CFLAGS_NOPIE} -DHAVE_FORKPTY" \
        LDFLAGS="-static -Wl,--gc-sections -s -L${PREFIX}/lib"
    make -j"$JOBS"
    make DESTDIR="$DESTDIR" install
}



######################################################
## SHORK Utilities building & copying               ##
######################################################

# Download and copy shorkcommon-sh
get_shorkcommon_sh()
{
    cd "${CURR_DIR}/build"

    # Skip if already copied
    if [ "$SHORKUTILS_RECLONE" != "true" ] && [ -f "${DESTDIR}/usr/bin/shorkcommon.sh" ]; then
        echo -e "${LIGHT_RED}shorkcommon-sh already copied, skipping...${RESET}"
        return
    fi

    # Delete if present
    if [ -d shorkcommon-sh ]; then
        echo -e "${YELLOW}shorkcommon-sh source already present, recloning...${RESET}"
        sudo rm -r shorkcommon-sh
    fi

    # Download source
    echo -e "${GREEN}Downloading shorkcommon-sh...${RESET}"
    git clone https://github.com/SharktasticA/shorkcommon-sh.git
    cd shorkcommon-sh

    # Copy
    echo -e "${GREEN}Copying shorkcommon-sh...${RESET}"
    cp shorkcommon.sh "${DESTDIR}"/usr/bin/shorkcommon.sh
}

# Download and compile shorkbin
get_shorkbin()
{
    cd "${CURR_DIR}/build"

    # Skip if already compiled
    if [ "$SHORKUTILS_RECLONE" != "true" ] && [ -f "${DESTDIR}/usr/bin/shorkbin" ]; then
        echo -e "${LIGHT_RED}shorkbin already compiled, skipping...${RESET}"
        return
    fi

    # Delete if present
    if [ -d shorkbin ]; then
        echo -e "${YELLOW}shorkbin source already present, recloning...${RESET}"
        sudo rm -r shorkbin
    fi

    # Download source
    echo -e "${GREEN}Downloading shorkbin...${RESET}"
    git clone $SHORKBIN_SRC
    cd shorkbin

    # Compile and install
    echo -e "${GREEN}Compiling shorkbin...${RESET}"
    make clean
    make -j"$JOBS" CC="${CC_STATIC}" AR="${AR}" RANLIB="${RANLIB}" STRIP="${STRIP}"
    make DESTDIR="$DESTDIR" install
}

# Download and compile shorkdir
get_shorkdir()
{
    cd "${CURR_DIR}/build"

    # Skip if already compiled
    if [ "$SHORKUTILS_RECLONE" != "true" ] && [ -f "${DESTDIR}/usr/bin/shorkdir" ]; then
        echo -e "${LIGHT_RED}shorkdir already compiled, skipping...${RESET}"
        return
    fi

    # Delete if present
    if [ -d shorkdir ]; then
        echo -e "${YELLOW}shorkdir source already present, recloning...${RESET}"
        sudo rm -r shorkdir
    fi

    # Download source
    echo -e "${GREEN}Downloading shorkdir...${RESET}"
    git clone https://github.com/SharktasticA/shorkdir.git
    cd shorkdir

    # Compile and install
    echo -e "${GREEN}Compiling shorkdir...${RESET}"
    make -j"$JOBS" CC="${CC_STATIC}" AR="${AR}" RANLIB="${RANLIB}" STRIP="${STRIP}"
    make DESTDIR="$DESTDIR" install
}

# Download and compile shorkfetch
get_shorkfetch()
{
    cd "${CURR_DIR}/build"

    # Skip if already compiled
    if [ "$SHORKUTILS_RECLONE" != "true" ] &&
        [ -f "${DESTDIR}/usr/bin/shorkfetch" ]; then
        echo -e "${LIGHT_RED}shorkfetch already compiled, skipping...${RESET}"
        return
    fi

    # Delete if present
    if [ -d shorkfetch ]; then
        echo -e "${YELLOW}shorkfetch source already present, recloning...${RESET}"
        sudo rm -r shorkfetch
    fi

    # Download source
    echo -e "${GREEN}Downloading shorkfetch...${RESET}"
    git clone --branch "${SHORKFETCH_VER}" "$SHORKFETCH_SRC"
    cd shorkfetch

    # Optimise for size
    sed -i 's|-O3|-Os|' Makefile

    # Skip packages field (no package manager, yet)
    sed -i 's|,pkgs,|,|' src/main.c

    # Skip screens field (don't have the right sysfs for it)
    sed -i 's|,scn,|,|' src/main.c

    # If no SHORKGUI included, skip DE and WM fields
    if ! $INCLUDE_SHORKGUI; then
        sed -i 's|,de,|,|' src/main.c
        sed -i 's|,wm,|,|' src/main.c
    fi

    # If no PCI IDs database included, skip GPU field
    if ! $INCLUDE_PCI_IDS; then
        sed -i 's|,gpu,|,|' src/main.c
    fi

    # If not SHORK 486/586, skip root FS field
    if [[ "$ID" != "shork-"*86 ]]; then
        sed -i 's|,root,|,|' src/main.c
    fi

    # If no true networking enabled, skip local IP field
    if ! $ENABLE_NET_ETH; then
        sed -i 's|,lip,|,|' src/main.c
    fi

    # Replace 16-colour ANSI escape code palette with 8-colour
    sed -i 's|,clrs,|,clba,|' src/main.c

    # Compile and install
    echo -e "${GREEN}Compiling shorkfetch...${RESET}"
    make clean
    if [[ "$ID" == "shork-"*86 ]] || [ "$ID" == "shork-disc" ]; then
        make -j"$JOBS" \
            X86_ONLY=1 \
            CC="${CC_STATIC}" \
            AR="${AR}" \
            RANLIB="${RANLIB}" \
            STRIP="${STRIP}"
    elif [ "$ID" == "shork-diskette" ]; then
        make -j"$JOBS" \
            X86_ONLY=1 \
            SHORK_DISKETTE=1 \
            NO_STR_CLEANING=1 \
            CC="${CC_STATIC}" \
            AR="${AR}" \
            RANLIB="${RANLIB}" \
            STRIP="${STRIP}"
    fi
    make DESTDIR="$DESTDIR" install
}

# Download and compile shorkhelp
get_shorkhelp()
{
    cd "${CURR_DIR}/build"

    # Skip if already compiled
    if [ "$SHORKUTILS_RECLONE" != "true" ] && [ -f "${DESTDIR}/usr/bin/shorkhelp" ]; then
        echo -e "${LIGHT_RED}shorkhelp already compiled, installing only...${RESET}"
        if [ -d shorkhelp ]; then
            cd shorkhelp
            make DESTDIR="$DESTDIR" install
        fi
        return
    fi

    # Delete if present
    if [ -d shorkhelp ]; then
        echo -e "${YELLOW}shorkhelp source already present, recloning...${RESET}"
        sudo rm -r shorkhelp
    fi

    # Download source
    echo -e "${GREEN}Downloading shorkhelp...${RESET}"
    git clone --recurse-submodules https://github.com/SharktasticA/shorkhelp
    cd shorkhelp

    # Compile and install
    echo -e "${GREEN}Compiling shorkhelp...${RESET}"
    make clean
    if [[ "$ID" == "shork-"*86 ]] || [ "$ID" == "shork-disc" ]; then
        make -j"$JOBS" CC="${CC_STATIC}" AR="${AR}" RANLIB="${RANLIB}" STRIP="${STRIP}"
    elif [ "$ID" == "shork-diskette" ]; then
        make SHORK_DISKETTE=1 -j"$JOBS" CC="${CC_STATIC}" AR="${AR}" RANLIB="${RANLIB}" STRIP="${STRIP}"
    fi
    make DESTDIR="$DESTDIR" install
}

# Download and copy shorkoff
get_shorkoff()
{
    cd "${CURR_DIR}/build"

    # Skip if already copied
    if [ "$SHORKUTILS_RECLONE" != "true" ] && [ -f "${DESTDIR}/sbin/shorkoff" ]; then
        echo -e "${LIGHT_RED}shorkoff already copied, skipping...${RESET}"
        return
    fi

    # Delete if present
    if [ -d shorkoff ]; then
        echo -e "${YELLOW}shorkoff source already present, recloning...${RESET}"
        sudo rm -r shorkoff
    fi

    # Download source
    echo -e "${GREEN}Downloading shorkoff...${RESET}"
    git clone https://github.com/SharktasticA/shorkoff.git
    cd shorkoff

    # Copy
    echo -e "${GREEN}Copying shorkoff...${RESET}"
    cp shorkoff.486 "${DESTDIR}"/sbin/shorkoff
    sudo chmod +x "${DESTDIR}"/sbin/shorkoff
}

# Download and compile shorkset
get_shorkset()
{
    cd "${CURR_DIR}/build"

    # Skip if already compiled
    if [ "$SHORKUTILS_RECLONE" != "true" ] && [ -f "${DESTDIR}/usr/libexec/shorkset" ]; then
        echo -e "${LIGHT_RED}shorkset already compiled, skipping...${RESET}"
        return
    fi

    # Delete if present
    if [ -d shorkset ]; then
        echo -e "${YELLOW}shorkset source already present, recloning...${RESET}"
        sudo rm -r shorkset
    fi

    # Download source
    echo -e "${GREEN}Downloading shorkset...${RESET}"
    git clone --recurse-submodules https://github.com/SharktasticA/shorkset.git
    cd shorkset

    # Compile and install
    make clean
    echo -e "${GREEN}Compiling shorkset...${RESET}"
    if $ENABLE_FB; then
        make FB=1 -j"$JOBS" CC="${CC_STATIC}" AR="${AR}" RANLIB="${RANLIB}" STRIP="${STRIP}"
    else
        make -j"$JOBS" CC="${CC_STATIC}" AR="${AR}" RANLIB="${RANLIB}" STRIP="${STRIP}"
    fi
    make DESTDIR="$DESTDIR" install
}

# Download and compile shorkstall
get_shorkstall()
{
    cd "${CURR_DIR}/build"

    # Skip if already compiled
    if [ "$SHORKUTILS_RECLONE" != "true" ] && [ -f "${DESTDIR}/usr/bin/shorkstall" ]; then
        echo -e "${LIGHT_RED}shorkstall already compiled, skipping...${RESET}"
        return
    fi

    # Delete if present
    if [ -d shorkstall ]; then
        echo -e "${YELLOW}shorkstall source already present, recloning...${RESET}"
        sudo rm -r shorkstall
    fi

    # Download source
    echo -e "${GREEN}Downloading shorkstall...${RESET}"
    git clone https://github.com/SharktasticA/shorkstall.git
    cd shorkstall

    # Compile and install
    make clean
    echo -e "${GREEN}Compiling shorkstall...${RESET}"
    make -j"$JOBS" CC="${CC_STATIC}" AR="${AR}" RANLIB="${RANLIB}" STRIP="${STRIP}"
    make DESTDIR="$DESTDIR" install
}

# Download and compile shorkut
get_shorkut()
{
    cd "${CURR_DIR}/build"

    # Skip if already compiled
    if [ "$SHORKUTILS_RECLONE" != "true" ] &&
        [ -f "${DESTDIR}/sbin/shorkut" ]; then
        echo -e "${LIGHT_RED}shorkut already compiled, skipping...${RESET}"
        return
    fi

    # Delete if present
    if [ -d shorkut ]; then
        echo -e "${YELLOW}shorkut source already present, recloning...${RESET}"
        sudo rm -r shorkut
    fi

    # Download source
    echo -e "${GREEN}Downloading shorkut...${RESET}"
    git clone "${SHORKUT_SRC}"
    cd shorkut

    # Compile and install
    make clean
    echo -e "${GREEN}Compiling shorkut...${RESET}"
    make -j"$JOBS" \
        CC="${CC_STATIC}" \
        AR="${AR}" \
        RANLIB="${RANLIB}" \
        STRIP="${STRIP}"
    make DESTDIR="$DESTDIR" install
}



######################################################
## SHORK Entertainment building & copying           ##
######################################################

# Download and compile shorklocomotive
get_shorklocomotive()
{
    cd "${CURR_DIR}/build"

    # Skip if already compiled
    if [ "$SHORKUTILS_RECLONE" != "true" ] && [ -f "${DESTDIR}/usr/bin/sl" ]; then
        echo -e "${LIGHT_RED}shorklocomotive already compiled, skipping...${RESET}"
        return
    fi

    # Delete if present
    if [ -d shorklocomotive ]; then
        echo -e "${YELLOW}shorklocomotive source already present, recloning...${RESET}"
        sudo rm -r shorklocomotive
    fi

    # Download source
    echo -e "${GREEN}Downloading shorklocomotive...${RESET}"
    git clone https://github.com/SharktasticA/shorklocomotive.git
    cd shorklocomotive

    # Compile and install
    echo -e "${GREEN}Compiling shorklocomotive...${RESET}"
    make -j"$JOBS" CC="${CC_STATIC}" AR="${AR}" RANLIB="${RANLIB}" STRIP="${STRIP}"
    make DESTDIR="$DESTDIR" install

    # Symlink shorklocomotive to sl
    ln -sf sl "${DESTDIR}/usr/bin/shorklocomotive"
}

# Download and compile shorkmatrix
get_shorkmatrix()
{
    cd "${CURR_DIR}/build"

    # Skip if already compiled
    if [ "$SHORKUTILS_RECLONE" != "true" ] && [ -f "${DESTDIR}/usr/bin/shorkmatrix" ]; then
        echo -e "${LIGHT_RED}shorkmatrix already compiled, skipping...${RESET}"
        return
    fi

    # Delete if present
    if [ -d shorkmatrix ]; then
        echo -e "${YELLOW}shorkmatrix source already present, recloning...${RESET}"
        sudo rm -r shorkmatrix
    fi

    # Download source
    echo -e "${GREEN}Downloading shorkmatrix...${RESET}"
    git clone https://github.com/SharktasticA/shorkmatrix.git
    cd shorkmatrix

    # Compile and install
    echo -e "${GREEN}Compiling shorkmatrix...${RESET}"
    make -j"$JOBS" CC="${CC_STATIC}" AR="${AR}" RANLIB="${RANLIB}" STRIP="${STRIP}"
    make DESTDIR="$DESTDIR" install
    ln -sf shorkmatrix "${DESTDIR}/usr/bin/cmatrix"
}

# Download and compile shorkmines
get_shorkmines()
{
    cd "${CURR_DIR}/build"

    # Skip if already compiled
    if [ "$SHORKUTILS_RECLONE" != "true" ] && [ -f "${DESTDIR}/usr/bin/shorkmines" ]; then
        echo -e "${LIGHT_RED}shorkmines already compiled, skipping...${RESET}"
        return
    fi

    # Delete if present
    if [ -d shorkmines ]; then
        echo -e "${YELLOW}shorkmines source already present, recloning...${RESET}"
        sudo rm -r shorkmines
    fi

    # Download source
    echo -e "${GREEN}Downloading shorkmines...${RESET}"
    git clone $SHORKMINES_SRC
    cd shorkmines

    git submodule update --init
    sed -i '1i SYSROOT ?=' libminesweeper/makefile
    sed -i 's|^$(CC) $(C_FLAGS) -c lib/minesweeper.c -Iinclude$|$(CC) $(C_FLAGS) -c lib/minesweeper.c -Iinclude -I$(SYSROOT)/include|' libminesweeper/makefile
    # Inject -lgpm flag into Makefile
    sed -i 's|-lncursesw -lminesweeper|-lncursesw -lminesweeper -lgpm|' Makefile

    # Compile and install
    echo -e "${GREEN}Compiling shorkmines...${RESET}"
    make CC="${CC_STATIC}" EMBEDDED=1 SYSROOT="$PREFIX" -j"$JOBS"
    make DESTDIR="${DESTDIR}" PREFIX="/usr" install

    # Symlink shorkmines to terminal-mines
    ln -sf shorkmines "${DESTDIR}/usr/bin/terminal-mines"
}

# Download and compile shorksay
get_shorksay()
{
    cd "${CURR_DIR}/build"

    # Skip if already compiled
    if [ "$SHORKUTILS_RECLONE" != "true" ] && [ -f "${DESTDIR}/usr/bin/shorksay" ]; then
        echo -e "${LIGHT_RED}shorksay already compiled, skipping...${RESET}"
        return
    fi

    # Delete if present
    if [ -d shorksay ]; then
        echo -e "${YELLOW}shorksay source already present, recloning...${RESET}"
        sudo rm -r shorksay
    fi

    # Download source
    echo -e "${GREEN}Downloading shorksay...${RESET}"
    git clone https://github.com/SharktasticA/shorksay.git
    cd shorksay

    # Compile and install
    echo -e "${GREEN}Compiling shorksay...${RESET}"
    make -j"$JOBS" CC="${CC_STATIC}" AR="${AR}" RANLIB="${RANLIB}" STRIP="${STRIP}"
    make DESTDIR="$DESTDIR" install

    # Symlink shorksay to cowsay
    ln -sf shorksay "${DESTDIR}/usr/bin/cowsay"
}



# Removes anything I've seemed unnecessary in the name of space saving 
trim_fat()
{
    echo -e "${GREEN}Trimming any possible fat...${RESET}"

    sudo rm -rf \
        "${DESTDIR}/usr/lib/pkgconfig" \
        "${DESTDIR}/usr/man" \
        "${DESTDIR}/usr/local/share/man" \
        "${DESTDIR}/usr/share/bash-completion" \
        "${DESTDIR}/usr/share/doc" \
        "${DESTDIR}/usr/share/info" \
        "${DESTDIR}/usr/share/man"

    if $INCLUDE_BTRFS_PROGS && ! $INCLUDE_GCC; then
        sudo rm -rf "${DESTDIR}/usr/include/btrfs/ctree.h"
        sudo rm -rf "${DESTDIR}/usr/include/btrfs/ioctl.h"
        sudo rm -rf "${DESTDIR}/usr/include/btrfs/kerncompat.h"
        sudo rm -rf "${DESTDIR}/usr/include/btrfs/rbtree_types.h"
        sudo rm -rf "${DESTDIR}/usr/include/btrfs/send.h"
        sudo rm -rf "${DESTDIR}/usr/include/btrfs/send-stream.h"
        sudo rm -rf "${DESTDIR}/usr/include/btrfs/send-utils.h"
        sudo rm -rf "${DESTDIR}/usr/include/btrfsutil.h"
        sudo rm -rf "${DESTDIR}/usr/include/btrfs/version.h"
        sudo rm -rf "${DESTDIR}/usr/lib/libbtrfs.a"
        sudo rm -rf "${DESTDIR}/usr/lib/libbtrfsutil.a"
    fi

    if $INCLUDE_DIALOG; then
        # TODO: consider skipping if GCC is included
        sudo rm -rf "${DESTDIR}/usr/lib/libdialog.a"
    fi

    if $INCLUDE_DOSFSTOOLS; then
        sudo rm -rf "${DESTDIR}/usr/local/share/doc/dosfstools"
    fi

    if $INCLUDE_E2FSPROGS; then
        sudo rm -rf "${DESTDIR}/usr/bin/compile_et"
        sudo rm -rf "${DESTDIR}/usr/bin/mk_cmds"

        # TODO: consider skipping if GCC is included
        sudo rm -rf "${DESTDIR}/usr/include/blkid"
        sudo rm -rf "${DESTDIR}/usr/include/e2p"
        sudo rm -rf "${DESTDIR}/usr/include/et"
        sudo rm -rf "${DESTDIR}/usr/include/ext2fs"
        sudo rm -rf "${DESTDIR}/usr/include/ss"
        sudo rm -rf "${DESTDIR}/usr/include/uuid"
        sudo rm -rf "${DESTDIR}/usr/include/com_err.h"
        sudo rm -rf "${DESTDIR}/usr/lib/libblkid.a"
        sudo rm -rf "${DESTDIR}/usr/lib/libcom_err.a"
        sudo rm -rf "${DESTDIR}/usr/lib/libe2p.a"
        sudo rm -rf "${DESTDIR}/usr/lib/libext2fs.a"
        sudo rm -rf "${DESTDIR}/usr/lib/libss.a"
        sudo rm -rf "${DESTDIR}/usr/lib/libuuid.a"
        sudo rm -rf "${DESTDIR}/usr/sbin/uuidd"
        sudo rm -rf "${DESTDIR}/usr/share/et"
        sudo rm -rf "${DESTDIR}/usr/share/locale"
        sudo rm -rf "${DESTDIR}/usr/share/ss"
    fi

    if $INCLUDE_EMACS; then
        sudo rm -rf "${DESTDIR}/usr/lib/systemd"
        sudo rm -rf "${DESTDIR}/usr/share/applications/"*.desktop
        sudo rm -rf "${DESTDIR}/usr/share/emacs/$EMACS_VER/etc/AUTHORS"
        sudo rm -rf "${DESTDIR}/usr/share/emacs/$EMACS_VER/etc/COPYING"
        sudo rm -rf "${DESTDIR}/usr/share/emacs/$EMACS_VER/etc/copyright-assign.txt"
        sudo rm -rf "${DESTDIR}/usr/share/emacs/$EMACS_VER/etc/HISTORY"
        sudo rm -rf "${DESTDIR}/usr/share/emacs/$EMACS_VER/etc/NEWS"*
        sudo rm -rf "${DESTDIR}/usr/share/emacs/$EMACS_VER/etc/CALC-NEWS"
        sudo rm -rf "${DESTDIR}/usr/share/emacs/$EMACS_VER/etc/EGLOT-NEWS"
        sudo rm -rf "${DESTDIR}/usr/share/emacs/$EMACS_VER/etc/NXML-NEWS"
        sudo rm -rf "${DESTDIR}/usr/share/emacs/$EMACS_VER/etc/NEXTSTEP"
        sudo rm -rf "${DESTDIR}/usr/share/emacs/$EMACS_VER/etc/MACHINES"
        sudo rm -rf "${DESTDIR}/usr/share/emacs/$EMACS_VER/etc/TODO"
        sudo rm -rf "${DESTDIR}/usr/share/emacs/$EMACS_VER/etc/PROBLEMS"
        sudo rm -rf "${DESTDIR}/usr/share/emacs/$EMACS_VER/etc/README"
        sudo rm -rf "${DESTDIR}/usr/share/emacs/$EMACS_VER/etc/JOKES"
        sudo rm -rf "${DESTDIR}/usr/share/emacs/$EMACS_VER/etc/rgb.txt"
        sudo rm -rf "${DESTDIR}/usr/share/emacs/$EMACS_VER/etc/DEVEL.HUMOR"
        sudo rm -rf "${DESTDIR}/usr/share/emacs/$EMACS_VER/etc/spook.lines"
        sudo rm -rf "${DESTDIR}/usr/share/emacs/$EMACS_VER/etc/yow.lines"
        sudo rm -rf "${DESTDIR}/usr/share/emacs/$EMACS_VER/etc/w32-feature.el"
        sudo rm -rf "${DESTDIR}/usr/share/emacs/$EMACS_VER/etc/emacs.icon"
        sudo rm -rf "${DESTDIR}/usr/share/emacs/$EMACS_VER/etc/emacs.metainfo.xml"
        sudo rm -rf "${DESTDIR}/usr/share/emacs/$EMACS_VER/etc/emacs.service"
        sudo rm -rf "${DESTDIR}/usr/share/emacs/$EMACS_VER/etc/ps-prin0.ps"
        sudo rm -rf "${DESTDIR}/usr/share/emacs/$EMACS_VER/etc/ps-prin1.ps"
        sudo rm -rf "${DESTDIR}/usr/share/emacs/$EMACS_VER/etc/gnus"
        sudo rm -rf "${DESTDIR}/usr/share/emacs/$EMACS_VER/etc/gnus-tut.txt"
        sudo rm -rf "${DESTDIR}/usr/share/emacs/$EMACS_VER/etc/nxml"
        sudo rm -rf "${DESTDIR}/usr/share/emacs/$EMACS_VER/etc/schema"
        sudo rm -rf "${DESTDIR}/usr/share/emacs/$EMACS_VER/etc/publicsuffix.txt.gz"
        sudo rm -rf "${DESTDIR}/usr/share/emacs/$EMACS_VER/etc/emacs-buffer.gdb"
        sudo rm -rf "${DESTDIR}/usr/share/emacs/$EMACS_VER/etc/emacs_lldb.py"
        sudo rm -rf "${DESTDIR}/usr/share/emacs/$EMACS_VER/etc/DEBUG"
        sudo rm -rf "${DESTDIR}/usr/share/emacs/$EMACS_VER/etc/images"
        sudo rm -rf "${DESTDIR}/usr/share/emacs/$EMACS_VER/lisp/pgtk-dnd.elc"
        sudo rm -rf "${DESTDIR}/usr/share/emacs/$EMACS_VER/lisp/x-dnd.elc"
        sudo rm -rf "${DESTDIR}/usr/share/emacs/$EMACS_VER/lisp/xwidget.elc"
        sudo rm -rf "${DESTDIR}/usr/share/emacs/$EMACS_VER/lisp/xt-mouse.elc"
        sudo rm -rf "${DESTDIR}/usr/share/emacs/$EMACS_VER/lisp/touch-screen.elc"
        sudo rm -rf "${DESTDIR}/usr/share/emacs/$EMACS_VER/lisp/w32-fns.elc"
        sudo rm -rf "${DESTDIR}/usr/share/emacs/$EMACS_VER/lisp/w32-vars.elc"
        sudo rm -rf "${DESTDIR}/usr/share/emacs/$EMACS_VER/lisp/image"
        sudo rm -rf "${DESTDIR}/usr/share/emacs/$EMACS_VER/lisp/image-mode.elc"
        sudo rm -rf "${DESTDIR}/usr/share/emacs/$EMACS_VER/lisp/image-file.elc"
        sudo rm -rf "${DESTDIR}/usr/share/emacs/$EMACS_VER/lisp/svg.elc"
        sudo rm -rf "${DESTDIR}/usr/share/emacs/$EMACS_VER/lisp/scroll-bar.elc"
        sudo rm -rf "${DESTDIR}/usr/share/emacs/$EMACS_VER/lisp/tool-bar.elc"
        sudo rm -rf "${DESTDIR}/usr/share/emacs/$EMACS_VER/lisp/tooltip.elc"
        sudo rm -rf "${DESTDIR}/usr/share/emacs/$EMACS_VER/lisp/pixel-scroll.elc"
        sudo rm -rf "${DESTDIR}/usr/share/emacs/$EMACS_VER/lisp/mwheel.elc"
        sudo rm -rf "${DESTDIR}/usr/share/emacs/$EMACS_VER/lisp/soundex.elc"
        sudo rm -rf "${DESTDIR}/usr/share/emacs/$EMACS_VER/etc/refcards/"*.pdf
        sudo rm -rf "${DESTDIR}/usr/share/emacs/$EMACS_VER/etc/refcards/Makefile"
        sudo rm -rf "${DESTDIR}/usr/share/emacs/$EMACS_VER/etc/refcards/README"
        sudo rm -rf "${DESTDIR}/usr/share/emacs/$EMACS_VER/etc/"*.desktop
        find "${DESTDIR}/usr/share/emacs/$EMACS_VER/etc/charsets" -maxdepth 1 -type f \! -name '8859-2.map' \! -name '8859-13.map' \! -name '8859-15.map' \! -name 'README' -delete
        sudo rm -rf "${DESTDIR}/usr/share/icons"
        sudo rm -rf "${DESTDIR}/usr/share/metainfo"
    fi

    if $INCLUDE_FILE; then
        sudo rm -rf "${DESTDIR}/usr/include/magic.h"
        sudo rm -rf "${DESTDIR}/usr/lib/libmagic.a"
        sudo rm -rf "${DESTDIR}/usr/lib/libmagic.la"
    fi

    if $INCLUDE_GCC; then
        sudo rm -rf "${DESTDIR}/opt/${CROSS_ARCH}-linux-musl-native/${CROSS_ARCH}-linux-musl"
        sudo rm -rf "${DESTDIR}/opt/${CROSS_ARCH}-linux-musl-native/share"
        for bin in "${DESTDIR}/opt/${CROSS_ARCH}-linux-musl-native/bin/"*; do
            if [ -f "$bin" ]; then
                "$STRIP" "$bin" 2>/dev/null || true
            fi
        done
        for bin in "${DESTDIR}/opt/${CROSS_ARCH}-linux-musl-native/libexec/gcc/${CROSS_ARCH}-linux-musl/11.2.1/"*; do
            if [ -f "$bin" ]; then
                "$STRIP" "$bin" 2>/dev/null || true
            fi
        done
    fi

    if $INCLUDE_GIT; then
        cd "${DESTDIR}/usr/libexec/git-core"
        sudo rm -f git-imap-send git-http-fetch git-http-backend git-daemon git-p4 git-svn git-send-email
        cd "${DESTDIR}/usr/bin"
        sudo rm -f git-shell git-cvsserver scalar
        sudo rm -rf "${DESTDIR}/usr/share/gitweb" "${DESTDIR}/usr/share/perl5" "${DESTDIR}/usr/share/git-core/templates"
        # Create empty directory otherwise Git will complain
        mkdir -p "${DESTDIR}/usr/share/git-core/templates"
    fi

    if $INCLUDE_GNUPG; then
        sudo rm -f "${DESTDIR}/usr/bin/gpgsm"
        sudo rm -f "${DESTDIR}/usr/bin/gpgparsemail"
        sudo rm -f "${DESTDIR}/usr/bin/gpg-card"
        sudo rm -f "${DESTDIR}/usr/libexec/scdaemon"
        sudo rm -f "${DESTDIR}/usr/bin/gpg-wks-client"
        sudo rm -f "${DESTDIR}/usr/libexec/gpg-wks-client"
        sudo rm -f "${DESTDIR}/usr/bin/gpg-wks-server"
        sudo rm -f "${DESTDIR}/usr/bin/gpg-mail-tube"
        sudo rm -f "${DESTDIR}/usr/bin/gpg-authcode-sign.sh"
        sudo rm -f "${DESTDIR}/usr/sbin/addgnupghome"
        sudo rm -f "${DESTDIR}/usr/sbin/applygnupgdefaults"
        sudo rm -f "${DESTDIR}/usr/bin/gpgscm"
    fi

    if $INCLUDE_GPM; then
        sudo rm -f "${DESTDIR}/usr/lib/libgpm.so.2"
        sudo rm -f "${DESTDIR}/usr/lib/libgpm.so.2.1.0"
        if ! $INCLUDE_GCC; then
            sudo rm -f "${DESTDIR}/usr/include/gpm.h"
            sudo rm -f "${DESTDIR}/usr/lib/libgpm.a"
        fi
    fi

    if $INCLUDE_SHORKGUI && ! $ENABLE_MULTIUSER_REAL; then
        sudo rm -rf "${DESTDIR}/home"
    fi

    if $INCLUDE_JOE; then
        sudo rm -rf "${DESTDIR}/usr/share/applications/joe.desktop"
    fi

    if $INCLUDE_JQ && ! $INCLUDE_GCC; then
        sudo rm -rf "${DESTDIR}/usr/bin/onig-config"
        sudo rm -rf "${DESTDIR}/usr/include/jq.h"
        sudo rm -rf "${DESTDIR}/usr/include/jv.h"
        sudo rm -rf "${DESTDIR}/usr/include/oniggnu.h"
        sudo rm -rf "${DESTDIR}/usr/include/oniguruma.h"
        sudo rm -rf "${DESTDIR}/usr/lib/libjq.a"
        sudo rm -rf "${DESTDIR}/usr/lib/libjq.la"
        sudo rm -rf "${DESTDIR}/usr/lib/libonig.a"
        sudo rm -rf "${DESTDIR}/usr/lib/libonig.la"
    fi

    if $INCLUDE_LYNX; then
        sed -i '/^#/d' "${DESTDIR}"/usr/etc/lynx.lss
        sed -i '/^#/d' "${DESTDIR}"/usr/etc/lynx.cfg
    fi

    if $INCLUDE_MIDNIGHT_CMDR; then
        sudo rm -rf "${DESTDIR}/usr/share/mc/syntax/ada95.syntax"
        sudo rm -rf "${DESTDIR}/usr/share/mc/syntax/aspx.syntax"
        sudo rm -rf "${DESTDIR}/usr/share/mc/syntax/b.syntax"
        #sudo rm -rf "${DESTDIR}/usr/share/mc/syntax/cabal.syntax"
        #sudo rm -rf "${DESTDIR}/usr/share/mc/syntax/changelog.syntax"
        #sudo rm -rf "${DESTDIR}/usr/share/mc/syntax/cobol.syntax"
        sudo rm -rf "${DESTDIR}/usr/share/mc/syntax/cs.syntax"
        #sudo rm -rf "${DESTDIR}/usr/share/mc/syntax/css.syntax"
        sudo rm -rf "${DESTDIR}/usr/share/mc/syntax/cuda.syntax"
        sudo rm -rf "${DESTDIR}/usr/share/mc/syntax/cython.syntax"
        sudo rm -rf "${DESTDIR}/usr/share/mc/syntax/debian-changelog.syntax"
        sudo rm -rf "${DESTDIR}/usr/share/mc/syntax/debian-control.syntax"
        sudo rm -rf "${DESTDIR}/usr/share/mc/syntax/debian-description.syntax"
        sudo rm -rf "${DESTDIR}/usr/share/mc/syntax/debian-sources-list.syntax"
        sudo rm -rf "${DESTDIR}/usr/share/mc/syntax/dlink.syntax"
        sudo rm -rf "${DESTDIR}/usr/share/mc/syntax/d.syntax"
        sudo rm -rf "${DESTDIR}/usr/share/mc/syntax/eiffel.syntax"
        sudo rm -rf "${DESTDIR}/usr/share/mc/syntax/erlang.syntax"
        sudo rm -rf "${DESTDIR}/usr/share/mc/syntax/glsl.syntax"
        #sudo rm -rf "${DESTDIR}/usr/share/mc/syntax/go.syntax"
        #sudo rm -rf "${DESTDIR}/usr/share/mc/syntax/haskell.syntax"
        sudo rm -rf "${DESTDIR}/usr/share/mc/syntax/hive.syntax"
        #sudo rm -rf "${DESTDIR}/usr/share/mc/syntax/html.syntax"
        sudo rm -rf "${DESTDIR}/usr/share/mc/syntax/idl.syntax"
        sudo rm -rf "${DESTDIR}/usr/share/mc/syntax/jal.syntax"
        sudo rm -rf "${DESTDIR}/usr/share/mc/syntax/java.syntax"
        sudo rm -rf "${DESTDIR}/usr/share/mc/syntax/kotlin.syntax"
        #sudo rm -rf "${DESTDIR}/usr/share/mc/syntax/latex.syntax"
        #sudo rm -rf "${DESTDIR}/usr/share/mc/syntax/mail.syntax"
        #sudo rm -rf "${DESTDIR}/usr/share/mc/syntax/markdown.syntax"
        #sudo rm -rf "${DESTDIR}/usr/share/mc/syntax/meson.syntax"
        sudo rm -rf "${DESTDIR}/usr/share/mc/syntax/ml.syntax"
        sudo rm -rf "${DESTDIR}/usr/share/mc/syntax/named.syntax"
        sudo rm -rf "${DESTDIR}/usr/share/mc/syntax/nemerle.syntax"
        sudo rm -rf "${DESTDIR}/usr/share/mc/syntax/octave.syntax"
        sudo rm -rf "${DESTDIR}/usr/share/mc/syntax/opencl.syntax"
        sudo rm -rf "${DESTDIR}/usr/share/mc/syntax/osl.syntax"
        #sudo rm -rf "${DESTDIR}/usr/share/mc/syntax/pascal.syntax"
        #sudo rm -rf "${DESTDIR}/usr/share/mc/syntax/perl.syntax"
        #sudo rm -rf "${DESTDIR}/usr/share/mc/syntax/php.syntax"
        #sudo rm -rf "${DESTDIR}/usr/share/mc/syntax/PKGBUILD.syntax"
        #sudo rm -rf "${DESTDIR}/usr/share/mc/syntax/po.syntax"
        sudo rm -rf "${DESTDIR}/usr/share/mc/syntax/povray.syntax"
        sudo rm -rf "${DESTDIR}/usr/share/mc/syntax/procmail.syntax"
        #sudo rm -rf "${DESTDIR}/usr/share/mc/syntax/properties.syntax"
        sudo rm -rf "${DESTDIR}/usr/share/mc/syntax/protobuf.syntax"
        sudo rm -rf "${DESTDIR}/usr/share/mc/syntax/puppet.syntax"
        sudo rm -rf "${DESTDIR}/usr/share/mc/syntax/r.syntax"
        sudo rm -rf "${DESTDIR}/usr/share/mc/syntax/ruby.syntax"
        sudo rm -rf "${DESTDIR}/usr/share/mc/syntax/rust.syntax"
        sudo rm -rf "${DESTDIR}/usr/share/mc/syntax/slang.syntax"
        sudo rm -rf "${DESTDIR}/usr/share/mc/syntax/smalltalk.syntax"
        sudo rm -rf "${DESTDIR}/usr/share/mc/syntax/spec.syntax"
        sudo rm -rf "${DESTDIR}/usr/share/mc/syntax/spice.syntax"
        sudo rm -rf "${DESTDIR}/usr/share/mc/syntax/swift.syntax"
        sudo rm -rf "${DESTDIR}/usr/share/mc/syntax/tcl.syntax"
        #sudo rm -rf "${DESTDIR}/usr/share/mc/syntax/texinfo.syntax"
        #sudo rm -rf "${DESTDIR}/usr/share/mc/syntax/toml.syntax"
        sudo rm -rf "${DESTDIR}/usr/share/mc/syntax/ts.syntax"
        #sudo rm -rf "${DESTDIR}/usr/share/mc/syntax/tt.syntax"
        #sudo rm -rf "${DESTDIR}/usr/share/mc/syntax/verilog.syntax"
        sudo rm -rf "${DESTDIR}/usr/share/mc/syntax/vhdl.syntax"
        #sudo rm -rf "${DESTDIR}/usr/share/mc/syntax/xml.syntax"
        #sudo rm -rf "${DESTDIR}/usr/share/mc/syntax/yaml.syntax"
        sudo rm -rf "${DESTDIR}/usr/share/mc/syntax/yum-repo.syntax"
    fi

    if $INCLUDE_MG; then
        sudo rm -rf "${DESTDIR}/usr/share/mg"
    fi

    if $INCLUDE_NFS_UTILS; then
        # Server-side tools
        sudo rm -rf "${DESTDIR}/usr/sbin/exportfs"
        sudo rm -rf "${DESTDIR}/usr/sbin/rpc.mountd"
        sudo rm -rf "${DESTDIR}/usr/sbin/rpc.nfsd"
        sudo rm -rf "${DESTDIR}/usr/sbin/nfsdclnts"
        sudo rm -rf "${DESTDIR}/usr/sbin/nfsd-iomode-advisor"
        sudo rm -rf "${DESTDIR}/usr/sbin/nfsref"
        sudo rm -rf "${DESTDIR}/var/lib/nfs/etab"
        sudo rm -rf "${DESTDIR}/var/lib/nfs/rmtab"

        sudo rm -rf "${DESTDIR}/usr/sbin/fsidd"

        # Python scripts
        sudo rm -rf "${DESTDIR}/usr/sbin/mountstats"
        sudo rm -rf "${DESTDIR}/usr/sbin/nfsiostat"
        sudo rm -rf "${DESTDIR}/usr/sbin/rpcctl"
        sudo rm -rf "${DESTDIR}/usr/libexec/nfsrahead"
        sudo rm -rf "${DESTDIR}/usr/sbin/nfs-fh-verify"

        # BusyBox uses mdev
        sudo rm -rf "${DESTDIR}/usr/lib/udev"

        # Don't need v4
        sudo rm -rf "${DESTDIR}/sbin/mount.nfs4"
        sudo rm -rf "${DESTDIR}/sbin/umount.nfs4"
    fi

    if $INCLUDE_NTFSPROGS_PLUS; then
        for H in acls attrib attrlist bitmap bootsect cache collate compat \
            compress debug device device_io dir ea efs endians fsck index \
            inode ioctl layout lcnalloc lib_utils logfile logging mft misc \
            mst ntfstime object_id param plugin problem realpath reparse \
            runlist security support types unistr volume xattrs; do
            sudo rm -rf "${DESTDIR}/usr/include/${H}.h"
        done
        rmdir --ignore-fail-on-non-empty "${DESTDIR}/usr/include" 2>/dev/null || true
        sudo rm -rf "${DESTDIR}/usr/lib/libntfs.a" "${DESTDIR}/usr/lib/libntfs.la"
        rmdir --ignore-fail-on-non-empty "${DESTDIR}/usr/lib" 2>/dev/null || true
    fi

    if $INCLUDE_PERL; then
        sudo rm -f  "${DESTDIR}"/usr/bin/{perlbug,perlthanks,prove}
        sudo rm -rf "${DESTDIR}"/usr/lib/perl5/*/App/Prove*
        sudo rm -rf "${DESTDIR}"/usr/lib/perl5/*/CPAN "${DESTDIR}"/usr/bin/cpan
        sudo rm -rf "${DESTDIR}"/usr/lib/perl5/*/unicore
        sudo rm -rf "${DESTDIR}"/usr/lib/perl5/*/{Win32*,VMS,Amiga,vmsish.pm,DCLsym.pm,ARexx.pm,EBCDIC}
    fi

    if $INCLUDE_SUDO; then
        sudo rm -rf "${DESTDIR}/usr/sbin/sudo_logsrvd"
        sudo rm -rf "${DESTDIR}/usr/sbin/sudo_sendlog"
        sudo rm -rf "${DESTDIR}/etc/sudo_logsrvd.conf"
        sudo rm -rf "${DESTDIR}/usr/bin/sudoreplay"
        sudo rm -rf "${DESTDIR}/usr/bin/cvtsudoers"
        sudo rm -rf "${DESTDIR}/usr/include/sudo_plugin.h"
        sudo rm -rf "${DESTDIR}/usr/lib/tmpfiles.d/sudo.conf"
        sudo rm -rf "${DESTDIR}/etc/sudoers.dist"
    fi

    if $INCLUDE_VIM; then
        KEEP='^(nosyntax|syntax|synload|syncolor|a65|asm.*|avra|fasm|ia64|masm|mmix|nasm|tasm|tiasm|vmasm|z8a|cpp?|cs|csc|sh|bash|make|cmake.*|diff|vim.*|basic|freebasic|ibasic|qb64|vb|awk|git.*|tmux|python2?|pyrex|pymanifest|cfg|conf.*|dosini|change(log)?|debchangelog|cabal.*|fortran|rust|tex|plaintex|texinfo|texmf|initex|context|n?roff|man|x?html.*|css|javascript.*|java|javacc|json.*|modula[23].*|m3build|m3quake|php|phtml|xml|xsd|xslt|xquery|dtd|yaml|sql.*|mysql|plsql|esqlc|n1ql|typescript.*)\.vim$'
        for d in syntax indent ftplugin; do
            find "${DESTDIR}/usr/share/vim/vim92/$d" -maxdepth 1 -type f -printf '%f\n' 2>/dev/null | grep -Ev "$KEEP" | xargs -I{} sudo rm -f "${DESTDIR}/usr/share/vim/vim92/$d/{}"
        done
        find "${DESTDIR}/usr/share/vim/vim92/syntax" -maxdepth 1 -type d -printf '%f\n' | grep -v '^shared$\|^modula2$' | xargs -I{} sudo rm -rf "${DESTDIR}/usr/share/vim/vim92/syntax/{}"
        find "${DESTDIR}/usr/share/vim/vim92/tutor" -maxdepth 1 -type f ! -name 'tutor1' ! -name 'tutor2' ! -name 'tutor.vim' ! -name 'README.txt' -exec sudo rm -f {} +
        sudo rm -rf "${DESTDIR}/usr/share/applications/"*.desktop
        sudo rm -rf "${DESTDIR}/usr/share/icons"
    fi

    # find . -type f -print -exec file {} \;
    for dir in \
        "${DESTDIR}"/bin \
        "${DESTDIR}"/sbin \
        "${DESTDIR}"/usr/bin; do
        for bin in "$dir"/*; do
            [ -f "$bin" ] && "$STRIP" "$bin" 2>/dev/null || true
        done
    done

    if [ -f "${DESTDIR}/usr/bin/shorkhelp" ]; then
        if [ "$ID" == "shork-diskette" ]; then
            # SHORK DISKETTE cannot afford to have program DB descriptions
            rm -f "${DESTDIR}/usr/share/shorkhelp/program-descs.csv"
        fi

        # Trim program DB names to just what actually exists in DESTDIR
        local TMP_NAMES=$(mktemp)
        local TMP_CSV=$(mktemp)
        find "${DESTDIR}/" -not -type d | \
            awk -F/ '{ print $NF }' | \
            sort -u > "$TMP_NAMES"

        awk -F, '
            NR == FNR { seen[$0] = 1; next }
            FNR == 1 || ($2 in seen)
        ' "$TMP_NAMES" \
            "${DESTDIR}/usr/share/shorkhelp/program-names.csv" > "$TMP_CSV"

        cat "$TMP_CSV" > "${DESTDIR}/usr/share/shorkhelp/program-names.csv"
        rm -f "$TMP_NAMES" "$TMP_CSV"
    fi
}

# Copies all licences for included software
# TODO: GRUB, xcalc, xclock, xeyes
copy_licences()
{
    cd "${CURR_DIR}/build"

    if [ "$ID" == "shork-diskette" ]; then
        cp "${CURR_DIR}/sysfiles/diskette/LICENCES.txt" "${DESTDIR}"
        return
    fi

    echo -e "${GREEN}Gathering & copying all needed licences for included software...${RESET}"
    mkdir -p "${DESTDIR}/LICENCES"
    CSV="Name,Type,File"

    if [ -f "../../COPYING" ]; then
        cp "../../COPYING" "${DESTDIR}/LICENCES/shork.txt"
        CSV+="\nSHORK,GNU GPLv3,shork.txt"
    fi

    if [ -f "${CURR_DIR}/build/linux/COPYING" ]; then
        cp "${CURR_DIR}/build/linux/COPYING" "${DESTDIR}/LICENCES/linux.txt"
        CSV+="\nLinux,GNU GPLv2,linux.txt"
    fi

    if [ -f "${CURR_DIR}/build/busybox-$BUSYBOX_VER/LICENSE" ]; then
        cp "${CURR_DIR}/build/busybox-$BUSYBOX_VER/LICENSE" "${DESTDIR}/LICENCES/busybox.txt"
        CSV+="\nBusyBox,GNU GPLv2,busybox.txt"
    fi

    if [ -f "${SYSROOT}/usr/include/sys/queue.h" ]; then
        sed -n '3,/^ \*\/$/p' "${SYSROOT}/usr/include/sys/queue.h" \
            > "${DESTDIR}/LICENCES/bsd-queue.txt"
        CSV+="\nBSD queue.h,BSD 3-Clause,bsd-queue.txt"
    fi

    if $INCLUDE_BIND9_DNSUTILS && 
        [ -f "${CURR_DIR}/build/bind-${BIND9_DNSUTILS_VER}/COPYING" ]; then
        cp "${CURR_DIR}/build/bind-${BIND9_DNSUTILS_VER}/COPYING" \
            "${DESTDIR}/LICENCES/bind9_dnsutils.txt"
        CSV+="\nBIND 9 DNS utilities,MPL 2.0,bind9_dnsutils.txt"
    fi

    if $NEED_BROTLI && 
        [ -f "${CURR_DIR}/build/brotli/LICENSE" ]; then
        cp "${CURR_DIR}/build/brotli/LICENSE" "${DESTDIR}/LICENCES/brotli.txt"
        CSV+="\nBrotli,MIT,brotli.txt"
    fi

    if $INCLUDE_BTRFS_PROGS && 
        [ -f "${CURR_DIR}/build/btrfs-progs-v${BTRFS_PROGS_VER}/COPYING" ]; then
        cp "${CURR_DIR}/build/btrfs-progs-v${BTRFS_PROGS_VER}/COPYING" \
            "${DESTDIR}/LICENCES/btrfs-progs.txt"
        CSV+="\nbtrfs-progs,GNU GPLv2,btrfs-progs.txt"
    fi

    if $INCLUDE_C3270 && 
        [ -f "${CURR_DIR}/build/x3270/LICENSE.md" ]; then
        cp "${CURR_DIR}/build/x3270/LICENSE.md" "${DESTDIR}/LICENCES/c3270.txt"
        CSV+="\nc3270,BSD 3-Clause,c3270.txt"
    fi

    if $INCLUDE_CHRONY &&
        [ -f "${CURR_DIR}/build/chrony-${CHRONY_VER}/COPYING" ]; then
        cp "${CURR_DIR}/build/chrony-${CHRONY_VER}/COPYING" "${DESTDIR}/LICENCES/chrony.txt"
        CSV+="\nchrony,GNU GPLv2,chrony.txt"
    fi

    if $NEED_LIBSOFTFP && 
        [ -f "${CURR_DIR}/build/libsoftfp/llvm-project/LICENSE.TXT" ]; then
        cp "${CURR_DIR}/build/libsoftfp/llvm-project/LICENSE.TXT" "${DESTDIR}/LICENCES/compiler-rt.txt"
        CSV+="\nCompiler-RT,Apache 2.0 w/ LLVM Exceptions,compiler-rt.txt"
    fi

    if $INCLUDE_KEYMAPS &&
        [ -f "${CURR_DIR}/build/kbd/LICENSE" ]; then
        cp "${CURR_DIR}/build/kbd/LICENSE" "${DESTDIR}/LICENCES/kbd.txt"
        CSV+="\nconsole-data & KBD keymaps pack,GNU GPLv2,kbd.txt"
    fi

    if $INCLUDE_CSCOPE && 
        [ -f "${CURR_DIR}/build/cscope-cscope/COPYING" ]; then
        cp "${CURR_DIR}/build/cscope-cscope/COPYING" "${DESTDIR}/LICENCES/cscope.txt"
        CSV+="\nCscope,BSD 3-Clause,cscope.txt"
    fi

    if $INCLUDE_CTRIS && 
        [ -f "${CURR_DIR}/build/CTris/LICENSE" ]; then
        cp "${CURR_DIR}/build/CTris/LICENSE" "${DESTDIR}/LICENCES/ctris.txt"
        CSV+="\nCTris,MIT,ctris.txt"
    fi

    if $NEED_CURL && 
        [ -f "${CURR_DIR}/build/curl-${CURL_VER}/COPYING" ]; then
        cp "${CURR_DIR}/build/curl-${CURL_VER}/COPYING" "${DESTDIR}/LICENCES/curl.txt"
        CSV+="\ncurl,MIT,curl.txt"
    fi

    if $INCLUDE_DIALOG && 
        [ -f "${CURR_DIR}/build/dialog-${DIALOG_VER}/COPYING" ]; then
        cp "${CURR_DIR}/build/dialog-${DIALOG_VER}/COPYING" "${DESTDIR}/LICENCES/dialog.txt"
        CSV+="\ndialog,GNU LGPLv2.1,dialog.txt"
    fi

    if $INCLUDE_DMIDECODE && 
        [ -f "${CURR_DIR}/build/dmidecode-${DMIDECODE_VER}/LICENSE" ]; then
        cp "${CURR_DIR}/build/dmidecode-${DMIDECODE_VER}/LICENSE" \
            "${DESTDIR}/LICENCES/dmidecode.txt"
        CSV+="\ndmidecode,GNU GPLv2,dmidecode.txt"
    fi

    if $INCLUDE_DOSEMU2 && 
        [ -f "${CURR_DIR}/build/dosemu2-dosemu2-${DOSEMU2_VER}/COPYING.DOSEMU" ]; then
        cp "${CURR_DIR}/build/dosemu2-dosemu2-${DOSEMU2_VER}/COPYING.DOSEMU" "${DESTDIR}/LICENCES/dosemu2.txt"
        CSV+="\ndosemu2,GNU GPLv2,dosemu2.txt"
    fi

    if $INCLUDE_DOSFSTOOLS && 
        [ -f "${CURR_DIR}/build/dosfstools/COPYING" ]; then
        cp "${CURR_DIR}/build/dosfstools/COPYING" "${DESTDIR}/LICENCES/dosfstools.txt"
        CSV+="\ndosfstools,GNU GPLv3,dosfstools.txt"
    fi

    if $INCLUDE_DROPBEAR && 
        [ -f "${CURR_DIR}/build/dropbear/LICENSE" ]; then
        cp "${CURR_DIR}/build/dropbear/LICENSE" "${DESTDIR}/LICENCES/dropbear.txt"
        CSV+="\nDropbear,MIT + BSD 2-Clause,dropbear.txt"
    fi

    if $INCLUDE_E2FSPROGS && 
        [ -f "${CURR_DIR}/build/e2fsprogs-$E2FSPROGS_VER/NOTICE" ]; then
        cp "${CURR_DIR}/build/e2fsprogs-$E2FSPROGS_VER/NOTICE" "${DESTDIR}/LICENCES/e2fsprogs.txt"
        CSV+="\ne2fsprogs,GNU GPLv2 & LGPLv2,e2fsprogs.txt"
    fi

    if $INCLUDE_EXFATPROGS && 
        [ -f "${CURR_DIR}/build/exfatprogs/COPYING" ]; then
        cp "${CURR_DIR}/build/exfatprogs/COPYING" \
            "${DESTDIR}/LICENCES/exfatprogs.txt"
        CSV+="\nexfatprogs,GNU GPLv2,exfatprogs.txt"
    fi

    if [[ "$ID" == "shork-"*86 ]] &&
       $FIX_EXTLINUX &&
        [ -f "${CURR_DIR}/build/syslinux/COPYING" ]; then
        cp "${CURR_DIR}/build/syslinux/COPYING" "${DESTDIR}/LICENCES/extlinux.txt"
        CSV+="\nEXTLINUX,GNU GPLv2,extlinux.txt"
    fi

    if $INCLUDE_FDUTILS &&
        [ -f "${CURR_DIR}/build/fdutils-${FDUTILS_VER}/COPYING" ]; then
        cp "${CURR_DIR}/build/fdutils-${FDUTILS_VER}/COPYING" \
            "${DESTDIR}/LICENCES/fdutils.txt"
        CSV+="\nfdutils,GNU GPLv2,fdutils.txt"
    fi

    if $INCLUDE_FILE && 
        [ -f "${CURR_DIR}/build/file/COPYING" ]; then
        cp "${CURR_DIR}/build/file/COPYING" "${DESTDIR}/LICENCES/file.txt"
        CSV+="\nfile,BSD 2-Clause,file.txt"
    fi

    if $INCLUDE_FREEDOS; then
        wget_download "${DESTDIR}/LICENCES/freedos.txt" \
            "https://raw.githubusercontent.com/FDOS/kernel/refs/heads/master/COPYING"
        CSV+="\nFreeDOS,GNU GPLv2,freedos.txt"
    fi

    if $INCLUDE_GCC &&
        [ -f "../../COPYING" ]; then
        cp "../../COPYING" "${DESTDIR}/LICENCES/gcc.txt"
        wget_download "${DESTDIR}/LICENCES/gcc-exception.txt" \
            "https://raw.githubusercontent.com/gcc-mirror/gcc/master/COPYING.RUNTIME"
        CSV+="\nGCC,GNU GPLv3,gcc.txt"
        CSV+="\nGCC Runtime,GCC Runtime Library Exception,gcc-exception.txt"
    fi

    if $INCLUDE_GIT && 
        [ -f "${CURR_DIR}/build/git/COPYING" ]; then
        cp "${CURR_DIR}/build/git/COPYING" "${DESTDIR}/LICENCES/git.txt"
        CSV+="\nGit,GNU GPLv2,git.txt"
    fi

    if $NEED_GLIB && 
        [ -f "${CURR_DIR}/build/glib-${GLIB_VER}/COPYING" ]; then
        cp "${CURR_DIR}/build/glib-${GLIB_VER}/COPYING" "${DESTDIR}/LICENCES/glib.txt"
        CSV+="\nGLib,GNU LGPLv2.1,glib.txt"
    fi

    if $INCLUDE_AUTOCONF && 
        [ -f "${CURR_DIR}/build/autoconf-${AUTOCONF_VER}/COPYING" ]; then
        cp "${CURR_DIR}/build/autoconf-${AUTOCONF_VER}/COPYING" "${DESTDIR}/LICENCES/autoconf.txt"
        CSV+="\nGNU Autoconf,GNU GPLv2,autoconf.txt"
    fi

    if $INCLUDE_AUTOMAKE && 
        [ -f "${CURR_DIR}/build/automake-${AUTOMAKE_VER}/COPYING" ]; then
        cp "${CURR_DIR}/build/automake-${AUTOMAKE_VER}/COPYING" "${DESTDIR}/LICENCES/automake.txt"
        CSV+="\nGNU Automake,GNU GPLv2,automake.txt"
    fi

    if $INCLUDE_INDENT && 
        [ -f "${CURR_DIR}/build/indent-${INDENT_VER}/COPYING" ]; then
        cp "${CURR_DIR}/build/indent-${INDENT_VER}/COPYING" "${DESTDIR}/LICENCES/indent.txt"
        CSV+="\nGNU Indent,GNU GPLv3,indent.txt"
    fi

    if $NEED_LIBTASN1 && 
        [ -f "${CURR_DIR}/build/libtasn1-${LIBTASN1_VER}/COPYING" ]; then
        cp "${CURR_DIR}/build/libtasn1-${LIBTASN1_VER}/COPYING" "${DESTDIR}/LICENCES/libtasn1.txt"
        CSV+="\nGNU Libtasn1,GNU GPLv3,libtasn1.txt"
    fi

    if $INCLUDE_LIBTOOL && 
        [ -f "${CURR_DIR}/build/libtool-${LIBTOOL_VER}/COPYING" ]; then
        cp "${CURR_DIR}/build/libtool-${LIBTOOL_VER}/COPYING" "${DESTDIR}/LICENCES/libtool.txt"
        CSV+="\nGNU Libtool,GNU GPLv2,libtool.txt"
    fi

    if $NEED_LIBUNISTRING && 
        [ -f "${CURR_DIR}/build/libunistring-${LIBUNISTRING_VER}/COPYING" ]; then
        cp "${CURR_DIR}/build/libunistring-${LIBUNISTRING_VER}/COPYING" "${DESTDIR}/LICENCES/libunistring.txt"
        CSV+="\nGNU libunistring,GNU GPLv3,libunistring.txt"
    fi

    if $INCLUDE_M4 && 
        [ -f "${CURR_DIR}/build/m4-${M4_VER}/COPYING" ]; then
        cp "${CURR_DIR}/build/m4-${M4_VER}/COPYING" "${DESTDIR}/LICENCES/m4.txt"
        CSV+="\nGNU m4,GNU GPLv3,m4.txt"
    fi

    if $INCLUDE_MAKE && 
        [ -f "${CURR_DIR}/build/make-${MAKE_VER}/COPYING" ]; then
        cp "${CURR_DIR}/build/make-${MAKE_VER}/COPYING" "${DESTDIR}/LICENCES/make.txt"
        CSV+="\nGNU Make,GNU GPLv3,make.txt"
    fi

    if $INCLUDE_MIDNIGHT_CMDR &&
        [ -f "${CURR_DIR}/build/mc/doc/COPYING" ]; then
        cp "${CURR_DIR}/build/mc/doc/COPYING" "${DESTDIR}/LICENCES/mc.txt"
        CSV+="\nGNU Midnight Commander,GNU GPLv3,mc.txt"
    fi

    if $NEED_GMP &&
        [ -f "${CURR_DIR}/build/gmp-${GMP_VER}/COPYING" ]; then
        cp "${CURR_DIR}/build/gmp-${GMP_VER}/COPYING" "${DESTDIR}/LICENCES/gmp.txt"
        CSV+="\nGNU MP,GNU GPLv3,gmp.txt"
    fi

    if $INCLUDE_MTOOLS && 
        [ -f "${CURR_DIR}/build/mtools-${MTOOLS_VER}/COPYING" ]; then
        cp "${CURR_DIR}/build/mtools-${MTOOLS_VER}/COPYING" \
            "${DESTDIR}/LICENCES/mtools.txt"
        CSV+="\nGNU Mtools,GNU GPLv3,mtools.txt"
    fi

    if $INCLUDE_NANO &&
        [ -f "${CURR_DIR}/build/nano-$NANO_VER/COPYING" ]; then
        cp "${CURR_DIR}/build/nano-$NANO_VER/COPYING" "${DESTDIR}/LICENCES/nano.txt"
        CSV+="\nGNU nano,GNU GPLv3,nano.txt"
    fi

    if $NEED_NETTLE && 
        [ -f "${CURR_DIR}/build/nettle-$NETTLE_VER/COPYINGv2" ]; then
        cp "${CURR_DIR}/build/nettle-$NETTLE_VER/COPYINGv2" "${DESTDIR}/LICENCES/nettle.txt"
        CSV+="\nGNU Nettle,GNU GPLv2,nettle.txt"
    fi

    if $INCLUDE_GNUPG && 
        [ -f "${CURR_DIR}/build/gnupg-$GNUPG_VER/COPYING" ]; then
        cp "${CURR_DIR}/build/gnupg-$GNUPG_VER/COPYING" "${DESTDIR}/LICENCES/gnupg.txt"
        CSV+="\nGnuPG & pinentry,GNU GPLv3,gnupg.txt"
    fi

    if $NEED_GNUTLS && 
        [ -f "${CURR_DIR}/build/gnutls-$GNUTLS_VER/COPYING.LESSERv2" ]; then
        cp "${CURR_DIR}/build/gnutls-$GNUTLS_VER/COPYING.LESSERv2" "${DESTDIR}/LICENCES/gnutls.txt"
        CSV+="\nGnuTLS,GNU LGPLv2.1,gnutls.txt"
    fi

    if $INCLUDE_GPM && 
        [ -f "${CURR_DIR}/build/gpm/COPYING" ]; then
        cp "${CURR_DIR}/build/gpm/COPYING" "${DESTDIR}/LICENCES/gpm.txt"
        CSV+="\ngpm,GNU GPLv2,gpm.txt"
    fi

    if $INCLUDE_GPTFDISK &&
        [ -f "${CURR_DIR}/build/gptfdisk-${GPTFDISK_VER}/COPYING" ]; then
        cp "${CURR_DIR}/build/gptfdisk-${GPTFDISK_VER}/COPYING" \
            "${DESTDIR}/LICENCES/gptfdisk.txt"
        CSV+="\nGPT fdisk,GNU GPLv2,gptfdisk.txt"
    fi

    if $INCLUDE_HDPARM && 
        [ -f "${CURR_DIR}/build/hdparm-${HDPARM_VER}/LICENSE.TXT" ]; then
        cp "${CURR_DIR}/build/hdparm-${HDPARM_VER}/LICENSE.TXT" \
            "${DESTDIR}/LICENCES/hdparm.txt"
        CSV+="\nhdparm,BSD-style,hdparm.txt"
    fi

    if $INCLUDE_HTOP && 
        [ -f "${CURR_DIR}/build/htop/COPYING" ]; then
        cp "${CURR_DIR}/build/htop/COPYING" "${DESTDIR}/LICENCES/htop.txt"
        CSV+="\nhtop,GNU GPLv2,htop.txt"
    fi

    if [ -f "${DESTDIR}/usr/share/fonts/opentype/ibm-plex-mono/IBMPlexMono-Regular.otf" ] && 
        [ -f "${CURR_DIR}/build/plex/LICENSE.txt" ]; then
        cp "${CURR_DIR}/build/plex/LICENSE.txt" "${DESTDIR}/LICENCES/ibm-plex.txt"
        CSV+="\nIBM Plex,SIL OFL 1.1,ibm-plex.txt"
    fi

    if $INCLUDE_CON_FONTS && 
        [ -f "${CURR_DIR}/build/IBM3161-font/LICENSE.txt" ]; then
        cp "${CURR_DIR}/build/IBM3161-font/LICENSE.txt" "${DESTDIR}/LICENCES/ibm3161-font.txt"
        CSV+="\nIBM3161-font,GNU Unifont GPLv2,ibm3161-font.txt"
    fi

    if $INCLUDE_CON_FONTS && 
        [ -f "${CURR_DIR}/build/Inconsolata-psf/OFL.txt" ]; then
        cp "${CURR_DIR}/build/Inconsolata-psf/OFL.txt" "${DESTDIR}/LICENCES/inconsolata.txt"
        CSV+="\nInconsolata,SIL OFL 1.1,inconsolata.txt"
    fi

    if $NEED_INIH && 
        [ -f "${CURR_DIR}/build/inih/LICENSE.txt" ]; then
        cp "${CURR_DIR}/build/inih/LICENSE.txt" \
            "${DESTDIR}/LICENCES/inih.txt"
        CSV+="\ninih,BSD 3-Clause,inih.txt"
    fi

    if $INCLUDE_ISAPNPTOOLS &&
        [ -f "${CURR_DIR}/build/isapnptools/COPYING" ]; then
        cp "${CURR_DIR}/build/isapnptools/COPYING" \
            "${DESTDIR}/LICENCES/isapnptools.txt"
        CSV+="\nisapnptools,GNU GPLv2,isapnptools.txt"
    fi

    if [ "$ID" == "shork-disc" ] &&
       $FIX_EXTLINUX &&
        [ -f "${CURR_DIR}/build/syslinux/COPYING" ]; then
        cp "${CURR_DIR}/build/syslinux/COPYING" "${DESTDIR}/LICENCES/isolinux.txt"
        CSV+="\nISOLINUX,GNU GPLv2,isolinux.txt"
    fi

    if $INCLUDE_JOE &&
        [ -f "${CURR_DIR}/build/joe/COPYING" ]; then
        cp "${CURR_DIR}/build/joe/COPYING" "${DESTDIR}/LICENCES/joe.txt"
        CSV+="\nJoe's Own Editor,GNU GPLv2,joe.txt"
    fi

    if $INCLUDE_JQ &&
        [ -f "${CURR_DIR}/build/jq/COPYING" ]; then
        cp "${CURR_DIR}/build/jq/COPYING" "${DESTDIR}/LICENCES/jq.txt"
        CSV+="\njq,MIT + CC BY 3.0 + ICU,jq.txt"
    fi

    if [ -f "${DESTDIR}/usr/local/bin/lapifetch" ] && 
        [ -f "${CURR_DIR}/build/lapifetch/LICENSE" ]; then
        cp "${CURR_DIR}/build/lapifetch/LICENSE" "${DESTDIR}/LICENCES/lapifetch.txt"
        CSV+="\nlapitfetch,MIT,lapifetch.txt"
    fi

    if $NEED_LIBASSUAN && 
        [ -f "${CURR_DIR}/build/libassuan-${LIBASSUAN_VER}/COPYING" ]; then
        cp "${CURR_DIR}/build/libassuan-${LIBASSUAN_VER}/COPYING" "${DESTDIR}/LICENCES/libassuan.txt"
        CSV+="\nlibassuan,GNU GPLv3,libassuan.txt"
    fi

    if $NEED_LIBAO && 
        [ -f "${CURR_DIR}/build/libao/COPYING" ]; then
        cp "${CURR_DIR}/build/libao/COPYING" "${DESTDIR}/LICENCES/libao.txt"
        CSV+="\nlibao,GNU GPLv2,libao.txt"
    fi

    if $NEED_LIBB64 && 
        [ -f "${CURR_DIR}/build/libb64/LICENSE.md" ]; then
        cp "${CURR_DIR}/build/libb64/LICENSE.md" \
            "${DESTDIR}/LICENCES/libb64.txt"
        CSV+="\nlibb64,public domain,libb64.txt"
    fi

    if $NEED_LIBBLKID && 
        [ -f "${CURR_DIR}/build/libblkid/util-linux/COPYING" ]; then
        cp "${CURR_DIR}/build/libblkid/util-linux/COPYING" \
            "${DESTDIR}/LICENCES/libblkid.txt"
        CSV+="\nlibblkid,GNU LGPLv2.1,libblkid.txt"
    fi

    if [ "$INCLUDE_E2FSPROGS" = true -o "$NEED_LIBEXT2FS_LIBCOM_ERR" = true ] &&
        [ -f "${CURR_DIR}/build/e2fsprogs-$E2FSPROGS_VER/lib/et/com_err.c" ]; then
        sed -n '/^ \* Copyright/,/warranty\.$/p' \
            "${CURR_DIR}/build/e2fsprogs-$E2FSPROGS_VER/lib/et/com_err.c" | \
            sed 's/^ \* \{0,1\}//' > "${DESTDIR}/LICENCES/libcom_err.txt"
        CSV+="\nlibcom_err,MIT SIPB,libcom_err.txt"
    fi

    if $NEED_LIBEDIT && 
        [ -f "${CURR_DIR}/build/libedit-${LIBEDIT_VER}/COPYING" ]; then
        cp "${CURR_DIR}/build/libedit-${LIBEDIT_VER}/COPYING" \
            "${DESTDIR}/LICENCES/libedit.txt"
        CSV+="\nlibedit,BSD 3-Clause,libedit.txt"
    fi

    if $NEED_LIBEVENT && 
        [ -f "${CURR_DIR}/build/libevent/LICENSE" ]; then
        cp "${CURR_DIR}/build/libevent/LICENSE" "${DESTDIR}/LICENCES/libevent.txt"
        CSV+="\nlibevent,BSD 3-Clause,libevent.txt"
    fi

    if $NEED_LIBEXT2FS_LIBCOM_ERR; then
        wget_download "${DESTDIR}/LICENCES/libext2fs.txt" \
            "https://www.gnu.org/licenses/old-licenses/lgpl-2.0.txt" \
            "https://raw.githubusercontent.com/spdx/license-list-data/refs/heads/main/text/LGPL-2.0-only.txt"
        CSV+="\nlibext2fs,GNU LGPLv2,libext2fs.txt"
    fi

    if $NEED_LIBFFI && 
        [ -f "${CURR_DIR}/build/libffi/LICENSE" ]; then
        cp "${CURR_DIR}/build/libffi/LICENSE" "${DESTDIR}/LICENCES/libffi.txt"
        CSV+="\nlibffi,MIT,libffi.txt"
    fi

    if $NEED_LIBGCRYPT && 
        [ -f "${CURR_DIR}/build/libgcrypt-${LIBGCRYPT_VER}/COPYING" ]; then
        cp "${CURR_DIR}/build/libgcrypt-${LIBGCRYPT_VER}/COPYING" "${DESTDIR}/LICENCES/libgcrypt.txt"
        CSV+="\nlibgcrypt,GNU GPLv3,libgcrypt.txt"
    fi

    if $NEED_LIBGPG_ERROR && 
        [ -f "${CURR_DIR}/build/libgpg-error-${LIBGPG_ERROR_VER}/COPYING" ]; then
        cp "${CURR_DIR}/build/libgpg-error-${LIBGPG_ERROR_VER}/COPYING" "${DESTDIR}/LICENCES/libgpg-error.txt"
        CSV+="\nlibgpg-error,GNU GPLv3,libgpg-error.txt"
    fi

    if $NEED_LIBID3TAG && 
        [ -f "${CURR_DIR}/build/libid3tag/COPYING" ]; then
        cp "${CURR_DIR}/build/libid3tag/COPYING" "${DESTDIR}/LICENCES/libid3tag.txt"
        CSV+="\nlibid3tag,GNU GPLv2,libid3tag.txt"
    fi

    if $NEED_LIBIDN2 && 
        [ -f "${CURR_DIR}/build/libidn2-${LIBIDN2_VER}/COPYING" ]; then
        cp "${CURR_DIR}/build/libidn2-${LIBIDN2_VER}/COPYING" "${DESTDIR}/LICENCES/libidn2.txt"
        CSV+="\nlibidn2,GNU GPLv3,libidn2.txt"
    fi

    if $NEED_LIBKSBA && 
        [ -f "${CURR_DIR}/build/libksba-${LIBKSBA_VER}/COPYING" ]; then
        cp "${CURR_DIR}/build/libksba-${LIBKSBA_VER}/COPYING" "${DESTDIR}/LICENCES/libksba.txt"
        CSV+="\nlibksba,GNU GPLv3,libksba.txt"
    fi

    if $NEED_LIBMAD && 
        [ -f "${CURR_DIR}/build/libmad/COPYING" ]; then
        cp "${CURR_DIR}/build/libmad/COPYING" "${DESTDIR}/LICENCES/libmad.txt"
        CSV+="\nlibmad,GNU GPLv2,libmad.txt"
    fi

    if $NEED_LIBPCAP && 
        [ -f "${CURR_DIR}/build/libpcap-${LIBPCAP_VER}/LICENSE" ]; then
        cp "${CURR_DIR}/build/libpcap-${LIBPCAP_VER}/LICENSE" "${DESTDIR}/LICENCES/libpcap.txt"
        CSV+="\nlibpcap,BSD 3-Clause,libpcap.txt"
    fi

    if $NEED_LIBPOPT && 
        [ -f "${CURR_DIR}/build/popt-popt-${LIBPOPT_VER}-release/COPYING" ]; then
        cp "${CURR_DIR}/build/popt-popt-${LIBPOPT_VER}-release/COPYING" \
            "${DESTDIR}/LICENCES/libpopt.txt"
        CSV+="\nlibpopt,MIT,libpopt.txt"
    fi

    if $NEED_LIBSMI && 
        [ -f "${CURR_DIR}/build/libsmi/COPYING" ]; then
        cp "${CURR_DIR}/build/libsmi/COPYING" "${DESTDIR}/LICENCES/libsmi.txt"
        CSV+="\nlibsmi,BSD-like + Beerware,libsmi.txt"
    fi

    if $INCLUDE_E2FSPROGS &&
        [ -f "${CURR_DIR}/build/e2fsprogs-$E2FSPROGS_VER/lib/ss/data.c" ]; then
        sed -n '/^ \* Copyright/,/warranty\.$/p' "${CURR_DIR}/build/e2fsprogs-$E2FSPROGS_VER/lib/ss/data.c" | sed 's/^ \* \{0,1\}//' > "${DESTDIR}/LICENCES/libss.txt"
        CSV+="\nlibss,MIT SIPB,libss.txt"
    fi

    if $NEED_LIBSSH2 && 
        [ -f "${CURR_DIR}/build/libssh2/COPYING" ]; then
        cp "${CURR_DIR}/build/libssh2/COPYING" "${DESTDIR}/LICENCES/libssh2.txt"
        CSV+="\nlibssh2,BSD 3-Clause,libssh2.txt"
    fi

    if $NEED_LIBSYSFS && 
        [ -f "${CURR_DIR}/build/sysfsutils/lib/LGPL" ]; then
        cp "${CURR_DIR}/build/sysfsutils/lib/LGPL" "${DESTDIR}/LICENCES/libsysfs.txt"
        CSV+="\nlibsysfs,GNU LGPLv2.1,libsysfs.txt"
    fi

    if $NEED_LIBURCU && 
        [ -f "${CURR_DIR}/build/userspace-rcu/LICENSES/LGPL-2.1-or-later.txt" ]; then
        cp "${CURR_DIR}/build/userspace-rcu/LICENSES/LGPL-2.1-or-later.txt" "${DESTDIR}/LICENCES/liburcu.txt"
        CSV+="\nliburcu,GNU LGPLv2.1,liburcu.txt"
    fi

    if $INCLUDE_E2FSPROGS &&
        [ -f "${CURR_DIR}/build/e2fsprogs-$E2FSPROGS_VER/lib/uuid/COPYING" ]; then
        cp "${CURR_DIR}/build/e2fsprogs-$E2FSPROGS_VER/lib/uuid/COPYING" \
            "${DESTDIR}/LICENCES/libuuid.txt"
        CSV+="\nlibuuid,BSD 3-Clause,libuuid.txt"
    elif $NEED_LIBUUID &&
        [ -f "${CURR_DIR}/build/libuuid/util-linux/Documentation/licenses/COPYING.BSD-3-Clause" ]; then
        cp "${CURR_DIR}/build/libuuid/util-linux/Documentation/licenses/COPYING.BSD-3-Clause" \
            "${DESTDIR}/LICENCES/libuuid.txt"
        CSV+="\nlibuuid,BSD 3-Clause,libuuid.txt"
    fi

    if $NEED_LIBUV && 
        [ -f "${CURR_DIR}/build/libuv/LICENSE" ]; then
        cp "${CURR_DIR}/build/libuv/LICENSE" "${DESTDIR}/LICENCES/libuv.txt"
        CSV+="\nlibuv,MIT,libuv.txt"
    fi

    if $NEED_LIBXLSXWRITER && 
        [ -f "${CURR_DIR}/build/libxlsxwriter/License.txt" ]; then
        cp "${CURR_DIR}/build/libxlsxwriter/License.txt" "${DESTDIR}/LICENCES/libxlsxwriter.txt"
        CSV+="\nlibxlsxwriter,BSD 2-Clause,libxlsxwriter.txt"
    fi

    if $NEED_LIBXML2 && 
        [ -f "${CURR_DIR}/build/libxml2/Copyright" ]; then
        cp "${CURR_DIR}/build/libxml2/Copyright" "${DESTDIR}/LICENCES/libxml2.txt"
        CSV+="\nlibxml2,MIT,libxml2.txt"
    fi

    if $NEED_LIBZIP && 
        [ -f "${CURR_DIR}/build/libzip/LICENSE" ]; then
        cp "${CURR_DIR}/build/libzip/LICENSE" "${DESTDIR}/LICENCES/libzip.txt"
        CSV+="\nlibzip,BSD 3-Clause,libzip.txt"
    fi

    if $INCLUDE_LSB_RELEASE_MIN && 
        [ -f "${CURR_DIR}/build/lsb-release-minimal/LICENSE.txt" ]; then
        cp "${CURR_DIR}/build/lsb-release-minimal/LICENSE.txt" "${DESTDIR}/LICENCES/lsb-release-minimal.txt"
        CSV+="\nlsb-release-minimal,ISC,lsb-release-minimal.txt"
    fi

    if $INCLUDE_LSHW && 
        [ -f "${CURR_DIR}/build/lshw/COPYING" ]; then
        cp "${CURR_DIR}/build/lshw/COPYING" "${DESTDIR}/LICENCES/lshw.txt"
        CSV+="\nlshw,GNU GPLv2,lshw.txt"
    fi

    if $INCLUDE_LUA && 
        [ -f "${CURR_DIR}/build/lua/lua.h" ]; then
        sed -n '/^\* Copyright/,/^\* SOFTWARE/p' "${CURR_DIR}/build/lua/lua.h" | sed 's/^\* \{0,1\}//' > "${DESTDIR}/LICENCES/lua.txt"
        CSV+="\nLua,MIT,lua.txt"
    fi

    if $INCLUDE_LYNX && 
        [ -f "${CURR_DIR}/build/lynx-snapshots/COPYING" ]; then
        cp "${CURR_DIR}/build/lynx-snapshots/COPYING" "${DESTDIR}/LICENCES/lynx.txt"
        CSV+="\nLynx,GNU GPLv2,lynx.txt"
    fi

    if [ -f "${DESTDIR}/usr/local/musl/lib/libc.so" ] &&
        [ -f "${CURR_DIR}/build/musl-$MUSL_VER/COPYRIGHT" ]; then
        cp "${CURR_DIR}/build/musl-$MUSL_VER/COPYRIGHT" "${DESTDIR}/LICENCES/musl.txt"
        CSV+="\nmusl,MIT,musl.txt"
    elif $INCLUDE_GCC; then
        wget_download "${DESTDIR}/LICENCES/musl.txt" \
            "https://git.musl-libc.org/cgit/musl/plain/COPYRIGHT"
        CSV+="\nmusl,MIT,musl.txt"
    fi

    if $INCLUDE_MEMTESTER && 
        [ -f "${CURR_DIR}/build/memtester-${MEMTESTER_VER}/COPYING" ]; then
        cp "${CURR_DIR}/build/memtester-${MEMTESTER_VER}/COPYING" "${DESTDIR}/LICENCES/memtester.txt"
        CSV+="\nmemtester,GNU GPLv2,memtester.txt"
    fi

    if $INCLUDE_MG && 
        [ -f "${CURR_DIR}/build/mg/UNLICENSE" ]; then
        cp "${CURR_DIR}/build/mg/UNLICENSE" "${DESTDIR}/LICENCES/mg.txt"
        CSV+="\nMg,unlicense,mg.txt"
    fi

    if $INCLUDE_MICROPYTHON && 
        [ -f "${CURR_DIR}/build/micropython/LICENSE" ]; then
        cp "${CURR_DIR}/build/micropython/LICENSE" "${DESTDIR}/LICENCES/micropython.txt"
        CSV+="\nMicroPython,MIT,micropython.txt"
    fi

    if $INCLUDE_MPG321 && 
        [ -f "${CURR_DIR}/build/mpg321/COPYING" ]; then
        cp "${CURR_DIR}/build/mpg321/COPYING" "${DESTDIR}/LICENCES/mpg321.txt"
        CSV+="\nmpg321,GNU GPLv2,mpg321.txt"
    fi

    if $INCLUDE_MT_ST && 
        [ -f "${CURR_DIR}/build/mt-st/COPYING" ]; then
        cp "${CURR_DIR}/build/mt-st/COPYING" "${DESTDIR}/LICENCES/mt-st.txt"
        CSV+="\nmt-st,GNU GPLv2,mt-st.txt"
    fi

    if $INCLUDE_NASM && 
        [ -f "${CURR_DIR}/build/nasm/LICENSE" ]; then
        cp "${CURR_DIR}/build/nasm/LICENSE" "${DESTDIR}/LICENCES/nasm.txt"
        CSV+="\nNASM,BSD 2-Clause,nasm.txt"
    fi

    if $INCLUDE_NCDU && 
        [ -f "${CURR_DIR}/build/ncdu-$NCDU_VER/COPYING" ]; then
        cp "${CURR_DIR}/build/ncdu-$NCDU_VER/COPYING" "${DESTDIR}/LICENCES/ncdu.txt"
        CSV+="\nNcdu,MIT,ncdu.txt"
    fi

    if $INCLUDE_NETHACK && 
        [ -f "${CURR_DIR}/build/NetHack/dat/license" ]; then
        cp "${CURR_DIR}/build/NetHack/dat/license" "${DESTDIR}/LICENCES/nethack.txt"
        CSV+="\nNetHack,NetHack GPL,nethack.txt"
    fi

    if $INCLUDE_NBSDGAMES && 
        [ -f "${CURR_DIR}/build/nbsdgames/LICENSE" ]; then
        cp "${CURR_DIR}/build/nbsdgames/LICENSE" "${DESTDIR}/LICENCES/nbsdgames.txt"
        CSV+="\nNew BSD Games,CC0 1.0 Universal,nbsdgames.txt"
    fi

    if [ -f "${PREFIX}/lib/libncursesw.a" ] && 
        [ -f "${CURR_DIR}/build/ncurses-${NCURSES_VER}/COPYING" ]; then
        cp "${CURR_DIR}/build/ncurses-${NCURSES_VER}/COPYING" "${DESTDIR}/LICENCES/ncurses.txt"
        CSV+="\nncurses,MIT,ncurses.txt"
    fi

    if [ -f "${DESTDIR}/usr/bin/nedit" ] && 
        [ -f "${CURR_DIR}/build/nedit/COPYRIGHT" ]; then
        cp "${CURR_DIR}/build/nedit/COPYRIGHT" "${DESTDIR}/LICENCES/nedit.txt"
        CSV+="\nNEdit,GNU GPLv2,nedit.txt"
    fi

    if $NEED_NPTH && 
        [ -f "${CURR_DIR}/build/npth-${NPTH_VER}/COPYING.LIB" ]; then
        cp "${CURR_DIR}/build/npth-${NPTH_VER}/COPYING.LIB" "${DESTDIR}/LICENCES/npth.txt"
        CSV+="\nnPth,GNU LGPLv2.1,npth.txt"
    fi

    if $INCLUDE_NTFSPROGS_PLUS && 
        [ -f "${CURR_DIR}/build/ntfsprogs-plus/COPYING" ]; then
        cp "${CURR_DIR}/build/ntfsprogs-plus/COPYING" \
            "${DESTDIR}/LICENCES/ntfsprogs-plus.txt"
        CSV+="\nntfsprogs-plus,GNU GPLv2,ntfsprogs-plus.txt"
    fi

    if [ -f "${DESTDIR}/usr/bin/oneko" ]; then
        echo "Public domain" | tee "${DESTDIR}/LICENCES/oneko.txt" > /dev/null
        CSV+="\noneko,public domain,oneko.txt"
    fi

    if $NEED_CURL || $NEED_OPENSSL && 
        [ -f "${CURR_DIR}/build/openssl/LICENSE.txt" ]; then
        cp "${CURR_DIR}/build/openssl/LICENSE.txt" "${DESTDIR}/LICENCES/openssl.txt"
        CSV+="\nOpenSSL,Apache 2.0,openssl.txt"
    fi

    if $INCLUDE_PATCHELF && 
        [ -f "${CURR_DIR}/build/patchelf-$PATCHELF_VER/COPYING" ]; then
        cp "${CURR_DIR}/build/patchelf-$PATCHELF_VER/COPYING" "${DESTDIR}/LICENCES/patchelf.txt"
        CSV+="\nPatchELF,GNU GPLv3,patchelf.txt"
    fi

    if $INCLUDE_PCI_IDS && 
        [ -f "../../COPYING" ]; then
        {
            printf "The pci.ids file is distributed with SHORK under the GNU General Public License\nv3. The PCI ID database is a compilation of factual data, and as such the\ncopyright only covers the aggregation and formatting. The copyright is held by\nMartin Mares and Albert Pool.\n\n--------------------------------------------------------------------------------\n\n"
            cat "../../COPYING"
        } > "${DESTDIR}/LICENCES/pci-ids.txt"
        CSV+="\npci.ids,GNU GPLv3,pci-ids.txt"
    fi

    if $INCLUDE_PCIUTILS &&
        [ -f "${CURR_DIR}/build/pciutils/COPYING" ]; then
        cp "${CURR_DIR}/build/pciutils/COPYING" \
            "${DESTDIR}/LICENCES/pciutils.txt"
        CSV+="\npciutils,GNU GPLv2,pciutils.txt"
    fi

    if $INCLUDE_PCMCIAUTILS &&
        [ -f "${CURR_DIR}/build/pcmciautils-${PCMCIAUTILS_VER}/COPYING" ]; then
        cp "${CURR_DIR}/build/pcmciautils-${PCMCIAUTILS_VER}/COPYING" \
            "${DESTDIR}/LICENCES/pcmciautils.txt"
        CSV+="\npcmciautils,GNU GPLv2,pcmciautils.txt"
    fi

    if $INCLUDE_PERL && 
        [ -f "${CURR_DIR}/build/perl-${PERL_VER}/Copying" ]; then
        cp "${CURR_DIR}/build/perl-${PERL_VER}/Copying" "${DESTDIR}/LICENCES/perl.txt"
        CSV+="\nPerl & perl-cross,GNU GPLv1,perl.txt"
    fi

    if $NEED_SLANG && 
        [ -f "${CURR_DIR}/build/slang-${SLANG_VER}/COPYING" ]; then
        cp "${CURR_DIR}/build/slang-${SLANG_VER}/COPYING" \
            "${DESTDIR}/LICENCES/slang.txt"
        CSV+="\nS-Lang,GNU GPLv2,slang.txt"
    fi

    if $INCLUDE_SC_IM && \
        [ -f "${CURR_DIR}/build/sc-im/LICENSE" ]; then
        cp "${CURR_DIR}/build/sc-im/LICENSE" "${DESTDIR}/LICENCES/sc-im.txt"
        CSV+="\nsc-im,BSD 4-Clause,sc-im.txt"
    fi

    if $INCLUDE_SDPARM && 
        [ -f "${CURR_DIR}/build/sdparm-${SDPARM_VER}/COPYING" ]; then
        cp "${CURR_DIR}/build/sdparm-${SDPARM_VER}/COPYING" \
            "${DESTDIR}/LICENCES/sdparm.txt"
        CSV+="\nsdparm,BSD 3-Clause,sdparm.txt"
    fi

    if $INCLUDE_SETSERIAL; then
        wget_download "${DESTDIR}/LICENCES/setserial.txt" \
            "https://www.gnu.org/licenses/old-licenses/gpl-2.0.txt" \
            "https://raw.githubusercontent.com/spdx/license-list-data/main/text/GPL-2.0-only.txt"
        CSV+="\nsetserial,GNU GPLv2,setserial.txt"
    fi

    if $INCLUDE_SHORKTAINMENT &&
        [ -f "${CURR_DIR}/build/shorkmines/LICENSE" ]; then
        cp "${CURR_DIR}/build/shorkmines/LICENSE" "${DESTDIR}/LICENCES/shorkmines.txt"
        CSV+="\nSHORKMINES,MIT,shorkmines.txt"
    fi

    if [ -f "${DESTDIR}/usr/bin/st" ] && 
        [ -f "${CURR_DIR}/build/st/LICENSE" ]; then
        cp "${CURR_DIR}/build/st/LICENSE" "${DESTDIR}/LICENCES/st.txt"
        CSV+="\nst,MIT,st.txt"
    fi

    if $INCLUDE_STRACE && 
        [ -f "${CURR_DIR}/build/strace/COPYING" ]; then
        cp "${CURR_DIR}/build/strace/COPYING" "${DESTDIR}/LICENCES/strace.txt"
        CSV+="\nstrace,GNU LGPLv2.1,strace.txt"
    fi

    if $INCLUDE_SUDO && 
        [ -f "${CURR_DIR}/build/sudo-$SUDO_VER/LICENSE.md" ]; then
        cp "${CURR_DIR}/build/sudo-$SUDO_VER/LICENSE.md" "${DESTDIR}/LICENCES/sudo.txt"
        CSV+="\nsudo,ISC + BSD 2-Clause + BSD 3-Clause + zlib,sudo.txt"
    fi

    if $INCLUDE_SYSFSUTILS && 
        [ -f "${CURR_DIR}/build/sysfsutils/cmd/GPL" ]; then
        cp "${CURR_DIR}/build/sysfsutils/cmd/GPL" "${DESTDIR}/LICENCES/sysfsutils.txt"
        CSV+="\nsysfsutils,GNU GPLv2,sysfsutils.txt"
    fi

    if $INCLUDE_TCPDUMP && 
        [ -f "${CURR_DIR}/build/tcpdump-${TCPDUMP_VER}/LICENSE" ]; then
        cp "${CURR_DIR}/build/tcpdump-${TCPDUMP_VER}/LICENSE" "${DESTDIR}/LICENCES/tcpdump.txt"
        CSV+="\ntcpdump,BSD 3-Clause,tcpdump.txt"
    fi

    if $INCLUDE_CON_FONTS && 
        [ -f "${CURR_DIR}/build/terminus-font-4.49.1.tar.gz" ]; then
        tar -xzf "${CURR_DIR}/build/terminus-font-4.49.1.tar.gz" -O terminus-font-4.49.1/OFL.TXT > "${DESTDIR}"/LICENCES/terminus.txt
        CSV+="\nTerminus,SIL OFL 1.1,terminus.txt"
    fi

    if [ -f "${DESTDIR}/usr/bin/tic" ] && 
        [ -f "${CURR_DIR}/build/ncurses-${NCURSES_VER}/COPYING" ]; then
        cp "${CURR_DIR}/build/ncurses-${NCURSES_VER}/COPYING" "${DESTDIR}/LICENCES/ncurses.txt"
        CSV+="\ntic,MIT,ncurses.txt"
    fi

    if $INCLUDE_TILDE && 
        [ -f "${CURR_DIR}/build/tilde-$TILDE_VER/COPYING" ]; then
        cp "${CURR_DIR}/build/tilde-$TILDE_VER/COPYING" "${DESTDIR}/LICENCES/tilde.txt"
        CSV+="\nTilde,GNU GPLv3,tilde.txt"
    fi

    if $INCLUDE_TCC && 
        [ -f "${CURR_DIR}/build/tinycc-mirror-repository/COPYING" ]; then
        cp "${CURR_DIR}/build/tinycc-mirror-repository/COPYING" "${DESTDIR}/LICENCES/tcc.txt"
        CSV+="\nTiny C Compiler,GNU LGPLv2.1,tcc.txt"
    fi

    if [ -f "${DESTDIR}/usr/bin/Xfbdev" ] &&
        [ -f "${CURR_DIR}/build/tinyx/COPYING" ]; then
        cp "${CURR_DIR}/build/tinyx/COPYING" "${DESTDIR}/LICENCES/tinyx.txt"
        CSV+="\nTinyX,GNU GPLv3,tinyx.txt"
    fi

    if $INCLUDE_TMUX && 
        [ -f "${CURR_DIR}/build/tmux/COPYING" ]; then
        cp "${CURR_DIR}/build/tmux/COPYING" "${DESTDIR}/LICENCES/tmux.txt"
        CSV+="\ntmux,ISC,tmux.txt"
    fi

    if $INCLUDE_TN5250 && 
        [ -f "${CURR_DIR}/build/tn5250/COPYING" ]; then
        cp "${CURR_DIR}/build/tn5250/COPYING" "${DESTDIR}/LICENCES/tn5250.txt"
        CSV+="\ntn5250,GNU LGPLv2.1,tn5250.txt"
    fi

    if $INCLUDE_TNFTP && 
        [ -f "${CURR_DIR}/build/tnftp-$TNFTP_VER/COPYING" ]; then
        cp "${CURR_DIR}/build/tnftp-$TNFTP_VER/COPYING" "${DESTDIR}/LICENCES/tnftp.txt"
        CSV+="\ntnftp,BSD 2-Clause,tnftp.txt"
    fi

    if [ -f "${DESTDIR}/usr/bin/twm" ] && 
        [ -f "${CURR_DIR}/build/twm/COPYING" ]; then
        cp "${CURR_DIR}/build/twm/COPYING" "${DESTDIR}/LICENCES/twm.txt"
        CSV+="\nTWM,MIT,twm.txt"
    fi

    if $INCLUDE_CTAGS && 
        [ -f "${CURR_DIR}/build/ctags/COPYING" ]; then
        cp "${CURR_DIR}/build/ctags/COPYING" "${DESTDIR}/LICENCES/ctags.txt"
        CSV+="\nUniversal Ctags,GPLv2,ctags.txt"
    fi

    if $INCLUDE_UTIL_LINUX && 
        [ -f "${CURR_DIR}/build/util-linux/COPYING" ]; then
        cp "${CURR_DIR}/build/util-linux/COPYING" "${DESTDIR}/LICENCES/util-linux.txt"
        CSV+="\nutil-linux,GNU GPLv2,util-linux.txt"
    fi

    if $INCLUDE_VIM && 
        [ -f "${CURR_DIR}/build/vim/LICENSE" ]; then
        cp "${CURR_DIR}/build/vim/LICENSE" "${DESTDIR}/LICENCES/vim.txt"
        CSV+="\nVim,Vim License,vim.txt"
    fi

    # TODO: $NEED_X86EMU

    if $INCLUDE_XFSPROGS && 
        [ -f "${CURR_DIR}/build/xfsprogs-${XFSPROGS_VER}/LICENSES/GPL-2.0" ]; then
        cp "${CURR_DIR}/build/xfsprogs-${XFSPROGS_VER}/LICENSES/GPL-2.0" \
            "${DESTDIR}/LICENCES/xfsprogs.txt"
        CSV+="\nxfsprogs,GNU GPLv2,xfsprogs.txt"
    fi

    if [ -f "${DESTDIR}/usr/bin/xli" ] && 
        [ -f "${CURR_DIR}/build/xli/LICENSE" ]; then
        cp "${CURR_DIR}/build/xli/LICENSE" "${DESTDIR}/LICENCES/xli.txt"
        CSV+="\nxli,MIT,xli.txt"
    fi

    if [ -f "${DESTDIR}/usr/bin/xload" ] && 
        [ -f "${CURR_DIR}/build/xload-1.2.0/COPYING" ]; then
        cp "${CURR_DIR}/build/xload-1.2.0/COPYING" "${DESTDIR}/LICENCES/xload.txt"
        CSV+="\nxload,MIT,xload.txt"
    fi

    if [ -f "${DESTDIR}/usr/bin/xset" ] && 
        [ -f "${CURR_DIR}/build/xset-1.2.5/COPYING" ]; then
        cp "${CURR_DIR}/build/xset-1.2.5/COPYING" "${DESTDIR}/LICENCES/xset.txt"
        CSV+="\nxset,MIT,xset.txt"
    fi

    if $NEED_ZLIB && 
        [ -f "${CURR_DIR}/build/zlib/LICENSE" ]; then
        cp "${CURR_DIR}/build/zlib/LICENSE" "${DESTDIR}/LICENCES/zlib.txt"
        CSV+="\nzlib,zlib,zlib.txt"
    fi

    if $NEED_ZSTD && 
        [ -f "${CURR_DIR}/build/zstd/COPYING" ]; then
        cp "${CURR_DIR}/build/zstd/COPYING" "${DESTDIR}/LICENCES/zstd.txt"
        CSV+="\nZstandard,GNU GPLv2,zstd.txt"
    fi

    echo -e "$CSV" > "${DESTDIR}/LICENCES/manifest.csv"
}

# Copies test files and shell scripts for testing certain SHORK 486/586
# features and capabilities
copy_tests()
{
    echo -e "${GREEN}Copying test suite...${RESET}"
    mkdir -p "${DESTDIR}"/tests
    cp -rf "${CURR_DIR}"/tests/* "${DESTDIR}"/tests
    sudo chmod +x "${DESTDIR}"/tests/*.sh
    sudo chmod +x "${DESTDIR}"/tests/*/*.sh
    cd "${DESTDIR}"
}



######################################################
## Filesystem & disk image building                 ##
######################################################

# Builds the root filesystem
build_filesystem()
{
    echo -e "${GREEN}Building the root system...${RESET}"
    cd "${DESTDIR}"

    echo -e "${GREEN}Creating required directories...${RESET}"
    mkdir -p {dev,proc,etc/init.d,sys,tmp,usr/share,usr/libexec,banners,mnt,var/games,var/run}

    echo -e "${GREEN}Configure permissions...${RESET}"
    chmod +x "${CURR_DIR}"/sysfiles/*/rc
    chmod +x "${CURR_DIR}"/sysfiles/*/rc.micro
    chmod +x "${CURR_DIR}"/sysfiles/default.script
    chmod +x "${CURR_DIR}"/sysfiles/dir
    chmod +x "${CURR_DIR}"/shorkutils/shorkgui
    chmod +x "${CURR_DIR}"/sysfiles/vdir

    echo -e "${GREEN}Copying system files...${RESET}"
    copy_sysfile "${CURR_DIR}"/sysfiles/dir "${DESTDIR}"/bin/dir
    copy_sysfile "${CURR_DIR}"/sysfiles/hostname "${DESTDIR}"/etc/hostname
    copy_sysfile "${CURR_DIR}"/sysfiles/issue "${DESTDIR}"/etc/issue
    if [ "$ID" != "shork-diskette" ]; then
        copy_sysfile "${CURR_DIR}"/sysfiles/mtab "${DESTDIR}"/etc/mtab
    fi
    copy_sysfile "${CURR_DIR}"/sysfiles/os-release "${DESTDIR}"/etc/os-release
    copy_sysfile "${CURR_DIR}"/sysfiles/vdir "${DESTDIR}"/bin/vdir

    if [[ "$ID" == "shork-"*86 ]]; then
        if [ "$BUILD_TYPE" != "micro" ]; then
            copy_sysfile "${CURR_DIR}"/sysfiles/486/rc "${DESTDIR}"/etc/init.d/rc
            copy_sysfile "${CURR_DIR}"/sysfiles/486/profile "${DESTDIR}"/etc/profile
            copy_sysfile "${CURR_DIR}"/sysfiles/486/welcome "${DESTDIR}"/banners/welcome
            copy_sysfile "${CURR_DIR}"/sysfiles/goodbye-80 "${DESTDIR}"/banners/goodbye-80
            copy_sysfile "${CURR_DIR}"/sysfiles/goodbye-100 "${DESTDIR}"/banners/goodbye-100
            copy_sysfile "${CURR_DIR}"/sysfiles/goodbye-128 "${DESTDIR}"/banners/goodbye-128
            copy_sysfile "${CURR_DIR}"/sysfiles/passwd "${DESTDIR}"/etc/passwd
        else
            copy_sysfile "${CURR_DIR}"/sysfiles/486/rc.micro "${DESTDIR}"/etc/init.d/rc
            copy_sysfile "${CURR_DIR}"/sysfiles/486/profile.micro "${DESTDIR}"/etc/profile
            copy_sysfile "${CURR_DIR}"/sysfiles/486/welcome.micro "${DESTDIR}"/banners/welcome
        fi
    elif [ "$ID" == "shork-disc" ]; then
        copy_sysfile "${CURR_DIR}"/sysfiles/disc/profile "${DESTDIR}"/etc/profile
        copy_sysfile "${CURR_DIR}"/sysfiles/disc/rc "${DESTDIR}"/etc/init.d/rc
        copy_sysfile "${CURR_DIR}"/sysfiles/disc/welcome "${DESTDIR}"/banners/welcome
    elif [ "$ID" == "shork-diskette" ]; then
        copy_sysfile "${CURR_DIR}"/sysfiles/diskette/profile "${DESTDIR}"/etc/profile
        copy_sysfile "${CURR_DIR}"/sysfiles/diskette/rc "${DESTDIR}"/etc/init.d/rc
        copy_sysfile "${CURR_DIR}"/sysfiles/diskette/welcome "${DESTDIR}"/banners/welcome
    fi

    if [ "$ID" != "shork-diskette" ] && [ "$BUILD_TYPE" != "micro" ]; then
        echo -e "${GREEN}Copying and compiling terminfo database...${RESET}"
        mkdir -p "${DESTDIR}"/usr/share/terminfo/src/
        cp "${CURR_DIR}"/sysfiles/terminfo.src \
            "${DESTDIR}"/usr/share/terminfo/src/
        tic -x -1 -o "${DESTDIR}"/usr/share/terminfo \
            "${DESTDIR}"/usr/share/terminfo/src/terminfo.src
        #tic -x -e "linux,st-256color,vt100,xterm,dumb" \
        #    -o "${DESTDIR}"/usr/share/terminfo \
        #    "${CURR_DIR}/build/ncurses-${NCURSES_VER}/misc/terminfo.src"
    fi

    if $INCLUDE_DOSEMU2; then
        mkdir -p "${DESTDIR}"/etc/dosemu
        mkdir -p "${DESTDIR}"/root/.dosemu
        copy_sysfile "${CURR_DIR}"/sysfiles/dosemu.conf "${DESTDIR}"/etc/dosemu/dosemu.conf
        copy_sysfile "${CURR_DIR}"/sysfiles/dosemurc "${DESTDIR}"/root/.dosemu/dosemurc
        mkdir -p "${DESTDIR}"/var/run/user/0
        sudo chmod 700 "${DESTDIR}"/var/run/user/0
    fi

    if [ -f "${DESTDIR}/etc/shorkset.conf" ]; then
        echo -e "${GREEN}Configuring dynamic swap's default status...${RESET}"
        if $ENABLE_DYN_SWAP; then
            sed -i "s|DYN_SWAP_ENABLED=0|DYN_SWAP_ENABLED=1|" "${DESTDIR}/etc/shorkset.conf"
        else
            sed -i "s|DYN_SWAP_ENABLED=1|DYN_SWAP_ENABLED=0|" "${DESTDIR}/etc/shorkset.conf"
        fi
    fi

    if $INCLUDE_SHORKGUI; then
        echo -e "${GREEN}Installing files needed for SHORKGUI...${RESET}"
        mkdir -p "${DESTDIR}/usr/share/X11/app-defaults"
        copy_sysfile "${CURR_DIR}"/shorkutils/shorkgui "${DESTDIR}"/usr/bin/shorkgui
        copy_sysfile "${CURR_DIR}"/sysfiles/XCalc "${DESTDIR}"/usr/share/X11/app-defaults/XCalc
        if [[ $USED_WM == "TWM" ]]; then 
            echo -e "${GREEN}Installing SHORKGUI-specific TWM configuration...${RESET}"
            copy_sysfile "${CURR_DIR}"/sysfiles/dark.twmrc "${DESTDIR}"/usr/share/X11/twm/dark.twmrc
            copy_sysfile "${CURR_DIR}"/sysfiles/light.twmrc "${DESTDIR}"/usr/share/X11/twm/light.twmrc
        fi
    fi

    if $INCLUDE_GIT; then
        echo -e "${GREEN}Copying pre-defined Git settings...${RESET}"
        mkdir -p "${DESTDIR}"/usr/etc
        copy_sysfile "${CURR_DIR}"/sysfiles/gitconfig "${DESTDIR}"/usr/etc/gitconfig
    fi

    if $INCLUDE_GNUPG; then
        echo -e "${GREEN}Copying pre-defined GnuPG settings...${RESET}"
        mkdir -p "${DESTDIR}"/etc/gnupg
        copy_sysfile "${CURR_DIR}"/sysfiles/gpg-agent.conf "${DESTDIR}"/etc/gnupg/gpg-agent.conf
    fi

    if $INCLUDE_KEYMAPS; then
        get_keymaps
        if [ -n "$SET_KEYMAP" ] &&
            [ -f "${DESTDIR}/etc/shorkset.conf" ]; then
            echo -e "${GREEN}Setting default keymap...${RESET}"
            sed -i "s|^KEYMAP=.*|KEYMAP=\"$SET_KEYMAP\"|" "${DESTDIR}/etc/shorkset.conf"
        fi
    fi

    if $INCLUDE_MG; then
        echo -e "${GREEN}Copying pre-defined Mg settings...${RESET}"
        copy_sysfile "${CURR_DIR}"/sysfiles/mg "${DESTDIR}"/etc/mg
    fi

    if $ENABLE_FB; then
        mkdir -p "${DESTDIR}/usr/share/backgrounds"
        if [ "$ID" == "shork-486" ]; then
            copy_sysfile "${CURR_DIR}"/branding/shork-486_640x480.ppm "${DESTDIR}"/usr/share/backgrounds/shork_640x480.ppm
            copy_sysfile "${CURR_DIR}"/branding/shork-486_640x480.png "${DESTDIR}"/usr/share/backgrounds/shork_640x480.png
            copy_sysfile "${CURR_DIR}"/branding/shork-486_640x480_invert.png "${DESTDIR}"/usr/share/backgrounds/shork_640x480_invert.png
        elif [ "$ID" == "shork-586" ]; then
            copy_sysfile "${CURR_DIR}"/branding/shork-586_640x480.ppm "${DESTDIR}"/usr/share/backgrounds/shork_640x480.ppm
            copy_sysfile "${CURR_DIR}"/branding/shork-586_640x480.png "${DESTDIR}"/usr/share/backgrounds/shork_640x480.png
            copy_sysfile "${CURR_DIR}"/branding/shork-586_640x480_invert.png "${DESTDIR}"/usr/share/backgrounds/shork_640x480_invert.png
        fi
    fi

    if $ENABLE_MULTIUSER_REAL; then
        echo -e "${GREEN}Copying mutli-user-related files...${RESET}"

        mkdir -p "${DESTDIR}"/home
        mkdir -p "${DESTDIR}"/root
        sudo chmod 700 "${DESTDIR}"/root

        copy_sysfile "${CURR_DIR}"/sysfiles/486/inittab.getty "${DESTDIR}"/etc/inittab
        copy_sysfile "${CURR_DIR}"/sysfiles/busybox.conf "${DESTDIR}"/etc/busybox.conf
        copy_sysfile "${CURR_DIR}"/sysfiles/group "${DESTDIR}"/etc/group
        copy_sysfile "${CURR_DIR}"/sysfiles/shadow "${DESTDIR}"/etc/shadow

        if [ -n "$ROOT_PASSWD" ]; then
            ROOT_PASSWD_LINE="root:$ROOT_PASSWD:0:0:99999:7:::"
            if ! grep -Fxq "$ROOT_PASSWD_LINE" "${DESTDIR}/etc/shadow"; then
                printf '%s\n' "$ROOT_PASSWD_LINE" | tee -a "${DESTDIR}/etc/shadow" >/dev/null
            fi
        fi

        # Remove hard-coded variables intended for single-user builds
        sed -i '/^export HOME=\/root$/d' "${DESTDIR}/etc/profile"
        sed -i '/^export USER=root$/d' "${DESTDIR}/etc/profile"
        sed -i '/^export LOGNAME=root$/d' "${DESTDIR}/etc/profile"
        sed -i '/^export LOGIN_TIMEOUT=0$/d' "${DESTDIR}/etc/profile"

        if $INCLUDE_SUDO; then
            echo -e "${GREEN}Copying sudo configuration...${RESET}"
            copy_sysfile "${CURR_DIR}"/sysfiles/sudoers "${DESTDIR}"/etc/sudoers
            copy_sysfile "${CURR_DIR}"/sysfiles/sudo.conf "${DESTDIR}"/etc/sudo.conf
            if $SETUP_DYN_SWAP; then
                copy_sysfile "${CURR_DIR}"/sysfiles/dyn_swap_sudoers "${DESTDIR}"/etc/sudoers.d/dyn_swap
            fi
        fi
    else
        if [[ "$ID" == "shork-"*86 ]]; then
            mkdir -p "${DESTDIR}"/root
            if [ "$BUILD_TYPE" == "micro" ]; then
                copy_sysfile "${CURR_DIR}"/sysfiles/486/inittab.micro "${DESTDIR}"/etc/inittab
            else
                copy_sysfile "${CURR_DIR}"/sysfiles/486/inittab.nogetty "${DESTDIR}"/etc/inittab
            fi
        elif [ "$ID" == "shork-disc" ]; then
            mkdir -p "${DESTDIR}"/root
            copy_sysfile "${CURR_DIR}"/sysfiles/disc/inittab "${DESTDIR}"/etc/inittab
        elif [ "$ID" == "shork-diskette" ]; then
            copy_sysfile "${CURR_DIR}"/sysfiles/diskette/inittab "${DESTDIR}"/etc/inittab
        fi
    fi

    if $ENABLE_NET_ETH; then
        echo -e "${GREEN}Copying networking-related files...${RESET}"
        mkdir -p "${DESTDIR}"/etc/iproute2
        mkdir -p "${DESTDIR}"/usr/share/udhcpc
        copy_sysfile "${CURR_DIR}"/sysfiles/default.script "${DESTDIR}"/usr/share/udhcpc/default.script
        copy_sysfile "${CURR_DIR}"/sysfiles/resolv.conf "${DESTDIR}"/etc/resolv.conf
        copy_sysfile "${CURR_DIR}"/sysfiles/services "${DESTDIR}"/etc/services
    fi

    # Configure for SERIAL_CON_PORT if serial console mode is enabled
    if $ENABLE_SERIAL_CON; then
        echo -e "${GREEN}Configuring system files for serial console mode...${RESET}"

        if $ENABLE_MULTIUSER_REAL; then
            sed -i "s/^tty1::respawn:\/sbin\/getty -n 38400 tty1/${SERIAL_CON_PORT}::respawn:\/sbin\/getty -L ${SERIAL_CON_PORT} 115200 vt100/" "${DESTDIR}/etc/inittab"
        else
            sed -i "s/^tty1::respawn/${SERIAL_CON_PORT}::respawn/" "${DESTDIR}/etc/inittab"
        fi
        sed -i "/^tty[23]::respawn/d" "${DESTDIR}/etc/inittab"
    fi

    if $INCLUDE_NANO; then
        echo -e "${GREEN}Copying pre-defined nano settings...${RESET}"
        mkdir -p "${DESTDIR}"/usr/etc
        copy_sysfile "${CURR_DIR}"/sysfiles/nanorc "${DESTDIR}"/usr/etc/nanorc
    fi

    if ! $INCLUDE_PCIUTILS && $INCLUDE_PCI_IDS; then
        # Include a subset of PCI IDs for shorkfetch's GPU identification
        # **Work offloaded to Python**
        echo -e "${GREEN}Generating pci.ids database...${RESET}"
        cd "${CURR_DIR}"/
        python3 -c "from helpers import *; build_pci_ids()"
    fi

    if $INCLUDE_TMUX; then
        echo -e "${GREEN}Copying pre-defined tmux settings...${RESET}"
        copy_sysfile "${CURR_DIR}"/sysfiles/tmux.conf "${DESTDIR}"/etc/tmux.conf
    fi

    if $NEED_OPENSSL; then
        # Use host's CA certifications for OpenSSL HTTPS support
        echo -e "${GREEN}Installing CA certificates for OpenSSL HTTPS support...${RESET}"
        mkdir -p "${DESTDIR}"/etc/ssl
        copy_sysfile /etc/ssl/certs/ca-certificates.crt "${DESTDIR}"/etc/ssl/cert.pem
    fi

    # Copy payload
    if [[ "$ID" == "shork-"*86 ]]; then
        if [ -d "${DESTDIR}/root/.dosemu/drive_c" ] &&
            [ -d "${CURR_DIR}/payload/drive_c" ] && $INCLUDE_DOSEMU2 &&
            ! $INCLUDE_FREEDOS; then
            rm -rf "${DESTDIR}/root/.dosemu/drive_c/"*
            cp -a "${CURR_DIR}/payload/drive_c/." \
                "${DESTDIR}/root/.dosemu/drive_c/"
        fi
    elif [ "$ID" == "shork-disc" ]; then
        cp -a "${CURR_DIR}/payload/." "${DESTDIR}/root/"
        rm -rf "${DESTDIR}/root/drive_c" "${DESTDIR}/root/notice.txt"
    fi

    echo -e "${GREEN}Ensure file permissions are correct...${RESET}"
    sudo chown -R root:root "${DESTDIR}"
    sudo find "${DESTDIR}" -type d -exec chmod 755 {} +
    sudo find "${DESTDIR}" -type f ! -perm -111 -exec chmod 644 {} +
    sudo chmod 1777 "${DESTDIR}/tmp"
}

# Sets any specifically required filesystem permissions based on enabled
# options
set_filesystem_perms()
{
    echo -e "${GREEN}Setting filesystem permissions...${RESET}"

    # Make sure particular files within DESTDIR have correct permissions
    # Format: "path|owner:group|mode|type(f=file/d=dir)"
    PATHS=(
        "${DESTDIR}/etc|root:root|0755|d"
        "${DESTDIR}/etc/busybox.conf|root:root|0644|f"
        "${DESTDIR}/etc/group|root:root|0644|f"
        "${DESTDIR}/etc/hostname|root:root|0644|f"
        "${DESTDIR}/etc/init.d|root:root|0755|d"
        "${DESTDIR}/etc/inittab|root:root|0644|f"
        "${DESTDIR}/etc/issue|root:root|0644|f"
        "${DESTDIR}/etc/os-release|root:root|0644|f"
        "${DESTDIR}/etc/passwd|root:root|0644|f"
        "${DESTDIR}/etc/profile|root:root|0644|f"
        "${DESTDIR}/etc/shadow|root:42|0640|f"
        "${DESTDIR}/etc/shorkset.conf|root:root|0644|f"
        "${DESTDIR}/etc/sudo.conf|root:root|0644|f"
        "${DESTDIR}/etc/sudo_logsrvd.conf|root:root|0644|f"
        "${DESTDIR}/etc/sudoers|root:root|0440|f"
        "${DESTDIR}/etc/sudoers.d|root:root|0750|d"
        "${DESTDIR}/etc/sudoers.dist|root:root|0440|f"
        "${DESTDIR}/usr/bin/sudoedit|root:root|0755|f"
        "${DESTDIR}/usr/sbin/visudo|root:root|0755|f"
        "${DESTDIR}/usr/bin/fdmount|root:root|4755|f"
    )

    # Setuid binaries only matter with multiple users
    if $ENABLE_MULTIUSER_REAL; then
        PATHS+=(
            "${DESTDIR}/bin/busybox|root:root|4755|f"
            "${DESTDIR}/usr/bin/sudo|root:root|4755|f"
        )
    fi

    for P in "${PATHS[@]}"; do
        IFS='|' read -r path owner mode type <<< "$P"
        if [ "$type" = "d" ] && [ -d "$path" ]; then
            sudo chown "$owner" "$path"
            sudo chmod "$mode" "$path"
        elif [ "$type" = "f" ] && [ -f "$path" ]; then
            sudo chown "$owner" "$path"
            sudo chmod "$mode" "$path"
        fi
    done

    # Process init.d scripts separately
    if [ -d "${DESTDIR}/etc/init.d" ]; then
        for f in "${DESTDIR}/etc/init.d/"*; do
            [ -f "$f" ] || continue
            sudo chown root:root "$f"
            sudo chmod 0755 "$f"
        done
    fi

    # Process sudoers.d frags separately
    if [ -d "${DESTDIR}/etc/sudoers.d" ]; then
        for f in "${DESTDIR}/etc/sudoers.d/"*; do
            [ -f "$f" ] || continue
            sudo chown root:root "$f"
            sudo chmod 0440 "$f"
        done
    fi
}

# Compresses the root filesystem (SHORK DISKETTE)
compress_filesystem()
{
    cd "${DESTDIR}"
    echo -e "${GREEN}Compressing root filesystem into one file...${RESET}"
    find . | cpio -H newc -o | xz --format=lzma --check=crc32 --lzma1=dict=512KiB -e > "${CURR_DIR}"/build/rootfs.cpio.lzma
}

# Find and set EXTLINUX MBR binary (can be different depending on distro)
find_mbr_bin()
{
    for CAND in /usr/lib/SYSLINUX/mbr.bin \
        /usr/lib/syslinux/mbr/mbr.bin \
        /usr/lib/syslinux/bios/mbr.bin \
        /usr/share/syslinux/mbr.bin \
        /usr/share/syslinux/mbr.bin
    do
        if [ -f "$CAND" ]; then
            MBR_BIN="$CAND"
            break
        fi
    done
}

# Partition disk image
partition_disk_img()
{
    cd "${CURR_DIR}"/build/

    local ALIGNED_SECTORS="$1"

    # If boot partition is enabled, calculate its sectors and push root
    # partition back to match
    if $ENABLE_BOOT_PART; then
        BOOT_SIZE=$((BOOT_PART_SIZE * 2048))
        ROOT_START=$((DISK_SECTORS_TRACK + BOOT_SIZE))
    else
        ROOT_START=$DISK_SECTORS_TRACK
    fi

    if [ -n "$TARGET_SWAP" ] && [ "$TARGET_SWAP" -gt 0 ]; then
        echo -e "${GREEN}Setting up for root and swap partitions...${RESET}"
        SWAP_SIZE=$((TARGET_SWAP * 2048))
        ROOT_SIZE=$((ALIGNED_SECTORS - ROOT_START - SWAP_SIZE))
        SWAP_START=$((ROOT_START + ROOT_SIZE))

        if $ENABLE_BOOT_PART; then
            sed -e "s/@BOOT_SIZE@/${BOOT_SIZE}/g" \
                -e "s/@ROOT_START@/${ROOT_START}/g" \
                -e "s/@ROOT_SIZE@/${ROOT_SIZE}/g" \
                -e "s/@SWAP_START@/${SWAP_START}/g" \
                -e "s/@SWAP_SIZE@/${SWAP_SIZE}/g" \
                "${CURR_DIR}/sysfiles/partitions_boot_swap" | sudo sfdisk "${CURR_DIR}/images/${ID}.img"
        else
            sed -e "s/@ROOT_SIZE@/${ROOT_SIZE}/g" \
                -e "s/@SWAP_START@/${SWAP_START}/g" \
                -e "s/@SWAP_SIZE@/${SWAP_SIZE}/g" \
                "${CURR_DIR}/sysfiles/partitions_swap" | sudo sfdisk "${CURR_DIR}/images/${ID}.img"
        fi
    else
        echo -e "${GREEN}Setting up for just root partition (no swap)...${RESET}"
        ROOT_SIZE=$((ALIGNED_SECTORS - ROOT_START))

        if $ENABLE_BOOT_PART; then
            sed -e "s/@BOOT_SIZE@/${BOOT_SIZE}/g" \
                -e "s/@ROOT_START@/${ROOT_START}/g" \
                -e "s/@ROOT_SIZE@/${ROOT_SIZE}/g" \
                "${CURR_DIR}/sysfiles/partitions_boot_noswap" | sudo sfdisk "${CURR_DIR}/images/${ID}.img"
        else
            sed "s/@ROOT_SIZE@/${ROOT_SIZE}/g" \
                "${CURR_DIR}/sysfiles/partitions_noswap" | sudo sfdisk "${CURR_DIR}/images/$ID.img"
        fi
    fi

    ROOT_PART_SIZE=$((ROOT_SIZE / 2048))
}

# Install EXTLINUX bootloader (SHORK 486/586)
install_extlinux_bootloader()
{
    cd "${CURR_DIR}"/build/

    EXTLINUX_BIN="extlinux"
    BOOTLDR_USED="EXTLINUX"
    if $FIX_EXTLINUX; then
        EXTLINUX_BIN="${CURR_DIR}/build/syslinux/bios/extlinux/extlinux"
        BOOTLDR_USED="patched EXTLINUX"
    fi

    sudo mkdir -p "/mnt/${ID}/boot/syslinux"

    if $ENABLE_MENU; then
        echo -e "${GREEN}Installing menu-based EXTLINUX bootloader...${RESET}"
        copy_sysfile "${CURR_DIR}"/sysfiles/486/syslinux.cfg.menu  "/mnt/${ID}/boot/syslinux/syslinux.cfg" true
        
        SYSLINUX_DIRS="
        /usr/lib/syslinux/modules/bios
        /usr/lib/syslinux/bios
        /usr/share/syslinux
        /usr/lib/syslinux
        "

        copy_syslinux_file()
        {
            for d in $SYSLINUX_DIRS; do
                if [ -f "$d/$1" ]; then
                    sudo cp "$d/$1" "/mnt/${ID}/boot/syslinux/"
                    return 0
                fi
            done
            echo "ERROR: $1 not found"
            exit 1
        }

        copy_syslinux_file menu.c32
        copy_syslinux_file libutil.c32
        copy_syslinux_file libcom32.c32
        copy_syslinux_file libmenu.c32
    else
        echo -e "${GREEN}Installing boot-only EXTLINUX bootloader...${RESET}"
        copy_sysfile "${CURR_DIR}"/sysfiles/486/syslinux.cfg.boot  "/mnt/${ID}/boot/syslinux/syslinux.cfg" true
    fi

    if $ENABLE_BOOT_PART; then
        sudo sed -i \
            -e 's#/boot/syslinux/#/syslinux/#g' \
            -e 's#/boot/bzImage#/bzImage#g' \
            -e 's#root=/dev/sda1#root=/dev/sda2#g' \
            "/mnt/${ID}/boot/syslinux/syslinux.cfg"
    fi

    # If required, specify the target scancode set
    if [[ $SCANCODE_SET != -1 ]]; then
        sudo sed -i "s/atkbd.extra=1/atkbd.set=${SCANCODE_SET} atkbd.extra=1/" "/mnt/${ID}/boot/syslinux/syslinux.cfg"
    fi

    # Disable vdso32 if ENABLE_NO_VDS032
    if [ "$ENABLE_NO_VDS032" = true ]; then
        sudo sed -i "s/vdso32=1/vdso32=0/" "/mnt/${ID}/boot/syslinux/syslinux.cfg"
    fi

    sudo "$EXTLINUX_BIN" --install "/mnt/${ID}/boot/syslinux"

    # Configure for SERIAL_CON_PORT if serial console mode is enabled
    if $ENABLE_SERIAL_CON; then
        echo -e "${GREEN}Configuring bootloader for serial console mode...${RESET}"
        sudo sed -i "s/Starting ${DIST}/Starting ${DIST} (serial console mode)/g" "/mnt/${ID}/boot/syslinux/syslinux.cfg"
        sudo sed -i "s/console=tty1/console=${SERIAL_CON_PORT},115200n8/g" "/mnt/${ID}/boot/syslinux/syslinux.cfg"
        sudo sed -i "s/ vga=normal//g" "/mnt/${ID}/boot/syslinux/syslinux.cfg"
    fi

    # Install MBR boot code
    sudo dd if="$MBR_BIN" of="${CURR_DIR}/images/${ID}.img" bs=440 count=1 conv=notrunc
}

# Install GRUB bootloader (SHORK 486/586)
install_grub_bootloader()
{
    cd "${CURR_DIR}"/build/

    sudo mkdir -p "/mnt/${ID}/boot/grub"

    if $ENABLE_MENU; then
        echo -e "${GREEN}Installing menu-based GRUB bootloader...${RESET}"
        copy_sysfile "${CURR_DIR}"/sysfiles/486/grub.cfg.menu "/mnt/${ID}/boot/grub/grub.cfg" true
    else
        echo -e "${GREEN}Installing boot-only GRUB bootloader...${RESET}"
        copy_sysfile "${CURR_DIR}"/sysfiles/486/grub.cfg.boot "/mnt/${ID}/boot/grub/grub.cfg" true
    fi

    if $ENABLE_BOOT_PART; then
        sudo sed -i \
            -e 's#/boot/bzImage#/bzImage#g' \
            -e 's#root=/dev/sda1#root=/dev/sda2#g' \
            "/mnt/${ID}/boot/grub/grub.cfg"
    fi

    # If required, specify the target scancode set
    if [[ $SCANCODE_SET != -1 ]]; then
        sudo sed -i "s/atkbd.extra=1/atkbd.set=${SCANCODE_SET} atkbd.extra=1/" "/mnt/${ID}/boot/grub/grub.cfg"
    fi

    # Disable vdso32 if ENABLE_NO_VDS032
    if [ "$ENABLE_NO_VDS032" = true ]; then
        sudo sed -i "s/vdso32=1/vdso32=0/" "/mnt/${ID}/boot/grub/grub.cfg"
    fi

    sudo mount --bind /dev  "/mnt/${ID}/dev"
    sudo mount --bind /proc "/mnt/${ID}/proc"
    sudo mount --bind /sys  "/mnt/${ID}/sys"

    GRUB_CMD=""
    for CAND in grub-install grub2-install; do
        CAND_PATH=$(PATH="$PATH:/usr/sbin:/sbin" command -v "$CAND")
        if [ -n "$CAND_PATH" ]; then
            GRUB_CMD="$CAND_PATH"
            break
        fi
    done
    if [ -z "$GRUB_CMD" ]; then
        echo -e "${GREEN}ERROR: grub-install could not be found${RESET}"
        exit 1
    fi
    sudo "$GRUB_CMD" --target=i386-pc --boot-directory="/mnt/${ID}/boot" --modules="ext2 part_msdos biosdisk" --force "$1"

    # Configure for SERIAL_CON_PORT if serial console mode is enabled
    if $ENABLE_SERIAL_CON; then
        echo -e "${GREEN}Configuring bootloader for serial console mode...${RESET}"
        sudo sed -i "s/Starting ${DIST}/Starting ${DIST} (serial console mode)/g" "/mnt/${ID}/boot/grub/grub.cfg"
        sudo sed -i "s/console=tty1/console=${SERIAL_CON_PORT},115200n8/g" "/mnt/${ID}/boot/grub/grub.cfg"
        sudo sed -i "s/ vga=normal//g" "/mnt/${ID}/boot/grub/grub.cfg"
    fi

    sudo umount "/mnt/${ID}/dev"
    sudo umount "/mnt/${ID}/proc"
    sudo umount "/mnt/${ID}/sys"

    BOOTLDR_USED="GRUB"
}

# Install ISOLINUX bootloader (SHORK DISC)
install_isolinux_bootloader()
{
    cd "${CURR_DIR}"/build/

    echo -e "${GREEN}Installing ISOLINUX bootloader...${RESET}"

    BOOTLDR_USED="ISOLINUX"

    # Copy main bootloader binary
    if $FIX_EXTLINUX; then
        BOOTLDR_USED="patched ISOLINUX"
        sudo cp "${CURR_DIR}/build/syslinux/bios/core/isolinux.bin" "${DESTDIR}/boot/isolinux"
    else
        ISOLINUX_BIN_CANS="
        /usr/lib/ISOLINUX/isolinux.bin
        /usr/lib/syslinux/bios/isolinux.bin
        /usr/share/syslinux/isolinux.bin
        "

        ISOLINUX_BIN_FOUND=false
        for c in $ISOLINUX_BIN_CANS; do
            if [ -f "$c" ]; then
                sudo cp "$c" "${DESTDIR}/boot/isolinux"
                ISOLINUX_BIN_FOUND=true
                break
            fi
        done

        if ! $ISOLINUX_BIN_FOUND; then
            echo -e "${RED}ERROR: ISOLINUX binary not found${RESET}"
            exit 1
        fi
    fi

    # Copy helper(s)
    SYSLINUX_DIRS="
    /usr/lib/syslinux/modules/bios
    /usr/lib/syslinux/bios
    /usr/share/syslinux
    /usr/lib/syslinux
    "

    copy_syslinux_file()
    {
        for d in $SYSLINUX_DIRS; do
            if [ -f "$d/$1" ]; then
                sudo cp "$d/$1" "${DESTDIR}/boot/isolinux"
                return 0
            fi
        done
        echo "ERROR: $1 not found"
        exit 1
    }

    copy_syslinux_file ldlinux.c32
}

# Install SYSLINUX bootloader (SHORK DISKETTE)
install_syslinux_bootloader()
{
    cd "${CURR_DIR}"/build/

    echo -e "${GREEN}Installing SYSLINUX bootloader...${RESET}"

    SYSLINUX_BIN="syslinux"
    BOOTLDR_USED="SYSLINUX"
    if $FIX_EXTLINUX; then
        SYSLINUX_BIN="${CURR_DIR}/build/syslinux/bios/linux/syslinux"
        BOOTLDR_USED="patched SYSLINUX"
    fi 
    sudo chmod 666 "${CURR_DIR}/images/${ID}.img"
    for i in $(seq 0 31); do
        [ -e /dev/loop$i ] || sudo mknod -m 660 /dev/loop$i b 7 $i
    done
    sudo "$SYSLINUX_BIN" --install "${CURR_DIR}/images/${ID}.img"
}

# Build a disk image containing our system (SHORK 486/586)
build_disk_img()
{
    cd "${CURR_DIR}"/build/

    # Cleans up all temporary block-device states when script exits, fails or interrupted
    cleanup()
    {
        set +e

        mountpoint="/mnt/${ID}"
        if $ENABLE_BOOT_PART && mountpoint -q "${mountpoint}/boot" 2>/dev/null; then
            sudo umount -lf "${mountpoint}/boot" || true
        fi
        if mountpoint -q "$mountpoint" 2>/dev/null; then
            sudo umount -lf "$mountpoint" || true
        fi

        if [ -n "$loop" ]; then
            sudo kpartx -dv "$loop" 2>/dev/null || true
            sudo losetup -d "$loop" 2>/dev/null || true
        fi
    }
    trap cleanup EXIT ERR INT TERM



    echo -e "${GREEN}Estimating required disk size...${RESET}"

    # Get the size of our kernel and root fs
    KERNEL_BYTES=$(stat -c %s bzImage)
    ROOT_BYTES=$(sudo du -B1 -s root/ | cut -f1)
    FILES_BYTES=$((KERNEL_BYTES + ROOT_BYTES))
    FILES_MIB=$(((FILES_BYTES + 1048575) / 1048576))

    # Extra partitions that must fit inside the total disk size
    EXTRA_PART_MIB=0
    if [ -n "$TARGET_SWAP" ] && [ "$TARGET_SWAP" -gt 0 ]; then
        EXTRA_PART_MIB=$((EXTRA_PART_MIB + TARGET_SWAP))
    fi
    if $ENABLE_BOOT_PART; then
        EXTRA_PART_MIB=$((EXTRA_PART_MIB + BOOT_PART_SIZE))
    fi

    # For a plain mini/micro build, the process is simpler since we have a
    # pretty good idea of the smallest acceptable disk size and have no 
    # need to factor in some overhead
    if [[ "$BUILD_TYPE" =~ ^(mini|micro)$ ]] &&
       [ "$TARGET_DISK" -ge $((FILES_MIB + EXTRA_PART_MIB)) ]; then
        if [ "$BUILD_TYPE" == "micro" ] &&
            [ "$TARGET_DISK" -le "$MICRO_TARGET_DISK" ]; then
            TOTAL_DISK_SIZE=$MICRO_TARGET_DISK
        elif [ "$BUILD_TYPE" == "mini" ] &&
            [ "$TARGET_DISK" -le "$MINI_TARGET_DISK" ]; then
            TOTAL_DISK_SIZE=$MINI_TARGET_DISK
        else
            TOTAL_DISK_SIZE=$TARGET_DISK
        fi
    # Everything else...
    else
        OVERHEAD_MIB=4
        # Calculate some overhead to take into account metadata, partition
        # alignment, bootloader structures, etc.
        # We can assume these features demand more
        if [[ ! "$BUILD_TYPE" =~ ^(mini|micro)$ ]]; then
            OVERHEAD_MIB=16
            if [ "$INCLUDE_GCC" = true ] ||
                [ "$INCLUDE_SHORKGUI" = true ] ||
                [ "$INCLUDE_TSHARK" = true ]; then
                OVERHEAD_MIB=48
            fi
        fi

        # Estimate how big of a disk we need to contain the three things
        # above
        TOTAL_MIB=$((FILES_MIB + OVERHEAD_MIB + EXTRA_PART_MIB))

        # Use target disk value if provided and large enough
        if [ -n "$TARGET_DISK" ]; then
            if [ "$TARGET_DISK" -lt "$TOTAL_MIB" ]; then
                TOTAL_DISK_SIZE=$((TOTAL_MIB + 25))
                echo -e "${YELLOW}WARNING: the provided target disk value (${TARGET_DISK}MiB) is smaller than required size (${TOTAL_DISK_SIZE}MiB) - using calculated size instead${RESET}"
            else
                echo -e "${GREEN}Using user-specified disk size (${TARGET_DISK}MiB)${RESET}"
                TOTAL_DISK_SIZE=$TARGET_DISK
            fi
        fi
    fi

    # Align to boundary
    TOTAL_DISK_SIZE=$((((TOTAL_DISK_SIZE + BOUNDARY_ALIGN - 1) /
        BOUNDARY_ALIGN) * BOUNDARY_ALIGN))



    # Create the image
    echo -e "${GREEN}Creating the disk image...${RESET}"
    dd if=/dev/zero of="../images/${ID}.img" bs=1M count="$TOTAL_DISK_SIZE" status=progress

    # Enlarges the image so it ends on a whole CHS-cylinder boundary
    SECTORS_PER_CYL=$((DISK_HEADS*DISK_SECTORS_TRACK))
    IMG_SIZE=$(stat -c %s "../images/${ID}.img")
    SECTORS_NO=$((IMG_SIZE / 512))
    ALIGNED_SECTORS=$(((SECTORS_NO + SECTORS_PER_CYL - 1) / SECTORS_PER_CYL * SECTORS_PER_CYL))
    ALIGNED_IMG_SIZE=$((ALIGNED_SECTORS * 512))
    truncate -s "$ALIGNED_IMG_SIZE" "../images/${ID}.img"
    DISK_CYLINDERS=$((ALIGNED_SECTORS / SECTORS_PER_CYL))



    # Partition the image
    echo -e "${GREEN}Partitioning the disk image...${RESET}"
    partition_disk_img "$ALIGNED_SECTORS"

    # Ensure loop devices exist (Docker does not always create them)
    for i in $(seq 0 255); do
        [ -e /dev/loop"$i" ] || sudo mknod /dev/loop"$i" b 7 "$i"
    done
    [ -e /dev/loop-control ] || sudo mknod /dev/loop-control c 10 237

    # Expose partition
    loop=$(sudo losetup -f --show "../images/${ID}.img")
    sudo kpartx -av "$loop"
    if $ENABLE_BOOT_PART; then
        boot_part="/dev/mapper/$(basename "$loop")p1"
        root_part="/dev/mapper/$(basename "$loop")p2"
        if [ "$TARGET_SWAP" -ne 0 ]; then
            swap_part="/dev/mapper/$(basename "$loop")p3"
        fi
    else
        root_part="/dev/mapper/$(basename "$loop")p1"
        if [ "$TARGET_SWAP" -ne 0 ]; then
            swap_part="/dev/mapper/$(basename "$loop")p2"
        fi
    fi

    # Create root partition
    echo -e "${GREEN}Creating root partition...${RESET}"
    sudo mkfs.ext4 -F -m 1 "$root_part"
    sudo mkdir -p "/mnt/${ID}"
    sudo mount "$root_part" "/mnt/${ID}"
    sudo mkdir -p /mnt/$ID/{dev,proc,sys,boot}

    # Create boot partition if enabled
    if $ENABLE_BOOT_PART; then
        echo -e "${GREEN}Creating boot partition...${RESET}"
        sudo mkfs.ext2 -F "$boot_part"
        sudo mount "$boot_part" "/mnt/${ID}/boot"
    fi

    # Populate root partition
    sudo cp -a root//. "/mnt/${ID}"

    # Append boot partition's fstab entry after root/ has been copied
    if $ENABLE_BOOT_PART; then
        echo "/dev/sda1 /boot ext2 defaults 0 2" | sudo tee -a "/mnt/${ID}/etc/fstab"
    fi

    # Create swap partition if enabled
    if [ "$TARGET_SWAP" -ne 0 ]; then
        echo -e "${GREEN}Creating swap partition...${RESET}"
        sudo mkswap "$swap_part"
        SWAP_DEV=$($ENABLE_BOOT_PART && echo /dev/sda3 || echo /dev/sda2)
        echo "$SWAP_DEV none swap sw 0 0" | sudo tee -a "/mnt/${ID}/etc/fstab"
    fi



    # Install the kernel
    echo -e "${GREEN}Copying kernel image...${RESET}"
    sudo cp bzImage "/mnt/${ID}/boot/bzImage"



    # Install a bootloader
    if $USE_GRUB; then
        install_grub_bootloader "$loop"
    else
        install_extlinux_bootloader
    fi



    # Ensure filesystem is in a clean state
    echo -e "${GREEN}Unmounting filesystem...${RESET}"
    if $ENABLE_BOOT_PART; then
        sudo umount "/mnt/${ID}/boot"
    fi
    sudo umount "/mnt/${ID}"
    if $ENABLE_BOOT_PART; then
        sudo fsck.ext2 -f -p "$boot_part"
    fi
    sudo fsck.ext4 -f -p "$root_part"
}

# Copy after-build report to system (SHORK 486/586)
copy_report()
{
    cd "${CURR_DIR}"/build/

    cleanup()
    {
        set +e

        bootpoint="/mnt/${ID}/boot"
        mountpoint="/mnt/${ID}"

        if $ENABLE_BOOT_PART && mountpoint -q "$bootpoint" 2>/dev/null; then
            sudo umount -lf "$bootpoint" || true
        fi
        if mountpoint -q "$mountpoint" 2>/dev/null; then
            sudo umount -lf "$mountpoint" || true
        fi

        if [ -n "$loop" ]; then
            sudo kpartx -dv "$loop" 2>/dev/null || true
            sudo losetup -d "$loop" 2>/dev/null || true
        fi
    }
    trap cleanup EXIT ERR INT TERM

    echo -e "${GREEN}Copying after-build report to disk image...${RESET}"

    # Expose the partition in the existing image
    loop=$(sudo losetup -f --show "../images/${ID}.img")
    sudo kpartx -av "$loop"
    if $ENABLE_BOOT_PART; then
        root_part="/dev/mapper/$(basename "$loop")p2"
    else
        root_part="/dev/mapper/$(basename "$loop")p1"
    fi

    # Mount root partition and copy the report in
    sudo mkdir -p "/mnt/${ID}"
    sudo mount "$root_part" "/mnt/${ID}"
    sudo mkdir -p "/mnt/${ID}/var/log/shork"
    sudo cp "${CURR_DIR}/images/report.txt" "/mnt/${ID}/var/log/shork/build-report.log"

    # Ensure filesystem is in a clean state
    echo -e "${GREEN}Unmounting filesystem...${RESET}"
    sudo umount "/mnt/${ID}"
    sudo fsck.ext4 -f -p "$root_part"
}

# Build an optical disc image containing our system (SHORK DISC)
build_disc_img()
{
    cd "${CURR_DIR}"/build/

    sudo mkdir -p "${DESTDIR}/boot/isolinux"

    # Install bootloader
    install_isolinux_bootloader

    # Copy ISOLINUX configuration
    echo -e "${GREEN}Copying ISOLINUX configuration...${RESET}"
    copy_sysfile "${CURR_DIR}"/sysfiles/disc/isolinux.cfg "${DESTDIR}/boot/isolinux/isolinux.cfg" true

    # If required, specify the target scancode set
    if [[ $SCANCODE_SET != -1 ]]; then
        sudo sed -i "s/atkbd.extra=1/atkbd.set=${SCANCODE_SET} atkbd.extra=1/" "${DESTDIR}/boot/isolinux/isolinux.cfg"
    fi

    # Disable vdso32 if ENABLE_NO_VDS032
    if [ "$ENABLE_NO_VDS032" = true ]; then
        sudo sed -i "s/vdso32=1/vdso32=0/" "${DESTDIR}/boot/isolinux/isolinux.cfg"
    fi

    # Install the kernel
    echo -e "${GREEN}Copying kernel image...${RESET}"
    sudo cp bzImage "${DESTDIR}/boot/bzImage"

    sudo genisoimage \
        -o "${CURR_DIR}/images/${ID}.iso" \
        -b boot/isolinux/isolinux.bin \
        -c boot/isolinux/boot.cat \
        -no-emul-boot \
        -boot-load-size 4 \
        -boot-info-table \
        -R -J \
        -V "SHORKDISC" \
        "${DESTDIR}"
}

# Build a floppy diskette image containing our system (SHORK DISKETTE)
build_diskette_img()
{
    cd "${CURR_DIR}"/build/

    # Cleans up all temporary block-device states when script exits, fails or interrupted
    cleanup()
    {
        set +e

        mountpoint="/mnt/${ID}"
        if mountpoint -q "$mountpoint" 2>/dev/null; then
            sudo umount -lf "$mountpoint" || true
        fi

        if [ -n "$loop" ]; then
            sudo kpartx -dv "$loop" 2>/dev/null || true
            sudo losetup -d "$loop" 2>/dev/null || true
        fi

        sudo rm -rf /mnt/$ID || true
    }
    trap cleanup EXIT ERR INT TERM

    # Create a diskette image
    DISKETTE_SIZE=$((1440 * TARGET_DISK))
    echo -e "${GREEN}Creating a ${DISKETTE_SIZE}-byte floppy diskette image...${RESET}"
    sudo dd if=/dev/zero of="../images/${ID}.img" bs=1k count=$DISKETTE_SIZE
    sudo mkdosfs -n SHORKDISK "../images/${ID}.img"

    # Install a bootloader
    install_syslinux_bootloader

    # Ensure loop devices exist (Docker does not always create them)
    for i in $(seq 0 255); do
        [ -e /dev/loop"$i" ] || sudo mknod /dev/loop"$i" b 7 "$i"
    done
    [ -e /dev/loop-control ] || sudo mknod /dev/loop-control c 10 237

    # Mount it for copying files
    echo -e "${GREEN}Mounting diskette image for copying files...${RESET}"
    sudo mkdir -p "/mnt/${ID}"
    LOOP=$(sudo losetup -f --show "../images/${ID}.img")
    sudo mount -t msdos -o rw "$LOOP" "/mnt/${ID}"

    # Copy SYSLINUX configuration
    echo -e "${GREEN}Copying SYSLINUX configuration...${RESET}"
    copy_sysfile "${CURR_DIR}"/sysfiles/diskette/syslinux.cfg  "/mnt/${ID}/syslinux.cfg" true

    # If required, specify the target scancode set
    if [[ $SCANCODE_SET != -1 ]]; then
        sudo sed -i "s/atkbd.extra=1/atkbd.set=${SCANCODE_SET} atkbd.extra=1/" "/mnt/${ID}/syslinux.cfg"
    fi

    # Disable vdso32 if ENABLE_NO_VDS032
    if [ "$ENABLE_NO_VDS032" = true ]; then
        sudo sed -i "s/vdso32=1/vdso32=0/" "/mnt/${ID}/syslinux.cfg"
    fi

    # Install the kernel
    echo -e "${GREEN}Copying kernel image...${RESET}"
    sudo cp bzImage "/mnt/${ID}"

    # Copy compressed root filesystem
    echo -e "${GREEN}Copying compressed root filesystem...${RESET}"
    sudo cp rootfs.cpio.lzma "/mnt/${ID}"

    # Make directory to be used as /home when booted
    sudo mkdir "/mnt/${ID}/data" || true

    # Unmount the image
    echo -e "${GREEN}Unmounting diskette image...${RESET}"
    sudo umount "/mnt/${ID}"
    sudo losetup -d "$LOOP"
}

# Converts the disk image to VMware virtual machine disk format
# (SHORK 486/586)
make_vmdk()
{
    cd "${CURR_DIR}"/images/

    echo -e "${GREEN}Creating VMware virtual machine disk from raw disk image...${RESET}"
    qemu-img convert -f raw -O vmdk "${ID}.img" "${ID}.vmdk"
}



######################################################
## End of build report generation                   ##
######################################################

# Checks if a given BusyBox .config feature is included and puts it in
# either an EXCLUDED or INCLUDED list for the after-build report to display
check_bb_config()
{
    DOT_CONFIG="${CURR_DIR}/build/busybox-${BUSYBOX_VER}/.config"

    local symbol="$1"
    local name="$2"

    if [ -z "$symbol" ] && [ -z "$name" ] ; then
        return
    fi

    if [ -z "$name" ]; then
        name="${symbol#CONFIG_}"
        name="${name,,}"
    fi

    if grep -q "${symbol}=y" "$DOT_CONFIG"; then
        INCLUDED_BB_CMDS+=("$name")
    else
        EXCLUDED_BB_CMDS+=("$name")
    fi
}

# Checks if a given program or feature file is included and puts it in 
# either an EXCLUDED or included list for the after-build report to display
check_installed_file()
{
    local name="$1"
    local path="$2"

    if [ -f "${DESTDIR}/${path}" ]; then
        INCLUDED_FEATURES+=("$name")
    else
        EXCLUDED_FEATURES+=("$name")
    fi
}

# Checks what BusyBox commands are enabled
get_included_busybox_commands()
{
    check_bb_config "CONFIG_AR" ""
    check_bb_config "CONFIG_XZ" ""
    check_bb_config "CONFIG_GZIP" ""
    check_bb_config "CONFIG_TAR" ""
    check_bb_config "CONFIG_UNZIP" ""
    check_bb_config "CONFIG_BASENAME" ""
    check_bb_config "CONFIG_CAT" ""
    check_bb_config "CONFIG_CHGRP" ""
    check_bb_config "CONFIG_CHMOD" ""
    check_bb_config "CONFIG_CHOWN" ""
    check_bb_config "CONFIG_CHROOT" ""
    check_bb_config "CONFIG_CP" ""
    check_bb_config "CONFIG_CUT" ""
    check_bb_config "CONFIG_DATE" ""
    check_bb_config "CONFIG_DD" ""
    check_bb_config "CONFIG_DF" ""
    check_bb_config "CONFIG_DIRNAME" ""
    check_bb_config "CONFIG_DOS2UNIX" ""
    check_bb_config "CONFIG_UNIX2DOS" ""
    check_bb_config "CONFIG_DU" ""
    check_bb_config "CONFIG_ECHO" ""
    check_bb_config "CONFIG_ENV" ""
    check_bb_config "CONFIG_EXPAND" ""
    check_bb_config "CONFIG_UNEXPAND" ""
    check_bb_config "CONFIG_EXPR" ""
    check_bb_config "CONFIG_FALSE" ""
    check_bb_config "CONFIG_FOLD" ""
    check_bb_config "CONFIG_HEAD" ""
    check_bb_config "CONFIG_LN" ""
    check_bb_config "CONFIG_LS" ""
    check_bb_config "CONFIG_MKDIR" ""
    check_bb_config "CONFIG_MKNOD" ""
    check_bb_config "CONFIG_MV" ""
    check_bb_config "CONFIG_NICE" ""
    check_bb_config "CONFIG_NOHUP" ""
    check_bb_config "CONFIG_NPROC" ""
    check_bb_config "CONFIG_PASTE" ""
    check_bb_config "CONFIG_PRINTENV" ""
    check_bb_config "CONFIG_PRINTF" ""
    check_bb_config "CONFIG_PWD" ""
    check_bb_config "CONFIG_READLINK" ""
    check_bb_config "CONFIG_RM" ""
    check_bb_config "CONFIG_RMDIR" ""
    check_bb_config "CONFIG_SEQ" ""
    check_bb_config "CONFIG_SLEEP" ""
    check_bb_config "CONFIG_STAT" ""
    check_bb_config "CONFIG_STTY" ""
    check_bb_config "CONFIG_SYNC" ""
    check_bb_config "CONFIG_TEE" ""
    check_bb_config "CONFIG_TEST" ""
    check_bb_config "CONFIG_TOUCH" ""
    check_bb_config "CONFIG_TR" ""
    check_bb_config "CONFIG_TRUE" ""
    check_bb_config "CONFIG_TRUNCATE" ""
    check_bb_config "CONFIG_TTY" ""
    check_bb_config "CONFIG_UNAME" ""
    check_bb_config "CONFIG_BB_ARCH" "arch"
    check_bb_config "CONFIG_USLEEP" ""
    check_bb_config "CONFIG_WC" ""
    check_bb_config "CONFIG_WHO" ""
    check_bb_config "CONFIG_W" ""
    check_bb_config "CONFIG_USERS" ""
    check_bb_config "CONFIG_WHOAMI" ""
    check_bb_config "CONFIG_YES" ""
    check_bb_config "CONFIG_CHVT" ""
    check_bb_config "CONFIG_CLEAR" ""
    check_bb_config "CONFIG_SETFONT" ""
    check_bb_config "CONFIG_LOADKMAP" ""
    check_bb_config "CONFIG_SHOWKEY" ""
    check_bb_config "CONFIG_WHICH" ""
    check_bb_config "CONFIG_AWK" ""
    check_bb_config "CONFIG_DIFF" ""
    check_bb_config "CONFIG_ED" ""
    check_bb_config "CONFIG_PATCH" ""
    check_bb_config "CONFIG_SED" ""
    check_bb_config "CONFIG_VI" ""
    check_bb_config "CONFIG_FIND" ""
    check_bb_config "CONFIG_GREP" ""
    check_bb_config "CONFIG_HALT" ""
    check_bb_config "CONFIG_INIT" ""
    check_bb_config "CONFIG_ADDGROUP" ""
    check_bb_config "CONFIG_ADDUSER" ""
    check_bb_config "CONFIG_CHPASSWD" ""
    check_bb_config "CONFIG_CRYPTPW" ""
    check_bb_config "CONFIG_MKPASSWD" ""
    check_bb_config "CONFIG_DELUSER" ""
    check_bb_config "CONFIG_DELGROUP" ""
    check_bb_config "CONFIG_GETTY" ""
    check_bb_config "CONFIG_LOGIN" ""
    check_bb_config "CONFIG_PASSWD" ""
    check_bb_config "CONFIG_SU" ""
    check_bb_config "CONFIG_SULOGIN" ""
    check_bb_config "CONFIG_BLKID" ""
    check_bb_config "CONFIG_CAL" ""
    check_bb_config "CONFIG_DMESG" ""
    check_bb_config "CONFIG_EJECT" ""
    check_bb_config "CONFIG_FDFORMAT" ""
    check_bb_config "CONFIG_FDISK" ""
    check_bb_config "CONFIG_HEXDUMP" ""
    check_bb_config "CONFIG_XXD" ""
    check_bb_config "CONFIG_LOSETUP" ""
    check_bb_config "CONFIG_LSBLK" ""
    check_bb_config "CONFIG_LSPCI" ""
    check_bb_config "CONFIG_LSUSB" ""
    check_bb_config "CONFIG_MDEV" ""
    check_bb_config "CONFIG_MKFS_EXT2" "mke2fs/mkfs.ext2"
    check_bb_config "CONFIG_MKFS_VFAT" "mkdosfs/mkfs.vfat"
    check_bb_config "CONFIG_MKSWAP" ""
    check_bb_config "CONFIG_MOUNT" ""
    check_bb_config "CONFIG_MOUNTPOINT" ""
    check_bb_config "CONFIG_REV" ""
    check_bb_config "CONFIG_SWAPON" ""
    check_bb_config "CONFIG_SWAPOFF" ""
    check_bb_config "CONFIG_TASKSET" ""
    check_bb_config "CONFIG_UMOUNT" ""
    check_bb_config "CONFIG_UUIDGEN" ""
    check_bb_config "CONFIG_ASCII" ""
    check_bb_config "CONFIG_BC" ""
    check_bb_config "CONFIG_DC" ""
    check_bb_config "CONFIG_BEEP" ""
    check_bb_config "CONFIG_CRONTAB" ""
    check_bb_config "CONFIG_GETFATTR" ""
    check_bb_config "CONFIG_LESS" ""
    check_bb_config "CONFIG_MAN" ""
    check_bb_config "CONFIG_PARTPROBE" ""
    check_bb_config "CONFIG_SETFATTR" ""
    check_bb_config "CONFIG_TIME" ""
    check_bb_config "CONFIG_TREE" ""
    check_bb_config "CONFIG_VOLNAME" ""
    check_bb_config "CONFIG_FTPGET" ""
    check_bb_config "CONFIG_FTPPUT" ""
    check_bb_config "CONFIG_HOSTNAME" ""
    check_bb_config "CONFIG_IFCONFIG" ""
    check_bb_config "CONFIG_IP" ""
    check_bb_config "CONFIG_PING" ""
    check_bb_config "CONFIG_ROUTE" ""
    check_bb_config "CONFIG_TELNET" ""
    check_bb_config "CONFIG_TRACEROUTE" ""
    check_bb_config "CONFIG_WGET" ""
    check_bb_config "CONFIG_WHOIS" ""
    check_bb_config "CONFIG_UDHCPC" ""
    check_bb_config "CONFIG_FREE" ""
    check_bb_config "CONFIG_KILL" ""
    check_bb_config "CONFIG_KILLALL" ""
    check_bb_config "CONFIG_PKILL" ""
    check_bb_config "CONFIG_PMAP" ""
    check_bb_config "CONFIG_PS" ""
    check_bb_config "CONFIG_PSTREE" ""
    check_bb_config "CONFIG_TOP" ""
    check_bb_config "CONFIG_UPTIME" ""
    check_bb_config "CONFIG_VMSTAT" ""
    check_bb_config "CONFIG_ASH" ""

    # Added 2026-06-30
    check_bb_config "CONFIG_UNCOMPRESS" ""
    check_bb_config "CONFIG_GUNZIP" ""
    check_bb_config "CONFIG_ZCAT" ""
    check_bb_config "CONFIG_BUNZIP2" ""
    check_bb_config "CONFIG_BZCAT" ""
    check_bb_config "CONFIG_UNLZMA" ""
    check_bb_config "CONFIG_LZCAT" ""
    check_bb_config "CONFIG_LZMA" ""
    check_bb_config "CONFIG_UNXZ" ""
    check_bb_config "CONFIG_XZCAT" ""
    check_bb_config "CONFIG_BZIP2" ""
    check_bb_config "CONFIG_CPIO" ""
    check_bb_config "CONFIG_LZOP" ""
    check_bb_config "CONFIG_UNLZOP" ""
    check_bb_config "CONFIG_LZOPCAT" ""

    # Added 2026-07-16
    check_bb_config "CONFIG_CKSUM" ""
    check_bb_config "CONFIG_CRC32" ""
    check_bb_config "CONFIG_COMM" ""
    check_bb_config "CONFIG_FACTOR" ""
    check_bb_config "CONFIG_HOSTID" ""
    check_bb_config "CONFIG_INSTALL" ""
    check_bb_config "CONFIG_LINK" ""
    check_bb_config "CONFIG_MD5SUM" ""
    check_bb_config "CONFIG_SHA1SUM" ""
    check_bb_config "CONFIG_SHA256SUM" ""
    check_bb_config "CONFIG_SHA384SUM" ""
    check_bb_config "CONFIG_SHA512SUM" ""
    check_bb_config "CONFIG_SHA3SUM" ""
    check_bb_config "CONFIG_MKFIFO" ""
    check_bb_config "CONFIG_MKTEMP" ""
    check_bb_config "CONFIG_NL" ""
    check_bb_config "CONFIG_OD" ""
    check_bb_config "CONFIG_REALPATH" ""
    check_bb_config "CONFIG_SHRED" ""
    check_bb_config "CONFIG_SHUF" ""
    check_bb_config "CONFIG_SORT" ""
    check_bb_config "CONFIG_SPLIT" ""
    check_bb_config "CONFIG_SUM" ""
    check_bb_config "CONFIG_TAC" ""
    check_bb_config "CONFIG_TAIL" ""
    check_bb_config "CONFIG_TIMEOUT" ""
    check_bb_config "CONFIG_TSORT" ""
    check_bb_config "CONFIG_UNIQ" ""
    check_bb_config "CONFIG_UNLINK" ""
    check_bb_config "CONFIG_BASE32" ""
    check_bb_config "CONFIG_BASE64" ""
    check_bb_config "CONFIG_ID" ""
    check_bb_config "CONFIG_LOGNAME" ""

    # Added 2026-07-17
    check_bb_config "CONFIG_FALLOCATE" ""

    # Added 2026-07-18
    check_bb_config "CONFIG_EGREP" ""
    check_bb_config "CONFIG_FGREP" ""
    check_bb_config "CONFIG_XARGS" ""
    check_bb_config "CONFIG_FDFLUSH" ""
    check_bb_config "CONFIG_GETOPT" ""
    check_bb_config "CONFIG_HWCLOCK" ""
    check_bb_config "CONFIG_MORE" ""
    check_bb_config "CONFIG_HEXEDIT" ""
    check_bb_config "CONFIG_LSSCSI" ""
    check_bb_config "CONFIG_STRINGS" ""
    check_bb_config "CONFIG_FUSER" ""
    check_bb_config "CONFIG_IOSTAT" ""
    check_bb_config "CONFIG_LSOF" ""
    check_bb_config "CONFIG_PGREP" ""
    check_bb_config "CONFIG_PIDOF" ""
    check_bb_config "CONFIG_PWDX" ""
    check_bb_config "CONFIG_WATCH" ""
    check_bb_config "CONFIG_NC" ""
    check_bb_config "CONFIG_NETCAT" ""

    # Added 2026-08-14
    check_bb_config "CONFIG_UUDECODE" ""
    check_bb_config "CONFIG_UUENCODE" ""

    # Added 2026-08-20
    check_bb_config "CONFIG_DEPMOD" ""
    check_bb_config "CONFIG_INSMOD" ""
    check_bb_config "CONFIG_LSMOD" ""
    check_bb_config "CONFIG_MODINFO" ""
    check_bb_config "CONFIG_MODPROBE" ""
    check_bb_config "CONFIG_RMMOD" ""

    # Added 2026-09-20
    check_bb_config "CONFIG_DNSDOMAINNAME" ""
    check_bb_config "CONFIG_IPCALC" ""
    check_bb_config "CONFIG_NETSTAT" ""
    check_bb_config "CONFIG_NSLOOKUP" ""
    check_bb_config "CONFIG_PSCAN" ""

    # Added 2026-09-29
    check_bb_config "CONFIG_POWEROFF" ""
    check_bb_config "CONFIG_REBOOT" ""

    # Added 2026-09-30
    check_bb_config "CONFIG_FTPD" ""
    check_bb_config "CONFIG_INETD" ""
    check_bb_config "CONFIG_TELNETD" ""
    check_bb_config "CONFIG_TFTPD" ""
    check_bb_config "CONFIG_TFTP" ""

    # Added 2026-10-16
    check_bb_config "CONFIG_FBSET" ""
    check_bb_config "CONFIG_FBSPLASH" ""

    # Added 2026-10-23
    check_bb_config "CONFIG_CHATTR" ""
    check_bb_config "CONFIG_FATATTR" ""
    check_bb_config "CONFIG_FSCK" ""
    check_bb_config "CONFIG_LSATTR" ""
    check_bb_config "CONFIG_TUNE2FS" ""

    readarray -t INCLUDED_BB_CMDS < <(printf '%s\n' "${INCLUDED_BB_CMDS[@]}" | sort)
    readarray -t EXCLUDED_BB_CMDS < <(printf '%s\n' "${EXCLUDED_BB_CMDS[@]}" | sort)
}

# Checks what kernel-level support, programs and features are enabled and
# puts them in either an EXCLUDED or INCLUDED list for the after-build
# report to display
get_installed_progs_feats()
{
    # Kernel features
    if [[ "$ID" == "shork-"*86 ]]; then
        if $ENABLE_BTRFS; then
            INCLUDED_FEATURES+=("kernel-level Btrfs filesystem support")
        else
            EXCLUDED_FEATURES+=("kernel-level Btrfs filesystem support")
        fi

        if $ENABLE_CDROM; then
            INCLUDED_FEATURES+=("kernel-level CD-ROM & DVD-ROM support")
        else
            EXCLUDED_FEATURES+=("kernel-level CD-ROM & DVD-ROM support")
        fi

        if $ENABLE_DMI; then
            INCLUDED_FEATURES+=("kernel-level DMI support")
        else
            EXCLUDED_FEATURES+=("kernel-level DMI support")
        fi
    
        if $ENABLE_EPOLL; then
            INCLUDED_FEATURES+=("kernel-level eventpoll support")
        else
            EXCLUDED_FEATURES+=("kernel-level eventpoll support")
        fi

        if $ENABLE_EVDEV; then
            INCLUDED_FEATURES+=("kernel-level event interface support")
        else
            EXCLUDED_FEATURES+=("kernel-level event interface support")
        fi

        if $ENABLE_EXFAT; then
            INCLUDED_FEATURES+=("kernel-level exFAT filesystem support")
        else
            EXCLUDED_FEATURES+=("kernel-level exFAT filesystem support")
        fi

        if $ENABLE_FB; then
            INCLUDED_FEATURES+=("vesafb & vga16fb framebuffer support")
        else
            EXCLUDED_FEATURES+=("vesafb & vga16fb framebuffer support")
        fi

        if $ENABLE_HIGHMEM; then
            INCLUDED_FEATURES+=("kernel-level high memory support")
        else
            EXCLUDED_FEATURES+=("kernel-level high memory support")
        fi

        if $ENABLE_LOOP; then
            INCLUDED_FEATURES+=("kernel-level loopback device support")
        else
            EXCLUDED_FEATURES+=("kernel-level loopback device support")
        fi

        if $ENABLE_MODULES; then
            INCLUDED_FEATURES+=("loadable kernel module support")
        else
            EXCLUDED_FEATURES+=("loadable kernel module support")
        fi

        if $ENABLE_MOUSE; then
            INCLUDED_FEATURES+=("kernel-level mouse support")
        else
            EXCLUDED_FEATURES+=("kernel-level mouse support")
        fi

        if $ENABLE_MULTIUSER_KRN; then
            INCLUDED_FEATURES+=("kernel-level multi-user support")
        else
            EXCLUDED_FEATURES+=("kernel-level multi-user support")
        fi

        if $ENABLE_NET_BASE; then
            INCLUDED_FEATURES+=("kernel-level networking support (base)")
        else
            EXCLUDED_FEATURES+=("kernel-level networking support (base)")
        fi

        if $ENABLE_NET_ETH; then
            INCLUDED_FEATURES+=("kernel-level networking support (ethernet)")
        else
            EXCLUDED_FEATURES+=("kernel-level networking support (ethernet)")
        fi

        if $ENABLE_NET_PCMCIA; then
            INCLUDED_FEATURES+=("kernel-level networking support (PCMCIA)")
        else
            EXCLUDED_FEATURES+=("kernel-level networking support (PCMCIA)")
        fi

        if $ENABLE_NFS; then
            INCLUDED_FEATURES+=("kernel-level NFS support")
        else
            EXCLUDED_FEATURES+=("kernel-level NFS support")
        fi

        if $ENABLE_NTFS; then
            INCLUDED_FEATURES+=("kernel-level NTFS filesystem support")
        else
            EXCLUDED_FEATURES+=("kernel-level NTFS filesystem support")
        fi

        if $ENABLE_PCMCIA; then
            INCLUDED_FEATURES+=("kernel-level PCMCIA support")
        else
            EXCLUDED_FEATURES+=("kernel-level PCMCIA support")
        fi

        if $ENABLE_PREEMPT_FULL; then
            INCLUDED_FEATURES+=("full kernel preemption model")
        else
            EXCLUDED_FEATURES+=("full kernel preemption model")
        fi

        if $ENABLE_SATA; then
            INCLUDED_FEATURES+=("kernel-level SATA support")
        else
            EXCLUDED_FEATURES+=("kernel-level SATA support")
        fi

        if $ENABLE_SCSI_EXP; then
            INCLUDED_FEATURES+=("kernel-level SCSI media changer & tape drive support")
        else
            EXCLUDED_FEATURES+=("kernel-level SCSI media changer & tape drive support")
        fi

        if $ENABLE_SOUND; then
            INCLUDED_FEATURES+=("kernel-level sound support")
        else
            EXCLUDED_FEATURES+=("kernel-level sound support")
        fi

        if $ENABLE_SYSVIPC; then
            INCLUDED_FEATURES+=("kernel-level System V IPC support")
        else
            EXCLUDED_FEATURES+=("kernel-level System V IPC support")
        fi

        if $ENABLE_TASKSTATS; then
            INCLUDED_FEATURES+=("kernel-level taskstats support")
        else
            EXCLUDED_FEATURES+=("kernel-level taskstats support")
        fi

        if $ENABLE_UNICODE_CF; then
            INCLUDED_FEATURES+=("kernel-level Unicode casefolding support")
        else
            EXCLUDED_FEATURES+=("kernel-level Unicode casefolding support")
        fi

        if $ENABLE_USB; then
            INCLUDED_FEATURES+=("kernel-level USB & HID support")
        else
            EXCLUDED_FEATURES+=("kernel-level USB & HID support")
        fi

        if $ENABLE_VM86; then
            INCLUDED_FEATURES+=("kernel-level VM86 support")
        else
            EXCLUDED_FEATURES+=("kernel-level VM86 support")
        fi

        if $ENABLE_XFS; then
            INCLUDED_FEATURES+=("kernel-level XFS filesystem support")
        else
            EXCLUDED_FEATURES+=("kernel-level XFS filesystem support")
        fi

        if $ENABLE_ZSWAP; then
            INCLUDED_FEATURES+=("kernel-level zswap support")
        else
            EXCLUDED_FEATURES+=("kernel-level zswap support")
        fi
    elif [ "$ID" == "shork-diskette" ]; then
        if $ENABLE_CDROM; then
            INCLUDED_FEATURES+=("kernel-level block device support")
        else
            EXCLUDED_FEATURES+=("kernel-level block device support")
        fi
    fi

    # BusyBox features
    if [[ "$ID" == "shork-"*86 ]]; then
        if $ENABLE_HELP_VERBOSE; then
            INCLUDED_FEATURES+=("BusyBox verbose --help")
        else
            EXCLUDED_FEATURES+=("BusyBox verbose --help")
        fi
    fi

    # Misc features
    if [[ "$ID" == "shork-"*86 ]]; then
        if [ -d "${DESTDIR}/usr/share/keymaps" ]; then
            INCLUDED_FEATURES+=("console-data ${CON_DATA_VER} & KBD ${KBD_VER} keymaps pack")
        else
            EXCLUDED_FEATURES+=("console-data ${CON_DATA_VER} & KBD ${KBD_VER} keymaps pack")
        fi

        if [ -d "${DESTDIR}/usr/share/consolefonts" ]; then
            INCLUDED_FEATURES+=("console-setup ${CON_SETUP_VER} console fonts pack")
        else
            EXCLUDED_FEATURES+=("console-setup ${CON_SETUP_VER} console fonts pack")
        fi

        check_installed_file "musl for TCC ${MUSL_VER}" "/usr/local/musl/lib/libc.so"
    fi
    if [[ "$ID" == "shork-"*86 ]] || [ "$ID" == "shork-disc" ] ; then
        check_installed_file "pci.ids database" "/usr/share/misc/pci.ids"
    fi

    # SHORKUTILS
    if [ "$BUILD_TYPE" != "micro" ]; then
        check_installed_file "SHORKFETCH ${SHORKFETCH_VER}" "/usr/bin/shorkfetch"
        check_installed_file "SHORKHELP" "/usr/bin/shorkhelp"
        if [[ "$ID" == "shork-"*86 ]]; then
            check_installed_file "SHORKBIN" "/usr/bin/shorkbin"
            check_installed_file "SHORKDIR" "/usr/bin/shorkdir"
            check_installed_file "SHORKGUI" "/usr/bin/shorkgui"
            check_installed_file "SHORKOFF" "/sbin/shorkoff"
            check_installed_file "SHORKSET" "/usr/libexec/shorkset"
            check_installed_file "SHORKUT" "/sbin/shorkut"
        fi
        if [ "$ID" == "shork-disc" ]; then
            check_installed_file "SHORKSTALL" "/usr/bin/shorkstall"
            check_installed_file "SHORKUT" "/sbin/shorkut"
        fi
    fi

    # SHORKTAINMENT
    if [ "$ID" != "shork-diskette" ]; then
        check_installed_file "SHORKLOCOMOTIVE" "/usr/bin/shorklocomotive"
        check_installed_file "SHORKMATRIX" "/usr/bin/shorkmatrix"
        check_installed_file "SHORKMINES" "/usr/bin/shorkmines"
        check_installed_file "SHORKSAY" "/usr/bin/shorksay"
    fi

    # SHORKGUI
    if [[ "$ID" == "shork-"*86 ]]; then
        check_installed_file "oneko" "/usr/bin/oneko"
        check_installed_file "st" "/usr/bin/st"
        check_installed_file "twm" "/usr/bin/twm"
        check_installed_file "xcalc" "/usr/bin/xcalc"
        check_installed_file "xclock" "/usr/bin/xclock"
        check_installed_file "xeyes" "/usr/bin/xeyes"
        check_installed_file "xli" "/usr/bin/xli"
        check_installed_file "xload" "/usr/bin/xload"
        check_installed_file "Xfbdev" "/usr/bin/Xfbdev"
        check_installed_file "xset" "/usr/bin/xset"
    fi

    # SHORKTUI
    if [[ "$ID" == "shork-"*86 ]]; then
        check_installed_file "GCC ${GCC_VER} + musl" "/opt/${CROSS_ARCH}-linux-musl-native/bin/gcc"
        check_installed_file "GNU Binutils ${BINUTILS_VER}" "/opt/${CROSS_ARCH}-linux-musl-native/bin/ar"
        check_installed_file "x3270 ${C3270_VER}" "/usr/bin/c3270"
        check_installed_file "Cscope ${CSCOPE_VER}" "/usr/bin/cscope"
        check_installed_file "Universal Ctags ${CTAGS_VER}" "/usr/bin/ctags"
        check_installed_file "cURL ${CURL_VER}" "/usr/bin/curl"
        check_installed_file "dialog ${DIALOG_VER}" "/usr/bin/dialog"
        check_installed_file "tnftp ${TNFTP_VER}" "/usr/bin/ftp"
        check_installed_file "Git ${GIT_VER}" "/usr/bin/git"
        check_installed_file "htop ${HTOP_VER}" "/usr/bin/htop"
        check_installed_file "GNU Indent ${INDENT_VER}" "/usr/bin/indent"
        check_installed_file "Joe's Own Editor ${JOE_VER}" "/usr/bin/joe"
        check_installed_file "Lua ${LUA_VER}" "/usr/bin/lua"
        check_installed_file "Lynx ${LYNX_VER}" "/usr/bin/lynx"
        check_installed_file "GNU Make ${MAKE_VER}" "/usr/bin/make"
        check_installed_file "Mg ${MG_VER}" "/usr/bin/mg"
        check_installed_file "MicroPython ${MICROPYTHON_VER}" "/usr/bin/micropython"
        check_installed_file "mpg321 ${MPG321_VER}" "/usr/bin/mpg321"
        check_installed_file "mt-st ${MT_ST_VER}" "/bin/mt"
        check_installed_file "GNU nano ${NANO_VER}" "/usr/bin/nano"
        check_installed_file "NASM ${NASM_VER}" "/usr/bin/nasm"
        check_installed_file "Dropbear ${DROPBEAR_VER}" "/usr/bin/ssh"
        check_installed_file "sc-im ${SC_IM_VER}" "/usr/bin/sc-im"
        check_installed_file "Tiny C Compiler ${TCC_VER}" "/usr/local/bin/i386-tcc"
        check_installed_file "tic ${NCURSES_VER}" "/usr/bin/tic"
        check_installed_file "Tilde ${TILDE_VER}" "/usr/bin/tilde"
        check_installed_file "tmux ${TMUX_VER}" "/usr/bin/tmux"
        check_installed_file "tn5250 ${TN5250_VER}" "/usr/bin/tn5250"
        check_installed_file "Vim ${VIM_VER}" "/usr/bin/vim"
        check_installed_file "sudo ${SUDO_VER}" "/usr/bin/sudo"
        check_installed_file "GnuPG ${GNUPG_VER}" "/usr/bin/gpg"
        check_installed_file "PatchELF ${PATCHELF_VER}" "/usr/bin/patchelf"
        check_installed_file "lsb-release-minimal ${LSB_RELEASE_MIN_VER}" "/usr/bin/lsb_release"
        check_installed_file "jq ${JQ_VER}" "/usr/bin/jq"
        check_installed_file "gpm ${GPM_VER}" "/usr/sbin/gpm"
        check_installed_file "GNU Midnight Commander ${MIDNIGHT_CMDR_VER}" "/usr/bin/mc"
        check_installed_file "BIND 9 DNS utilities ${BIND9_VER}" "/usr/bin/dig"
        check_installed_file "New BSD Games ${NBSDGAMES_VER}" "/usr/bin/nbsdgames"
        check_installed_file "CTris" "/usr/bin/ctris"
        check_installed_file "chrony ${CHRONY_VER}" "/usr/bin/chronyc"
        check_installed_file "tcpdump ${TCPDUMP_VER}" "/usr/bin/tcpdump"
        check_installed_file "NetHack ${NETHACK_VER}" "/usr/bin/nethack"
        check_installed_file "pcmciautils ${PCMCIAUTILS_VER}" "/sbin/lspcmcia"
    fi
    if [[ "$ID" == "shork-"*86 ]] || [ "$ID" == "shork-disc" ]; then
        check_installed_file "util-linux ${UTIL_LINUX_VER}" "/usr/bin/whereis"
        check_installed_file "file ${FILE_VER}" "/usr/bin/file"
        check_installed_file "strace ${STRACE_VER}" "/usr/bin/strace"
        check_installed_file "dosfstools ${DOSFSTOOLS_VER}" "/sbin/fatlabel"
        check_installed_file "e2fsprogs ${E2FSPROGS_VER}" "/usr/bin/chattr"
        check_installed_file "Ncdu ${NCDU_VER}" "/usr/bin/ncdu"
        check_installed_file "memtester ${MEMTESTER_VER}" "/usr/bin/memtester"
        check_installed_file "isapnptools ${ISAPNPTOOLS_VER}" "/sbin/isapnp"
        check_installed_file "pciutils ${PCIUTILS_VER}" "/usr/sbin/setpci"
        check_installed_file "lshw ${LSHW_VER}" "/usr/sbin/lshw"
        check_installed_file "sysfsutils ${SYSFSUTILS_VER}" "/usr/bin/systool"
        check_installed_file "dmidecode ${DMIDECODE_VER}" "/usr/sbin/dmidecode"
        check_installed_file "hdparm ${HDPARM_VER}" "/sbin/hdparm"
        check_installed_file "sdparm ${SDPARM_VER}" "/usr/bin/sdparm"
        check_installed_file "setserial ${SETSERIAL_VER}" "/usr/sbin/setserial"
        check_installed_file "GNU Mtools ${MTOOLS_VER}" "/usr/bin/mtools"
        check_installed_file "exfatprogs ${EXFATPROGS_VER}" "/usr/sbin/mkfs.exfat"
        check_installed_file "ntfsprogs-plus ${NTFSPROGS_PLUS_VER}" "/usr/sbin/mkntfs"
        check_installed_file "fdutils ${FDUTILS_VER}" "/usr/bin/superformat"
        check_installed_file "xfsprogs ${XFSPROGS_VER}" "/usr/sbin/mkfs.xfs"
        check_installed_file "btrfs-progs ${BTRFS_PROGS_VER}" "/usr/bin/mkfs.btrfs"
        check_installed_file "GPT fdisk ${GPTFDISK_VER}" "/usr/sbin/gdisk"
    fi

    if [[ ${#INCLUDED_FEATURES[@]} -gt 0 ]]; then
        readarray -t INCLUDED_FEATURES < <(printf '%s\n' "${INCLUDED_FEATURES[@]}" | sort -f)
    fi
    if [[ ${#EXCLUDED_FEATURES[@]} -gt 0 ]]; then
        readarray -t EXCLUDED_FEATURES < <(printf '%s\n' "${EXCLUDED_FEATURES[@]}" | sort -f)
    fi
}

# Generate a report to go in the images folder to indicate details about this build
generate_report()
{
    DATE=$(date "+%Y-%m-%d  %H:%M:%S")
    END_TIME=$(date +%s)
    TOTAL_SECONDS=$(( END_TIME - START_TIME ))
    MINS=$(( TOTAL_SECONDS / 60 ))
    SECS=$(( TOTAL_SECONDS % 60 ))

    TARGET_ARCH_STR="486SX"
    if [ "$TARGET_ARCH" = "486DX" ]; then
        TARGET_ARCH_STR="486DX/487SX"
    elif [ "$TARGET_ARCH" = "586" ]; then
        TARGET_ARCH_STR="\"586\" w/o TSC"
    elif [ "$TARGET_ARCH" = "586TSC" ]; then
        TARGET_ARCH_STR="586 w/ TSC"
    elif [ "$TARGET_ARCH" = "586MMX" ]; then
        TARGET_ARCH_STR="586 w/ TSC & MMX"
    fi

    BUSYBOX_VER="${BUSYBOX_VER//_/.}"

    local lines=(
        "============================================================================"
        "==                        SHORK after-build report                        =="
        "============================================================================"
        "==                          $DATE                          =="
        "============================================================================"
        ""
        "OS/version:          $DIST $VERSION"
        "Architecture:        $TARGET_ARCH_STR"
        "Kernel:              Linux $LINUX_VER"
        "Base:                BusyBox $BUSYBOX_VER"
        "Bootloader:          $BOOTLDR_USED"
    )

    if [[ "$ID" == "shork-"*86 ]]; then
        lines+=(
            ""
            "Build type:          $BUILD_TYPE"
            "Build time:          $MINS minutes, $SECS seconds"
        )
    else
        lines+=(
            ""
            "Build time:          $MINS minutes, $SECS seconds"
        )
    fi

    if [ -n "$USED_PARAMS" ]; then
        lines+=(
            "Build parameters:$USED_PARAMS"
        )
    fi
    
    if $DOTENV_USED; then
        lines+=(".env used:           yes")
    else
        lines+=(".env used:           no")
    fi

    if [[ "$ID" == "shork-"*86 ]]; then
        lines+=(
            ""
            "Est. minimum RAM:    ${EST_MIN_RAM}"
            "Total disk size:     ${TOTAL_DISK_SIZE}MiB"
        )

        if $ENABLE_BOOT_PART; then
            lines+=("Boot partition size: ${BOOT_PART_SIZE}MiB")
        fi

        lines+=("Root partition size: ${ROOT_PART_SIZE}MiB")

        if [ "$TARGET_SWAP" -ne 0 ]; then
            lines+=("Swap partition size: ${TARGET_SWAP}MiB")
        fi

        lines+=(
            "CHS geometry:        $DISK_CYLINDERS/$DISK_HEADS/$DISK_SECTORS_TRACK"
        )

        if $ENABLE_MENU; then
            lines+=("Boot style:          menu")
        else
            lines+=("Boot style:          boot only")
        fi
    elif [ "$ID" == "shork-disc" ]; then
        DISC_B=$(stat -c%s "${CURR_DIR}/images/${ID}.iso")
        DISC_MB=$(echo "scale=2; $DISC_B / 1000000" | bc)
        lines+=(
            ""
            "Est. minimum RAM:    ${EST_MIN_RAM}"
            "Disc size:           ${DISC_MB}MB"
        )
    elif [ "$ID" == "shork-diskette" ]; then
        DISKETTE_B=$(( 1440 * TARGET_DISK ))
        DISKETTE_MB=$(echo "scale=2; $DISKETTE_B / 1000" | bc)
        lines+=(
            ""
            "Est. minimum RAM:    ${EST_MIN_RAM}"
            "Diskette size:       ${DISKETTE_MB}MB"
        )
    fi



    if [[ ${#INCLUDED_BB_CMDS[@]} -gt 0 ]]; then
        INCL_BB_CMDS_LINES=()
        line=""
        for CMD in "${INCLUDED_BB_CMDS[@]}"; do
            if [[ -z "$line" ]]; then
                NEW="$CMD"
            else
                NEW="$line, $CMD"
            fi
            if (( ${#NEW} > 76 )); then
                INCL_BB_CMDS_LINES+=("$line")
                line="$CMD"
            else
                line="$NEW"
            fi
        done
        INCL_BB_CMDS_LINES+=("$line")

        lines+=(
            ""
            "Included BusyBox commands:"
        )
        for l in "${INCL_BB_CMDS_LINES[@]}"; do
            lines+=("$l")
        done
    fi



    if [[ ${#INCLUDED_FEATURES[@]} -gt 0 ]]; then
        lines+=(
            ""
            "Included programs & features:"
        )
        for feat in "${INCLUDED_FEATURES[@]}"; do
            lines+=(" * $feat")
        done
    fi



    if [[ "$ID" == "shork-"*86 ]] && [[ ${#EXCLUDED_BB_CMDS[@]} -gt 0 ]]; then
        EXCL_BB_CMDS_LINES=()
        line=""
        for CMD in "${EXCLUDED_BB_CMDS[@]}"; do
            if [[ -z "$line" ]]; then
                NEW="$CMD"
            else
                NEW="$line, $CMD"
            fi
            if (( ${#NEW} > 76 )); then
                EXCL_BB_CMDS_LINES+=("$line")
                line="$CMD"
            else
                line="$NEW"
            fi
        done
        EXCL_BB_CMDS_LINES+=("$line")

        lines+=(
            ""
            "Excluded BusyBox commands:"
        )
        for l in "${EXCL_BB_CMDS_LINES[@]}"; do
            lines+=("$l")
        done
    fi



    if [[ ${#EXCLUDED_FEATURES[@]} -gt 0 ]]; then
        lines+=(
            ""
            "Excluded programs & features:"
        )
        for feat in "${EXCLUDED_FEATURES[@]}"; do
            lines+=(" * $feat")
        done
    fi



    if $DOTENV_USED; then
         if [ -f "${CURR_DIR}/.env" ]; then
            lines+=(
                ""
                ".env contents:"
            )
            while IFS= read -r envline; do
                case "$envline" in
                    ROOT_PASSWD=*)
                        lines+=("ROOT_PASSWD=*REDACTED*")
                        ;;
                    *)
                        lines+=("$envline")
                        ;;
                esac
            done < "${CURR_DIR}/.env"
        fi
    fi

    printf "%b\n" "${lines[@]}" | tee "${CURR_DIR}/images/report.txt" > /dev/null
}



get_sudo
fix_perms

mkdir -p {build/modules,"${STAGE_DIR}",build/staging,images,packages}

if ! $DONT_DEL_ROOT; then
    delete_root_dir
fi

get_prerequisites
check_host_tc_versions
get_musl_cross

case ":$PATH:" in
  *:"$PREFIX/bin":*) ;;
  *) PATH="$PREFIX/bin:$PATH" ;;
esac
export PATH

if ! $SKIP_BB; then
    get_busybox
fi

get_gpm
get_ncurses
if [ "$BUILD_TYPE" != "micro" ] && [ "$BUILD_TYPE" != "mini" ]; then
    get_tic
fi

if $INCLUDE_STRACE; then
    get_strace
fi
if $INCLUDE_UTIL_LINUX; then
    get_util_linux
fi

if ! $SKIP_KRN; then
    get_kernel
fi
if [[ "$ID" == "shork-"*86 ]]; then
    copy_modules
fi

# Compile prerequisites
if $NEED_RUST; then
    get_rust
fi
if $NEED_ZLIB; then
    get_zlib
fi
if $NEED_OPENSSL; then
    get_openssl
fi
if $NEED_CURL; then
    get_curl
fi
if $NEED_LIBAO; then
    get_libao
fi
if $NEED_LIBEVENT; then
    get_libevent
fi
if $NEED_LIBID3TAG; then
    get_libid3tag
fi
if $NEED_LIBMAD; then
    get_libmad
fi
if $NEED_LIBXLSXWRITER; then
    get_libxlsxwriter
fi
if $NEED_LIBXML2; then
    get_libxml2
fi
if $NEED_LIBZIP; then
    get_libzip
fi
if $NEED_LIBUUID; then
    get_libuuid
fi
if $NEED_X86EMU; then
    get_x86emu
fi
if $NEED_LIBUNISTRING; then
    get_libunistring
fi
if $NEED_LIBTOOL; then
    get_libtool_tilde
fi
if $NEED_LIBTRANSCRIPT; then
    get_libtranscript
fi
if $NEED_LIBT3CONFIG; then
    get_libt3config
fi
if $NEED_LIBT3KEY; then
    get_libt3key
fi
if $NEED_LIBT3WINDOW; then
    get_libt3window
fi
if $NEED_PCRE2; then
    get_pcre2
fi
if $NEED_LIBT3WIDGET; then
    get_libt3widget
fi
if $NEED_LIBT3HIGHLIGHT; then
    get_libt3highlight
fi
if $NEED_GCCGO; then
    get_gccgo
fi
if $NEED_LIBSOFTFP;then
    get_libsoftfp
fi
if $NEED_NPTH; then
    get_npth
fi
if $NEED_LIBGPG_ERROR; then
    get_libgpg_error
fi
if $NEED_LIBGCRYPT; then
    get_libgcrypt
fi
if $NEED_LIBASSUAN; then
    get_libassuan
fi
if $NEED_LIBKSBA; then
    get_libksba
fi
if $NEED_LIBFFI; then
    get_libffi
fi
if $NEED_GLIB; then
    get_glib
fi
if $NEED_LIBSSH2; then
    get_libssh2
fi
if $NEED_CARES; then
    get_cares
fi
if $NEED_LIBSSH; then
    get_libssh
fi
if $NEED_LIBPCAP; then
    get_libpcap
fi
if $NEED_LIBSMI; then
    get_libsmi
fi
if $NEED_GMP; then
    get_gmp
fi
if $NEED_NETTLE; then
    get_nettle
fi
if $NEED_LIBTASN1; then
    get_libtasn1
fi
if $NEED_BROTLI; then
    get_brotli
fi
if $NEED_ZSTD; then
    get_zstd
fi
if $NEED_LIBIDN2; then
    get_libidn2
fi
if $NEED_GNUTLS; then
    get_gnutls
fi
if $NEED_KRB5; then
    get_krb5
fi
if $NEED_XXHASH; then
    get_xxhash
fi
if $NEED_LZ4; then
    get_lz4
fi
if $NEED_SNAPPY; then
    get_snappy
fi
if $NEED_LIBLUA; then
    get_liblua
fi
if $NEED_LIBNL; then
    get_libnl
fi
if $NEED_LIBCAP; then
    get_libcap
fi
if $NEED_LOADKEYS; then
    get_kbd
fi
if $NEED_LIBURCU; then
    get_liburcu
fi
if $NEED_LIBUV; then
    get_libuv
fi
if $NEED_LIBB64; then
    get_libb64
fi
if $NEED_SLANG; then
    get_slang
fi
if $NEED_LIBSYSFS; then
    get_libsysfs
fi
if $NEED_LIBBLKID; then
    get_libblkid
fi
if $NEED_MUSL_FTS; then
    get_musl_fts
fi
if $NEED_LIBMOUNT; then
    get_libmount
fi
if $NEED_LIBTIRPC; then
    get_libtirpc
fi
if $NEED_SQLITE; then
    get_sqlite
fi
if $NEED_ICU; then
    get_icu
fi
if $NEED_INIH; then
    get_inih
fi
if $NEED_LIBEDIT; then
    get_libedit
fi
if $NEED_LIBEXT2FS_LIBCOM_ERR; then
    get_libext2fs_libcom_err
fi
if $NEED_LIBPOPT; then
    get_libpopt
fi

# Compile SHORKGUI
if $INCLUDE_SHORKGUI; then
    prepare_x11
    get_tinyx
    if [[ $USED_WM == "TWM" ]]; then
        get_twm
    fi
    get_oneko
    get_st
    get_xcalc
    get_xclock
    get_xeyes
    get_xli
    get_xload
    get_xset
    fix_perms
fi

if $INCLUDE_CON_FONTS; then
    get_console_fonts
fi

# Compile bunlded programs
# m4 is required to be present before compiling Autoconf
if $INCLUDE_M4; then
    get_prog_tar \
        "usr/bin" \
        "m4" \
        "m4" \
        "${M4_VER}" \
        "m4-${M4_VER}" \
        ".tar.xz" \
        "$M4_SRC" \
        "xf" \
        false \
        false \
        "/usr" \
        ""
fi
if $INCLUDE_AUTOCONF; then
    get_prog_tar \
        "usr/bin" \
        "autoconf" \
        "autoconf" \
        "${AUTOCONF_VER}" \
        "autoconf-${AUTOCONF_VER}" \
        ".tar.xz" \
        "$AUTOCONF_SRC" \
        "xf" \
        false \
        false \
        "/usr" \
        "M4=/usr/bin/m4"
fi
if $INCLUDE_AUTOMAKE; then
    get_prog_tar \
        "usr/bin" \
        "automake" \
        "automake" \
        "${AUTOMAKE_VER}" \
        "automake-${AUTOMAKE_VER}" \
        ".tar.xz" \
        "$AUTOMAKE_SRC" \
        "xf" \
        false \
        false \
        "/usr"
fi
if $INCLUDE_BIND9_DNSUTILS; then
    get_bind9_dnsutils
fi
if $INCLUDE_BTRFS_PROGS; then
    get_prog_tar \
        "usr/bin" \
        "mkfs.btrfs" \
        "btrfs-progs" \
        "${BTRFS_PROGS_VER}" \
        "btrfs-progs-v${BTRFS_PROGS_VER}" \
        ".tar.xz" \
        "${BTRFS_PROGS_SRC}" \
        "xf" \
        false \
        false \
        "/usr" \
        "--build=$("${HOST_CC}" -dumpmachine) --disable-shared --disable-documentation --disable-python --disable-zoned --disable-libudev --disable-backtrace --disable-lzo --with-convert=ext2 PKG_CONFIG='pkg-config --static'" \
        "" \
        "-I${SYSROOT}/usr/include" \
        "-L${SYSROOT}/usr/lib" \
        "-lpthread -Wl,--end-group"
    init_dyn_swap "${DESTDIR}/usr/bin/btrfs" 32
fi
if $INCLUDE_C3270; then
    get_prog_git \
        "usr/bin" \
        "c3270" \
        "c3270" \
        "x3270" \
        "$C3270_SRC" \
        "$C3270_VER" \
        "" \
        false \
        false \
        false \
        "/usr" \
        "--enable-c3270 --disable-x3270 --disable-s3270 --disable-b3270 --disable-tcl3270 --disable-pr3287 --disable-x3270if --disable-playback  --disable-mitm --disable-wc3270" \
        "" \
        "" \
        "-lgpm"
fi
if $INCLUDE_CHRONY; then
    get_prog_tar \
        "usr/bin" \
        "chronyc" \
        "chrony" \
        "${CHRONY_VER}" \
        "chrony-${CHRONY_VER}" \
        ".tar.gz" \
        "$CHRONY_SRC" \
        "xzf" \
        false \
        false \
        "/usr" \
        "-sysconfdir=/etc --localstatedir=/var \
        --chronyrundir=/var/run/chrony --host-system=Linux \
        --host-machine=${ARCH} --with-user=root --with-chronyc-user=root \
        --with-pidfile=/var/run/chrony/chronyd.pid --disable-readline \
        --without-editline --without-nss --without-tomcrypt \
        --without-seccomp --disable-ipv6"
fi
if $INCLUDE_CSCOPE; then
    get_prog_git \
        "usr/bin" \
        "cscope" \
        "cscope" \
        "cscope-cscope" \
        "$CSCOPE_SRC" \
        "v$CSCOPE_VER" \
        "" \
        false \
        true \
        false \
        "/usr" \
        "" \
        "" \
        "" \
        "-lgpm"
fi
if $INCLUDE_CTAGS; then
    get_prog_git \
        "usr/bin" \
        "ctags" \
        "ctags" \
        "ctags" \
        "$CTAGS_SRC" \
        "v$CTAGS_VER" \
        "" \
        true \
        false \
        false \
        "/usr" \
        "--disable-pcre2 --disable-external-sort --disable-yaml --disable-json --disable-iconv --disable-seccomp"
fi
if $INCLUDE_CTRIS; then
    get_ctris
fi
if $INCLUDE_DIALOG; then
    get_prog_tar \
        "usr/bin" \
        "dialog" \
        "dialog" \
        "${DIALOG_VER}" \
        "dialog-${DIALOG_VER}" \
        ".tgz" \
        "$DIALOG_SRC" \
        "xzf" \
        false \
        false \
        "/usr" \
        "" \
        "" \
        "" \
        "-lgpm"
fi
if $INCLUDE_DMIDECODE; then
    get_prog_tar \
        "/usr/sbin" \
        "dmidecode" \
        "dmidecode" \
        "$DMIDECODE_VER" \
        "dmidecode-${DMIDECODE_VER}" \
        ".tar.xz" \
        "$DMIDECODE_SRC" \
        "-xJf" \
        false \
        false \
        "" \
        "" \
        "" \
        "" \
        ""
fi
if $INCLUDE_DOSEMU2; then
    get_prog_tar \
        "usr/bin" \
        "dosemu.bin" \
        "dosemu2" \
        "${DOSEMU2_VER}" \
        "dosemu2-${DOSEMU2_VER}" \
        "" \
        "$DOSEMU2_SRC" \
        "xzf" \
        true \
        false \
        "/usr" \
        "--sysconfdir=/etc --disable-x --disable-sdl --disable-fdpp --disable-dj64 --disable-alsa --disable-libao --disable-ladspa --disable-fluidsynth --disable-midimisc --disable-dlplugins --disable-cpuemu ac_cv_have_decl_MADV_POPULATE_WRITE=no"

    mkdir -p "${DESTDIR}"/root/.dosemu/drive_c

    # Make the dosemu bootstrap script pure shell-compatible and remove
    # unneeded parts
    sed -i -e '1s|^#!/usr/bin/env bash|#!/bin/sh|' \
        -e 's/\$BASHPID/\$\$/g' \
        "${DESTDIR}/usr/bin/dosemu"
    sed -i -e '/^LOCAL_BUILD_PATH=/d' \
        -e '/^LOCAL_BIN_DIR=/d' \
        -e '/if \[ "\$BINDIR" = "\$(realpath -q \$LOCAL_BUILD_PATH\/\$LOCAL_BIN_DIR)" \]; then/,/^  fi$/d' \
        -e 's/if \[ "`id -ur`" -eq 0 \]; then/if [ "$(whoami)" = "root" ]; then/' \
        -e '/if \[ -f "\$LOG_FILE" -a -x "\/usr\/bin\/dpkg-query" \]; then/,/^fi$/d' \
        "${DESTDIR}/usr/bin/dosemu"

    init_dyn_swap "${DESTDIR}/usr/bin/dosemu.bin" 8
    cp "${CURR_DIR}/sysfiles/dos" "${DESTDIR}"/usr/bin/dos
    chmod +x "${DESTDIR}"/usr/bin/dos

    if $INCLUDE_FREEDOS; then
        get_freedos
    else
        rm -rf "${DESTDIR}/root/.dosemu/drive_c/"*
    fi
fi
if $INCLUDE_DOSFSTOOLS; then
    get_prog_git \
        "sbin" \
        "fatlabel" \
        "dosfstools" \
        "dosfstools" \
        "$DOSFSTOOLS_SRC" \
        "v$DOSFSTOOLS_VER" \
        "" \
        true \
        false \
        false \
        "" \
        "--enable-compat-symlinks --sbindir=/sbin"
fi
if $INCLUDE_DROPBEAR; then
    get_dropbear
fi
if $INCLUDE_E2FSPROGS; then
    get_prog_tar \
        "usr/sbin" \
        "e2image" \
        "e2fsprogs" \
        "${E2FSPROGS_VER}" \
        "e2fsprogs-${E2FSPROGS_VER}" \
        ".tar.xz" \
        "${E2FSPROGS_SRC}/v${E2FSPROGS_VER}" \
        "xf" \
        false \
        false \
        "/usr" \
        "--disable-fuse2fs --enable-libuuid --enable-libblkid --disable-uuidd"
fi
if $INCLUDE_EMACS; then
    get_prog_tar \
        "usr/bin" \
        "emacs" \
        "emacs" \
        "${EMACS_VER}" \
        "emacs-${EMACS_VER}" \
        ".tar.xz" \
        "$EMACS_SRC" \
        "xf" \
        false \
        false \
        "/usr" \
        "--without-x --without-ns --without-gsettings --without-gconf --without-imagemagick --without-json --without-modules --without-dbus --without-gpm --without-gtk --without-toolkit-scroll-bars --without-xwidgets --without-libsystemd --without-selinux --with-xml2 --without-harfbuzz --with-gnutls=no --without-sound ac_cv_func_malloc_0_nonnull=yes ac_cv_func_realloc_0_nonnull=yes"
fi
if $INCLUDE_EXFATPROGS; then
    get_prog_git \
        "usr/sbin" \
        "mkfs.exfat" \
        "exfatprogs" \
        "exfatprogs" \
        "$EXFATPROGS_SRC" \
        "$EXFATPROGS_VER" \
        "" \
        true \
        false \
        false \
        "/usr" \
        "--disable-shared"
fi
if $INCLUDE_FILE; then
    get_file
fi
if $INCLUDE_FDUTILS; then
    get_fdutils
fi
if $INCLUDE_GIT; then
    get_git
    init_dyn_swap "${DESTDIR}/usr/bin/git" 8
fi
if $INCLUDE_GNUPG; then
    get_prog_tar \
        "usr/bin" \
        "pinentry-tty" \
        "Pinentry" \
        "${PINENTRY_VER}" \
        "pinentry-${PINENTRY_VER}" \
        ".tar.bz2" \
        "${PINENTRY_SRC}" \
        "xjf" \
        false \
        false \
        "/usr" \
        "--sysconfdir=/etc --enable-pinentry-tty --disable-pinentry-curses --disable-pinentry-qt --disable-pinentry-qt5 --disable-pinentry-gtk2 --disable-pinentry-gnome3 --disable-pinentry-tqt --disable-pinentry-qt4 --disable-pinentry-emacs --disable-pinentry-fltk --disable-pinentry-efl --disable-libsecret --without-libsecret GPG_ERROR_CONFIG=${SYSROOT}/usr/bin/gpg-error-config GPGRT_CONFIG=${SYSROOT}/usr/bin/gpgrt-config LIBASSUAN_CONFIG=${SYSROOT}/usr/bin/libassuan-config PKG_CONFIG_PATH=${SYSROOT}/usr/lib/pkgconfig" \
        "" \
        "" \
        "-lgcc"

    get_prog_tar \
        "usr/bin" \
        "gpg" \
        "GnuPG" \
        "${GNUPG_VER}" \
        "gnupg-${GNUPG_VER}" \
        ".tar.bz2" \
        "${GNUPG_SRC}" \
        "xjf" \
        false \
        false \
        "/usr" \
        "--enable-static --disable-shared --disable-doc --disable-ldap --disable-nls --disable-gpgsm --disable-scdaemon --disable-card-support --disable-wks-tools --disable-sqlite --disable-tofu --disable-dirmngr --disable-photo-viewers --disable-ntbtls --disable-gnutls GPG_ERROR_CONFIG=${SYSROOT}/usr/bin/gpg-error-config GPGRT_CONFIG=${SYSROOT}/usr/bin/gpgrt-config LIBGCRYPT_CONFIG=${SYSROOT}/usr/bin/libgcrypt-config LIBASSUAN_CONFIG=${SYSROOT}/usr/bin/libassuan-config KSBA_CONFIG=${SYSROOT}/usr/bin/ksba-config NPTH_CONFIG=${SYSROOT}/usr/bin/npth-config PKG_CONFIG_PATH=${SYSROOT}/usr/lib/pkgconfig" \
        "" \
        "" \
        "-lgcc"
fi
if $INCLUDE_GPTFDISK; then
    get_gptfdisk
fi
if $INCLUDE_HDPARM; then
    get_hdparm
fi
if $INCLUDE_HTOP; then
    get_htop
fi
if $INCLUDE_HWINFO; then
    get_hwinfo
fi
if $INCLUDE_INDENT; then
    get_prog_tar \
        "usr/bin" \
        "indent" \
        "indent" \
        "${INDENT_VER}" \
        "indent-${INDENT_VER}" \
        ".tar.xz" \
        "$INDENT_SRC" \
        "xf" \
        false \
        false \
        "/usr" \
        ""
fi
if $INCLUDE_ISAPNPTOOLS; then
    get_prog_git \
        "sbin" \
        "isapnp" \
        "isapnptools" \
        "isapnptools" \
        "$ISAPNPTOOLS_SRC" \
        "isapnptools-$ISAPNPTOOLS_VER" \
        "isapnptools/1.27-musl-del-old-url.patch" \
        false \
        false \
        true \
        "/usr" \
        "--sbindir=/sbin" \
        "-fcommon -DHAVE_STRNCASECMP -include stddef.h -include stdlib.h -include string.h -include unistd.h"
fi
if $INCLUDE_JOE; then
    get_joe
fi
if $INCLUDE_JQ; then
    get_prog_git \
        "usr/bin" \
        "jq" \
        "jq" \
        "jq" \
        "$JQ_SRC" \
        "jq-$JQ_VER" \
        "" \
        false \
        true \
        false \
        "/usr" \
        "--with-oniguruma=builtin"
fi
if $INCLUDE_LIBTOOL; then
    get_prog_tar \
        "usr/bin" \
        "libtool" \
        "libtool" \
        "${LIBTOOL_VER}" \
        "libtool-${LIBTOOL_VER}" \
        ".tar.xz" \
        "$LIBTOOL_SRC" \
        "xf" \
        false \
        false \
        "/usr"
fi
if $INCLUDE_LSB_RELEASE_MIN; then
    get_lsb_release_minimal
fi
if $INCLUDE_LSHW; then
    get_lshw
fi
if $INCLUDE_LUA; then
    get_lua
fi
if $INCLUDE_LYNX; then
    get_prog_git \
        "usr/bin" \
        "lynx" \
        "lynx" \
        "lynx-snapshots" \
        "$LYNX_SRC" \
        "v$LYNX_VER" \
        "" \
        false \
        false \
        false \
        "/usr" \
        "--with-ssl --with-ssl-dir=\"$SYSROOT\" --with-openssl --enable-mouse" \
        "" \
        "" \
        "-lncursesw -ltinfo -latomic -lgpm"
fi
if $INCLUDE_MAKE; then
    get_prog_tar \
        "usr/bin" \
        "make" \
        "make" \
        "${MAKE_VER}" \
        "make-${MAKE_VER}" \
        ".tar.gz" \
        "$MAKE_SRC" \
        "xzf" \
        false \
        false \
        "/usr" \
        ""
fi
if $INCLUDE_MEMTESTER; then
    get_memtester
fi
if $INCLUDE_MG; then
    get_mg
fi
if $INCLUDE_MICRO; then
    get_micro
fi
if $INCLUDE_MICROPYTHON; then
    get_micropython
fi
if $INCLUDE_MIDNIGHT_CMDR; then
    get_prog_git \
        "usr/bin" \
        "mc" \
        "mc" \
        "mc" \
        "$MIDNIGHT_CMDR_SRC" \
        "$MIDNIGHT_CMDR_VER" \
        "" \
        true \
        false \
        false \
        "/usr" \
        "--with-screen=ncurses --without-x --disable-mclib --enable-vfs-sftp " \
        "-I${SYSROOT}/usr/include -I${PREFIX}/include" \
        "-L${SYSROOT}/usr/lib -L${PREFIX}/lib" \
        "-Wl,--start-group -lssh2 -lcrypto -lz -lpcre2-8 -Wl,-Bstatic -latomic -lncursesw -ltinfo -lgpm -Wl,--end-group"
    init_dyn_swap "${DESTDIR}/usr/bin/mc" 4
fi
if $INCLUDE_MPG321; then
    get_mpg321
fi
if $INCLUDE_MT_ST; then
    get_prog_git \
        "bin" \
        "mt" \
        "mt-st" \
        "mt-st" \
        "$MT_ST_SRC" \
        "v$MT_ST_VER" \
        "" \
        false \
        false \
        false \
        "/usr" \
        ""
fi
if $INCLUDE_MTOOLS; then
    get_prog_tar \
        "/usr/bin" \
        "mtools" \
        "mtools" \
        "$MTOOLS_VER" \
        "mtools-${MTOOLS_VER}" \
        ".tar.bz2" \
        "$MTOOLS_SRC" \
        "-xjf" \
        false \
        false \
        "/usr" \
        "--disable-floppyd --without-x" \
        "" \
        "" \
        ""
fi
if $INCLUDE_NANO; then
    get_nano
fi
if $INCLUDE_NASM; then
    get_nasm
fi
if $INCLUDE_NBSDGAMES; then
    get_nbsdgames
fi
if $INCLUDE_NCDU; then
    get_prog_tar \
        "usr/bin" \
        "ncdu" \
        "ncdu" \
        "${NCDU_VER}" \
        "ncdu-${NCDU_VER}" \
        ".tar.gz" \
        "${NCDU_SRC}" \
        "xzf" \
        false \
        false \
        "/usr" \
        "" \
        "" \
        "" \
        "-lgpm"
fi
if $INCLUDE_NETHACK; then
    get_nethack
fi
if $INCLUDE_NFS_UTILS; then
    get_prog_tar \
        "sbin" \
        "mount.nfs" \
        "nfs-utils" \
        "${NFS_UTILS_VER}" \
        "nfs-utils-${NFS_UTILS_VER}" \
        ".tar.gz" \
        "${NFS_UTILS_SRC}/${NFS_UTILS_VER}" \
        "xzf" \
        false \
        false \
        "/usr" \
        "--disable-nfsv4 --disable-ipv6 --disable-nfsdctl --disable-gss XML2_CFLAGS=-I${PREFIX}/include/libxml2 XML2_LIBS='-L${PREFIX}/lib -lxml2 -lm'" \
        "-Wno-error" \
        "" \
        "-Wl,--end-group"
fi
if $INCLUDE_NTFSPROGS_PLUS; then
    ACLOCAL_PATH="${SYSROOT}/usr/share/aclocal" \
    get_prog_git \
        "/usr/sbin" \
        "mkntfs" \
        "ntfsprogs-plus" \
        "ntfsprogs-plus" \
        "$NTFSPROGS_PLUS_SRC" \
        "$NTFSPROGS_PLUS_VER" \
        "" \
        true \
        false \
        false \
        "/usr" \
        "--disable-shared --enable-static" \
        "" \
        "" \
        "-lgcrypt -lgpg-error"
fi
if $INCLUDE_PATCHELF; then
    get_prog_tar \
        "usr/bin" \
        "patchelf" \
        "patchelf" \
        "${PATCHELF_VER}" \
        "patchelf-${PATCHELF_VER}" \
        ".tar.gz" \
        "${PATCHELF_SRC}" \
        "xzf" \
        false \
        false \
        "/usr"
fi
if $INCLUDE_PCIUTILS; then
    get_pciutils
fi
if $INCLUDE_PCMCIAUTILS; then
    get_prog_tar \
        "sbin" \
        "pccardctl" \
        "pcmciautils" \
        "$PCMCIAUTILS_VER" \
        "pcmciautils-${PCMCIAUTILS_VER}" \
        ".tar.gz" \
        "$PCMCIAUTILS_SRC" \
        "xzf" \
        false \
        false \
        "" \
        "" \
        "-D_GNU_SOURCE -include sys/types.h -DPCMCIAUTILS_VERSION=\\\"${PCMCIAUTILS_VER}\\\"" \
        "-L${SYSROOT}/usr/lib" \
        "-lsysfs"
fi
if $INCLUDE_PERL; then
    get_perl
    init_dyn_swap "${DESTDIR}/usr/bin/perl"
fi
if $INCLUDE_RUSTID; then
    get_rustid
fi
if $INCLUDE_SC_IM; then
    get_sc_im
fi
if $INCLUDE_SDPARM; then
    get_prog_tar \
        "/usr/bin" \
        "sdparm" \
        "sdparm" \
        "$SDPARM_VER" \
        "sdparm-${SDPARM_VER}" \
        ".tgz" \
        "$SDPARM_SRC" \
        "-xzf" \
        false \
        false \
        "/usr" \
        "" \
        "" \
        "" \
        ""
fi
if $INCLUDE_SETSERIAL; then
    get_setserial
fi
if $INCLUDE_SUDO; then
    get_prog_tar \
        "usr/bin" \
        "sudo" \
        "sudo" \
        "${SUDO_VER}" \
        "sudo-${SUDO_VER}" \
        ".tar.gz" \
        "$SUDO_SRC" \
        "xzf" \
        false \
        false \
        "/usr" \
        "--sysconfdir=/etc --with-runas-group=root --enable-sudoers-group=root --with-rundir=/tmp/run/sudo --with-vardir=/tmp/run/sudo --disable-shared --disable-pie --without-pam --without-pam-session --with-plugindir=/usr/libexec/sudo --enable-static-sudoers --disable-shared-libutil --without-lecture --disable-zlib --disable-openssl --without-sendmail --disable-nls --with-editor=/bin/vi"
fi
if $INCLUDE_SYSFSUTILS; then
    get_prog_git \
        "usr/bin" \
        "systool" \
        "sysfsutils" \
        "sysfsutils" \
        "$SYSFSUTILS_SRC" \
        "v${SYSFSUTILS_VER}" \
        "" \
        false \
        true \
        false \
        "/usr" \
        "--disable-shared --enable-static" \
        "" \
        "" \
        ""
fi
if $INCLUDE_TCC; then
    get_prog_tar \
        "usr/local/musl/lib" \
        "libc.so" \
        "musl" \
        "${MUSL_VER}" \
        "musl-${MUSL_VER}" \
        ".tar.gz" \
        "${MUSL_SRC_1},${MUSL_SRC_2}" \
        "xzf" \
        false \
        false \
        "" \
        ""
    get_tcc
    init_dyn_swap "${DESTDIR}/usr/local/bin/i386-tcc" 16
    ln -sf /usr/local/bin/i386-tcc "${DESTDIR}"/usr/bin/tcc || true
fi
if $INCLUDE_TCPDUMP; then
    get_prog_tar \
        "usr/bin" \
        "tcpdump" \
        "tcpdump" \
        "${TCPDUMP_VER}" \
        "tcpdump-${TCPDUMP_VER}" \
        ".tar.xz" \
        "$TCPDUMP_SRC" \
        "xf" \
        false \
        false \
        "/usr" \
        "--disable-local-libpcap --with-crypto=$SYSROOT --with-smi --without-cap-ng PCAP_CONFIG=$SYSROOT/usr/bin/pcap-config" \
        "" \
        "" \
        "-ldl -lpthread -latomic"
    # Delete versioned copies
    rm -f "${DESTDIR}"/usr/bin/tcpdump.[0-9]*
fi
if $INCLUDE_TILDE; then
    get_tilde
fi
if $INCLUDE_TMUX; then
    get_prog_git \
        "usr/bin" \
        "tmux" \
        "tmux" \
        "tmux" \
        "$TMUX_SRC" \
        "$TMUX_VER" \
        "" \
        true \
        false \
        false \
        "/usr" \
        "LIBS=\"-levent -lncursesw -lutil -lrt -lpthread -lm\""
fi
if $INCLUDE_TN5250; then
    get_tn5250
fi
if $INCLUDE_TNFTP; then
    get_tnftp
fi
if $INCLUDE_TSHARK; then
    get_tshark
    init_dyn_swap "${DESTDIR}/usr/bin/tshark"
fi
if $INCLUDE_VIM; then
    get_vim
    init_dyn_swap "${DESTDIR}/usr/bin/vim" 16
fi
if $INCLUDE_XFSPROGS; then
    get_prog_tar \
        "usr/sbin" \
        "mkfs.xfs" \
        "xfsprogs" \
        "${XFSPROGS_VER}" \
        "xfsprogs-${XFSPROGS_VER}" \
        ".tar.xz" \
        "${XFSPROGS_SRC}" \
        "xf" \
        false \
        false \
        "/usr" \
        "--build=$("${HOST_CC}" -dumpmachine) --disable-shared --disable-scrub --enable-editline=yes --disable-gettext --disable-healer --with-systemd-unit-dir=no --with-crond-dir=no --with-udev-rule-dir=no BUILD_CC=${HOST_CC} BUILD_CFLAGS=-O2 CXX='${CXX_STATIC}' CXXFLAGS='${CFLAGS_NOPIE} -ffunction-sections -fdata-sections'" \
        "-Dhist_init=xfs_hist_init" \
        "-Wl,-u,tgetent -Wl,-u,tgetnum -Wl,-u,tgetstr -Wl,-u,tgetflag -Wl,-u,tgoto -Wl,-u,tputs -lncursesw" \
        "-lncursesw -lpthread -Wl,--end-group"
    init_dyn_swap "${DESTDIR}/usr/sbin/xfs_repair" 32
fi
if $INCLUDE_GCC; then
    get_gcc
    init_dyn_swap "${DESTDIR}/opt/${CROSS_ARCH}-linux-musl-native/bin/gcc"
    init_dyn_swap "${DESTDIR}/opt/${CROSS_ARCH}-linux-musl-native/bin/g++"
    init_dyn_swap "${DESTDIR}/opt/${CROSS_ARCH}-linux-musl-native/bin/gfortran"

    if $INCLUDE_LUA; then
        echo -e "${GREEN}Installing Lua headers and library...${RESET}"
        install -D -m 644 "${CURR_DIR}/build/lua/liblua.a" "$GCC_SYSROOT/lib/liblua.a"
        install -D -m 644 "${CURR_DIR}/build/lua/lua.h" "$GCC_SYSROOT/include/lua.h"
        install -D -m 644 "${CURR_DIR}/build/lua/luaconf.h" "$GCC_SYSROOT/include/luaconf.h"
        install -D -m 644 "${CURR_DIR}/build/lua/lualib.h" "$GCC_SYSROOT/include/lualib.h"
        install -D -m 644 "${CURR_DIR}/build/lua/lauxlib.h" "$GCC_SYSROOT/include/lauxlib.h"
    fi

    if $NEED_CURL; then
        echo -e "${GREEN}Installing libcurl and related headers...${RESET}"
        mkdir -p "$GCC_SYSROOT/include/curl"
        cp "$SYSROOT/include/curl/"*.h "$GCC_SYSROOT/include/curl/"
        install -D -m 644 "$SYSROOT/lib/libcurl.a" "$GCC_SYSROOT/lib/libcurl.a"
    fi

    if $NEED_OPENSSL; then
        echo -e "${GREEN}Installing OpenSSL and related headers...${RESET}"
        mkdir -p "$GCC_SYSROOT/include/openssl"
        cp "$SYSROOT/include/openssl/"*.h "$GCC_SYSROOT/include/openssl/"
        install -D -m 644 "$SYSROOT/lib/libssl.a" "$GCC_SYSROOT/lib/libssl.a"
        install -D -m 644 "$SYSROOT/lib/libcrypto.a" "$GCC_SYSROOT/lib/libcrypto.a"
    fi

    if $NEED_ZLIB; then
        echo -e "${GREEN}Installing zlib and related headers...${RESET}"
        install -D -m 644 "$SYSROOT/usr/include/zlib.h" "$GCC_SYSROOT/include/zlib.h"
        install -D -m 644 "$SYSROOT/usr/include/zconf.h" "$GCC_SYSROOT/include/zconf.h"
        install -D -m 644 "$SYSROOT/usr/lib/libz.a" "$GCC_SYSROOT/lib/libz.a"
    fi
else
    if $INCLUDE_ISAPNPTOOLS; then
        rm -rf "${DESTDIR}/usr/include/isapnp" \
            "${DESTDIR}/usr/lib/libisapnp.a"
    fi
fi

if [ "$BUILD_TYPE" != "micro" ]; then
    get_shorkfetch
    get_shorkhelp
    if [[ "$ID" == "shork-"*86 ]]; then
        get_shorkcommon_sh
        get_shorkbin
        get_shorkdir
        get_shorkoff
        get_shorkset
        get_shorkut
    elif [ "$ID" == "shork-disc" ]; then
        if $INCLUDE_SHORKSTALL; then
            get_shorkstall
        fi
        get_shorkut
    fi

    if $INCLUDE_SHORKTAINMENT; then
        get_shorklocomotive
        get_shorkmatrix
        get_shorkmines
        get_shorksay
    fi
fi

if $TRIM_FAT; then
    trim_fat
fi
copy_licences
if $INCLUDE_TESTS; then
    copy_tests
fi

build_filesystem
set_filesystem_perms
if [ "$ID" == "shork-diskette" ]; then
    compress_filesystem
fi

if $FIX_EXTLINUX; then
    get_patched_xlinux
fi
if [[ "$ID" == "shork-"*86 ]] && [ "$USE_GRUB" = false ]; then
    find_mbr_bin
fi
if [[ "$ID" == "shork-"*86 ]]; then
    build_disk_img
elif [ "$ID" == "shork-disc" ]; then
    build_disc_img
elif [ "$ID" == "shork-diskette" ]; then
    build_diskette_img
fi

get_included_busybox_commands
get_installed_progs_feats
generate_report
if [[ "$ID" == "shork-"*86 ]]; then
    copy_report
    if $ENABLE_VMDK; then
        make_vmdk
    fi
fi
fix_perms
clean_stale_mounts
