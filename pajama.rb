class Pajama < Formula
  desc "Open a tmux session per project and restore its pane layout"
  homepage "https://github.com/rafi/pajama"
  license "MIT"

  head do
    url "https://github.com/rafi/pajama.git", branch: "master"
    depends_on "rust" => :build
  end

  depends_on "fzf"
  depends_on "tmux"

  on_macos do
    on_arm do
      url "https://github.com/rafi/pajama/releases/download/v0.1.2/pajama-v0.1.2-darwin-arm64.tar.gz"
      sha256 "136e430589fed3ae201d3060324fb7a078e585b14a5f63a0d438f83e7dc0a49e"
    end
    on_intel do
      url "https://github.com/rafi/pajama/releases/download/v0.1.2/pajama-v0.1.2-darwin-amd64.tar.gz"
      sha256 "52381128942ec883a3eb21124a303d57be63f8cc6827feac9f39a50a91c0b19f"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/rafi/pajama/releases/download/v0.1.2/pajama-v0.1.2-linux-arm64.tar.gz"
      sha256 "c9a874c39fcc75c0f97d159104478cfba301e464b8069a422b4c60bf701273d9"
    end
    on_intel do
      url "https://github.com/rafi/pajama/releases/download/v0.1.2/pajama-v0.1.2-linux-amd64.tar.gz"
      sha256 "997e541c928908c5967c522f6e2090ddcc106460d8a929576c5d98cdbe06e403"
    end
  end

  def install
    if build.head?
      system "cargo", "install", *std_cargo_args
    else
      bin.install "pj"
    end
    man1.install "man/pj.1"
    bash_completion.install "completions/pj.bash" => "pj"
    zsh_completion.install "completions/_pj"
    fish_completion.install "completions/pj.fish"
    pkgshare.install "examples"
  end

  def caveats
    <<~EOS
      To bring omp conversations back with their sessions, copy the example:
        mkdir -p ~/.config/pj/resume
        cp #{opt_pkgshare}/examples/resume/omp ~/.config/pj/resume/
    EOS
  end

  test do
    assert_match "pajama #{version}", shell_output("#{bin}/pj --version")
    # pj reads tmux sessions first, so it gets a tmux folder with no server in it.
    ENV.delete("TMUX")
    ENV["TMUX_TMPDIR"] = testpath
    assert_match "not a directory", shell_output("#{bin}/pj #{testpath}/missing/ 2>&1", 1)
  end
end
