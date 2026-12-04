class CrowCli < Formula
  desc "Reverse agents and persistent tmux-like terminal sessions"
  homepage "https://github.com/startedourmission/crow-cli"
  url "https://github.com/startedourmission/crow-cli/archive/refs/tags/v0.6.3.tar.gz"
  sha256 "2a27e1674c090fdf8dbb7084ccd334c9b971a673aa0fa860018358f4f7bb1b0d"
  license "MIT"
  head "https://github.com/startedourmission/crow-cli.git", branch: "main"

  bottle do
    root_url "https://github.com/startedourmission/homebrew-tap/releases/download/crow-cli-0.6.3"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "5f9a09b0394622acb754ca0c4b85c1f140955fa37c16b316bdb3f14ad1eeed3c"
    sha256 cellar: :any_skip_relocation, sequoia:       "9fb221338a6443f2917becc44a930acad93589bd0025d8c444114415b179f085"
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
