# Transmission daemon (Arch Linux)

A Transmission 4.1.x felhasználói daemonhoz készült, szelektált konfiguráció. Nem teljes settings.json-mentés, nem symlink.

- 30 MB/s feltöltési korlát (1000/1000 Mbit/s kapcsolaton, Wi-Fi-re visszafogva), korlátlan letöltés.
- 200 globális peer, 40 peer/torrent alapérték, 2 aktív letöltés, 16 MiB cache.
- 51413-as fix peer port, automatikus UPnP/NAT-PMP portleképezés, preferált titkosítás, 50.0 seed ratio.
- A webes RPC csak helyi gépen figyel. A telepítő a meglévő RPC-hitelesítési adatokat megőrzi.

- µTP engedélyezve, elakadt torrent felismerése 30 perc után, seed queue kikapcsolva.

## Telepítés

Arch Linuxon szükséges: `transmission-cli`, `python`, `procps-ng`.

A repó gyökeréből:

```bash
bash transmission/install.sh --dry-run
```

Ez csak felsorolja az érintett kulcsokat. Az alkalmazás előtt állítsd le a saját daemonodat a megszokott módon; a script nem állítja le és nem indítja el automatikusan. Ellenőrizd, hogy valóban a megfelelő konfigurációs mappára mutat.

```bash
bash transmission/install.sh --apply
```

Cél: `${TRANSMISSION_HOME:-${XDG_CONFIG_HOME:-$HOME/.config}/transmission-daemon}/settings.json`.
A meglévő konfigurációból privát biztonsági másolat készül (settings.backup.*.json).
A szkript csak a sablonban lévő kulcsokat írja felül, egyéb kulcsokat és torrentállományokat nem módosít.
Új konfigurációnál a letöltési hely ~/Downloads/torrents. A már meglévő letöltési könyvtárat nem írja át.
A 4.1-es alapértelmezett kötőjeles kulcsformátumot használjuk; észlelt új formátum esetén kézi migráció szükséges.
Ha a daemon futás közben írja a fájlt vagy újraindul egy szolgáltatásból, ne alkalmazd, amíg biztosan le nem állt.

## Systemd user service

A szolgáltatásfájl telepítése a repó gyökeréből:

```bash
mkdir -p ~/.config/systemd/user
cp -i transmission/transmission-daemon.service ~/.config/systemd/user/
systemctl --user daemon-reload
systemctl --user enable --now transmission-daemon.service
```

A daemon a ~/.config/transmission-daemon könyvtárat használja.
Hiba esetén 5 másodperc után automatikusan újraindul.

Konfiguráció alkalmazása előtt:

```bash
systemctl --user stop transmission-daemon.service
```

Konfiguráció alkalmazása után:

```bash
systemctl --user start transmission-daemon.service
```

## Ellenőrzés

Ellenőrizd a daemon működését:

```bash
transmission-remote -si
ss -lntup | grep -E '51413|9091'
```

A 9091-es RPC-portot ne továbbítsd az internetre. A peer port külső elérhetőségét a Transmission `port_test` RPC-metódusával IPv4/IPv6 szerint ellenőrizheted.
Lásd: https://github.com/transmission/transmission/blob/main/docs/rpc-spec.md#44-port-checking

A 30 MB/s értéket a tényleges hálózati teljesítményhez igazítsd, főleg Wi-Fi kapcsolaton. Az új torrentek peer limitje 40; már meglévő torrentekhez a limit külön is módosítható. A tényleges külső portelérhetőség router- és szolgáltatófüggő.

A repóban nincs torrentlista, resume, statisztika, privát cím, jelszó vagy token. Ne commitold a daemon élő konfigurációs fájlját vagy biztonsági mentéseit.

## Futtatás csak hálózati tápról

Töltőn a daemon elindul, akkun leáll (a letöltés is). A `transmission-power.service`
a `jrepas` felhasználónevet és az `AC` tápforrásnevet tartalmazza, más gépen igazítsd.

```bash
sudo cp transmission/transmission-power.service /etc/systemd/system/
sudo cp transmission/99-transmission-power.rules /etc/udev/rules.d/
sudo systemctl daemon-reload
sudo udevadm control --reload
```
