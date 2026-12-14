cask "mozkey" do
  version "1.4.0"
  sha256 "5f7fdee92a6aa2a5f9c9ce18fb93a90c734e0e1a3d94ed9b37484dfa9762305d"

  url "https://github.com/koyasi777/mozkey/releases/download/v#{version}/Mozkey_v#{version}_macos_universal.pkg"
  name "Mozkey"
  desc "Japanese input method based on Mozc"
  homepage "https://github.com/koyasi777/mozkey"

  livecheck do
    url :url
    strategy :github_latest
  end

  depends_on macos: :monterey

  pkg "Mozkey_v#{version}_macos_universal.pkg"

  # installer sets COMMAND_LINE_INSTALL=1, so the pkg skips registering the
  # input source. Register it here as the invoking user.
  postflight_steps do
    run "/Library/Input Methods/Mozc.app/Contents/MacOS/Mozc",
        args:         ["--register_input_source"],
        must_succeed: false
  end

  uninstall launchctl: [
              "org.mozc.inputmethod.Japanese.Converter",
              "org.mozc.inputmethod.Japanese.Renderer",
            ],
            pkgutil:   "org.mozc.pkg.JapaneseInput",
            delete:    [
              "/Applications/Mozc",
              "/Library/Input Methods/Mozc.app",
            ]

  zap trash: [
    "~/Library/Application Support/Mozc",
    "~/Library/Logs/Mozc",
    "~/Library/Saved Application State/org.mozc.inputmethod.Japanese.Tool.ConfigDialog.savedState",
  ]

  caveats do
    logout
  end
end
