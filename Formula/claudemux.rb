class Claudemux < Formula
  desc "Live status pane and tmux launcher for Claude Code sessions"
  homepage "https://github.com/mquinnv/claudemux"
  license "MIT"

  depends_on "git"
  depends_on "tmux"

  on_macos do
    on_arm do
      url "https://github.com/mquinnv/claudemux/releases/download/v1.6.0/claudemux_1.6.0_darwin_arm64.tar.gz"
      sha256 "9e8a07f48c7bfa940581f6cd01c1dc9ddf6287cdd655dd7f7d30e1ddeddfb50d"
    end
    on_intel do
      url "https://github.com/mquinnv/claudemux/releases/download/v1.6.0/claudemux_1.6.0_darwin_amd64.tar.gz"
      sha256 "2c8d812c64130853843a1303fa491260fd398ac06580831df59efcda46ab8a14"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/mquinnv/claudemux/releases/download/v1.6.0/claudemux_1.6.0_linux_arm64.tar.gz"
      sha256 "be6f11239763dfc50f0fd08591b8ffd0a6c0f03b8b760564fe49f3aedc6d896c"
    end
    on_intel do
      url "https://github.com/mquinnv/claudemux/releases/download/v1.6.0/claudemux_1.6.0_linux_amd64.tar.gz"
      sha256 "063e1106ed859bdd880463356d7b033375d3189a34d9ec8de8f9c019422d4a56"
    end
  end

  def install
    # All three files must stay SIBLINGS: claudemux locates
    # project-color-resolve.sh by looking next to its own resolved path. The
    # Claude Code hooks are claudemux-head subcommands, so there are no hook
    # scripts to ship. Keep the real files together in libexec and put only
    # symlinks on PATH.
    #
    # Keep this list in sync with install.sh and .github/workflows/release.yml
    # in mquinnv/claudemux: naming a file the tarball lacks fails the install.
    libexec.install "claudemux-head", "claudemux", "project-color-resolve.sh"
    bin.install_symlink libexec/"claudemux-head"
    bin.install_symlink libexec/"claudemux"
  end

  def caveats
    <<~EOS
      claudemux registers its Claude Code hooks automatically the first time
      you run it. No manual edits to ~/.claude/settings.json are needed.

      Get started:
        claudemux ~/path/to/project
    EOS
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/claudemux-head version")
  end
end
