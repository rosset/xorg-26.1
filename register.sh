PROJECT="xorg-26.1"
REPO_URL="https://github.com/rosset/xorg-26.1.git"
BRANCH="main"

# 1. xorg-x11-proto-devel
copr-cli add-package-scm "$PROJECT" \
  --name xorg-x11-proto-devel \
  --clone-url "$REPO_URL" \
  --commit "$BRANCH" \
  --spec xorg-x11-proto-devel/xorg-x11-proto-devel.spec \
  --method make_srpm \
  --webhook-rebuild on

# 2. libpciaccess
copr-cli add-package-scm "$PROJECT" \
  --name libpciaccess \
  --clone-url "$REPO_URL" \
  --commit "$BRANCH" \
  --spec libpciaccess/libpciaccess.spec \
  --method make_srpm \
  --webhook-rebuild on

# 3. xorg-x11-server
copr-cli add-package-scm "$PROJECT" \
  --name xorg-x11-server \
  --clone-url "$REPO_URL" \
  --commit "$BRANCH" \
  --spec xorg-x11-server/xorg-x11-server.spec \
  --method make_srpm \
  --webhook-rebuild on

# 4. xorg-x11-drv-libinput
copr-cli add-package-scm "$PROJECT" \
  --name xorg-x11-drv-libinput \
  --clone-url "$REPO_URL" \
  --commit "$BRANCH" \
  --spec xorg-x11-drv-libinput/xorg-x11-drv-libinput.spec \
  --method make_srpm \
  --webhook-rebuild on

