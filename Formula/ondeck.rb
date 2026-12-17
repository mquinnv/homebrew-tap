class Ondeck < Formula
  desc "Live status pane and tmux launcher for Claude Code sessions"
  homepage "https://github.com/mquinnv/ondeck"
  license "MIT"

  depends_on "git"
  depends_on "tmux"

  on_macos do
    on_arm do
      url "https://github.com/mquinnv/ondeck/releases/download/v2.0.0/ondeck_2.0.0_darwin_arm64.tar.gz"
      sha256 "16673a40ae50b05ebab38f4f27feace5cbcf2958a9ac0cf75c85f81540fa1404"
    end
    on_intel do
      url "https://github.com/mquinnv/ondeck/releases/download/v2.0.0/ondeck_2.0.0_darwin_amd64.tar.gz"
      sha256 "d8e43e4902cc2b5dc8cec9d48742d395f3d4dccab15aa29f8642ac85fba6843f"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/mquinnv/ondeck/releases/download/v2.0.0/ondeck_2.0.0_linux_arm64.tar.gz"
      sha256 "dd99dfcbe85644b1f898fb32dbb07fe0673bdf30d7ccce13de801411d3c60247"
    end
    on_intel do
      url "https://github.com/mquinnv/ondeck/releases/download/v2.0.0/ondeck_2.0.0_linux_amd64.tar.gz"
      sha256 "018609e234c4b29433b9a41e86d619e4d0bac42cf648425cb41827cff2fa13e7"
    end
  end

  def install
    # All four files must stay SIBLINGS: ondeck locates
    # project-color-resolve.sh and ondeck-tab-color by looking next to its
    # own resolved path. The Claude Code hooks are ondeck-head subcommands,
    # so there are no hook scripts to ship. Keep the real files together in
    # libexec and put only symlinks on PATH.
    #
    # Keep this list in sync with install.sh and .github/workflows/release.yml
    # in mquinnv/ondeck: naming a file the tarball lacks fails the install.
    libexec.install "ondeck-head", "ondeck", "ondeck-tab-color", "project-color-resolve.sh"

    # The old names are links, in libexec and on PATH. A head started as
    # claudemux-head watches that file and restarts itself when it changes,
    # so the link moves every running head onto ondeck-head.
    libexec.install_symlink libexec/"ondeck" => "claudemux"
    libexec.install_symlink libexec/"ondeck-head" => "claudemux-head"
    %w[ondeck-head ondeck claudemux-head claudemux].each do |name|
      bin.install_symlink libexec/name
    end
  end

  def caveats
    <<~EOS
      ondeck registers its Claude Code hooks automatically the first time
      you run it. No manual edits to ~/.claude/settings.json are needed.

      claudemux and claudemux-head still work: they are links to ondeck and
      ondeck-head. Your config and state stay where they are.

      Get started:
        ondeck ~/path/to/project
    EOS
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/ondeck-head version")
    assert_match version.to_s, shell_output("#{bin}/claudemux-head version")
    assert_predicate libexec/"ondeck-tab-color", :executable?
  end
end
