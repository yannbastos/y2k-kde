# y2k-kde

Tema para KDE Plasma 6 com estética Y2K / PlayStation 2: cromado, prata metálico, azul elétrico e aquele brilho de menu de console do começo dos anos 2000.

## Variantes

| Variante         | Ideia                                   | Status         |
|------------------|-----------------------------------------|----------------|
| **Steel Silver** | prata metálico com detalhes em azul     | em andamento   |
| **Toxic**        | verde ácido / radioativo                | planejada      |
| **Red Eye**      | escuro com acentos em vermelho          | planejada      |
| **Millennium**   | creme com azul-cobalto e preto          | planejada      |

## Mockups

Cada tema tem um mockup do desktop em `docs/mockup/<tema>.html` (abre no navegador). Ele é a
referência visual para converter cada parte em arquivos do KDE.

- [Steel Silver](docs/mockup/steel-silver.html)
- [Toxic](docs/mockup/toxic.html)
- [Red Eye](docs/mockup/red-eye.html)
- [Millennium](docs/mockup/millennium.html)

## Estrutura (GNU Stow)

Cada pasta de primeiro nível (menos `docs/`) é um **pacote do Stow** e espelha a estrutura da `~`.
O arquivo real fica no repositório. Na home só existe um link simbólico apontando para ele.

| Pacote | O que tem | Onde aparece na home |
|---|---|---|
| `colors` | 4 esquemas: `SteelSilver`, `Toxic`, `RedEye`, `Millennium` | `~/.local/share/color-schemes/` |
| `konsole` | imagens de fundo | `~/.local/share/konsole/` |
| `fastfetch` | logo `y2k-eye.txt` | `~/.config/fastfetch/` |
| `fonts` | Michroma, Rajdhani, Share Tech Mono, Bebas Neue e Archivo | `~/.local/share/fonts/y2k-kde/` |
| `wallpapers` | um wallpaper e uma imagem de login por variante | `~/.local/share/wallpapers/y2k-kde/` |
| `assets` | **modelos** (Konsole e seu perfil, abas, Aurorae, Starship, fastfetch) e o ícone `y2k-star.svg` | `~/.local/share/y2k-kde/` |
| `plasma` | estilo do Plasma `Y2K` (painel, popups, widgets, tooltip) | `~/.local/share/plasma/desktoptheme/Y2K/` |
| `fish` | os comandos `tema`, `y2k-painel` e `y2k-krunner` | `~/.config/fish/functions/` |
| `plasmoid` | widgets `org.y2k.hud` (Y2K HUD), `org.y2k.switcher` (Y2K Variantes) `org.y2k.launcher` (Y2K Launcher) e `org.y2k.query` (Y2K Query) | `~/.local/share/plasma/plasmoids/` |

`docs/mockup/` é só referência visual e não é pacote do Stow. Imagens `*.jpg` e a pasta `refs/`
(referências externas) ficam fora do git. Os PNGs do tema são arte original e vão para o repo.

## O comando `tema`

O repo guarda **modelos**; o comando `tema` gera os arquivos da variante ativa **fora do repo**,
então o git não fica sujo ao trocar de variante.

```fish
tema              # mostra a variante atual
tema steel        # ou: toxic | red-eye | millennium
```

Cada troca aplica o esquema de cores, o wallpaper e os ícones (Papirus claro em Steel e Millennium,
escuro em Toxic e Red Eye) e gera:

| Arquivo gerado (não editar) | Modelo no repo |
|---|---|
| `~/.config/starship.toml` | `assets/.local/share/y2k-kde/starship.base.toml` |
| `~/.config/fastfetch/config.jsonc` | `assets/.local/share/y2k-kde/fastfetch.base.jsonc` |
| `~/.local/share/konsole/Y2K-<Variante>.colorscheme` | `assets/.local/share/y2k-kde/konsole/<variante>.colorscheme.in` |
| `~/.local/share/konsole/Y2K.profile` | `assets/.local/share/y2k-kde/konsole/Y2K.profile.in` |
| `~/.local/share/aurorae/themes/Y2K/` | `assets/.local/share/y2k-kde/aurorae/` |
| `~/.config/Kvantum/Y2K-<Variante>/` | `assets/.local/share/y2k-kde/kvantum/` |
| `~/.local/share/plasma/look-and-feel/org.y2k.splash/` | `assets/.local/share/y2k-kde/splash/` |
| `~/.local/share/konsole/y2k-tabs.qss` | `assets/.local/share/y2k-kde/konsole-tabs.qss.in` |

O `tema` também troca o **avatar do usuário** pelo de `~/.local/share/y2k-kde/avatar/<variante>.png`,
via AccountsService (`SetIconFile`, sem senha). Para outra foto, escolha em Configurações do Sistema →
Usuários; a próxima troca de variante a substitui.

A variante ativa fica em `~/.local/state/y2k-kde/current`. Abra um Konsole novo para ver o terminal.

## Estilo do Plasma "Y2K"

Cantos chanfrados de 6px, borda de 1px, marcas "+" de 7px nos cantos, fundo opaco e faixa de acento de 3px no topo
dos popups. Se o visual não atualizar depois de editar os SVGs: `plasma-apply-desktoptheme default && plasma-apply-desktoptheme Y2K`.
As cores **não são fixas**: os SVGs usam as classes `ColorScheme-*`, então o estilo segue o esquema
ativo nas quatro variantes, sem gerar nada. O que não está no pacote vem do Breeze.

```fish
plasma-apply-desktoptheme Y2K       # aplicar (o `tema` já faz isso se for preciso)
plasma-apply-desktoptheme default   # voltar ao Breeze
```

O próximo `tema` aplica o `Y2K` de novo.

## Splash (tela de carregamento)

O `tema` gera o pacote `org.y2k.splash` com as cores da variante e grava só o `ksplashrc`
(`[KSplash] Theme=org.y2k.splash`, `Engine=KSplashQML`). **Não** aplique o "Y2K Splash" como Tema
Global nem use `plasma-apply-lookandfeel`: isso resetaria o resto do tema.

```fish
ksplashqml org.y2k.splash --test    # pré-visualizar (tela cheia; feche com Ctrl+C no terminal)
kwriteconfig6 --file ksplashrc --group KSplash --key Theme org.kde.breeze.desktop    # voltar ao Breeze
```

O próximo `tema` ativa o splash Y2K de novo.

## Tela de login

O gerenciador de login usado é o **Plasma Login Manager**, que não aceita temas: só a imagem de fundo.
A imagem fica em `~/.local/share/wallpapers/y2k-kde/login-system.png`, com o centro e o topo
direito livres para o relógio e o campo de senha. (As `login-<variante>.png` são usadas na tela de
bloqueio.) **O login usa a imagem neutra fixa `login-system.png`:** é escolhida uma vez, à mão, e não segue o `tema`.

1. `systemsettings kcm_plasmalogin` (módulo "Tela de login").
2. Tipo de papel de parede: Imagem → adicionar → escolher o PNG (a pasta `.local` é oculta: `Ctrl+H`
   no seletor, ou cole o caminho).
3. Aplicar e informar a senha. O módulo copia a imagem para a pasta do usuário do login.

Para voltar: no mesmo módulo, escolha o papel de parede anterior ou use o botão de redefinir.

## Tela de bloqueio

**Acompanha a variante:** o `tema` põe no bloqueio a imagem `login-<variante>.png` (`kscreenlockerrc`,
grupos `Greeter` → `Wallpaper` → `org.kde.image` → `General`, chave `Image`).

Pré-visualizar sem bloquear: `/usr/lib/kscreenlocker_greet --testing`. Voltar ao padrão (o próximo
`tema` aplica de novo):
`kwriteconfig6 --file kscreenlockerrc --group Greeter --group Wallpaper --group org.kde.image --group General --key Image --delete`

## Pesquisa flutuante (`org.y2k.query`, "QUERY // 01")

O widget ocupa 2px no painel e abre uma janela centralizada. Busca aplicativos, configurações, calculadora,
conversor de unidades e arquivos recentes (até 8 resultados). `↑↓` navegam, `Enter` abre, `Esc` ou
clique fora fecham.

- **Instalar:** adicione o widget **Y2K Query** ao painel.
- **Atalho:** `Alt+Espaço` é do widget, e o KRunner fica em `Alt+F2` (e na tecla `Search`). Numa máquina
  nova: tire `Alt+Espaço` do KRunner (Configurações do Sistema → Teclado → Atalhos → KRunner) e
  depois defina-o no widget (modo de edição do painel → configurar o widget → Atalhos de teclado).
- **Voltar ao KRunner:** remova o atalho do widget e devolva `Alt+Espaço` ao KRunner.

## KRunner enxuto (plano B)

`y2k-krunner` desliga histórico, favoritos e abas do navegador, janelas, linha de comando, atalhos de
pesquisa na web, atalhos globais e Central de aplicativos. Mantém aplicativos, configurações, calculadora, conversor e arquivos recentes. Para
religar um buscador: Configurações do Sistema → Pesquisa → Plugins.

## Estilo dos aplicativos (Kvantum)

Controles dentro dos apps Qt: botões chanfrados, abas inclinadas, rádio em losango, progresso
segmentado, rolagem fina. O `tema` gera `~/.config/Kvantum/Y2K-<Variante>/` com as cores **lidas do
`.colors` da variante** e roda `kvantummanager --set`.

- **Dependência:** `sudo pacman -S kvantum`.
- **Ligar:** Configurações do Sistema → Cores e temas → Estilo de aplicativo → **kvantum**. Os apps já
  abertos precisam ser reabertos.
- **Máquina nova:** o `tema` define `widgetStyle=kvantum` sozinho, se o `kvantummanager` existir.
- **Voltar:** na mesma tela, escolha **Breeze**. O próximo `tema` liga o kvantum de novo; para ficar no
  Breeze, remova o bloco do `widgetStyle` no `tema.fish`.
- **Pré-visualizar sem ligar:** `env QT_STYLE_OVERRIDE=kvantum kvantumpreview -style kvantum`.

Aproximações, por limite do Kvantum: o botão padrão do diálogo tem borda na cor do texto e fundo
levemente tingido (o texto não pode mudar de cor só nele); o título do group box é normal, sem chip;
o separador do combobox faz parte do desenho da seta.

## Menu de aplicativos (`org.y2k.launcher`)

Substitui o Kickoff no painel ("Conceito A: memory card"). Usa os mesmos modelos e ações do Kickoff:
categorias, favoritos, busca e suspender/reiniciar/desligar (com a confirmação do Plasma). As cores
seguem o esquema ativo.

- **Adicionar:** botão direito no painel → "Adicionar widgets" → **Y2K Launcher**; arraste para o
  começo do painel e remova o Kickoff. A tecla Meta abre o primeiro lançador do painel.
- **Teclado:** digite para buscar; setas na grade; Tab alterna entre categorias e grade; Enter abre;
  Esc fecha. Clique direito num bloco adiciona ou remove dos favoritos.
- **Ícones coloridos:** botão direito no ícone do widget → Configurar → "Usar ícones coloridos"
  (por padrão são monocromáticos).
- **Voltar ao Kickoff:** botão direito no painel → "Adicionar widgets" → **Menu de aplicativos**, e
  remova o Y2K Launcher.

A busca traz só aplicativos e configurações do sistema (buscadores `krunner_services` e
`krunner_systemsettings`), sem histórico, favoritos do navegador ou arquivos. O KRunner (`Alt+Espaço`)
segue a configuração do `y2k-krunner`.

## Perfil do Konsole

O perfil `Y2K` também é um **modelo**: o `tema` gera `Y2K.profile` trocando `@SCHEME@` pelo esquema da
variante. Para mudar fonte ou outras opções, edite `Y2K.profile.in`; mudanças feitas pela interface
do Konsole são sobrescritas na próxima troca de variante.

## Decoração de janelas (Aurorae "Y2K")

O `tema` gera a decoração SVG `Y2K` com as cores da variante e a ativa (`kwinrc`:
`library=org.kde.kwin.aurorae.v2`, `theme=__aurorae__svg__Y2K`). Requer o pacote `aurorae`.

O plugin guarda o tema em memória pelo nome, então o `tema` passa pelo Breeze e volta para o KWin
reler os SVGs. Por isso as barras de título piscam a cada troca.

Para voltar ao Breeze: Configurações do Sistema → Decorações de janela (o próximo `tema` ativa a
Y2K de novo).

## Abas angulares do Konsole

O Konsole usa a folha de estilo `y2k-tabs.qss`, gerada pelo `tema` nas cores da variante. Para ligar
(uma vez só):

```fish
kwriteconfig6 --file konsolerc --group TabBar --key TabBarUseUserStyleSheet --type bool true
kwriteconfig6 --file konsolerc --group TabBar --key TabBarUserStyleSheetFile "file://$HOME/.local/share/konsole/y2k-tabs.qss"
```

A barra de abas só aparece com duas ou mais abas (padrão do Konsole). Depois de trocar de variante,
abra uma janela nova.

**Barra de ferramentas:** o estado dela fica num campo binário do `konsolestaterc`, então esconda
pela interface: botão direito na barra → desmarque as barras mostradas. Para uma única execução,
existe `konsole --hide-toolbars`.

## Instalação numa máquina nova

Requisitos: `git`, `stow`, fish, KDE Plasma 6, Konsole, fastfetch, starship, `aurorae` e o tema de ícones Papirus.
Os comandos abaixo são para o fish.

```fish
git clone https://github.com/yannbastos/y2k-kde.git ~/projetos/y2k-kde
cd ~/projetos/y2k-kde
# cria os destinos antes, para o stow não linkar pastas inteiras
mkdir -p ~/.config/fastfetch ~/.config/fish/functions ~/.local/share/{color-schemes,konsole,wallpapers/y2k-kde,y2k-kde,plasma/plasmoids,plasma/desktoptheme,fonts/y2k-kde}
stow -t ~ colors konsole fastfetch fonts wallpapers assets fish plasmoid plasma
fc-cache -f                                                                                # registra as fontes
kwriteconfig6 --file konsolerc --group "Desktop Entry" --key DefaultProfile Y2K.profile    # perfil padrão do Konsole
tema steel                                                                                 # gera os arquivos e aplica
# depois, ligue a folha de estilo das abas (ver "Abas angulares do Konsole")
```

Para o prompt, adicione no fim do `~/.config/fish/config.fish`: `starship init fish | source`.

Se já existir um arquivo real com o mesmo nome, o Stow não sobrescreve: mova-o antes.
Para desfazer os links: `stow -D -t ~ colors konsole fastfetch fonts wallpapers assets fish plasmoid plasma`.
Os três arquivos gerados continuam na home.

## Depois do stow

- **Widget:** botão direito na área de trabalho → "Adicionar widgets" → procure **Y2K HUD**.
- **Botões de variante:** botão direito no painel → "Adicionar widgets" → **Y2K Variantes**.
- **Visibilidade do painel:** com o widget Y2K Variantes já no painel, rode `y2k-painel` uma vez. O
  painel fica flutuante e "esquiva janelas": some quando uma janela encosta e volta com o mouse na
  borda. Para voltar a "sempre visível":
  `qdbus6 org.kde.plasmashell /PlasmaShell org.kde.PlasmaShell.evaluateScript 'panels().forEach(function(p){p.hiding="none"})'`
- **Painel e ícone do menu:** são configurados manualmente. O ícone é
  `~/.local/share/y2k-kde/y2k-star.svg`.

## Licença dos esquemas de cores

Os arquivos `.colors` derivam do Breeze (KDE) e mantêm o cabeçalho de créditos, sob
`LGPL-2.0-or-later`.

## Licença das fontes

As fontes em `fonts/` são distribuídas sob a SIL Open Font License (OFL). O texto de cada uma está
nos arquivos `OFL-*.txt`, ao lado das fontes.
