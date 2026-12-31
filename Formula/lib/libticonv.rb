class Libticonv < Formula
  desc "TiConv library is a part of the TiLP project"
  homepage "http://lpg.ticalc.org/prj_tilp"
  url "https://github.com/debrouxl/tilibs/archive/76b3c8f218d4c6a580338c73d32b7b57c883a562.tar.gz"
  version "1.1.6"
  sha256 "82c9b536e48efe1148ca34d1a3469dd8c59e9afd20db4aae15855f065ad46217"
  license "GPL-2.0-or-later"
  revision 3
  compatibility_version 1
  head "https://github.com/debrouxl/tilibs.git", branch: "master"
  livecheck do
    url "https://raw.githubusercontent.com/debrouxl/tilibs/refs/heads/master/libticonv/trunk/configure.ac"
    regex(/VERSION="(.*)"/i)
    strategy :page_match
  end

  bottle do
    root_url "https://ghcr.io/v2/jlp04/homebrew"
    rebuild 3
    manifest_sha256 "02811e1c52e1c92efa0118aac8879dcd2f7e83a8f35db6ff9a3e16d34e3fead5"
    sha256 cellar: :any, arm64_golden_gate: "b1b5225f13de839ab1a7c639ac025d2730a44af94baadaa4bf8fed617858890f"
    sha256 cellar: :any, arm64_tahoe:       "bbf44a1ecb92fd196ac2063fcd8aae9bb042a40034e27e72c2416ccf44870f3f"
    sha256 cellar: :any, arm64_sequoia:     "b78f4c303c30037968da6e16912fa71f82bbde136bbcc2c9f66087eb34bbf742"
    sha256 cellar: :any, arm64_linux:       "dbf9468916c3ab35069b49595cec6a4f0cee79eb6a46d662c390d6b75b9a7a9c"
    sha256 cellar: :any, x86_64_linux:      "8c42ff259938acb0029ad58462de04645194fb1d6758356897aa3676813a1517"
  end

  depends_on "autoconf" => :build
  depends_on "automake" => :build
  depends_on "libtool" => :build
  depends_on "pkgconf" => [:build, :test]
  depends_on "tfdocgen" => :build
  depends_on "glib"

  on_macos do
    depends_on "gettext"
  end

  deny_network_access!

  def install
    Dir.chdir("libticonv/trunk")
    system "autoreconf", "-i", "-f"
    system "./configure", *std_configure_args, "--disable-silent-rules"
    system "make"
    system "make", "check"
    system "make", "install"
  end

  test do
    (testpath/"test.c").write <<~EOS
      #include <stdio.h>
      #include <string.h>
      #include <glib.h>
      #include <ticonv.h>

      int main() {
        ticonv_version_get();
        char ti92_varname[9] = { 0 };
        char *utf8;

        utf8 = ticonv_varname_to_utf8(CALC_TI92, ti92_varname, -1);
        printf("UTF-8 varname: <%s> (%i)\\n", ti92_varname, (int)strlen(ti92_varname));
        ticonv_utf8_free(utf8);
      }
    EOS
    flags = shell_output("pkg-config --cflags --libs ticonv").chomp.split
    system ENV.cc, "-Os", "-g", "-Wall", "-W", "test.c", *flags, "-o", "test"
    system "./test"
  end
end
