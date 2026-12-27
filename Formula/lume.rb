class Lume < Formula
  desc "Self-hosted, formally verified systems, AI, and quantum programming language"
  homepage "https://github.com/OmegaSoftDLL/lume"
  version "1.3.0"
  license any_of: ["MIT", "Apache-2.0"]

  on_macos do
    if Hardware::CPU.arm?
      url "https://github.com/OmegaSoftDLL/lume/releases/download/v1.3.0/lume-v1.3.0-macos-aarch64.tar.gz"
      sha256 "925e7051c945736c9e36b98f02a279db86d403dd1d3b8a94baad40a5c1565f10"
    else
      url "https://github.com/OmegaSoftDLL/lume/releases/download/v1.3.0/lume-v1.3.0-macos-x86_64.tar.gz"
      sha256 "1c5b2afa07da6a1903b5473111e4f928741fe9c19b6634c0131917a4742627c2"
    end
  end

  on_linux do
    if Hardware::CPU.arm?
      url "https://github.com/OmegaSoftDLL/lume/releases/download/v1.3.0/lume-v1.3.0-linux-aarch64.tar.gz"
      sha256 "55ffb267d75cb09ba17744f7a75decc53f900192f8ad39b5f1ffc1afcfc0b5d6"
    else
      url "https://github.com/OmegaSoftDLL/lume/releases/download/v1.3.0/lume-v1.3.0-linux-x86_64.tar.gz"
      sha256 "b26d61319a4b96b4533b50baadfa0144ba319775164f43a911b035639a6db5e3"
    end
  end

  def install
    libexec.install Dir["*"]
    bin.install_symlink libexec/"bin/lume"
  end

  test do
    assert_match "lume", shell_output("#{bin}/lume --version")
  end
end
