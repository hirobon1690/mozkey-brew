cask "mozkey" do
  version "1.1.0"
  sha256 "65fc763f6b1d20499030a1abef435ce87d397cee215b58e4d3d07961f3ef93cb"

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
