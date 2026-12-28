# SK1 Bleu nuit

[Français](README.md) · [English](README.en.md) · **Português**

Nova interface azul-escura para a tela original da **Two Trees SK1**, com um programa aberto que conversa com o Moonraker e o Klipper.

![Prévia](docs/apercu-pt.png)

> [!WARNING]
> **Instale por sua conta e risco.** A tela é totalmente regravada. Uma queda de energia, um modelo de tela errado ou um arquivo danificado podem deixá-la inutilizável. Até agora a versão em francês foi instalada em **uma única SK1**; a versão em português só foi simulada. Este projeto não é feito nem aprovado pela Two Trees. Sem garantia (veja a licença).
>
> **O botão STOP passa pelo Klipper.** Ele não substitui a chave de energia: nunca deixe a máquina aquecendo sem supervisão.

## Recursos
- Temperaturas, impressão em andamento, arquivos com miniaturas, pausar, retomar, cancelar
- Ajustes ao vivo: Z-offset, velocidade, fluxo, ventoinha
- Filamento, movimentos, calibrações, Z-offset com papel, macros
- Wi-Fi com teclado na tela
- Botão **STOP** (parada de emergência do Klipper, um toque)

## Requisitos
- Tela **TJC4827X243_011C**, 480 × 272, em `/dev/ttyS1`
- Klipper e Moonraker funcionando, Python 3.7+, `python3-venv`, SSH e `sudo`
- **O seu `LKS.tft` original como backup. Sem backup, sem instalação.** Ele pertence ao fabricante e não é fornecido aqui: peça à Two Trees.

Testado com Klipper v0.14.0-18, Moonraker v0.11.0-31, Debian 10 (imagem do fabricante).

Nomes esperados na configuração do Klipper:

- `[output_pin caselight]`, `[filament_switch_sensor fila]`, `[z_tilt]`, `[bed_mesh]`, `[probe]`
- `[fan]`, `[fan_generic Side_fan]`, `[fan_generic Filter_fan]`
- `LOAD_MATERIAL`, `UNLOAD_MATERIAL`, `PAUSE`, `RESUME`, `CANCEL_PRINT`

Se os seus forem diferentes, edite `langues/pt/sk1tela.py`. O bico é aquecido (`M109`) **antes** de chamar as macros de filamento.

## Instalação
Sem impressão em andamento e com o aquecimento desligado.

```bash
git clone https://github.com/Jgood3d/sk1-bleu-nuit.git
cd sk1-bleu-nuit
bash installer.sh essai --langue pt                         # apenas verifica, sem mexer na tela
bash installer.sh installer /caminho/LKS.tft --langue pt     # cerca de 3 minutos
```

**Não corte a energia durante o envio.** Se o SSH cair, o envio continua.

Primeiros testes: STOP com a máquina parada e depois "Reiniciar firmware"; "Home tudo" com a mão perto da chave; carregar e descarregar (o bico deve aquecer antes de o filamento se mover); uma impressão pequena com pausa, retomada e cancelamento.

## Voltar à tela original
```bash
bash installer.sh retour --langue pt                        # cerca de 20 minutos
```

## Problemas
- **Envio interrompido ou tela travada**: desligue por 30 segundos, ligue e execute o mesmo comando de novo.
- **Tela sem resposta**: tire da tomada, desmonte a tela, coloque só o `LKS.tft` em um microSD FAT32 na entrada traseira, ligue e espere 100%.
- **Log**: `sudo journalctl -u sk1-bleu-nuit.service -n 40 --no-pager`
- **Textos**: estão em `source/traductions.txt`, correções são bem-vindas.

## Créditos e licença
Derivado do **[twotreesSk1-Rebuild](https://github.com/sanderethx/twotreesSk1-Rebuild) de SanderEthx** (design da interface, gerador de imagens, programa da tela). Obrigado!

Modificado em dezembro de 2026: traduções, tema, logo, botão STOP, instalador, macros da SK1. Feito com a ajuda do Claude (Anthropic).

**GPL-3.0**, veja [LICENSE](LICENSE). Fonte Inter sob licença OFL. Sem vínculo com a Two Trees.
