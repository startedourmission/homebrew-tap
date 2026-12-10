class CrowCli < Formula
  desc "Reverse agents and persistent tmux-like terminal sessions"
  homepage "https://github.com/startedourmission/crow-cli"
  url "https://github.com/startedourmission/crow-cli/archive/refs/tags/v0.6.7.tar.gz"
  sha256 "59442d2c2fc737ae6c6ab1ae324b8df71a2da10c40d9bee44a4babebc2b6603f"
  license "MIT"
  head "https://github.com/startedourmission/crow-cli.git", branch: "main"

  bottle do
    root_url "https://github.com/startedourmission/homebrew-tap/releases/download/crow-cli-0.6.7"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "15824a73cfb581b4a9b674bb56af1b972845b638b0de6cce1c7cb2ce03d68ab5"
    sha256 cellar: :any_skip_relocation, sequoia:       "e73fa87d58607f7606c3b3c619596407182d36da0ca8b45810067c8e4042e21c"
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
