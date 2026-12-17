# Update these ABI versions after extracting the 26.1.0 tarball:
# Check hw/xfree86/common/xf86Module.h for ABI_*_VERSION values
%global abi_ansic    0.4
%global abi_videodrv 25.2
%global abi_xinput   24.4
%global abi_extension 10.0

%global pkgname xorg-server

Name:           xorg-x11-server
Version:        26.1.0
Release:        901%{?dist}
Summary:        X.Org X11 X server
License:        MIT AND BSD-3-Clause AND ISC
URL:            https://www.x.org
Source0:        https://www.x.org/pub/individual/xserver/%{pkgname}-%{version}.tar.xz

# Core Build System (Meson/Ninja only - no Autotools)
BuildRequires:  meson >= 1.0.0
BuildRequires:  ninja-build
BuildRequires:  gcc
BuildRequires:  pkgconf-pkg-config
BuildRequires:  bison
BuildRequires:  flex

# Xorg Protocol & PCI/DRM
BuildRequires:  xorg-x11-proto-devel
BuildRequires:  libpciaccess-devel >= 0.19
BuildRequires:  libdrm-devel >= 2.4.109
BuildRequires:  mesa-libGL-devel
BuildRequires:  mesa-libEGL-devel
BuildRequires:  mesa-libgbm-devel
BuildRequires:  libepoxy-devel

# Core X11 Libraries
BuildRequires:  libX11-devel
BuildRequires:  xorg-x11-xtrans-devel
BuildRequires:  libXau-devel
BuildRequires:  libXdmcp-devel
BuildRequires:  libXext-devel
BuildRequires:  libXfixes-devel
BuildRequires:  libXfont2-devel
BuildRequires:  libXi-devel
BuildRequires:  libxkbfile-devel
BuildRequires:  libXmu-devel
BuildRequires:  libXpm-devel
BuildRequires:  libXrender-devel
BuildRequires:  libXres-devel
BuildRequires:  libxshmfence-devel
BuildRequires:  libXt-devel
BuildRequires:  libXtst-devel
BuildRequires:  libXv-devel
BuildRequires:  xcb-util-devel
BuildRequires:  xcb-util-image-devel
BuildRequires:  xcb-util-keysyms-devel
BuildRequires:  xcb-util-renderutil-devel
BuildRequires:  xcb-util-wm-devel
BuildRequires:  pixman-devel

# System / Security / Input
BuildRequires:  dbus-devel
BuildRequires:  libxcvt-devel
BuildRequires:  libtirpc-devel
BuildRequires:  libunwind-devel
BuildRequires:  openssl-devel
BuildRequires:  systemd-devel
BuildRequires:  xkbcomp

%description
X.Org X11 X server (Xorg 26.1.0, Meson build). Provides the non-Xwayland
servers: Xorg, Xephyr, Xnest, and Xvfb.

%package common
Summary:        Xorg server common files
Requires:       xkeyboard-config
Requires:       xkbcomp
Requires:       pixman

%description common
Common data files shared by X.Org servers.

%package Xorg
Summary:        Xorg X server
Requires:       %{name}-common = %{version}-%{release}
Requires:       mesa-dri-drivers
Requires:       xorg-x11-drv-libinput
Provides:       Xorg = %{version}-%{release}
Provides:       xserver-abi(ansic-%{abi_ansic}) = %{abi_ansic}
Provides:       xserver-abi(videodrv-%{abi_videodrv}) = %{abi_videodrv}
Provides:       xserver-abi(xinput-%{abi_xinput}) = %{abi_xinput}
Provides:       xserver-abi(extension-%{abi_extension}) = %{abi_extension}

%description Xorg
X.Org X11 Xorg hardware-accelerated server using the built-in modesetting DDX.

%package Xnest
Summary:        A nested X server
Requires:       %{name}-common = %{version}-%{release}

%description Xnest
Xnest is an X server which has been implemented as an ordinary X application.

%package Xephyr
Summary:        A nested X server with modern X extensions
Requires:       %{name}-common = %{version}-%{release}

%description Xephyr
Xephyr is a kdrive-based nested X server that targets a window on a host X server.

%package Xvfb
Summary:        A virtual framebuffer X server
Requires:       %{name}-common = %{version}-%{release}

%description Xvfb
Xvfb is a virtual framebuffer X server for headless environments.

%package devel
Summary:        SDK for X server driver module development
Requires:       %{name}-common = %{version}-%{release}
Requires:       libpciaccess-devel >= 0.19
Requires:       xorg-x11-proto-devel
Requires:       pixman-devel

%description devel
Headers and pkg-config files required to build Xorg input/video drivers
(such as xorg-x11-drv-libinput).

%prep
%autosetup -n %{pkgname}-%{version} -p1

%build
%meson \
    -Dxorg=true \
    -Dxephyr=true \
    -Dxnest=true \
    -Dxvfb=true \
    -Dglamor=true \
    -Dglx=true \
    -Ddrm=true \
    -Dpciaccess=true \
    -Dsystemd_logind=true \
    -Dsuid_wrapper=true \
    -Dxcsecurity=true \
    -Dxkb_dir=%{_datadir}/X11/xkb \
    -Dxkb_output_dir=%{_localstatedir}/lib/xkb \
    -Dmodule_dir=%{_libdir}/xorg/modules \
    -Ddefault_font_path="catalogue:/etc/X11/fontpath.d,built-ins" \
    -Dbuilder_string="Build ID: %{name} %{version}-%{release}" \
    -Ddevel-docs=false \
    -Ddocs=false

%meson_build

%install
%meson_install

# Ensure pkg-config and module directories exist cleanly
mkdir -p %{buildroot}%{_sysconfdir}/X11/xorg.conf.d
mkdir -p %{buildroot}%{_datadir}/X11/xorg.conf.d

%files common
%{_datadir}/X11/xorg.conf.d/
%{_libdir}/xorg/protocol.txt
%{_mandir}/man1/Xserver.1*

%files Xorg
%{_bindir}/X
%{_bindir}/Xorg
%{_bindir}/gtf
%{_libexecdir}/Xorg
%attr(4755,root,root) %{_libexecdir}/Xorg.wrap
%{_libdir}/xorg/modules/
%dir %{_sysconfdir}/X11/xorg.conf.d
%{_mandir}/man1/Xorg.1*
%{_mandir}/man1/Xorg.wrap.1*
%{_mandir}/man1/gtf.1*
%{_mandir}/man4/*.4*
%{_mandir}/man5/Xwrapper.config.5*
%{_mandir}/man5/xorg.conf.5*
%{_mandir}/man5/xorg.conf.d.5*

%files Xnest
%{_bindir}/Xnest
%{_mandir}/man1/Xnest.1*

%files Xephyr
%{_bindir}/Xephyr
%{_mandir}/man1/Xephyr.1*
%{_mandir}/man1/Xkdrive.1*

%files Xvfb
%{_bindir}/Xvfb
%{_mandir}/man1/Xvfb.1*

%files devel
%{_includedir}/xorg/
%{_libdir}/pkgconfig/xorg-server.pc
%{_datadir}/aclocal/xorg-server.m4

%changelog
* Thu Dec 17 2026 Filipe Rosset <rosset.filipe@gmail.com> - 26.1.0-900
- Initial Copr build of X.Org Server 26.1.0 (pure Meson)

