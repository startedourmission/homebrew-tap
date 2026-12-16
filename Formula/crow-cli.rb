class CrowCli < Formula
  desc "Reverse agents and persistent tmux-like terminal sessions"
  homepage "https://github.com/startedourmission/crow-cli"
  url "https://github.com/startedourmission/crow-cli/archive/refs/tags/v0.6.11.tar.gz"
  sha256 "8d50f122168d77a3351b6cd2b19764af5215ba19c83ec88b7280336ee12ec6a5"
  license "MIT"
  head "https://github.com/startedourmission/crow-cli.git", branch: "main"

  bottle do
    root_url "https://github.com/startedourmission/homebrew-tap/releases/download/crow-cli-0.6.11"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "662722d23069e3cd6c1f0f07c5783722b193002deb0d35eda91712f4581256f4"
    sha256 cellar: :any_skip_relocation, sequoia:       "b03a143b812292ee0e1eb1baf25c31e57926e96efb928d1e9c20d84bc4b0f832"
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
