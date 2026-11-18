final: prev:
let
  claudeVersion = prev.claude-code.version;
  claudeNpmPlatform = "linux-x64";

  claudeCode =
    if prev.stdenv.hostPlatform.system != "x86_64-linux" then
      prev.claude-code
    else
      assert prev.lib.assertMsg (claudeVersion == "2.1.296")
        "Update the claude-code NPM source hash in overlays/downloads.nix";
      prev.claude-code.overrideAttrs {
        src = prev.fetchurl {
          url = "https://registry.npmjs.org/@anthropic-ai/claude-code-${claudeNpmPlatform}/-/claude-code-${claudeNpmPlatform}-${claudeVersion}.tgz";
          hash = "sha512-+m01urgelnI+VJxPaKPEK0wixgq42uZ8PeCaUk5tX/8YoDBvSmC/REVQG2jQfJAr8dxunpjJ600FvLrcj1WWTw==";
        };

        dontUnpack = false;
        sourceRoot = ".";
        installPhase = builtins.replaceStrings
          [ "unzstd -q $src -o $out/bin/claude" ]
          [ "install -m755 package/claude $out/bin/claude" ]
          prev.claude-code.installPhase;
      };

  zoteroUnwrapped = prev.stdenvNoCC.mkDerivation {
    pname = "zotero";
    version = "10.0.7";
    src = prev.fetchurl {
      name = "Zotero-10.0.7_linux-x86_64.tar.xz";
      url = "https://download.zotero.org/client/release/10.0.7/Zotero-10.0.7_linux-x86_64.tar.xz";
      hash = "sha256-3fQ7UEE/AOqbqGPHkTpPE1AojB6BtFwqrxkiJ7Z9lUk=";
    };
    nativeBuildInputs = [ prev.xz ];
    dontUnpack = true;
    installPhase = ''
      mkdir -p $out/lib $out/bin
      tar -xJf $src --strip-components=1 -C $out/lib
      install -Dm644 $out/lib/icons/icon32.png $out/share/icons/hicolor/32x32/apps/zotero.png
      install -Dm644 $out/lib/icons/icon64.png $out/share/icons/hicolor/64x64/apps/zotero.png
      install -Dm644 $out/lib/icons/icon128.png $out/share/icons/hicolor/128x128/apps/zotero.png
      install -Dm644 $out/lib/icons/icon128.png $out/share/icons/hicolor/256x256/apps/zotero.png
      install -Dm644 /dev/null $out/share/applications/zotero.desktop
      printf '%s\n' \
        '[Desktop Entry]' \
        'Name=Zotero' \
        'Comment=Research assistant' \
        'Exec=zotero %U' \
        'Icon=zotero' \
        'Terminal=false' \
        'Type=Application' \
        'Categories=Office;Education;' \
        'MimeType=x-scheme-handler/zotero;' \
        > $out/share/applications/zotero.desktop
    '';
  };

  zoteroBinary = prev.buildFHSEnv {
    pname = "zotero";
    version = "10.0.7";
    targetPkgs = pkgs: with pkgs; [
      zoteroUnwrapped
      alsa-lib
      atk
      cairo
      cups
      dbus
      expat
      fontconfig
      freetype
      gdk-pixbuf
      gcc.cc.lib
      glib
      gtk3
      libGL
      libX11
      libXcomposite
      libXcursor
      libXdamage
      libXext
      libXfixes
      libXi
      libXinerama
      libXrandr
      libXrender
      libXtst
      libdrm
      libxcb
      libxkbcommon
      nspr
      nss
      pango
      pciutils
      wayland
    ];
    extraBwrapArgs = [ "--ro-bind ${zoteroUnwrapped}/lib /opt/zotero" ];
    runScript = "/opt/zotero/zotero";
    extraInstallCommands = ''
      cp -r ${zoteroUnwrapped}/share $out/
    '';
    meta = prev.zotero.meta // {
      mainProgram = "zotero";
      platforms = [ "x86_64-linux" ];
    };
  };
in
{
  claude-code = claudeCode;
  zotero = zoteroBinary;

  # The pinned nixpkgs source uses an unreachable Internet Archive snapshot.
  # Tencent's rolling URL currently provides 4.1.13; keep its hash pinned.
  wechat = if prev.stdenv.hostPlatform.system != "x86_64-linux" then prev.wechat else
    prev.callPackage (prev.path + "/pkgs/by-name/we/wechat/linux.nix") {
      pname = "wechat";
      version = "4.1.13";
      inherit (prev.wechat) meta;
      src = prev.fetchurl {
        name = "wechat-4.1.13-x86_64.AppImage";
        url = "https://dldir1v6.qq.com/weixin/Universal/Linux/WeChatLinux_x86_64.AppImage";
        hash = "sha256-RSYYC8qYASh5FZmvEi/0eVACpXFaUQ9qZUgOK+aHQkQ=";
      };
    };

  typora = prev.typora.overrideAttrs {
    src = prev.fetchurl {
      urls = [
        "https://downloads.typoraio.cn/linux/typora_${prev.typora.version}_amd64.deb"
        "https://download.typora.io/linux/typora_${prev.typora.version}_amd64.deb"
      ];
      hash = prev.typora.src.outputHash;
    };
  };
}
