# Free JetBrains Marketplace plugins baked into every enabled IDE, the
# counterparts of the nvf plugins. Marketplace id in the comment; bump the
# version in the url and the hash together (builds must match the IDE: all of
# these accept 2026.3 / build 263).
{ pkgs }:
let
  zip =
    {
      id,
      file,
      hash,
    }:
    pkgs.fetchzip {
      url = "https://plugins.jetbrains.com/files/${id}/${file}";
      inherit hash;
    };
in
[
  # 164, vim emulation
  (zip {
    id = "164";
    file = "1239039/IdeaVIM-2.50.0.zip";
    hash = "sha256-q7c14/10dJFR1OkXj47qmahRb9Arormhn8OQFX1DUn4=";
  })
  # 13360, easymotion for IdeaVim
  (zip {
    id = "13360";
    file = "628711/IdeaVim-EasyMotion-1.16.zip";
    hash = "sha256-Hfe5KLl8Os4igEiRzp557UvagmMmHQGhvpc7cS2kpf0=";
  })
  # 7086, AceJump: IdeaVim-EasyMotion refuses to load without it
  (zip {
    id = "7086";
    file = "738977/AceJump.zip";
    hash = "sha256-BW47ZEUINVnhV0RZ1np7Dkf3lfyrtKoZ9ej/SVct2Xs=";
  })
  # 15976, which-key popup for IdeaVim mappings (single jar)
  (pkgs.fetchurl {
    url = "https://plugins.jetbrains.com/files/15976/851109/IDEA_Which-Key-0.11.2.jar";
    hash = "sha256-jZLqMKbKQ8lMplUvGFC3A+VvdsjHh8eAEXYMxuVy5U8=";
  })
  # 30862, Dracula Void: the dracula palette on true black (nvf: dracula, transparent)
  (zip {
    id = "30862";
    file = "1167370/Dracula_Void-1.5.1.zip";
    hash = "sha256-KAIOm+/wv1WJO7EpgZ9LxT/ojB+KhAEuj/1sbMI06Qk=";
  })
  # 20710, rainbow brackets (free, open source "Lite"; rainbow-delimiters)
  (zip {
    id = "20710";
    file = "710071/intellij-rainbow-brackets-lite-1.3.0.zip";
    hash = "sha256-bCgstz9hbo0SChqHBahqaOtQ7fsyZlW3dZEnUeq/md0=";
  })
  # 10233, discord rich presence (neocord)
  (zip {
    id = "10233";
    file = "429396/JetBrains-Discord-Integration-1.12.0.zip";
    hash = "sha256-xf3LLAZAyxPefiObX73BvSbbaabzBZPE+h9a9ybBEzw=";
  })
  # 33482, direnv Everywhere: .envrc in run configs, builds, Gradle and terminal
  (zip {
    id = "33482";
    file = "1240205/direnv-0.5.0.zip";
    hash = "sha256-CF358mUozkKKhXp708ha/3O8N3P4yEdASujQb9tvx9Q=";
  })
]
