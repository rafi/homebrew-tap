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
      url "https://github.com/rafi/pajama/releases/download/v0.1.0/pajama-v0.1.0-darwin-arm64.tar.gz"
      sha256 "ff9a77b0ac943f62611dcfbdadb1b030bde2ae05c4594204d924971fa654516a"
    end
    on_intel do
      url "https://github.com/rafi/pajama/releases/download/v0.1.0/pajama-v0.1.0-darwin-amd64.tar.gz"
      sha256 "26ae99b70c8e1c00bbae3b74d7d0abde66825f45d23a5037eefe44d94b9a2358"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/rafi/pajama/releases/download/v0.1.0/pajama-v0.1.0-linux-arm64.tar.gz"
      sha256 "c2fa63a90b5f22ef71e33bf07b978cfc8eefa708397cbf251ca03ab4f23bd9ff"
    end
    on_intel do
      url "https://github.com/rafi/pajama/releases/download/v0.1.0/pajama-v0.1.0-linux-amd64.tar.gz"
      sha256 "6a70eda1726c7726be903da64590382db71ddcd31826eb8535fe064d5b918e4c"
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
  end

  def caveats
    <<~EOS
      To bring omp conversations back with their sessions, copy this example to
      ~/.config/pj/resume/omp:
        https://github.com/rafi/pajama/blob/v#{version}/examples/resume/omp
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
