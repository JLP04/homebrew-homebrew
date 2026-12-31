class Tfdocgen < Formula
  desc "Documentation generator specific to https://github.com/debrouxl/tilibs"
  homepage "http://lpg.ticalc.org/prj_tilp"
  url "https://github.com/debrouxl/tfdocgen/archive/a9d4bf89b9a54cdbddb970b3079d802a34d69cdb.tar.gz"
  version "1.00"
  sha256 "f760bf06c5b450508b6b3ff785cf58d4bdfbbf9d32f92cc152bb3998deb747f1"
  license "GPL-2.0-or-later"
  compatibility_version 1
  head "https://github.com/debrouxl/tfdocgen.git", branch: "master"
  livecheck do
    url "https://raw.githubusercontent.com/debrouxl/tfdocgen/refs/heads/master/trunk/configure.ac"
    regex(/AC_INIT\(tfdocgen, (.*), \[tilp-users@lists\.sourceforge\.net\]\)/i)
    strategy :page_match
  end

  bottle do
    root_url "https://ghcr.io/v2/jlp04/homebrew"
    rebuild 18
    manifest_sha256 "90ed7a4c30b888bff270ed14c853ce8702b4134bf5cd1f577a225afc8f010953"
    sha256 cellar: :any, arm64_golden_gate: "f2c9ece85d0cb10c0c4ea41cad4e8ea3d5dc9c28c4360b3c248967d101eeb7af"
    sha256 cellar: :any, arm64_tahoe:       "c47df8029c985646e8e2d40447013df671425055e827b4fb66348ac9d9130535"
    sha256 cellar: :any, arm64_sequoia:     "beaaf9fbf37ce25c81a2a82accbf43d49d6c01ad4d6d713d639faf33f393b16c"
    sha256 cellar: :any, arm64_linux:       "644d164863fe8bf03f4a10a3120baa38f1c481c1ce51a0e460d4ba0a3524aace"
    sha256 cellar: :any, x86_64_linux:      "7f644519d036a465025e1fd4324a45c8a7e2ffe4163a92e8a17e45c787fbc7eb"
  end

  depends_on "autoconf" => :build
  depends_on "automake" => :build
  depends_on "libtool" => :build
  depends_on "pcre2" => :build
  depends_on "pkgconf" => :build
  depends_on "glib"

  on_macos do
    depends_on "gettext"
  end

  resource "testdocs", :test do
    url "https://github.com/debrouxl/tilibs/archive/6dba390e7390c4b98ae96287b39a3971c331fbef.tar.gz"
    sha256 "c6c37882b73e86d6bee6f9b253976479491ab4956fbf5e556e3a585c66c94a50"
  end

  deny_network_access!

  def install
    Dir.chdir("trunk") if build.stable?
    system "autoreconf", "-i", "-f"
    system "./configure", *std_configure_args, "--disable-silent-rules"
    system "make"
    system "make", "install"
  end

  test do
    shell_output("#{bin}/tfdocgen --version")
    shell_output("#{bin}/tfdocgen --help")
    resource("testdocs").stage testpath/"libs"
    Dir.chdir(testpath/"libs/libticables/trunk")
    system bin/"tfdocgen", "./"
    assert_path_exists testpath/"libs/libticables/trunk/docs/html/api.html"
  end
end
