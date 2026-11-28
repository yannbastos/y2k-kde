# y2k-kde — deixa o KRunner só com o que interessa.
# Uso: y2k-krunner   (uma vez numa máquina nova)
# Desliga: histórico, favoritos e abas do navegador, janelas, linha de comando, atalhos de pesquisa na web,
# atalhos globais e Central de aplicativos.
# Aplicativos, configurações, calculadora, conversor de unidades e arquivos recentes continuam ligados.
function y2k-krunner --description 'Enxuga os buscadores do KRunner (y2k-kde)'
    for id in browserhistory browsertabs krunner_bookmarksrunner windows krunner_shell krunner_webshortcuts krunner_keys krunner_appstream
        kwriteconfig6 --file krunnerrc --group Plugins --key {$id}Enabled --type bool false
        or return 1
    end
    for id in krunner_services krunner_systemsettings calculator unitconverter krunner_recentdocuments
        kwriteconfig6 --file krunnerrc --group Plugins --key {$id}Enabled --type bool true
        or return 1
    end
    # o KRunner relê a configuração ao reabrir
    kquitapp6 krunner >/dev/null 2>&1
    echo "y2k-krunner: buscadores ajustados"
end
