class Ondeck < Formula
  desc "Live status pane and tmux launcher for Claude Code sessions"
  homepage "https://github.com/mquinnv/ondeck"
  license "MIT"

  depends_on "git"
  depends_on "tmux"

  on_macos do
    on_arm do
      url "https://github.com/mquinnv/ondeck/releases/download/v2.0.1/ondeck_2.0.1_darwin_arm64.tar.gz"
      sha256 "5c7c65738716afd3f954e3af48db85c56a447cf1e7a8a6208c07a231fdf87d24"
    end
    on_intel do
      url "https://github.com/mquinnv/ondeck/releases/download/v2.0.1/ondeck_2.0.1_darwin_amd64.tar.gz"
      sha256 "02f7b0b2dd3e83191d48ac0d9d00a70b6514a2455dfbb2b169619e5fe32083fa"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/mquinnv/ondeck/releases/download/v2.0.1/ondeck_2.0.1_linux_arm64.tar.gz"
      sha256 "68aca9ba45733bfed2714639714f988ae302b8522ab8e8c2482a161c82185309"
    end
    on_intel do
      url "https://github.com/mquinnv/ondeck/releases/download/v2.0.1/ondeck_2.0.1_linux_amd64.tar.gz"
      sha256 "2a230183f4f1bcaefade505a9bcc8841a93da4f9c3546f2b943f92e01690d51d"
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
