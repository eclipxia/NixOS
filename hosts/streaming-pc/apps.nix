{ username, ... }:
{
  # Opt in to Widevine (DRM) ahead of Brave's first start; there is no policy
  # for it. Only written while the file is missing, as Brave owns it afterwards.
  systemd.user.tmpfiles.users.${username}.rules = [
    ''f "%h/.config/BraveSoftware/Brave-Browser/Local State" 0600 - - - {"brave":{"widevine_opted_in":true}}''
  ];

  # A second policy file, next to the module's extensions.json. Bookmarks mean
  # less typing with a controller.
  environment.etc."brave/policies/managed/bookmarks.json".text = builtins.toJSON {
    BookmarkBarEnabled = true;
    ManagedBookmarks = [
      { toplevel_name = "Watch"; }
      {
        name = "YouTube";
        url = "https://www.youtube.com";
      }
      {
        name = "Twitch";
        url = "https://www.twitch.tv";
      }
      {
        name = "Netflix";
        url = "https://www.netflix.com";
      }
      {
        name = "Disney+";
        url = "https://www.disneyplus.com";
      }
      {
        name = "Prime Video";
        url = "https://www.primevideo.com";
      }
      # Add your Jellyfin or Plex address here.
    ];
  };

  myConfig.apps.webBrowsers.brave = {
    enable = true; # Shields blocks ads, so no ad blocker
    extensions = [
      "jplgfhpmjnbigmhklmmbgecoobifkmpa" # Proton VPN
    ];
  };
}
