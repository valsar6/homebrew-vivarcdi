cask "vivarcdi" do
  version "0.100.1"
  sha256 "0d4f7bb427104dbafa858a8292bd4ddb0a4515b3f3bbe54a572e801be8c366ee"

  url "https://github.com/valsar6/VivArcDi/releases/download/v#{version}/VivArcDi-#{version}.dmg"
  name "VivArcDi"
  desc "Make Vivaldi behave like Arc"
  homepage "https://github.com/valsar6/VivArcDi"

  depends_on :macos

  app "VivArcDi.app"
  installer script: {
    executable:   "#{staged_path}/VivArcDi.app/Contents/MacOS/VivArcDi",
    args:         ["install", "--if-installed", "--no-theme", "--quiet"],
    must_succeed: false,
  }

  preflight_steps do
    run "/usr/bin/xattr", args: ["-dr", "com.apple.quarantine", "{{staged_path}}/VivArcDi.app"], must_succeed: false
  end

  postflight_steps do
    run "/usr/bin/xattr", args: ["-dr", "com.apple.quarantine", "{{appdir}}/VivArcDi.app"], must_succeed: false
  end

  zap launchctl: "io.github.valsar6.vivarcdi.reapply",
      delete:    "~/Library/LaunchAgents/io.github.valsar6.vivarcdi.reapply.plist",
      trash:     [
        "~/Library/Application Support/VivArcDi/logs",
        "~/Library/Application Support/VivArcDi/managed-by",
        "~/Library/Application Support/VivArcDi/release-check.json",
      ]

  caveats <<~EOS
    The first time, open VivArcDi from Applications and click Install.

    brew upgrade applies the new VivArcDi by itself, so the features are there without opening the
    app. macOS asks for the App Management permission again after each update, because the app is
    ad-hoc signed. If VivArcDi says macOS did not let it change Vivaldi, turn VivArcDi on in System
    Settings > Privacy & Security > App Management and click Try again.

    Before you run brew uninstall, click Uninstall in the VivArcDi app, so that Vivaldi is restored and
    the background agent is removed. brew uninstall removes only the app; add --zap to remove the agent
    and the logs too.
  EOS
end
