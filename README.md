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
| `colors` | esquema de cores `SteelSilver.colors` | `~/.local/share/color-schemes/` |
| `konsole` | esquema, perfil `Y2K` e imagens de fundo | `~/.local/share/konsole/` |
| `fastfetch` | `config.jsonc` e logo `y2k-eye.txt` | `~/.config/fastfetch/` |
| `fonts` | Michroma, Rajdhani, Share Tech Mono, Bebas Neue e Archivo | `~/.local/share/fonts/y2k-kde/` |
| `wallpapers` | um wallpaper por variante | `~/.local/share/wallpapers/y2k-kde/` |
| `starship` | prompt do shell | `~/.config/starship.toml` |
| `plasmoid` | widget `org.y2k.hud` (Y2K HUD) | `~/.local/share/plasma/plasmoids/` |
| `assets` | ícone `y2k-star.svg` | `~/.local/share/y2k-kde/` |

`docs/mockup/` é só referência visual e não é pacote do Stow. Imagens `*.jpg` e a pasta `refs/`
(referências externas) ficam fora do git. Os PNGs do tema são arte original e vão para o repo.

## Instalação numa máquina nova

Requisitos: `git`, `stow`, KDE Plasma 6, Konsole, fastfetch e starship.

```bash
git clone https://github.com/yannbastos/y2k-kde.git ~/projetos/y2k-kde
cd ~/projetos/y2k-kde
# cria os destinos antes, para o stow não linkar pastas inteiras
mkdir -p ~/.config/fastfetch ~/.local/share/{color-schemes,konsole,fonts,wallpapers/y2k-kde,plasma/plasmoids,y2k-kde}
mkdir -p ~/.local/share/fonts/y2k-kde
stow -t ~ colors konsole fastfetch fonts wallpapers starship plasmoid assets
fc-cache -f                                                                                # registra as fontes
kwriteconfig6 --file konsolerc --group "Desktop Entry" --key DefaultProfile Y2K.profile    # perfil padrão do Konsole
plasma-apply-colorscheme SteelSilver                                                       # cores
plasma-apply-wallpaperimage ~/.local/share/wallpapers/y2k-kde/steel-silver.png             # wallpaper
```

Para o prompt, adicione no fim do `~/.config/fish/config.fish`: `starship init fish | source`.

Se já existir um arquivo real com o mesmo nome, o Stow não sobrescreve: mova-o antes.
O fundo do Konsole usa o caminho `/home/yannfb/...`: com outro usuário, ajuste a linha
`Wallpaper=` de `SteelSilver.colorscheme`.

Para desfazer os links: `stow -D -t ~ colors konsole fastfetch fonts wallpapers starship plasmoid assets`.

## Depois do stow

- **Widget:** botão direito na área de trabalho → "Adicionar widgets" → procure **Y2K HUD**.
- **Painel e ícone do menu:** são configurados manualmente. O ícone é
  `~/.local/share/y2k-kde/y2k-star.svg`.

## Licença das fontes

As fontes em `fonts/` são distribuídas sob a SIL Open Font License (OFL). O texto de cada uma está
nos arquivos `OFL-*.txt`, ao lado das fontes.
