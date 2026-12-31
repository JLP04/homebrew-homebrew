class Riscv64LinuxGnuBinutils < Formula
  desc "GNU Binutils for riscv64-linux-gnu cross development"
  homepage "https://www.gnu.org/software/binutils/"
  url "https://ftpmirror.gnu.org/binutils/binutils-2.47.tar.bz2"
  mirror "https://ftp.gnu.org/gnu/binutils/binutils-2.47.tar.bz2"
  sha256 "3068128c75cda9f898ccb4211d360246e8e195ffcc9dfb655b23ae23a54800e8"
  license "GPL-3.0-or-later"
  compatibility_version 1

  livecheck do
    formula "binutils"
  end

  bottle do
    root_url "https://ghcr.io/v2/jlp04/homebrew"
    rebuild 1
    manifest_sha256 "7c14d86ac91b73022c9fc0091f7e8d75453a2ec69aac6dd2c72e2206108d4f23"
    sha256 arm64_golden_gate: "4362b61e8ef01148c1fa012adab4e8ee7c84a20cc3fbb289ec1cacb7bbe033f9"
    sha256 arm64_tahoe:       "ffa7ef1be05a244b2cbd5eb2294d4896d592f11b81270077f722b2502b8add92"
    sha256 arm64_sequoia:     "e694e880438da499f8ef353c4ec48f9874071c63e5b767c723e2a97857efa19f"
    sha256 arm64_linux:       "560914cc91aa2d54b19d7dde3ed3f1695d7104edf1cc1e9483cfa3a43e36e32b"
    sha256 x86_64_linux:      "418914aa0eddf25cb56035d3507f255e6ce5d5bae342da3576723aa9c6d09486"
  end

  depends_on "pkgconf" => :build
  depends_on "zstd"

  on_system :linux, macos: :ventura_or_newer do
    depends_on "texinfo" => :build
  end

  on_linux do
    depends_on "zlib-ng-compat"
  end

  deny_network_access!

  def install
    target = "riscv64-linux-gnu"
    system "./configure", "--target=#{target}",
                          "--prefix=#{prefix}",
                          "--libdir=#{lib}/#{target}",
                          "--infodir=#{info}/#{target}",
                          "--with-system-zlib",
                          "--with-zstd",
                          "--disable-nls"
    system "make"
    system "make", "install"
  end

  test do
    (testpath/"test-s.s").write <<~ASM
      .section .text
      .globl _start
      _start:
          li a7, 93
          li a0, 0
          ecall
    ASM

    system bin/"riscv64-linux-gnu-as", "-o", "test-s.o", "test-s.s"
    assert_match "file format elf64-littleriscv",
                 shell_output("#{bin}/riscv64-linux-gnu-objdump -a test-s.o")
    assert_match "f()", shell_output("#{bin}/riscv64-linux-gnu-c++filt _Z1fv")
  end
end
