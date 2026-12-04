class CrowCli < Formula
  desc "Reverse agents and persistent tmux-like terminal sessions"
  homepage "https://github.com/startedourmission/crow-cli"
  url "https://github.com/startedourmission/crow-cli/archive/refs/tags/v0.6.2.tar.gz"
  sha256 "dd90c9ab10b43b10dfe5f6f34d2aea3eecadcf43b2f4bb301ffb0c6d2c06e645"
  license "MIT"
  head "https://github.com/startedourmission/crow-cli.git", branch: "main"

  bottle do
    root_url "https://github.com/startedourmission/homebrew-tap/releases/download/crow-cli-0.6.2"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "a0746b9d5976a2e4d915987df5518d0a9848573656fe2754d31458480950bc45"
    sha256 cellar: :any_skip_relocation, sequoia:       "c243ae7175b40b56a48b18f52d9fbe5f13bf22ff3931e870cf618125ecaf3081"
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
