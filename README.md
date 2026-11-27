# y2k-kde

Tema para KDE Plasma 6 com estética Y2K / PlayStation 2: cromado, prata metálico, azul elétrico e aquele brilho de menu de console do começo dos anos 2000.

## Variantes

| Variante         | Ideia                                   | Status         |
|------------------|-----------------------------------------|----------------|
| **Steel Silver** | prata metálico com detalhes em azul     | em andamento   |
| **Toxic**        | verde ácido / radioativo                | planejada      |
| **Red Eye**      | escuro com acentos em vermelho          | planejada      |

## Estrutura (GNU Stow)

Cada pasta de primeiro nível é um **pacote do Stow** e espelha a estrutura da `~`.
O arquivo real fica no repositório. Na home só existe um link simbólico apontando para ele.

```
y2k-kde/
├── colors/                          # pacote "colors"
│   └── .local/share/color-schemes/
│       └── SteelSilver.colors       # → ~/.local/share/color-schemes/SteelSilver.colors
├── konsole/                         # pacote "konsole"
│   └── .local/share/konsole/
│       ├── SteelSilver.colorscheme  # → ~/.local/share/konsole/SteelSilver.colorscheme
│       └── Y2K.profile              # → ~/.local/share/konsole/Y2K.profile
├── fastfetch/                       # pacote "fastfetch"
│   └── .config/fastfetch/
│       └── config.jsonc             # → ~/.config/fastfetch/config.jsonc
├── .gitignore
└── README.md
```

Wallpapers e imagens (`wallpapers/`, `*.jpg`, `*.png`) ficam fora do git.

## Instalação numa máquina nova

Requisitos: `git`, `stow`, KDE Plasma 6, Konsole e fastfetch.

```bash
git clone https://github.com/yannbastos/y2k-kde.git ~/projetos/y2k-kde
cd ~/projetos/y2k-kde
mkdir -p ~/.local/share/color-schemes ~/.local/share/konsole ~/.config/fastfetch   # para o stow linkar só os arquivos
stow -t ~ colors konsole fastfetch     # cria os links na home
kwriteconfig6 --file konsolerc --group "Desktop Entry" --key DefaultProfile Y2K.profile   # perfil padrão do Konsole
plasma-apply-colorscheme SteelSilver   # aplica o esquema de cores
```

Se já existir um arquivo real com o mesmo nome, o Stow não sobrescreve: mova-o antes.

Para desfazer os links: `stow -D -t ~ colors konsole fastfetch`.
