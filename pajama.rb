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
      url "https://github.com/rafi/pajama/releases/download/v0.1.1/pajama-v0.1.1-darwin-arm64.tar.gz"
      sha256 "a53852bbb4ec782f9ac3479678ab6294ab543ff8d1000e44ec36cf651018700f"
    end
    on_intel do
      url "https://github.com/rafi/pajama/releases/download/v0.1.1/pajama-v0.1.1-darwin-amd64.tar.gz"
      sha256 "49fddadbc6b4b56ed92ed7dcf2f6beec1a6bda936a84af9eeef411ef773b60cb"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/rafi/pajama/releases/download/v0.1.1/pajama-v0.1.1-linux-arm64.tar.gz"
      sha256 "14267cbe100e7d554bfb1bbb7b14fa11c9fa770174234a5a431b99e4b4b99296"
    end
    on_intel do
      url "https://github.com/rafi/pajama/releases/download/v0.1.1/pajama-v0.1.1-linux-amd64.tar.gz"
      sha256 "8a2262bffa4a508befa276801f3d44dcc102aa2d267e9f2da740a1d6bd087e85"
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
