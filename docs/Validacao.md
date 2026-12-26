## Capítulo IV — O reservatório dos que dormem

Godot 4.8 em janela, Forward+ a 1152 × 648. A rota envia comandos ao jogador desde a entrada do IV, verifica que o abrigo reduz o alerta, provoca a captura e confirma o reset. Depois, aciona a válvula, verifica a subida da água e a abertura da grade, cruza as plataformas e aciona a porta final.

- `scripts/tests/underhouse.gd` com `--windowed --disable-vsync --fixed-fps 60` passou com `frames=3214 reset=true capture=1 level=0.46 hatch=true warning=true cover=true`.
- `scripts/tests/nightmare_three.gd` em modo sem janela passou com `frames=4014 checkpoint=14 captures=3`, incluindo sombra, espelhos e contrapeso.
- Cinco capturas foram gravadas em `outputs/reservatorio` na pasta de trabalho desta sessão. A inspeção incluiu o leito, a travessia diante do gigante e a porta final.
- A exportação Windows Desktop gerou `Entre-o-Sono-e-as-Sombras-Reservatorio.exe`. A abertura do executável foi conferida em janela.
- A rota automatizada entra pelo checkpoint do IV e usa uma solução conhecida. A leitura das pistas em primeira partida e a travessia contínua entre capítulos ainda precisam de sessão manual. A porta final deixa a ligação física preparada para o V e retorna ao menu nesta versão.

## Capítulo V — O berçário vazio

- Godot 4.8 Forward+ em janela 1280 × 720, com `--fixed-fps 60 --script scripts/tests/underhouse.gd`. Resultado `IV-V PASS frames=5218 captures=2 cp=18 lamp1=true lamp2=true blocked=37`. Começou no IV, recuperou uma captura em cada capítulo, entrou no V pela porta e concluiu no coelho. A primeira grade reteve o jogador por 37 quadros durante a tentativa de passagem sem resolver a sombra.
- `scripts/tests/nightmare_three.gd` passou de novo com `THIRD PASS frames=4014 checkpoint=14 captures=3`.
- Capturas renderizadas em `outputs/bercario` na pasta da sessão. Foram inspecionadas a composição do segundo projetor e a reação do Cuidador.
- `--export-release "Windows Desktop"` gerou `Entre-o-Sono-e-as-Sombras-Bercario.exe` com 123070680 bytes. O executável abriu em janela com Forward+ e saiu normalmente após 150 quadros.
- Resta avaliar ritmo e leitura das pistas com alguém jogando pela primeira vez. O fim do V permanece na sala do coelho.
