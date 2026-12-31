class Tilp < Formula
  desc "Program allowing a computer to communicate with TI graphing calculators"
  homepage "http://lpg.ticalc.org/prj_tilp"
  url "https://github.com/debrouxl/tilp_and_gfm/archive/4a399bc491b2d2d9fdab76d23d7cf87a43b0beec.tar.gz"
  version "1.19"
  sha256 "33347790504b25a5b33bdf64f950ff86584e7668644a5f275441348e06b763c3"
  license "GPL-2.0-or-later"
  revision 7
  compatibility_version 1
  head "https://github.com/debrouxl/tilp_and_gfm.git", branch: "master"
  livecheck do
    url "https://raw.githubusercontent.com/debrouxl/tilp_and_gfm/refs/heads/master/tilp/trunk/configure.ac"
    regex(/AC_INIT\(TILP2, (.*), \[tilp-users@lists\.sourceforge\.net\]\)/i)
    strategy :page_match
  end

  bottle do
    root_url "https://ghcr.io/v2/jlp04/homebrew"
    rebuild 7
    manifest_sha256 "83f3a1868e950269ed75584b019d9034ba5ee1d2b3e54eb5191f9e9bcc1c910c"
    sha256 arm64_golden_gate: "833f71e5073fad1570c4acd87b042bbd03f6dba0c1b1b19f9a0892df5605f2cc"
    sha256 arm64_tahoe:       "bf5a2fd4a77ad1d2bac3f198b1eb4db04886490ee250f2e82073984c8cd73c0f"
    sha256 arm64_sequoia:     "62457e156054500728119b2893e5ddcbb2b1e81d3cd067f506c199d698827c14"
    sha256 arm64_linux:       "92728ea0f1cbbe90b6c59ea797531142a742b9a18f9b858188418ee619feae6f"
    sha256 x86_64_linux:      "1f946042d1ddc6446b93ebd0cedf5a334d0c1b00309e7fd2ea67fcb5aa571378"
  end

  depends_on "autoconf" => :build
  depends_on "automake" => :build
  depends_on "cairo" => :build
  depends_on "fontconfig" => :build
  depends_on "freetype" => :build
  depends_on "fribidi" => :build
  depends_on "gettext" => :build
  depends_on "graphite2" => :build
  depends_on "harfbuzz" => :build
  depends_on "intltool" => :build
  depends_on "jpeg" => :build
  depends_on "libpng" => :build
  depends_on "libtiff" => :build
  depends_on "libtool" => :build
  depends_on "libusb" => :build
  depends_on "libx11" => :build
  depends_on "libxau" => :build
  depends_on "libxcb" => :build
  depends_on "libxdmcp" => :build
  depends_on "libxext" => :build
  depends_on "libxrender" => :build
  depends_on "pixman" => :build
  depends_on "pkgconf" => :build
  depends_on "tfdocgen" => :build
  depends_on "xorgproto" => :build
  depends_on "zstd" => :build
  depends_on "at-spi2-core"
  depends_on "gdk-pixbuf"
  depends_on "glib"
  depends_on "gtk+"
  depends_on "libticables"
  depends_on "libticalcs"
  depends_on "libticonv"
  depends_on "libtifiles"
  depends_on "pango"

  uses_from_macos "libarchive" => :build

  on_macos do
    depends_on "cairo"
    depends_on "gettext"
    depends_on "harfbuzz"
  end

  on_linux do
    depends_on "perl" => :build
    depends_on "expat"
    depends_on "zlib-ng-compat"
  end

  resource "testfile1", :test do
    url "https://education.ti.com/-/media/CabriJr_CE_5.8.3.0048.8ek"
    sha256 "845594b672bd20f0903caa6ea93295601e802a901be3f2efdc480a3607d0eba8"
  end

  resource "testfile2", :test do
    url "https://education.ti.com/-/media/TI84CEBundle-5.8.5.74.b84"
    sha256 "a027c822f08622e0b4393f680f8824b7601db8748a1bee6a8e3fc5e1444d1161"
  end

  deny_network_access!

  def install
    Dir.chdir("tilp/trunk")
    system "autoreconf", "-i", "-f"
    system "./configure", *std_configure_args, "--disable-silent-rules"
    system "make"
    system "make", "check"
    system "make", "install"
  end

  test do
    resource("testfile1").stage testpath
    resource("testfile2").stage testpath
    shell_output("#{bin}/tilp --help")
    shell_output("#{bin}/tilp --version")
    system bin/"tilp", "-n"
    filenames = "CabriJr_CE_5.8.3.0048.8ek TI84CEBundle-5.8.5.74.b84".chomp.split
    system bin/"tilp", "-n", "--cable", "Null", "--calc", "None", *filenames
  end
end
