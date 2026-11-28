# y2k-kde — troca a variante do tema inteiro com um comando.
# Uso: tema steel | toxic | red-eye | millennium   (sem argumento: mostra a atual)
#
# Ideia central: o repo guarda MODELOS (~/.local/share/y2k-kde/); este script GERA
# os arquivos da variante ativa fora do repo, então o git nunca fica sujo.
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
    set -l header; set -l htext; set -l hinact; set -l hintext
    set -l accent; set -l seltext; set -l border; set -l alert
    set -l htext_rgb; set -l hintext_rgb
    # splash: parede, grade (#AARRGGBB), tinta e nome da variante
    set -l wall; set -l grid; set -l ink; set -l nome
    # splash: cor dos textos e da barra, quando diferentes de ink e accent
    set -l stext; set -l sbar
    switch $argv[1]
        case steel steel-silver silver
            set slug steel-silver; set id SteelSilver; set star steel_silver; set icons Papirus-Light
            set wall '#D3DCE6'; set grid '#141B2226'; set ink '#1B2226'; set nome 'STEEL SILVER'
            set acc '87;151;181'; set key '119;169;172'; set mut '135;148;160'; set bg '22;28;33'
            set header '#A8B6C6'; set htext '#1B2226'; set hinact '#CED6DE'; set hintext '#56626C'
            set accent '#5797B5'; set seltext '#1B2226'; set border '#9AA8B8'; set alert '#C8102E'
            set htext_rgb '27,34,38'; set hintext_rgb '86,98,108'
        case toxic
            set slug toxic; set id Toxic; set star toxic; set icons Papirus-Dark
            set wall '#090A07'; set grid '#1A7BD13A'; set ink '#7BD13A'; set nome 'TOXIC'
            set acc '123;209;58'; set key '207;219;112'; set mut '142;149;124'; set bg '6;8;5'
            set header '#1A2010'; set htext '#DCE0C8'; set hinact '#12160C'; set hintext '#8E957C'
            set accent '#7BD13A'; set seltext '#0E1208'; set border '#34401D'; set alert '#E8485F'
            set htext_rgb '220,224,200'; set hintext_rgb '142,149,124'
        case red red-eye redeye
            set slug red-eye; set id RedEye; set star red_eye; set icons Papirus-Dark
            set wall '#120607'; set grid '#2E8C3035'; set ink '#8C3035'; set nome 'RED EYE'
            set stext '#D8CFCB'; set sbar '#E7B362'
            set acc '231;179;98'; set key '217;118;122'; set mut '154;138;134'; set bg '10;4;5'
            set header '#2B0B0C'; set htext '#D8CFCB'; set hinact '#160A0B'; set hintext '#9A8A86'
            set accent '#8C3035'; set seltext '#FFFFFF'; set border '#4D1A1E'; set alert '#E8485F'
            set htext_rgb '216,207,203'; set hintext_rgb '154,138,134'
        case millennium mil
            set slug millennium; set id Millennium; set star millennium; set icons Papirus-Light
            set wall '#E8DCC4'; set grid '#14131211'; set ink '#2440C8'; set nome 'MILLENNIUM'
            set acc '110;134;240'; set key '185;196;245'; set mut '140;147;174'; set bg '14;18;32'
            set header '#131211'; set htext '#EFE5D2'; set hinact '#3A3833'; set hintext '#DDD0B8'
            set accent '#2440C8'; set seltext '#FFFFFF'; set border '#BFB29A'; set alert '#C8102E'
            set htext_rgb '239,229,210'; set hintext_rgb '221,208,184'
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

    # 4. Konsole: um esquema com o NOME da variante (janelas novas carregam do disco
    #    mesmo com o processo antigo aberto) e o perfil Y2K apontando para ele.
    set -l kdir ~/.local/share/konsole
    sed "s|@HOME@|$HOME|g" $base/konsole/$slug.colorscheme.in > $kdir/Y2K-$id.colorscheme
    sed "s|@SCHEME@|Y2K-$id|g" $base/konsole/Y2K.profile.in > $kdir/Y2K.profile

    # 4b. Abas do Konsole: folha de estilo com as cores da variante (formato R,G,B)
    set -l acc_c (string replace -a ';' ',' $acc)
    set -l mut_c (string replace -a ';' ',' $mut)
    set -l bg_c (string replace -a ';' ',' $bg)
    sed -e "s/@ACC@/$acc_c/g" -e "s/@MUT@/$mut_c/g" -e "s/@BG@/$bg_c/g" \
        $base/konsole-tabs.qss.in > $kdir/y2k-tabs.qss

    # 5. Starship: escolhe a paleta da variante
    sed "s/^palette = .*/palette = \"$star\"/" $base/starship.base.toml > ~/.config/starship.toml

    # 6. fastfetch: troca os marcadores de cor
    sed -e "s/@ACC@/$acc/g" -e "s/@KEY@/$key/g" -e "s/@MUT@/$mut/g" -e "s/@BG@/$bg/g" \
        $base/fastfetch.base.jsonc > ~/.config/fastfetch/config.jsonc

    # 7. Decoração de janelas (Aurorae "Y2K"): gera os SVGs com as cores e recarrega o KWin
    set -l adir ~/.local/share/aurorae/themes/Y2K
    mkdir -p $adir
    cp $base/aurorae/metadata.desktop $base/aurorae/metadata.json $adir/
    for f in decoration close maximize restore minimize
        sed -e "s/@HEADER@/$header/g" -e "s/@HTEXT@/$htext/g" -e "s/@HINACT@/$hinact/g" \
            -e "s/@HINTEXT@/$hintext/g" -e "s/@ACCENT@/$accent/g" -e "s/@SELTEXT@/$seltext/g" \
            -e "s/@BORDER@/$border/g" -e "s/@ALERT@/$alert/g" \
            $base/aurorae/$f.svg.in > $adir/$f.svg
    end
    sed -e "s/@HTEXT_RGB@/$htext_rgb/g" -e "s/@HINTEXT_RGB@/$hintext_rgb/g" $base/aurorae/Y2Krc.in > $adir/Y2Krc
    # O plugin Aurorae guarda o tema em memória pelo NOME: só "reconfigure" mantém as cores antigas.
    # Passar pelo Breeze destrói as decorações, e na volta os SVGs são lidos de novo do disco.
    kwriteconfig6 --file kwinrc --group org.kde.kdecoration2 --key library org.kde.breeze
    kwriteconfig6 --file kwinrc --group org.kde.kdecoration2 --key theme Breeze
    qdbus6 org.kde.KWin /KWin reconfigure >/dev/null 2>&1
    sleep 0.5
    # Decoração Y2K (aplicada aqui também para valer numa máquina nova)
    kwriteconfig6 --file kwinrc --group org.kde.kdecoration2 --key library org.kde.kwin.aurorae.v2
    kwriteconfig6 --file kwinrc --group org.kde.kdecoration2 --key theme __aurorae__svg__Y2K
    qdbus6 org.kde.KWin /KWin reconfigure >/dev/null 2>&1

    # 8. Guarda a variante ativa (o widget do painel lê daqui)
    mkdir -p (dirname $state)
    echo $slug > $state

    # 9. Estilo do Plasma Y2K (segue o esquema de cores; só aplica se ainda não for o atual)
    if test "$(kreadconfig6 --file plasmarc --group Theme --key name)" != Y2K
        plasma-apply-desktoptheme Y2K >/dev/null
    end

    # 10. Splash (tela de carregamento): gera o pacote com as cores da variante.
    #     Grava só o ksplashrc: plasma-apply-lookandfeel resetaria o resto do tema.
    set -l sdir ~/.local/share/plasma/look-and-feel/org.y2k.splash
    mkdir -p $sdir/contents/splash
    test -n "$stext"; or set stext $ink
    test -n "$sbar"; or set sbar $accent
    cp $base/splash/metadata.json $sdir/metadata.json
    sed -e "s|@WALL@|$wall|g" -e "s|@GRID@|$grid|g" -e "s|@INK@|$ink|g" -e "s|@ACCENT@|$accent|g" \
        -e "s|@NAME@|$nome|g" -e "s|@TEXT@|$stext|g" -e "s|@BAR@|$sbar|g" -e "s|@STAR@|file://$HOME/.local/share/y2k-kde/y2k-star.svg|g" \
        $base/splash/Splash.qml.in > $sdir/contents/splash/Splash.qml
    kwriteconfig6 --file ksplashrc --group KSplash --key Theme org.y2k.splash
    kwriteconfig6 --file ksplashrc --group KSplash --key Engine KSplashQML
    # 11. Avatar do usuário (AccountsService, o mesmo método do kcm_users). Não pede senha; se o
    #     sistema passar a exigir, a chamada falha com aviso em vez de abrir janela.
    set -l avatar $base/avatar/$slug.png
    if test -f $avatar
        busctl --system --allow-interactive-authorization=false call org.freedesktop.Accounts \
            /org/freedesktop/Accounts/User(id -u) org.freedesktop.Accounts.User SetIconFile s $avatar >/dev/null 2>&1
        or echo "tema: não foi possível trocar o avatar (AccountsService)" >&2
    end
    # 12. Tela de bloqueio: usa a imagem de login da variante (centro livre para relógio e senha)
    set -l lockimg ~/.local/share/wallpapers/y2k-kde/login-$slug.png
    if test -f $lockimg
        kwriteconfig6 --file kscreenlockerrc --group Greeter --key WallpaperPlugin org.kde.image
        kwriteconfig6 --file kscreenlockerrc --group Greeter --group Wallpaper --group org.kde.image --group General --key Image file://$lockimg
    end
    # 13. Kvantum: tema "Y2K-<Id>" com as cores lidas do próprio .colors da variante
    if type -q kvantummanager
        set -l paleta ~/.local/share/color-schemes/$id.colors
        set -l kv ~/.config/Kvantum/Y2K-$id
        set -l troca -e "s|@BORDER@|$border|g"
        for par in WIN:Window:BackgroundNormal TEXT:Window:ForegroundNormal MUTED:Window:ForegroundInactive \
                VIEW:View:BackgroundNormal ALT:View:BackgroundAlternate VIEWTEXT:View:ForegroundNormal \
                LINK:View:ForegroundLink VISITED:View:ForegroundVisited BTN:Button:BackgroundNormal \
                BTNTEXT:Button:ForegroundNormal ACC:Selection:BackgroundNormal SELTEXT:Selection:ForegroundNormal \
                HEADER:Header:BackgroundNormal HEADERTEXT:Header:ForegroundNormal \
                TOOLTIP:Tooltip:BackgroundNormal TOOLTIPTEXT:Tooltip:ForegroundNormal
            set -l c (string split : $par)
            set -l rgb (string split , (kreadconfig6 --file $paleta --group Colors:$c[2] --key $c[3]))
            set -a troca -e "s|@$c[1]@|"(printf '#%02X%02X%02X' $rgb)"|g"
        end
        mkdir -p $kv
        sed $troca $base/kvantum/Y2K.svg.in > $kv/Y2K-$id.svg
        sed $troca $base/kvantum/Y2K.kvconfig.in > $kv/Y2K-$id.kvconfig
        kvantummanager --set Y2K-$id >/dev/null 2>&1
        or echo "tema: kvantummanager não aplicou o tema Y2K-$id" >&2
        # garante o estilo de aplicativo kvantum (numa máquina nova); --notify avisa os apps abertos
        if test "$(kreadconfig6 --file kdeglobals --group KDE --key widgetStyle)" != kvantum
            kwriteconfig6 --notify --file kdeglobals --group KDE --key widgetStyle kvantum
        end
    end
    echo "✓ $id aplicado — janelas novas do Konsole já vêm na variante"
end
