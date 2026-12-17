class Ondeck < Formula
  desc "Live status pane and tmux launcher for Claude Code sessions"
  homepage "https://github.com/mquinnv/ondeck"
  license "MIT"

  depends_on "git"
  depends_on "tmux"

  on_macos do
    on_arm do
      url "https://github.com/mquinnv/ondeck/releases/download/v2.0.2/ondeck_2.0.2_darwin_arm64.tar.gz"
      sha256 "5d5ea4b84add8618938b7277487de6a2203bc7016707f38e6e28ce65308682da"
    end
    on_intel do
      url "https://github.com/mquinnv/ondeck/releases/download/v2.0.2/ondeck_2.0.2_darwin_amd64.tar.gz"
      sha256 "708c7cfe666f9b86950d8a3960aef666b9869b0d57967d93d23cc1f63f5b34aa"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/mquinnv/ondeck/releases/download/v2.0.2/ondeck_2.0.2_linux_arm64.tar.gz"
      sha256 "abe8c34e78fe1049694d789aa979d13a72ee908b87c570ea3bd38119b6127f26"
    end
    on_intel do
      url "https://github.com/mquinnv/ondeck/releases/download/v2.0.2/ondeck_2.0.2_linux_amd64.tar.gz"
      sha256 "9b818074696e5cb9d142fcf089cc042d8c5e394d9e6a64c2dc2346f40d1b2ed0"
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
