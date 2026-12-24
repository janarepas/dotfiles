# Dotfiles

Minimal Vim-, Neovim- és tmux-konfiguráció, valamint OpenLogi-,
qutebrowser- és yt-dlp-beállítások macOS és Linux rendszerekhez.
Az Alacritty-, Ghostty- és mpv-konfiguráció eltávolítása szándékos.
Shell-, PATH-, locale- és Linux-rendszerbeállításokat ez a repó nem kezel.

## Követelmények

- Neovim 0.12+ a teljes konfigurációhoz és a beépített `vim.pack` telepítőhöz.
- Vim 8.2+; a tartós undo csak az azt támogató buildben kapcsol be.
- tmux 3.2+; `infocmp` és a `screen-256color` vagy `tmux-256color` terminfo.
- Git a klónozáshoz és a Neovim-téma telepítéséhez.
- UTF-8 locale és 256 színt támogató terminál. Nerd Font nem szükséges.

Debian/Ubuntu alatt a rendszer csomagkezelőjéből telepíthető a `git`, `vim`,
`tmux`, `ncurses-bin`, `ncurses-term`; a Neovim verzióját külön ellenőrizd,
mert a disztribúció csomagja lehet régebbi. macOS alatt például Homebrew-val
telepíthető a Git, Neovim és tmux. Ellenőrzés: `nvim --version`, `vim --version`,
`tmux -V`, `infocmp tmux-256color`.

## Telepítés

Klónozd a repót a kívánt helyre. Az alábbi parancsok a repó gyökeréből futnak.
Előbb nézd meg és mentsd el a már meglévő konfigurációkat/szimbolikus linkeket.
A parancsok nem használnak kényszerített felülírást; csak még nem létező
célokra készíts linket.

```sh
mkdir -p "${XDG_CONFIG_HOME:-$HOME/.config}"
# Meglévő cél esetén kihagyás: könyvtáron belül sem készül újabb link.
link_if_absent() {
  if [ ! -e "$1" ]; then
    echo "Hiányzó forrás, kihagyva: $1"
  elif [ -e "$2" ] || [ -L "$2" ]; then
    echo "Már létezik, kihagyva: $2"
  else
    ln -s "$1" "$2"
  fi
}
link_if_absent "$PWD/nvim" "${XDG_CONFIG_HOME:-$HOME/.config}/nvim"
link_if_absent "$PWD/vim/vimrc" "$HOME/.vimrc"
link_if_absent "$PWD/tmux/tmux.conf" "$HOME/.tmux.conf"
link_if_absent "$PWD/openlogi" "${XDG_CONFIG_HOME:-$HOME/.config}/openlogi"
link_if_absent "$PWD/qutebrowser" "${XDG_CONFIG_HOME:-$HOME/.config}/qutebrowser"
link_if_absent "$PWD/yt-dlp" "${XDG_CONFIG_HOME:-$HOME/.config}/yt-dlp"
if [ "$(uname -s)" = Darwin ]; then
  mkdir -p "$HOME/.qutebrowser"
  link_if_absent "$PWD/qutebrowser/config.py" "$HOME/.qutebrowser/config.py"
fi
```

Ha már `~/.config/tmux` linket használsz, megtarthatod azt a `~/.tmux.conf`
helyett; ne telepíts két eltérő tmux-konfigurációt. A linkek abszolútak:
a klón áthelyezésekor újra létre kell hozni őket.

## Neovim: offline indulás és téma

A szerkesztő bővítmény nélkül is elindul. Induláskor nincs hálózati letöltés,
a telepített témát a natív `packadd` tölti be. A belső, nem publikus UI-modulra
nincs függőség.

A TokyoNight, Gitsigns, Telescope és Plenary telepítéséhez futtasd a `:DotfilesInstallPlugins`
parancsot Neovimben. Ehhez Git és GitHub-elérés szükséges. A verziókat a
`pack.lua` és az `nvim-pack-lock.json` együtt rögzíti.

A beépített LSP a telepített HTML-, CSS-, JSON- és TypeScript-szervereket
automatikusan indítja. A webes eszközök helyi telepítése Linuxon Node.js és npm mellett

```sh
tools="${XDG_DATA_HOME:-$HOME/.local/share}/nvim/tools"
npm install --prefix "$tools" --ignore-scripts prettier typescript@5 typescript-language-server vscode-langservers-extracted
mkdir -p "$tools/bin"
for tool in prettier tsserver typescript-language-server vscode-html-language-server vscode-css-language-server vscode-json-language-server; do
  ln -sfn "../node_modules/.bin/$tool" "$tools/bin/$tool"
done
```

A `Space p` élő fájlkeresőt nyit előnézettel. Gépelj be pár betűt,
a nyilakkal válassz, Enterrel nyisd meg a fájlt. Az Esc bezárja a keresőt.
Telescope hiányában a beépített `:find` indul. A `Space f`
kézzel formáz. Aktív LSP mellett a `gd` definícióra ugrik, a `K` dokumentációt
mutat, a `Space rn` átnevez, a `Space ca` kódműveletet indít.

## Vágólap és terminál

A Neovim a rendszer vágólapját használja, ha van szolgáltató; ennek hiányában
a hagyományos belső regiszterek maradnak aktívak:
macOS-on `pbcopy`/`pbpaste`, Linux Waylanden `wl-copy`/`wl-paste` (`wl-clipboard`),
X11-en `xclip` vagy `xsel`. Távoli vagy kijelző nélküli gépen a rendszer-vágólap
külön beállítást igényelhet. Diagnosztika: `:checkhealth vim.provider`.

A tmux belül `tmux-256color` értéket használ, ha elérhető; egyébként
`screen-256color` értékre esik vissza. SSH célgépen is szükséges a megfelelő
terminfo. Ellenőrizd a `TERM` értékét tmuxon belül és kívül. Az RGB támogatás
az adott külső termináltól függ; csak annak megfelelő `terminal-features`
beállítást adj hozzá.

## Közös szerkesztési beállítások

Két szóköz, tab helyett szóközök, sortördelés nélkül, relatív sorszámok,
intelligens kis-/nagybetűs keresés. Leader: szóköz.

| Billentyű | Művelet |
| --- | --- |
| `<leader>w` | Mentés |
| `<leader>q` | Ablak bezárása |
| `<leader>e` | Fájlböngésző |
| `<leader>h` | Kereséskiemelés törlése |
| `jk` vagy `jj` beszúráskor | Normál mód |

Az undo és swap helyreállítást segít; érzékeny tartalom is megmaradhat bennük.
Az új undo-könyvtárak 0700 jogosultsággal készülnek. Meglévő könyvtárak
jogosultságát külön ellenőrizd. A swap engedélyezett, külön backup nincs.


## Érzékeny fájlok

Vimben és Neovimben automatikusan kikapcsol a swap, a tartós undo és a
modeline a következő fájloknál: `.env`, `.env.*`, `*.pem`, `*.key`, `*.p12`,
`*.pfx`, SSH-kulcsok és a `.ssh`/`.gnupg` alatti fájlok, `.netrc`, `.authinfo`,
AWS credentials, kubeconfig az alapértelmezett helyén, Docker config,
`.npmrc`, `.pypirc`, `.git-credentials`. A fájlnév és a feloldott szimbolikus
link célja is számít. Az ideiglenes írási backupokra is vonatkozik a kizárás.
A már érzékenynek jelölt buffer átnevezés után is védett marad.

Más nevű érzékeny fájlnál szerkesztés előtt: `:setlocal noswapfile noundofile nomodeline`.
Az ideiglenes írási backup kizárásához a fájl teljes útvonalát is add hozzá a
`backupskip` opcióhoz, vagy indíts külön szerkesztőt `-n -i NONE` kapcsolókkal
és `nobackup nowritebackup noundofile nomodeline` beállításokkal.
Ez név alapú védelem; nem vizsgálja a tartalmat, és nem törli a korábban
létrejött undo/swap fájlokat. A regiszterek, parancselőzmények, a rendszer
vágólapja és a fájlrendszer korábbi másolatai külön kezelendők. Már nyitott
fájloknál indítsd újra a szerkesztőt a változás után.

## Környezetellenőrzés

A repó gyökeréből futtasd: `sh scripts/check-environment.sh`.
Az ellenőrzés macOS-on és Linuxon is futtatható; nem telepít csomagokat és
nem módosít konfigurációt. Külön jelzi a vágólap hiányzó szolgáltatóját,
a terminfo-bejegyzéseket és az elérhető Ghostty konfigurációellenőrzését.
SSH célgépen is futtasd; a színek, billentyűk, vágólap és elmosás tényleges
működését a célgépen kell ellenőrizni.


## OpenLogi

A `~/.config/openlogi` (vagy `$XDG_CONFIG_HOME/openlogi`) a repó
`openlogi` könyvtárára mutasson. Az alkalmazást külön kell telepíteni.
Az `openlogi/config.example.toml` a három eszköz beállításait mutatja.
Az `EXAMPLE_` kezdetű helyőrzők helyére a saját eszközök és vevők azonosítói
kerülnek. Az OpenLogi által létrehozott helyi `config.toml` fájlba másold át
a kívánt beállításokat a megfelelő profilhoz. A Git ezt a fájlt és a mentéseket kihagyja.

## qutebrowser

Csak a `qutebrowser/config.py` verziókövetett. Linuxon a konfigurációs könyvtár
az XDG_CONFIG_HOME alatti `qutebrowser` mappa. macOS-on a
`~/.qutebrowser/config.py` is erre a fájlra mutasson; a többi böngészőadatot
ne helyezd a repóba. Az `autoconfig.yml` helyi marad és induláskor betöltődik;
a közös `config.py` beállításai utána elsőbbséget kapnak. Webhelyenkénti
engedélyek, könyvjelzők, előzmények és munkamenetek nem kerülnek Gitbe.

- `,g`: GitHub-keresés relevancia szerint; `,y`: YouTube-keresés.
- Kilépéskor figyelmeztet, ha még folyamatban van letöltés.
- `,v`: az aktuális cím átadása mpv-nek, ha az mpv elérhető. macOS-on a
  Homebrew szokásos telepítési helyeit is ellenőrzi, mert a Finderből
  indított app PATH-ja eltérhet a terminálétól.
- `,p`: Passwords megnyitása, csak macOS-on, az alkalmazás teljes útvonalával.
- A macOS-os Command-billentyűk normál és beviteli módban is működnek:
  `⌘T` új lap, `⌘W` lapbezárás, `⌘⇧T` visszanyitás, `⌘N` új ablak,
  `⌘⇧N` privát ablak, `⌘⇧W` ablakbezárás, `⌘Q` kilépés,
  `⌘O` címsor szerkesztése, `⌘R` frissítés, `⌘⇧R` kényszerített frissítés,
  `⌘F` oldalon belüli keresés, `⌘G`/`⌘⇧G` következő/előző találat,
  `⌘[`/`⌘]` vissza/előre, `⌘⌥←`/`⌘⌥→` előző/következő lap,
  `⌘1`–`⌘8` lapszám, `⌘9` utolsó lap, `⌘+`/`⌘-` nagyítás/kicsinyítés,
  `⌘0` alapnagyítás. A normál módbeli `Ctrl+T` és `Ctrl+W` helyett
  a Command-változatot használd; a szövegszerkesztési és Vim-billentyűk megmaradnak.
- A sima görgetés és a lusta munkamenet-visszaállítás bekapcsolva, az
  automatikus médialejátszás kikapcsolva marad.
- Reklámblokkolás: `both`, ha az opcionális `adblock` modul telepítve van,
  különben `hosts`. Listák frissítése a böngészőben: `:adblock-update`.
- Új webhelyek JavaScript-vágólapengedélye `ask`; a helyileg külön
  engedélyezett webhelyek ezt felülírhatják. Ezeket a böngészőben lehet
  visszaállítani: `:config-unset -u https://example.org content.javascript.clipboard`.

Újratöltés a böngészőben: `:config-source`.

## yt-dlp

A `~/.config/yt-dlp` (vagy `$XDG_CONFIG_HOME/yt-dlp`) a repó `yt-dlp`
könyvtárára mutasson. Csak a `config` fájl verziókövetett; cookie-k,
bejelentkezési adatok és letöltési előzmények nem kerülhetnek a repóba.
A yt-dlp, a Deno és az összeillesztéshez szükséges FFmpeg külön telepítendő.

A meglévő konfiguráció változatlan: a legjobb külön video- és hangsávot
választja, szükség esetén egyesített formátumra esik vissza, az egyesítés
kimenete MP4, a fájlnév a videó címe. A Deno abszolút útvonala a jelenlegi
macOS-géphez és telepített verzióhoz kötött; más gépen vagy Deno-frissítés
után igazítsd a helyi telepítéshez.
