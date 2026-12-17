%global pkgname xorgproto

Name:           xorg-x11-proto-devel
Version:        2026.1
Release:        900%{?dist}
Summary:        X.Org X11 Protocol headers
License:        MIT AND BSD-3-Clause AND X11
URL:            https://gitlab.freedesktop.org/xorg/proto/xorgproto
Source0:        https://www.x.org/pub/individual/proto/%{pkgname}-%{version}.tar.xz
BuildArch:      noarch

BuildRequires:  gcc
BuildRequires:  meson
BuildRequires:  ninja-build

%description
X.Org X11 protocol headers (xorgproto), including XFixes 6.1 and DPMS 1.2
required by X.Org Server 26.1.0.

%prep
%autosetup -n %{pkgname}-%{version} -p1

%build
%meson
%meson_build

%install
%meson_install

%files
%license COPYING-*
%{_includedir}/X11/
%{_includedir}/GL/
%{_datadir}/pkgconfig/*.pc
%{_datadir}/doc/xorgproto/

%changelog
* Thu Dec 17 2026 Filipe Rosset <rosset.filipe@gmail.com> - 2026.1-900
- Update to 2026.1

* Thu Dec 17 2026 Filipe Rosset <rosset.filipe@gmail.com> - 2025.1-1
- Bump xorgproto to 2025.1 for Xorg 26.1.0 (XFixes 6.1 / DPMS 1.2)

