class Riscv32UnknownElfGcc < Formula
  desc "GNU compiler collection for riscv32-unknown-elf"
  homepage "https://gcc.gnu.org"
  url "https://ftpmirror.gnu.org/gcc/gcc-16.2.0/gcc-16.2.0.tar.xz"
  mirror "https://ftp.gnu.org/gnu/gcc/gcc-16.2.0/gcc-16.2.0.tar.xz"
  sha256 "e6738e29597f733270731aa90600f37ffdc045079dfc27ec7e8192cc81085c3e"
  license "GPL-3.0-or-later" => { with: "GCC-exception-3.1" }
  compatibility_version 1

  livecheck do
    formula "gcc"
  end

  bottle do
    root_url "https://ghcr.io/v2/jlp04/homebrew"
    rebuild 1
    manifest_sha256 "832625efe1c80d49e1135adf327aebe9bff48001b44a3c67d809953ca492ca84"
    sha256 arm64_golden_gate: "4f8fd232d8a9eaa66d04c82e24a3b8a53817b1b3876df4a3d185c05e3b4500b2"
    sha256 arm64_tahoe:       "296dfd159dc9b481de9e2195ff89c26aff41a724a70a3227082e4b082b172ff9"
    sha256 arm64_sequoia:     "e42ba96afde684cdaf7045f8a44b56905da770cd1dbf7c45cbebb6f680ef4d9c"
    sha256 arm64_linux:       "c674eb3e6b6d305e8270c7a08edca709e580ccfedc9b6f4c1a3205eb3df76f4f"
    sha256 x86_64_linux:      "c9e111bd8ca13047d5f8a88d5ce310387d85acad6fe5ac383181b0ccc1b38bc3"
  end

  depends_on "gmp"
  depends_on "libmpc"
  depends_on "mpfr"
  depends_on "riscv32-unknown-elf-binutils"
  depends_on "zstd"

  on_linux do
    depends_on "zlib-ng-compat"
  end

  deny_network_access!

  def install
    target = "riscv32-unknown-elf"
    mkdir "riscv32-unknown-elf-gcc-build" do
      system "../configure", "--target=#{target}",
                             "--prefix=#{prefix}",
                             "--infodir=#{info}/#{target}",
                             "--disable-nls",
                             "--without-isl",
                             "--without-headers",
                             "--with-as=#{formula_opt_bin("riscv32-unknown-elf-binutils")}/riscv32-unknown-elf-as",
                             "--with-ld=#{formula_opt_bin("riscv32-unknown-elf-binutils")}/riscv32-unknown-elf-ld",
                             "--with-system-zlib",
                             "--enable-languages=c,c++"
      system "make", "all-gcc"
      system "make", "install-gcc"
      system "make", "all-target-libgcc"
      system "make", "install-target-libgcc"

      # FSF-related man pages may conflict with native gcc
      rm_r(share/"man/man7")
    end
  end

  test do
    (testpath/"test-c.c").write <<~C
      int main(void)
      {
        int i=0;
        while(i<10) i++;
        return i;
      }
    C
    objdump = "#{formula_opt_bin("riscv32-unknown-elf-binutils")}/riscv32-unknown-elf-objdump"
    system bin/"riscv32-unknown-elf-gcc", "-c", "-o", "test-c.o", "test-c.c"
    assert_match "file format elf32-littleriscv",
                 shell_output("#{objdump} -a test-c.o")
  end
end
