{ pkgs, inputs, ... }:

let
  agentPkgs = import inputs.nixpkgs-agents {
    system = pkgs.stdenv.hostPlatform.system;
    config.allowUnfree = true;
  };

  # 用 symlinkJoin 包装原包输出，原包本身可走缓存，不重建
  deepseekHarnessWithBwrap = agentPkgs.symlinkJoin {
    name = "deepseek-harness-with-bwrap";
    paths = [ inputs.nur-rxda.packages.${pkgs.stdenv.hostPlatform.system}.deepseek-harness ];
    nativeBuildInputs = [ agentPkgs.makeWrapper ];
    postBuild = ''
      wrapProgram $out/bin/dsh \
        --prefix PATH : ${agentPkgs.lib.makeBinPath [ agentPkgs.bubblewrap ]}
    '';
  };

  chatgptWithBwrap = agentPkgs.symlinkJoin {
    name = "chatgpt-with-bwrap";
    paths = [ agentPkgs.chatgpt ];
    nativeBuildInputs = [ agentPkgs.makeWrapper ];
    postBuild = ''
      wrapProgram $out/bin/chatgpt \
        --prefix PATH : ${agentPkgs.lib.makeBinPath [ agentPkgs.bubblewrap ]}
    '';
  };
in
{
  home.packages = with agentPkgs; [
    gh
    codex
    opencode
    chatgptWithBwrap
    deepseekHarnessWithBwrap
    inputs.nur-rxda.packages.${pkgs.stdenv.hostPlatform.system}.cc-switch
    inputs.nur-rxda.packages.${pkgs.stdenv.hostPlatform.system}.orca
    inputs.nur-rxda.packages.${pkgs.stdenv.hostPlatform.system}.bilibili-video-downloader
  ];
}
