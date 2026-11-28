# y2k-kde — troca a variante do tema inteiro com um comando.
# Uso: tema steel | toxic | red-eye | millennium   (sem argumento: mostra a atual)
#
# Ideia central: o repo guarda MODELOS (~/.local/share/y2k-kde/*.base.*, *.in);
# este script GERA os arquivos da variante ativa fora do repo, então o git nunca fica sujo.
function tema --description 'Troca a variante do tema y2k-kde'
    set -l state ~/.local/state/y2k-kde/current
    set -l base ~/.local/share/y2k-kde

    if test (count $argv) -eq 0
        if test -f $state
            echo "variante atual: "(cat $state)
        else
            echo "nenhuma variante aplicada ainda"
        end
        echo "uso: tema steel | toxic | red-eye | millennium"
        return 0
    end

    set -l slug; set -l id; set -l star; set -l icons
    set -l acc; set -l key; set -l mut; set -l bg
    switch $argv[1]
        case steel steel-silver silver
            set slug steel-silver; set id SteelSilver; set star steel_silver; set icons Papirus-Light
            set acc '87;151;181'; set key '119;169;172'; set mut '135;148;160'; set bg '22;28;33'
        case toxic
            set slug toxic; set id Toxic; set star toxic; set icons Papirus-Dark
            set acc '123;209;58'; set key '207;219;112'; set mut '142;149;124'; set bg '6;8;5'
        case red red-eye redeye
            set slug red-eye; set id RedEye; set star red_eye; set icons Papirus-Dark
            set acc '231;179;98'; set key '217;118;122'; set mut '154;138;134'; set bg '10;4;5'
        case millennium mil
            set slug millennium; set id Millennium; set star millennium; set icons Papirus-Light
            set acc '110;134;240'; set key '185;196;245'; set mut '140;147;174'; set bg '14;18;32'
        case '*'
            echo "tema: variante desconhecida '$argv[1]'" >&2
            echo "uso: tema steel | toxic | red-eye | millennium" >&2
            return 1
    end

    # 1. Esquema de cores (se já for o atual, passa pelo Breeze para forçar a releitura)
    if test (kreadconfig6 --file kdeglobals --group General --key ColorScheme) = $id
        plasma-apply-colorscheme BreezeLight >/dev/null
    end
    plasma-apply-colorscheme $id >/dev/null; or return 1

    # 2. Wallpaper
    plasma-apply-wallpaperimage ~/.local/share/wallpapers/y2k-kde/$slug.png >/dev/null

    # 3. Ícones (claros nas variantes claras, escuros nas escuras)
    /usr/lib/plasma-changeicons $icons >/dev/null 2>&1

    # 4. Konsole: gera o esquema "Y2KCurrent" (o perfil Y2K aponta para ele)
    sed "s|@HOME@|$HOME|g" $base/konsole/$slug.colorscheme.in > ~/.local/share/konsole/Y2KCurrent.colorscheme

    # 4b. Abas do Konsole: folha de estilo com as cores da variante (formato R,G,B)
    set -l acc_c (string replace -a ';' ',' $acc)
    set -l mut_c (string replace -a ';' ',' $mut)
    set -l bg_c (string replace -a ';' ',' $bg)
    sed -e "s/@ACC@/$acc_c/g" -e "s/@MUT@/$mut_c/g" -e "s/@BG@/$bg_c/g" \
        $base/konsole-tabs.qss.in > ~/.local/share/konsole/y2k-tabs.qss

    # 5. Starship: escolhe a paleta da variante
    sed "s/^palette = .*/palette = \"$star\"/" $base/starship.base.toml > ~/.config/starship.toml

    # 6. fastfetch: troca os marcadores de cor
    sed -e "s/@ACC@/$acc/g" -e "s/@KEY@/$key/g" -e "s/@MUT@/$mut/g" -e "s/@BG@/$bg/g" \
        $base/fastfetch.base.jsonc > ~/.config/fastfetch/config.jsonc

    # 7. Guarda a variante ativa (o widget do painel lê daqui)
    mkdir -p (dirname $state)
    echo $slug > $state

    echo "✓ $id aplicado — abra um Konsole novo para ver o terminal"
end
