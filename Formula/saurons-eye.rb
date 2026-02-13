class SauronsEye < Formula
  desc "Git context exporter for LLMs — extract branch changes into LLM-ready prompts"
  homepage "https://github.com/jorrikklijnsma/saurons-eye"
  url "https://github.com/jorrikklijnsma/saurons-eye/archive/refs/tags/v2.0.0.tar.gz"
  sha256 "0019dfc4b32d63c1392aa264aed2253c1e0c2fb09216f8e2cc269bbfb8bb49b5"
  license "MIT"
  head "https://github.com/jorrikklijnsma/saurons-eye.git", branch: "main"

  def install
    bin.install "saurons-eye"
  end

  test do
    assert_match "saurons-eye v", shell_output("#{bin}/saurons-eye --version")
  end
end
