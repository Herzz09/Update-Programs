
# Header:
# dev: Herzz09
# data: 29/11/2026
# nome: update_soluctions.ps1

###################################################################################################################################
$Solutions = @(
    @{
        match = '0x8A150101|0x8A150103|0x8A150111|em uso|in use|is running'
        en = @{
            meaning = 'The program (or some of its files) is open and cannot be replaced.'
            fix = 'Close the program completely (also check the system tray) and run the update again.'
        }
        es = @{
            meaning = 'El programa (o algunos de sus archivos) está abierto y no se puede reemplazar.'
            fix = 'Cierra el programa por completo (revisa también la bandeja del sistema) y ejecuta la actualización de nuevo.'
        }
        pt = @{
            meaning = 'O programa (ou alguns arquivos dele) está aberto e não pode ser substituído.'
            fix = 'Feche o programa por completo (confira também a bandeja do sistema) e rode a atualização de novo.'
        }
    }
    @{
        match = '0x8A150102|0x80240016'
        en = @{
            meaning = 'Another installation or update is already in progress.'
            fix = 'Wait for it to finish or restart the PC, then run the script again.'
        }
        es = @{
            meaning = 'Ya hay otra instalación o actualización en curso.'
            fix = 'Espera a que termine o reinicia el PC y vuelve a ejecutar el script.'
        }
        pt = @{
            meaning = 'Já existe outra instalação ou atualização em andamento.'
            fix = 'Aguarde terminar ou reinicie o PC e rode o script de novo.'
        }
    }
    @{
        match = '0x8A150104|0x8A150110'
        en = @{
            meaning = 'A package this program needs is missing or failed to install.'
            fix = 'Run the update again. If it persists, install the dependency named in the error output by hand.'
        }
        es = @{
            meaning = 'Falta un paquete que este programa necesita o no se pudo instalar.'
            fix = 'Ejecuta la actualización de nuevo. Si persiste, instala a mano la dependencia indicada en la salida del error.'
        }
        pt = @{
            meaning = 'Falta um pacote que este programa precisa ou ele não conseguiu ser instalado.'
            fix = 'Rode a atualização de novo. Se persistir, instale manualmente a dependência citada na saída do erro.'
        }
    }
    @{
        match = '0x8A150105|0x80070070|not enough space|espaco insuficiente'
        en = @{
            meaning = 'The disk is full.'
            fix = 'Free up space on drive C: (Disk Cleanup or uninstall unused programs) and run again.'
        }
        es = @{
            meaning = 'El disco está lleno.'
            fix = 'Libera espacio en la unidad C: (Liberador de espacio o desinstala programas que no uses) y ejecuta de nuevo.'
        }
        pt = @{
            meaning = 'O disco está cheio.'
            fix = 'Libere espaço no C: (Limpeza de Disco ou desinstale programas que não usa) e rode de novo.'
        }
    }
    @{
        match = '0x8A150106'
        en = @{
            meaning = 'There is not enough memory to install.'
            fix = 'Close other programs and run the update again.'
        }
        es = @{
            meaning = 'No hay memoria suficiente para instalar.'
            fix = 'Cierra otros programas y ejecuta la actualización de nuevo.'
        }
        pt = @{
            meaning = 'Não há memória suficiente para instalar.'
            fix = 'Feche outros programas e rode a atualização de novo.'
        }
    }
    @{
        match = '0x8A150107|0x8A150008|0x80072EE7|0x80072EFD|0x80072EE2|0x8024402C|timed out|tempo esgotado'
        en = @{
            meaning = 'Network failure: the download or the connection to the update server failed.'
            fix = 'Check the internet connection (and proxy or VPN) and run again.'
        }
        es = @{
            meaning = 'Falla de red: la descarga o la conexión con el servidor de actualizaciones falló.'
            fix = 'Verifica la conexión a internet (y el proxy o la VPN) y ejecuta de nuevo.'
        }
        pt = @{
            meaning = 'Falha de rede: o download ou a conexão com o servidor de atualização falhou.'
            fix = 'Verifique a internet (e proxy ou VPN) e rode de novo.'
        }
    }
    @{
        match = '0x8A150108|0x8A150115|exit code: 1603'
        en = @{
            meaning = 'The installer of the program reported a fatal error.'
            fix = 'Close the program and try again. If it persists, uninstall it and install the latest version by hand.'
        }
        es = @{
            meaning = 'El instalador del programa informó un error fatal.'
            fix = 'Cierra el programa e inténtalo de nuevo. Si persiste, desinstálalo e instala la versión más nueva a mano.'
        }
        pt = @{
            meaning = 'O instalador do programa informou um erro fatal.'
            fix = 'Feche o programa e tente de novo. Se persistir, desinstale e instale a versão mais nova manualmente.'
        }
    }
    @{
        match = '0x8A15010C'
        en = @{
            meaning = 'The installation was cancelled before it finished.'
            fix = 'Run the update again and do not close or cancel any window that appears.'
        }
        es = @{
            meaning = 'La instalación se canceló antes de terminar.'
            fix = 'Ejecuta la actualización de nuevo y no cierres ni canceles ninguna ventana que aparezca.'
        }
        pt = @{
            meaning = 'A instalação foi cancelada antes de terminar.'
            fix = 'Rode a atualização de novo e não feche nem cancele nenhuma janela que aparecer.'
        }
    }
    @{
        match = '0x8A15010D|0x8A15010E'
        en = @{
            meaning = 'Another version (or a newer one) of the program is already installed.'
            fix = 'Usually nothing to do. If it keeps appearing, uninstall the old version and install the new one.'
        }
        es = @{
            meaning = 'Ya hay otra versión (o una más nueva) del programa instalada.'
            fix = 'Normalmente no hay nada que hacer. Si sigue apareciendo, desinstala la versión vieja e instala la nueva.'
        }
        pt = @{
            meaning = 'Já existe outra versão (ou uma mais nova) do programa instalada.'
            fix = 'Normalmente não há o que fazer. Se continuar aparecendo, desinstale a versão antiga e instale a nova.'
        }
    }
    @{
        match = '0x8A15010F'
        en = @{
            meaning = 'A policy of your organization blocks this installation.'
            fix = 'Ask the system administrator to allow it.'
        }
        es = @{
            meaning = 'Una política de tu organización bloquea esta instalación.'
            fix = 'Pide al administrador del sistema que lo permita.'
        }
        pt = @{
            meaning = 'Uma política da sua organização bloqueia esta instalação.'
            fix = 'Peça ao administrador do sistema para liberar.'
        }
    }
    @{
        match = '0x8A150112|0x8A150113|0x8A150114'
        en = @{
            meaning = 'The program cannot be updated this way (invalid parameter, system not supported, or the installer does not support upgrading).'
            fix = 'Uninstall the program and install the latest version by hand from the official site.'
        }
        es = @{
            meaning = 'El programa no se puede actualizar de esta forma (parámetro inválido, sistema no compatible o el instalador no permite actualizar).'
            fix = 'Desinstala el programa e instala la última versión a mano desde el sitio oficial.'
        }
        pt = @{
            meaning = 'O programa não pode ser atualizado desta forma (parâmetro inválido, sistema não suportado ou o instalador não permite atualizar).'
            fix = 'Desinstale o programa e instale a versão mais nova manualmente pelo site oficial.'
        }
    }
    @{
        match = '0x8A150011|0x8A15000F|0x8A15002D|hash does not match|hash nao confere'
        en = @{
            meaning = 'The downloaded installer does not match the expected file (corrupted or altered).'
            fix = 'Run winget source update and try again later. Do not force the installation.'
        }
        es = @{
            meaning = 'El instalador descargado no coincide con el archivo esperado (dañado o alterado).'
            fix = 'Ejecuta winget source update e inténtalo más tarde. No fuerces la instalación.'
        }
        pt = @{
            meaning = 'O instalador baixado não confere com o arquivo esperado (corrompido ou alterado).'
            fix = 'Rode winget source update e tente mais tarde. Não force a instalação.'
        }
    }
    @{
        match = '0x8A150019|0x80070005|acesso negado|access is denied'
        en = @{
            meaning = 'Permission problem: the action needs administrator rights or a file is locked.'
            fix = 'Run the script as administrator and close the program being updated.'
        }
        es = @{
            meaning = 'Problema de permisos: la acción necesita derechos de administrador o un archivo está bloqueado.'
            fix = 'Ejecuta el script como administrador y cierra el programa que se está actualizando.'
        }
        pt = @{
            meaning = 'Problema de permissão: a ação precisa de administrador ou um arquivo está bloqueado.'
            fix = 'Rode o script como administrador e feche o programa que está sendo atualizado.'
        }
    }
    @{
        match = '0x80070422'
        en = @{
            meaning = 'The Windows Update service is disabled.'
            fix = 'Run in an administrator prompt: sc config wuauserv start= demand and then net start wuauserv. Run the script again.'
        }
        es = @{
            meaning = 'El servicio de Windows Update está deshabilitado.'
            fix = 'Ejecuta en un símbolo del sistema de administrador: sc config wuauserv start= demand y luego net start wuauserv. Vuelve a ejecutar el script.'
        }
        pt = @{
            meaning = 'O serviço do Windows Update está desativado.'
            fix = 'Rode em um prompt de administrador: sc config wuauserv start= demand e depois net start wuauserv. Execute o script de novo.'
        }
    }
    @{
        match = '0x80073712'
        en = @{
            meaning = 'Windows system files (component store) are corrupted.'
            fix = 'Run DISM /Online /Cleanup-Image /RestoreHealth and then sfc /scannow, restart the PC and try again.'
        }
        es = @{
            meaning = 'Los archivos del sistema de Windows (almacén de componentes) están dañados.'
            fix = 'Ejecuta DISM /Online /Cleanup-Image /RestoreHealth y luego sfc /scannow, reinicia el PC e inténtalo de nuevo.'
        }
        pt = @{
            meaning = 'Os arquivos do sistema do Windows (repositório de componentes) estão corrompidos.'
            fix = 'Rode DISM /Online /Cleanup-Image /RestoreHealth e depois sfc /scannow, reinicie o PC e tente de novo.'
        }
    }
    @{
        match = '0x800F0922'
        en = @{
            meaning = 'The Windows update could not be installed (full system reserved partition, VPN, or .NET problem).'
            fix = 'Disconnect any VPN, free space on the system disk, restart the PC and try again.'
        }
        es = @{
            meaning = 'No se pudo instalar la actualización de Windows (partición reservada llena, VPN o problema de .NET).'
            fix = 'Desconecta cualquier VPN, libera espacio en el disco del sistema, reinicia el PC e inténtalo de nuevo.'
        }
        pt = @{
            meaning = 'Não foi possível instalar a atualização do Windows (partição reservada cheia, VPN ou problema do .NET).'
            fix = 'Desconecte qualquer VPN, libere espaço no disco do sistema, reinicie o PC e tente de novo.'
        }
    }
    @{
        match = '0x8A150003|0x8A15002C'
        en = @{
            meaning = 'winget could not complete the command, or the update of all apps finished with failures.'
            fix = 'Run the update again. If it persists, run winget source update and check which apps failed in the log.'
        }
        es = @{
            meaning = 'winget no pudo completar el comando, o la actualización de todas las apps terminó con fallos.'
            fix = 'Ejecuta la actualización de nuevo. Si persiste, ejecuta winget source update y revisa en el log qué apps fallaron.'
        }
        pt = @{
            meaning = 'O winget não conseguiu concluir o comando, ou a atualização de todos os apps terminou com falhas.'
            fix = 'Rode a atualização de novo. Se persistir, rode winget source update e veja no log quais apps falharam.'
        }
    }
    @{
        match = '0x8A150015|0x8A150012'
        en = @{
            meaning = 'The winget package sources are missing or not configured.'
            fix = 'In an administrator prompt run: winget source reset --force and then winget source update. Run the script again.'
        }
        es = @{
            meaning = 'Las fuentes de paquetes de winget faltan o no están configuradas.'
            fix = 'En un símbolo del sistema de administrador ejecuta: winget source reset --force y luego winget source update. Vuelve a ejecutar el script.'
        }
        pt = @{
            meaning = 'As fontes de pacotes do winget estão ausentes ou não configuradas.'
            fix = 'Em um prompt de administrador rode: winget source reset --force e depois winget source update. Execute o script de novo.'
        }
    }
    @{
        match = '0x8A150014|0x8A150016'
        en = @{
            meaning = 'winget did not find exactly one package for this program (none found or several matched).'
            fix = 'Run winget source update and try again. If it persists, update this program by hand.'
        }
        es = @{
            meaning = 'winget no encontró exactamente un paquete para este programa (ninguno o varios coinciden).'
            fix = 'Ejecuta winget source update e inténtalo de nuevo. Si persiste, actualiza este programa a mano.'
        }
        pt = @{
            meaning = 'O winget não encontrou exatamente um pacote para este programa (nenhum ou vários correspondem).'
            fix = 'Rode winget source update e tente de novo. Se persistir, atualize este programa manualmente.'
        }
    }
    @{
        match = '0x8A15001B|0x8A15001C'
        en = @{
            meaning = 'The Microsoft Store client is blocked by a policy.'
            fix = 'Ask the system administrator to allow it, or update this app from another source.'
        }
        es = @{
            meaning = 'El cliente de Microsoft Store está bloqueado por una política.'
            fix = 'Pide al administrador del sistema que lo permita, o actualiza esta app desde otra fuente.'
        }
        pt = @{
            meaning = 'O cliente da Microsoft Store está bloqueado por uma política.'
            fix = 'Peça ao administrador do sistema para liberar, ou atualize este app por outra fonte.'
        }
    }
    @{
        match = '0x8A150030'
        en = @{
            meaning = 'The uninstall command of the old version failed, so the update could not continue.'
            fix = 'Uninstall the program by hand (Settings > Apps), then install the latest version from the official site.'
        }
        es = @{
            meaning = 'El comando de desinstalación de la versión anterior falló, por lo que la actualización no pudo continuar.'
            fix = 'Desinstala el programa a mano (Configuración > Aplicaciones) e instala la última versión desde el sitio oficial.'
        }
        pt = @{
            meaning = 'O comando de desinstalação da versão antiga falhou, então a atualização não pôde continuar.'
            fix = 'Desinstale o programa manualmente (Configurações > Aplicativos) e instale a versão mais nova pelo site oficial.'
        }
    }
    @{
        match = '0x8A150056'
        en = @{
            meaning = 'The installer refuses to run from an administrator context.'
            fix = 'Update this program from a normal (non-administrator) window, or update it by hand.'
        }
        es = @{
            meaning = 'El instalador no permite ejecutarse con permisos de administrador.'
            fix = 'Actualiza este programa desde una ventana normal (sin administrador) o actualízalo a mano.'
        }
        pt = @{
            meaning = 'O instalador não aceita ser executado como administrador.'
            fix = 'Atualize este programa em uma janela normal (sem administrador) ou atualize manualmente.'
        }
    }
    @{
        match = '0x8A150010'
        en = @{
            meaning = 'None of the installers of this program is applicable to this system.'
            fix = 'Update the program by hand from the official site, or check whether it still supports your Windows version.'
        }
        es = @{
            meaning = 'Ninguno de los instaladores de este programa es aplicable a este sistema.'
            fix = 'Actualiza el programa a mano desde el sitio oficial o verifica si aún es compatible con tu versión de Windows.'
        }
        pt = @{
            meaning = 'Nenhum dos instaladores deste programa é aplicável a este sistema.'
            fix = 'Atualize o programa manualmente pelo site oficial ou verifique se ele ainda suporta a sua versão do Windows.'
        }
    }
    @{
        match = '0x8A15007D'
        en = @{
            meaning = 'The operation is not allowed from an administrator window for a program installed only for the current user.'
            fix = 'Run the script from a normal (non-administrator) window and update this program again.'
        }
        es = @{
            meaning = 'La operación no se permite desde una ventana de administrador para un programa instalado solo para el usuario actual.'
            fix = 'Ejecuta el script desde una ventana normal (sin administrador) y actualiza este programa de nuevo.'
        }
        pt = @{
            meaning = 'A operação não é permitida a partir de uma janela de administrador para um programa instalado só para o usuário atual.'
            fix = 'Rode o script em uma janela normal (sem administrador) e atualize este programa de novo.'
        }
    }
    @{
        match = '0x8A150049'
        en = @{
            meaning = 'The MSI installer of the program failed during the installation.'
            fix = 'Close the program and try again. If it persists, uninstall the old version and install the latest one by hand from the official site.'
        }
        es = @{
            meaning = 'El instalador MSI del programa falló durante la instalación.'
            fix = 'Cierra el programa e inténtalo de nuevo. Si persiste, desinstala la versión vieja e instala la más nueva a mano desde el sitio oficial.'
        }
        pt = @{
            meaning = 'O instalador MSI do programa falhou durante a instalação.'
            fix = 'Feche o programa e tente de novo. Se persistir, desinstale a versão antiga e instale a mais nova manualmente pelo site oficial.'
        }
    }
    @{
        match = '0x8A150006'
        en = @{
            meaning = 'Windows could not start the installer of the program (running the downloaded file failed).'
            fix = 'Check whether the antivirus blocked the installer, run winget source update and try again. If it persists, install it by hand from the official site.'
        }
        es = @{
            meaning = 'Windows no pudo iniciar el instalador del programa (falló la ejecución del archivo descargado).'
            fix = 'Verifica si el antivirus bloqueó el instalador, ejecuta winget source update e inténtalo de nuevo. Si persiste, instálalo a mano desde el sitio oficial.'
        }
        pt = @{
            meaning = 'O Windows não conseguiu iniciar o instalador do programa (a execução do arquivo baixado falhou).'
            fix = 'Verifique se o antivírus bloqueou o instalador, rode winget source update e tente de novo. Se persistir, instale manualmente pelo site oficial.'
        }
    }
    @{
        match = '0x8A15005C|0x8A15005B'
        en = @{
            meaning = 'winget could not extract the compressed archive of the installer.'
            fix = 'Free up disk space, run winget source update and try again. If it persists, install the program by hand.'
        }
        es = @{
            meaning = 'winget no pudo extraer el archivo comprimido del instalador.'
            fix = 'Libera espacio en disco, ejecuta winget source update e inténtalo de nuevo. Si persiste, instala el programa a mano.'
        }
        pt = @{
            meaning = 'O winget não conseguiu extrair o arquivo compactado do instalador.'
            fix = 'Libere espaço em disco, rode winget source update e tente de novo. Se persistir, instale o programa manualmente.'
        }
    }
    @{
        match = '0x00002331|0x80070002'
        en = @{
            meaning = 'The winget command could not be started (program not found or the App Installer alias is unavailable).'
            fix = 'Open Terminal and run winget --version. If it fails, repair or reinstall ''App Installer'' from the Microsoft Store and run the script again.'
        }
        es = @{
            meaning = 'No se pudo iniciar el comando winget (programa no encontrado o el alias de App Installer no está disponible).'
            fix = 'Abre Terminal y ejecuta winget --version. Si falla, repara o reinstala ''App Installer'' desde Microsoft Store y vuelve a ejecutar el script.'
        }
        pt = @{
            meaning = 'O comando winget não pôde ser iniciado (programa não encontrado ou o alias do App Installer está indisponível).'
            fix = 'Abra o Terminal e rode winget --version. Se falhar, repare ou reinstale o ''App Installer'' na Microsoft Store e execute o script de novo.'
        }
    }
    @{
        match = '0x000004C7|0x800704C7'
        en = @{
            meaning = 'The administrator permission was cancelled in the Windows prompt.'
            fix = 'Run the script again and accept the Windows administrator prompt when it appears.'
        }
        es = @{
            meaning = 'Se canceló el permiso de administrador en el aviso de Windows.'
            fix = 'Ejecuta el script de nuevo y acepta el aviso de administrador de Windows cuando aparezca.'
        }
        pt = @{
            meaning = 'A permissão de administrador foi cancelada na janela do Windows.'
            fix = 'Execute o script de novo e aceite o aviso de administrador do Windows quando ele aparecer.'
        }
    }
    @{
        match = '0x80070420|0x80240034'
        en = @{
            meaning = 'The Windows Update service could not be started or the update download was interrupted.'
            fix = 'Restart the Windows Update service (net start wuauserv), check the internet connection and run the script again.'
        }
        es = @{
            meaning = 'No se pudo iniciar el servicio de Windows Update o la descarga se interrumpió.'
            fix = 'Reinicia el servicio de Windows Update (net start wuauserv), verifica la conexión y vuelve a ejecutar el script.'
        }
        pt = @{
            meaning = 'O serviço do Windows Update não pôde ser iniciado ou o download foi interrompido.'
            fix = 'Reinicie o serviço do Windows Update (net start wuauserv), verifique a internet e execute o script de novo.'
        }
    }
    @{
        match = '0x000005B4'
        en = @{
            meaning = 'The installer did not respond (it was probably waiting on a window that could not be answered), so the try was cancelled.'
            fix = 'Update this program by hand, or restart the PC and run the script again.'
        }
        es = @{
            meaning = 'El instalador no respondió (probablemente esperaba una ventana que no se pudo responder), por lo que se canceló el intento.'
            fix = 'Actualiza este programa a mano, o reinicia el equipo y ejecuta el script de nuevo.'
        }
        pt = @{
            meaning = 'O instalador não respondeu (provavelmente esperava uma janela que não foi possível responder), então a tentativa foi cancelada.'
            fix = 'Atualize este programa manualmente, ou reinicie o PC e execute o script de novo.'
        }
    }
)
