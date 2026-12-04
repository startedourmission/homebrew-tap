class CrowCli < Formula
  desc "Reverse agents and persistent tmux-like terminal sessions"
  homepage "https://github.com/startedourmission/crow-cli"
  url "https://github.com/startedourmission/crow-cli/archive/refs/tags/v0.6.4.tar.gz"
  sha256 "439f95e1702397de3f2c227addebba831cad1fc2d0e6b4a67445635adbabd4cc"
  license "MIT"
  head "https://github.com/startedourmission/crow-cli.git", branch: "main"

  bottle do
    root_url "https://github.com/startedourmission/homebrew-tap/releases/download/crow-cli-0.6.4"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "cd53486c8cf9fd37805ef461660830bb59806f9e13ef658816a70166fedd2350"
    sha256 cellar: :any_skip_relocation, sequoia:       "85d865d1e3bfa21765ae89b4a7b4fb8395fe17d09244c640e13aa5a32a1baa29"
  end




  # Homebrew's own Python: macOS's /usr/bin/python3 is only a stub until
  # the Command Line Tools are installed.
  depends_on "python@3.13"

  def install
    system "make", "build"
    # The runtime copies crow, crowcli/ and src/ to servers, and finds the
    # daemon at build/crow-session next to the entry script.
    libexec.install "crow", "crowcli", "src", "build"
    (bin/"crow").write <<~SH
      #!/bin/bash
      exec "#{Formula["python@3.13"].opt_bin}/python3.13" "#{libexec}/crow" "$@"
    SH
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/crow --version")
    ENV["CROWCLI_HOME"] = testpath/"home"
    assert_match "crow-session", shell_output("#{bin}/crow doctor")
  end
end
