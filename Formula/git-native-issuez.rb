class GitNativeIssuez < Formula
  desc "Distributed issue tracking embedded in Git, rewritten in Zig"
  homepage "https://github.com/EuroZig/git-native-issuez"
  license "MIT"

  livecheck do
    url :stable
    strategy :github_latest
  end

  head do
    url "https://github.com/EuroZig/git-native-issuez.git", branch: "main"
    depends_on "zig" => :build
  end

  on_macos do
    depends_on macos: :ventura

    on_arm do
      url "https://github.com/EuroZig/git-native-issuez/releases/download/v0.10.1/git-native-issuez-0.10.1-full-aarch64-macos.tar.gz"
      sha256 "5a552c4a3db3b88ac46071af2637d84e3e0793ef4a28b52ceaa006b4dc8e29d7"
    end
    on_intel do
      url "https://github.com/EuroZig/git-native-issuez/releases/download/v0.10.1/git-native-issuez-0.10.1-full-x86_64-macos.tar.gz"
      sha256 "0ebe6ced948954ce983bb5b8a5f30bfd92958ce7c0f09ea61e7e19430b582474"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/EuroZig/git-native-issuez/releases/download/v0.10.1/git-native-issuez-0.10.1-full-aarch64-linux.tar.gz"
      sha256 "8f3e71ef7577434ee11c3a5330c964c63f48eb8bd3b073ce2ff01a21533f6716"
    end
    on_intel do
      url "https://github.com/EuroZig/git-native-issuez/releases/download/v0.10.1/git-native-issuez-0.10.1-full-x86_64-linux.tar.gz"
      sha256 "6f8fc7934c6c9f4668c69ee1ee74904405c5c2e8c944bc7d510f36d7ed037ab9"
    end
  end

  def install
    if build.head?
      # Built into a staging prefix laid out like the release archives, so
      # the rest of install is the same for both. ReleaseSafe, like the
      # releases. The global cache stays in the build directory (Zig 0.17
      # has no --global-cache-dir; it reads the environment variable).
      ENV["ZIG_GLOBAL_CACHE_DIR"] = buildpath/".zig-cache-global"
      system "zig", "build", "--prefix", buildpath/"dist", "--release=safe", "--summary", "line"
      cd buildpath/"dist"
    end

    bin.install Dir["bin/*"]
    man1.install Dir["share/man/man1/*"]
    zsh_completion.install Dir["share/zsh/site-functions/*"]

    # Shells load completions by command name, so every git-issue-<command>
    # entry point needs its own file. The release ships identical copies;
    # install one and link the rest to it.
    bash_completion.install "share/bash-completion/completions/git-issue"
    Dir["share/bash-completion/completions/git-issue-*"].each do |f|
      bash_completion.install_symlink bash_completion/"git-issue" => File.basename(f)
    end
    fish_completion.install "share/fish/vendor_completions.d/git-issue.fish"
    Dir["share/fish/vendor_completions.d/git-issue-*.fish"].each do |f|
      fish_completion.install_symlink fish_completion/"git-issue.fish" => File.basename(f)
    end
    doc.install Dir["share/doc/git-native-issuez/*"]
  end

  test do
    # HEAD builds report what git describe gives (0.6.0-22-g776aa047, or
    # 0.6.0 on the tag), not Homebrew's HEAD-776aa04.
    expected = build.head? ? /git-issue version \d+\.\d+\.\d+/ : "git-issue version #{version}"
    assert_match expected, shell_output("#{bin}/git-issue version")

    system "git", "init", "--quiet"
    system "git", "config", "user.name", "Homebrew"
    system "git", "config", "user.email", "test@brew.sh"
    system bin/"git-issue", "create", "Test issue"
    assert_match "Test issue", shell_output("#{bin}/git-issue ls")
  end
end
