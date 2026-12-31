class Riscv32UnknownElfBinutils < Formula
  desc "GNU Binutils for riscv32-unknown-elf cross development"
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
    rebuild 2
    manifest_sha256 "afc70e157864b7cf7a29c7ebb285537c5c56af0b4ee0daaed1ad55b58c8b307a"
    sha256 arm64_golden_gate: "3e3b65247f9ee1eeac221a8d09bedb60b9fe9f15c16681e85e01926a7e705a31"
    sha256 arm64_tahoe:       "f8b82ec20bf1538915c0e1e7c8e91854d3bbef2c2b9fdf4aca0457f898573203"
    sha256 arm64_sequoia:     "bd6817c5e172d9d7fb28ef98602124cdaae12c1fbe4c3934b2b5584269df47b5"
    sha256 arm64_linux:       "79d6bf23b1851aa971b8352b2ac2047fff60057aacdce0aabc1bbf456e6900dd"
    sha256 x86_64_linux:      "3947ff4e1b0b17cfc07300a540c8456d51f8d9d14e812c8f065f700b259fa01b"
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
    target = "riscv32-unknown-elf"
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

    system bin/"riscv32-unknown-elf-as", "-o", "test-s.o", "test-s.s"
    assert_match "file format elf32-littleriscv",
                 shell_output("#{bin}/riscv32-unknown-elf-objdump -a test-s.o")
    assert_match "f()", shell_output("#{bin}/riscv32-unknown-elf-c++filt _Z1fv")
  end
end
