{ ... }:
{
  flake.nixosModules.cloudflareDns =
    {
      config,
      lib,
      pkgs,
      ...
    }:
    let
      zone = config.homelab.domain;
      names = lib.filter (lib.hasSuffix ".${zone}") (lib.attrNames config.services.caddy.virtualHosts);

      script = pkgs.writeText "cloudflare-dns-sync.py" ''
        import json, os, urllib.request

        ZONE = "${zone}"
        IP = "10.1.10.54"
        TAG = "managed-by-nix"
        WANT = set(json.loads('${builtins.toJSON names}'))
        TOKEN = os.environ.get("CF_DNS_API_TOKEN") or os.environ["CLOUDFLARE_DNS_API_TOKEN"]


        def api(method, path, body=None):
            req = urllib.request.Request(
                "https://api.cloudflare.com/client/v4" + path,
                method=method,
                data=json.dumps(body).encode() if body else None,
                headers={"Authorization": "Bearer " + TOKEN, "Content-Type": "application/json"},
            )
            with urllib.request.urlopen(req, timeout=30) as r:
                return json.load(r)["result"]


        zid = api("GET", "/zones?name=" + ZONE)[0]["id"]
        base = f"/zones/{zid}/dns_records"
        records = api("GET", base + "?per_page=5000")
        ours = {r["name"]: r for r in records if r.get("comment") == TAG}
        other = {r["name"] for r in records if r.get("comment") != TAG}

        for name in sorted(WANT):
            body = {"type": "A", "name": name, "content": IP, "proxied": False, "comment": TAG}
            if name in other:
                print("skipping, unmanaged record exists:", name)
            elif name not in ours:
                api("POST", base, body)
                print("created", name)
            elif ours[name]["content"] != IP:
                api("PUT", f"{base}/{ours[name]['id']}", body)
                print("updated", name)

        for name, r in ours.items():
            if name not in WANT:
                api("DELETE", f"{base}/{r['id']}")
                print("deleted", name)
      '';
    in
    {
      systemd.services.cloudflare-dns-sync = {
        wantedBy = [ "multi-user.target" ];
        wants = [ "network-online.target" ];
        after = [ "network-online.target" ];
        serviceConfig = {
          Type = "oneshot";
          RemainAfterExit = true;
          DynamicUser = true;
          EnvironmentFile = config.sops.secrets.elpsy-moe_api.path;
          ExecStart = "${pkgs.python3}/bin/python3 ${script}";
        };
      };
    };
}
