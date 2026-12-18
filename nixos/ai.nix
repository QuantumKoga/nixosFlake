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

  # ------------------------------------------------------------
  # ComfyUI custom nodes dependencies
  # ------------------------------------------------------------

  blendModes = pkgs-ollama.pkgsRocm.python314Packages.buildPythonPackage {
    pname = "blend-modes";
    version = "2.2.0";
    pyproject = true;

    build-system = [
      pkgs-ollama.pkgsRocm.python314Packages.setuptools
    ];

    src = pkgs-ollama.fetchurl {
      url = "https://files.pythonhosted.org/packages/91/8a/45b841790ca838fdf145efde894b28a21b47c8903f455b40bace43938e5f/blend_modes-2.2.0.tar.gz";
      hash = "sha256-VOBwO+gwl6lK95LlKiH7vTryCmkLIckXUoPiFnYsEjo=";
    };

    propagatedBuildInputs = with pkgs-ollama.pkgsRocm.python314Packages; [
      numpy
      pillow
    ];
  };

  # ------------------------------------------------------------
  # ComfyUI optional image loader custom node
  # ------------------------------------------------------------

  optionalImageLoader = pkgs.runCommand "comfyui-optional-image-loader" { } ''
      mkdir -p $out

      cat > $out/__init__.py <<'PY'
    from .nodes import NODE_CLASS_MAPPINGS, NODE_DISPLAY_NAME_MAPPINGS

    __all__ = ["NODE_CLASS_MAPPINGS", "NODE_DISPLAY_NAME_MAPPINGS"]
    PY

      cat > $out/nodes.py <<'PY'
    import folder_paths
    from nodes import LoadImage


    class OptionalImageLoader:
        @classmethod
        def INPUT_TYPES(cls):
            load_image_inputs = LoadImage.INPUT_TYPES()
            image_options = load_image_inputs["required"]["image"]
            return {
                "required": {
                    "image": (
                        [""] + list(image_options[0]),
                        image_options[1],
                    ),
                }
            }

        RETURN_TYPES = ("IMAGE",)
        FUNCTION = "load_image"
        CATEGORY = "image"
        TITLE = "Optional Image Loader"

        def load_image(self, image):
            if not image:
                return (None,)
            loaded = LoadImage().load_image(image)
            return (loaded[0],)


    NODE_CLASS_MAPPINGS = {
        "OptionalImageLoader": OptionalImageLoader,
    }

    NODE_DISPLAY_NAME_MAPPINGS = {
        "OptionalImageLoader": "Optional Image Loader",
    }
    PY
  '';

  comfyuiExtraPackages =
    ps: with ps; [
      gguf
      matplotlib
      scikit-image
      scikit-learn
      timm
      pymatting
      loguru
      diffusers
      accelerate
      lark
      onnxruntime
      peft
      opencv4
      blendModes
    ];

  comfyuiPackage = pkgs-ollama.pkgsRocm.comfyui.override {
    extraPackages = comfyuiExtraPackages;
  };

  comfyuiPython = comfyuiPackage.pythonEnv;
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
    comfyuiPython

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
    "d /data/comfyui/custom_nodes 0755 comfyui comfyui -"

    "L+ /data/comfyui/custom_nodes/ComfyUI-OptionalImageLoader - - - - ${optionalImageLoader}"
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
    package = comfyuiPackage;

    listen = [ "0.0.0.0" ];
    port = 8188;
    dataDir = "/data/comfyui";
    extraArgs = [ "--disable-async-offload" ];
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
