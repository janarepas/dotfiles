# Dotfiles

Saját fejlesztői környezetem Linuxon és macOS-en. Vimben és Neovimben
ugyanazokat az alapbillentyűket használom. Terminálemulátorként Alacrittyt, promptként Starshipet használok.

| Terület | Konfiguráció |
| --- | --- |
| Szerkesztők | [Neovim](nvim/) – Catppuccin · [Vim](vim/vimrc) – Catppuccin Mocha |
| Terminál | [Alacritty](alacritty/) |
| Parancssor | [Starship](starship/starship.toml) · [Fish prompt](fish/functions/fish_prompt.fish) · [tmux](tmux/tmux.conf) |
| Böngészés és média | [qutebrowser](qutebrowser/config.py) · [yt-dlp](yt-dlp/config) |
| Egér és billentyűzet | [OpenLogi-minta](openlogi/config.example.toml) |
| Letöltéskezelés | [Transmission daemon (Arch Linux)](transmission/README.md) |

## Gyors kezdés

A példák Bash vagy Zsh alatt futnak. A programokat külön telepítsd.
A Neovim alapfunkcióihoz 0.12-es vagy újabb verzió kell.
Vim (opcionális) használatához legalább 8.2, a teljes funkciókészlethez
Vim 9.2 ajánlott. Tmuxhoz legalább 3.2 ajánlott.
Az FZF kereséshez `fzf`, a szövegkereséshez `ripgrep` szükséges.
A Vim Wayland-vágólap integrációjához Vim 9.2 és `wl-clipboard` ajánlott.

```sh
git clone https://github.com/janarepas/dotfiles.git "$HOME/dotfiles"
cd "$HOME/dotfiles"
sh scripts/check-environment.sh
```

Ha már van helyi példányod, lépj a gyökérkönyvtárába. Az
[ellenőrző szkript](scripts/check-environment.sh) megmutatja a hiányzó
eszközöket, a vágólap és a terminál képességeit. A beállításokat érintetlenül hagyja.

### Válaszd ki, mit használsz

Futtasd ezt a segédfüggvényt a repó gyökerében. Meglévő fájlt,
könyvtárat vagy szimbolikus linket mindig kihagy. Ha egy régi beállítást
lecserélnél, előbb mentsd el, majd mozgasd másik névre.

```sh
cfg="${XDG_CONFIG_HOME:-$HOME/.config}"
link_dotfile() {
  if [ ! -e "$PWD/$1" ] || [ -e "$2" ] || [ -L "$2" ]; then
    printf 'Kihagyva: %s\n' "$2"
    return
  fi
  mkdir -p "$(dirname "$2")" && ln -s "$PWD/$1" "$2"
}
```

Ugyanabban a terminálban csak a kívánt sorokat futtasd.

```sh
link_dotfile nvim "$cfg/nvim"
link_dotfile vim/vimrc "$HOME/.vimrc"
link_dotfile tmux/tmux.conf "$HOME/.tmux.conf"
link_dotfile fish/functions/fish_prompt.fish "$cfg/fish/functions/fish_prompt.fish"
link_dotfile alacritty/alacritty.toml "$cfg/alacritty/alacritty.toml"
link_dotfile starship/starship.toml "$cfg/starship.toml"
```

A linkeken keresztül végzett módosítások a repóba kerülnek. Ha áthelyezed
a repót, a linkeket is frissítsd. Ha már van tmux-konfigurációd a
`$cfg/tmux` alatt, hagyd ki a `.tmux.conf` sort.

## Neovim

Az alapvető szerkesztés offline is működik. A bővítmények első telepítéséhez
nyisd meg a Neovimet, majd futtasd a `:DotfilesInstallPlugins` parancsot.
Ehhez Git és GitHub-elérés kell. A verziókat a [telepítő](nvim/lua/pack.lua)
és a [lockfájl](nvim/nvim-pack-lock.json) rögzíti.

A sötét, átlátszó **Catppuccin** témát a Neovim 0.13 tartalmazza. Ha a téma hiányzik, a szerkesztő az alapértelmezett színsémát tölti be.

- **Gitsigns** jelzi a Git-változásokat; **Fugitive** Git-státuszt és műveleteket ad.
- **Fzf-lua** fájlokat, buffereket és szöveget keres, előnézettel. Csak az első
  kereséskor töltődik be; nincs szüksége Nerd Fontra.
- **nvim-cmp** LSP-, buffer- és fájlútvonal-kiegészítést ad a beépített snippet
  motorral. Ha a pluginok hiányoznak, a natív LSP-kiegészítés marad.
- **nvim-lint** opcionális, külső linterszkripteket futtat. Az automatikus
  ellenőrzés csak külön engedélyezett projektben aktív.

A korábbi Telescope/Plenary telepítésről váltáskor zárd be a Neovimet,
és helyezd át a két régi plugin könyvtárát a Neovim `site/pack` fáján kívülre
(mentésként), mielőtt újra elindítod. Futtasd a `:DotfilesInstallPlugins`
parancsot, majd indítsd újra a Neovimet.

### Fájlkeresés és gyorsbillentyűk

A projekt könyvtárában indítsd el az `nvim .` parancsot. Normál módban
nyomd meg egymás után a szóközt, a `p`-t és az `f`-et. Írj be néhány betűt
a fájlnévből, a nyilakkal válassz, majd nyomj Entert. Az Esc bezárja a keresőt.
Fzf nélkül a fájlkereséshez a beépített `:find` indul.

| Billentyű | Művelet | Hol működik? |
| --- | --- | --- |
| `Space w` / `Space q` | Mentés / ablak bezárása | Vim és Neovim |
| `Space e` / `Space h` | Fájlböngésző / kereséskiemelés törlése | Vim és Neovim |
| `jk` vagy `jj` | Vissza normál módba gépelés közben | Vim és Neovim |
| `Space pf` / `Ctrl+p` | Projektfájlok / Git-fájlok | Vim FZF / Neovim Fzf-lua |
| `Space ps` / `Space pws` / `Space pWs` | Projekt szövegkeresés / szó / WORD | Vim FZF / Neovim Fzf-lua |
| `Space pb` / `Space vh` | Bufferek / súgó keresése | Vim FZF / Neovim Fzf-lua |
| `Space pv` | Fájlböngésző | Vim és Neovim |
| `Space gs` | Git-státusz | Vim Git CLI / Neovim Fugitive |
| `Ctrl+d` / `Ctrl+u` | Fél oldal görgetése középre | Vim és Neovim |
| `J` / `K` (visual) | Kijelölt sorok mozgatása | Vim és Neovim |
| `Space p` (visual) / `Space d` | Beillesztés / törlés a yank regiszter megőrzésével | Vim és Neovim |
| `Space u` | Natív undo ágak listája | Vim és Neovim |
| `Space W` | Sortörés váltása | Vim és Neovim |
| `Ctrl+j` / `Ctrl+k` | Előző / következő quickfix elem | Vim és Neovim |
| `Space j` / `Space k` | Előző / következő location elem | Vim és Neovim |
| `Space s` | Kurzor alatti szó cseréje | Vim és Neovim |
| `Space y` / `Space Y` | Másolás a rendszer vágólapjára | Vim és Neovim, aktív vágólappal |
| `Space f` | Kézi Prettier-formázás | Vim és Neovim |
| `Space vl` | Kézi lint | Neovim |
| `Ctrl+n` / `Ctrl+p`, `Ctrl+y` (insert) | Kiegészítés választása, elfogadása | Vim és Neovim |
| `Ctrl+Space` (insert) | Kiegészítés indítása | Vim és Neovim |
| `gd` / `K` | Definíció / dokumentáció | Neovim aktív nyelvi szerverrel |
| `Space rn` / `Space vrn` / `Space ca` / `Space vca` | Átnevezés / kódműveletek | Neovim aktív nyelvi szerverrel |
| `Space vrr` / `Space vws` / `Space vd` | Referenciák / workspace szimbólumok / diagnosztika | Neovim aktív nyelvi szerverrel |

### Webfejlesztés

A [beépített LSP beállításai](nvim/lua/webdev.lua) automatikusan indítják
az elérhető HTML-, CSS-, JSON- és JavaScript/TypeScript-szervereket.
A Prettier kézzel indítható. Mentéskor a kód formázása változatlan marad.

A `:Lint` (vagy `Space vl`) egyszer futtatja a fájltípushoz tartozó
ellenőrzőt, ha telepítve van. Bash/sh: ShellCheck; Python: Ruff; JS/TS:
ESLint; CSS/SCSS: Stylelint. Az ESLint és Stylelint projektfüggő eszközök:
a helyi `node_modules/.bin` példányt vagy a PATH-on elérhető binárist
használják. Csak megbízható projektben futtasd, mert projektkódot tölthetnek be.
A `:LintEnable` a jelenlegi projektben, a Neovim-munkamenet végéig
engedélyezi a mentéskori lintelést; `:LintDisable` kikapcsolja.

<details>
<summary>Webes eszközök telepítése Node.js és npm segítségével</summary>

```sh
tools="${XDG_DATA_HOME:-$HOME/.local/share}/nvim/tools"
npm install --prefix "$tools" --ignore-scripts prettier typescript@5 typescript-language-server vscode-langservers-extracted
mkdir -p "$tools/bin"
for tool in prettier tsserver typescript-language-server vscode-html-language-server vscode-css-language-server vscode-json-language-server; do
  ln -sfn "../node_modules/.bin/$tool" "$tools/bin/$tool"
done
```

Indítsd újra a Neovimet. Az aktív szervereket a `:checkhealth vim.lsp`
paranccsal ellenőrizheted.

</details>

## Vim

A Vim könnyű, önálló alternatíva a Neovim mellett.
A Catppuccin Mocha színséma helyben található, átlátszó háttérrel.
Nincs szükség pluginmanagerre vagy futásidejű hálózati kapcsolatra.

- FZF: fájlok, Git-fájlok, bufferek és súgó keresése.
- Fájlelőnézet a `sed` használatával, az első 200 sor megjelenítésével.
- FZF nélkül natív `:find` fájlkeresés.
- Ripgrep: élő projektkeresés.
- Git CLI: státusz (`Space gs`) és diff (`Space gd`).
- Wayland: clipboard provider a `wl-copy` és `wl-paste` használatával.
- Tartós undo, natív undo history és relatív sorszámozás.
- Egységes kurzorforma és közös szerkesztési billentyűk.
- Másoláskor 150 ms-os vizuális kiemelés karakter- és sormódban.
- Automatikus Markdown-sortördelés és kurzorpozíció-visszaállítás.
- Natív automatikus kiegészítés, ha a Vim támogatja.
- A szóalapú kiegészítés csak az aktuális bufferből dolgozik.
- Kézi Prettier-formázás (`Space f` vagy `:Prettier`).
- A Neovim helyi `tools/bin` könyvtárának közös használata.

Az FZF funkciókhoz a csomag Vim-integrációja is szükséges.
A Neovim LSP-, linting- és pluginfunkciói nem részei a Vim profilnak.
Az `inccommand` élő helyettesítési előnézet szintén Neovim-specifikus.
A Prettier csak kézzel indul; hibánál a buffer változatlan marad.
Csak megbízható projektben futtasd, mert projektkonfigurációt tölthet be.

A színséma eredete: [Catppuccin](vim/CATPPUCCIN-SOURCE.md).

## Terminál és vágólap

Az Alacritty az Adwaita Mono betűtípust használja
12 pontos méretben, 90%-os háttéropacitással.

Az Alacrittyhez külön [tmux-profil](alacritty/tmux.conf) tartozik.

A [Starship](starship/starship.toml) egységes promptot biztosít.
Bash alatt a `~/.bashrc` fájlban aktiválható az
`eval "$(starship init bash)"` paranccsal.

A [közös tmux-profil](tmux/tmux.conf) a `tmux-256color` bejegyzést használja,
ha elérhető, egyébként a `screen-256color` bejegyzést. SSH-n a távoli gépen
is ellenőrizd a terminfo-adatokat.

A Neovim rendszer-vágólapjához Waylanden a `wl-clipboard`, X11-en az
`xclip` vagy az `xsel`, macOS-en a `pbcopy` és a `pbpaste` szükséges.
Ha csak a belső regiszterek működnek, futtasd a `:checkhealth vim.provider` parancsot.

## OpenLogi

A minta az MX Master 3, az MX Keys Mini és a Signature M650 L profilját
tartalmazza. Először párosítsd az eszközöket az OpenLogiban. Zárd be az
alkalmazást, készíts mentést a helyi `config.toml` fájlról, majd a megfelelő
profilhoz másold át a kívánt beállításokat. Tartsd meg a saját eszköz- és
vevőazonosítóidat. Az `EXAMPLE_` értékek helyőrzők.

A Git csak a mintát követi. A személyes konfiguráció és a mentések helyben maradnak.

## qutebrowser és yt-dlp

A qutebrowserhez ugyanazzal a segédfüggvénnyel csatolhatod a közös beállításokat.

```sh
if [ "$(uname -s)" = Darwin ]; then
  link_dotfile qutebrowser/config.py "$HOME/.qutebrowser/config.py"
else
  link_dotfile qutebrowser/config.py "$cfg/qutebrowser/config.py"
fi
```

A `:config-source` újratölti a beállításokat. A `,g` a GitHubon, a `,y`
a YouTube-on keres, a `,v` az aktuális címet adja át az mpv-nek.
A helyi `autoconfig.yml` után a közös beállítások érvényesülnek.
A könyvjelzőket, webhelyengedélyeket és munkameneteket tartsd helyben.
macOS-en a `,p` a Passwords alkalmazást nyitja meg, ha elérhető;
régebbi rendszeren a Keychain Access alkalmazást használja, ha telepítve van.

A yt-dlp profil a legjobb külön video- és hangsávot választja, ha elérhetők.
Az összeillesztéshez FFmpeg kell. A konfiguráció Linuxon és macOS-en is
használható, ha a `deno` a `PATH` változón keresztül elérhető.
A meglévő fájlokat nem írja felül. Az MP4 konténert összeillesztéskor
használja, automatikus átkódolás nélkül.
A [beállítást](yt-dlp/config) a gyors kezdésnél megadott segédfüggvénnyel
csatolhatod: `link_dotfile yt-dlp/config "$cfg/yt-dlp/config"`.

## Transmission (Arch Linux)

A [Transmission daemon profil](transmission/README.md) külön telepítővel
alkalmazható. Először a `bash transmission/install.sh --dry-run` paranccsal
ellenőrizd a módosításokat. A tényleges alkalmazás előtt állítsd le a daemont.
Az élő beállításokat, hitelesítési adatokat és mentéseket tartsd helyben.

## Érzékeny fájlok

A Vim és a Neovim a gyakori kulcs- és hitelesítő fájloknál kikapcsolja
a swapot, a tartós undót és a modeline-t. Ide tartoznak például a `.env`,
a `*.pem` és a `.ssh` alatti fájlok. A védelem a fájlnevet és a feloldott
útvonalat vizsgálja. A védelem mindkét szerkesztőben a fájl átnevezése után is érvényben marad.
Érzékeny buffereknél az automatikus kiegészítés és a yank-kiemelés
is ki van kapcsolva. A Vim Prettier-formázása szintén tiltott.
A szabályok nem jelentenek teljes körű titokvédelmet.

Más nevű érzékeny fájlt külön szerkesztőben is megnyithatsz.

```sh
nvim -n -i NONE --cmd 'set nobackup nowritebackup noundofile nomodeline' -u NONE -- /útvonal/fájl
```

A korábbi helyreállítási fájlok, a Viminfo/Shada, a regiszterek,
a vágólap és a már elkészült másolatok külön figyelmet igényelnek.
