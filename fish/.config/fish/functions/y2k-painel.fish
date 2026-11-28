# y2k-kde — deixa o painel flutuante e "esquivando janelas".
# Uso: y2k-painel   (uma vez numa máquina nova, depois de pôr o widget "Y2K Variantes" no painel)
# O painel é achado pelo widget org.y2k.switcher, porque o número dele muda de máquina para máquina.
function y2k-painel --description 'Painel do y2k-kde flutuante e esquivando janelas'
    set -l saida (qdbus6 org.kde.plasmashell /PlasmaShell org.kde.PlasmaShell.evaluateScript '
        panels().forEach(function (p) {
            if (p.widgets("org.y2k.switcher").length) {
                p.floating = true;
                p.hiding = "dodgewindows";
                print("painel " + p.id + ": flutuante, esquivando janelas\n");
            }
        });')
    or return 1

    if test -z "$saida"
        echo "y2k-painel: nenhum painel com o widget Y2K Variantes; adicione-o e rode de novo" >&2
        return 1
    end
    printf '%s\n' $saida | string match -v ''
end
