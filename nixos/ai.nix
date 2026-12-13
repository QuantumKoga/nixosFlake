{
  config,
  pkgs,
  pkgs-unstable,
  pkgs-ollama,
  ...
}:

let
  # ------------------------------------------------------------
  # Pokemon data API from another repo of mine
  # ------------------------------------------------------------

  pokemonAiPython = pkgs.python3.withPackages (
    ps: with ps; [
      # Scraper dependencies
      requests
      beautifulsoup4
      lxml
      tqdm

      # Pokémon AI API
      fastapi
      uvicorn
      pydantic
      httpx
      orjson
    ]
  );
in
{
  # ------------------------------------------------------------
  # SYSTEM BASE PACKAGES
  # ------------------------------------------------------------

  environment.systemPackages = with pkgs; [
    git
    curl
    wget
    htop
    vim
    jq

    # Python environment for Pokémon AI API and scrapers
    pokemonAiPython

    # LLM tooling
    llama-cpp

    # Debugging GPU / system
    pciutils
    usbutils

    # Network debugging
    iperf3
    openssl

    # ROCm tools (AMD)
    rocmPackages.rocminfo
    rocmPackages.rocm-smi
    rocmPackages.clr
    rocmPackages.rocblas
    rocmPackages.rocsparse
  ];

  # ------------------------------------------------------------
  # NETWORK / LAN ACCESS
  # ------------------------------------------------------------

  networking.firewall = {
    enable = true;
    allowedTCPPorts = [
      22
      11434
      8080
      8081
      8188
    ];
  };

  networking.enableIPv6 = false;
  networking.nameservers = [ "192.168.50.1" ];
  services.resolved.enable = false;

  # ------------------------------------------------------------
  # MODELS PARTITION ACCESS
  # ------------------------------------------------------------

  # Create the data directory without assigning ownership
  # to Ollama's dynamic systemd user.
  systemd.tmpfiles.rules = [
    "d /data 0755 root root -"
    "d /data/ollama 0755 root root -"
  ];

  # ------------------------------------------------------------
  # SSH SERVER
  # ------------------------------------------------------------

  services.openssh = {
    enable = true;

    settings = {
      PasswordAuthentication = false;
      PermitRootLogin = "no";
      KbdInteractiveAuthentication = false;
      StreamLocalBindUnlink = true;
    };
  };

  # ------------------------------------------------------------
  # GPU / ACCELERATION BASELINE
  # ------------------------------------------------------------

  hardware.graphics = {
    enable = true;
    enable32Bit = true;
  };

  # ------------------------------------------------------------
  # OLLAMA
  # ------------------------------------------------------------

  services.ollama = {
    enable = true;

    # Ollama from nixpkgs master with AMD ROCm
    package = pkgs-ollama.ollama-rocm;

    home = "/data/ollama";

    host = "0.0.0.0";
    port = 11434;
  };

  # ------------------------------------------------------------
  # COMFYUI - AMD RYZEN AI MAX+ 395 / STRIX HALO
  # ------------------------------------------------------------

  services.comfyui = {
    enable = true;
    package = pkgs-ollama.pkgsRocm.comfyui;
    listen = [ "0.0.0.0" ];
    port = 8188;
    dataDir = "/data/comfyui";
  };

  # ------------------------------------------------------------
  # POKEMON AI API
  # ------------------------------------------------------------

  systemd.services.pokemon-ai-api = {
    description = "Pokemon Champions API";

    wantedBy = [ "multi-user.target" ];
    after = [ "local-fs.target" ];

    serviceConfig = {
      Type = "simple";
      DynamicUser = true;

      WorkingDirectory = "/data/pokemon_ai";

      ExecStart = ''
        ${pokemonAiPython}/bin/uvicorn api.main:app \
          --host 127.0.0.1 \
          --port 8000
      '';

      Restart = "on-failure";
      RestartSec = 5;

      NoNewPrivileges = true;
      PrivateTmp = true;
      PrivateDevices = true;

      ProtectSystem = "strict";
      ProtectHome = true;

      ProtectKernelTunables = true;
      ProtectKernelModules = true;
      ProtectControlGroups = true;

      RestrictSUIDSGID = true;
      LockPersonality = true;

      RestrictAddressFamilies = [
        "AF_UNIX"
        "AF_INET"
        "AF_INET6"
      ];
    };
  };

  # ------------------------------------------------------------
  # OPEN WEB UI
  # ------------------------------------------------------------

  services.open-webui = {
    enable = true;

    host = "0.0.0.0";
    port = 8080;

    environment = {
      # Ollama
      OLLAMA_BASE_URL = "http://127.0.0.1:11434";

      # Web search through SearXNG
      ENABLE_WEB_SEARCH = "true";
      WEB_SEARCH_ENGINE = "searxng";
      SEARXNG_QUERY_URL = "http://127.0.0.1:8081/search?q=<query>";
      WEB_SEARCH_RESULT_COUNT = "10";

      # Native function calling
      DEFAULT_MODEL_PARAMS = ''{"function_calling":"native"}'';

      # Image generation through ComfyUI
      ENABLE_IMAGE_GENERATION = "true";
      IMAGE_GENERATION_ENGINE = "comfyui";
      COMFYUI_BASE_URL = "http://127.0.0.1:8188";
    };
  };

  # ------------------------------------------------------------
  # SEARXNG
  # ------------------------------------------------------------

  services.searx = {
    enable = true;

    settings = {
      server = {
        bind_address = "0.0.0.0";
        port = 8081;
        limiter = false;

        secret_key = "CHANGE-ME";
      };

      search = {
        safe_search = 0;
        formats = [
          "html"
          "json"
        ];
      };
    };
  };

  # ------------------------------------------------------------
  # PERFORMANCE
  # ------------------------------------------------------------

  boot.kernel.sysctl = {
    "vm.swappiness" = 10;
  };

  # ------------------------------------------------------------
  # USER EXPERIENCE
  # ------------------------------------------------------------

  services.tailscale.enable = false;

  # ------------------------------------------------------------
  # LAN VISIBILITY
  # ------------------------------------------------------------

  services.nginx = {
    enable = true;

    virtualHosts."ai.local" = {
      locations."/" = {
        proxyPass = "http://127.0.0.1:8080";
      };

      locations."/ollama/" = {
        proxyPass = "http://127.0.0.1:11434";
      };

      locations."/search/" = {
        proxyPass = "http://127.0.0.1:8081";
      };
    };
  };

  # ------------------------------------------------------------
  # HOST NAME
  # ------------------------------------------------------------

  networking.hostName = "minos";
}
