Name:           libpciaccess
Version:        0.19.1
Release:        900%{?dist}
Summary:        Standard PCI access library
License:        MIT
URL:            https://gitlab.freedesktop.org/xorg/lib/libpciaccess
Source0:        https://www.x.org/pub/individual/lib/%{name}-%{version}.tar.xz

BuildRequires:  gcc
BuildRequires:  meson
BuildRequires:  ninja-build
BuildRequires:  zlib-devel
BuildRequires:  hwdata-devel

%description
libpciaccess provides generic access to the PCI bus and devices for X.Org
and related graphics utilities.

%package devel
Summary:        Development files for %{name}
Requires:       %{name}%{?_isa} = %{version}-%{release}

%description devel
Headers and pkg-config files required to compile against libpciaccess.

%prep
%autosetup -p1

%build
%meson -Dzlib=enabled
%meson_build

%install
%meson_install

%files
%license COPYING
%doc AUTHORS README.md
%{_libdir}/libpciaccess.so.0*

%files devel
%{_includedir}/pciaccess.h
%{_libdir}/libpciaccess.so
%{_libdir}/pkgconfig/pciaccess.pc

%changelog
* Thu Dec 17 2026 Filipe Rosset <rosset.filipe@gmail.com> - 0.19.1-900
- Update to 0.19.1 (Meson build) for Xorg 26.1.0 Copr stack

