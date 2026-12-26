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

## Capítulo VI — Antes do amanhecer

- Godot 4.8 Forward+ em janela 1280 × 720. A rota dedicada passou com `V-VI PASS frames=2912 captures=2 cp=20 loom=1.0 covers=2 dawn=true`.
- A primeira tentativa foi interceptada na saída do V por cruzar o corredor sem se abrigar. A segunda revelou uma janela curta demais entre os abrigos da Suspensa. A terceira passou após corrigir a rota do V e ajustar a perseguição. Os capítulos anteriores ficaram fora desta rodada de teste.
- As capturas em `outputs/amanhecer` registram a porta, o Vigia, o tear, a Suspensa e o quarto final. A validação automatizada não mede a leitura em primeira partida nem a sensação da mixagem em fones.

## Capítulo VII — O quarto que ficou

- Godot 4.8 Forward+ em janela 1280 × 720. `scripts/tests/sleep_finale.gd` concluiu com `VI-VII PASS frames=4241 jumps=6 capture=1 cp=23 dialogue=5`.
- O teste saiu do final do VI pela janela, resolveu os dois enigmas com os comandos do jogador, deixou o desmoronamento alcançar a criança de propósito, confirmou o checkpoint, passou por seis saltos e três passagens baixas e alcançou o portal. Acompanhou a cutscene até o apagão.
- Uma segunda combinação, em modo sem janela, passou com `frames=4258`. A duração dos cinco WAVs está entre 1,0 e 6,92 segundos, sem saturação digital.
- Capturas em `outputs/quarto-final` na pasta da sessão. A inspeção encontrou sobreposição do colchão com o corpo e do rosto com a levitação. As posições e a câmera foram ajustadas.
