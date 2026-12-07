cask "mozkey" do
  version "1.2.0"
  sha256 "6983a9f813f00e434ef6a1f54147fdecf87ee11a85ca2b39bf31a7e613b5f384"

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
