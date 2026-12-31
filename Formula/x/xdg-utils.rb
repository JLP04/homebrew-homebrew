class XdgUtils < Formula
  desc "Tools allowing applications to easily integrate with the desktop environment"
  homepage "https://www.freedesktop.org/wiki/Software/xdg-utils/"
  url "https://gitlab.freedesktop.org/xdg/xdg-utils/-/archive/v1.2.1/xdg-utils-v1.2.1.tar.gz"
  sha256 "f6b648c064464c2636884c05746e80428110a576f8daacf46ef2e554dcfdae75"
  license "MIT"
  compatibility_version 1
  head "https://gitlab.freedesktop.org/xdg/xdg-utils.git", branch: "master"
  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    root_url "https://ghcr.io/v2/jlp04/homebrew"
    rebuild 6
    manifest_sha256 "984e26c62c733a95bec0f4776d5d5c39d7f3281cd5e39867fe880517d6fe43a5"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "ac2c5da83e96f6b45e7320e927fcf9696dc4d05b01920a0134aa941a11c57e27"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "3554122a10e70f36db269dcccbda7afb0476da0d813ba12715a35b7dd38de922"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "5c1e4df9c59d47ed6645297b5258de7b0f2c3c820c9010f528fb9514055aa561"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "2764a7793c0f78579425704fd8e9957898619d4a561bdb635bdea33d73e147c8"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "775f33955cac5a16293a43acdb829ca161eb95ed054f699673106757cb953634"
  end

  depends_on "w3m" => :build
  depends_on "xmlto" => :build

  on_linux do
    depends_on "w3m" => :test
  end

  deny_network_access!

  def install
    ENV["XML_CATALOG_FILES"] = "#{etc}/xml/catalog"
    system "./configure", *std_configure_args, "--disable-silent-rules"
    system "make"
    system "make", "install"
  end

  test do
    ENV["HOME"] = testpath
    ENV["BROWSER"] = "w3m" if OS.linux?
    (testpath/"desktop_icon_install.desktop").write <<~EOS
      [Desktop Entry]
      Version=1.0
      Encoding=UTF-8
      Type=Application

      Exec=touch xdg-test-desktop-icon-install.tmp

      Name=Desktop_Icon
      StartupNotify=false
    EOS
    system "#{bin}/xdg-desktop-icon", "install", "--novendor", "desktop_icon_install.desktop"
    assert_path_exists testpath/"Desktop/desktop_icon_install.desktop"
    system "#{bin}/xdg-desktop-icon", "uninstall", "desktop_icon_install.desktop"
    if OS.linux?
      (testpath/"test.txt").write <<~EOS
        Hello.
      EOS
      system "#{bin}/xdg-open", testpath/"test.txt"
      system "#{bin}/xdg-open", "https://www.freedesktop.org/wiki/Software/xdg-utils/"
      (testpath/"test.html").write <<~EOS
        <html><body>Hello.</body></html>
      EOS
      system "#{bin}/xdg-open", testpath/"test.html"
    end
    system "#{bin}/xdg-email", "'Jeremy White <jwhite@example.com>'" if OS.linux?
    system "#{bin}/xdg-mime", "query", "default", "text/plain"
    system "#{bin}/xdg-settings", "get", "default-web-browser" if OS.linux?
  end
end
