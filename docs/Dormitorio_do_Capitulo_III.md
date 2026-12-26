# O quarto impossível · Dormitório

## Galeria das sombras

`ShadowGallery.gd` projeta uma silhueta do protagonista nos dois espelhos.
A marca no primeiro piso e a silhueta em pé ensinam a abrir a primeira
grade. O segundo espelho pede a silhueta agachada. O colosso varre o chão
com a luz. Ao notar a criança em pé, vira a cabeça, baixa o corpo e
intensifica a luz antes de capturar. Agachar permite cruzar a ronda. O
checkpoint 13 restaura as duas grades e reinicia a ronda.

Depois do contrapeso, a criança cruza até a porta com raízes e abre o
acesso à escada. A transição termina de volta ao menu sem introduzir um
checkpoint ou área jogável para o Capítulo IV.

Entre X 792 e 829, a criança passa diante de três criaturas adormecidas. As
alcovas recuam atrás da passarela. Luz fria nas extremidades e uma luz âmbar
no centro revelam os rostos abatidos, as pálpebras cerradas e as manchas de
sangue. Aproximar-se revela a respiração espacial. Correr ou saltar faz a
criatura próxima se contrair e a luz enfraquecer. A reação é atmosférica e
não bloqueia a passagem.

## A passagem da contrapesa

Depois do checkpoint 14, uma grade trava a saída. O carrinho acolchoado
corre num trilho visível. O cabo e duas peças de latão iguais ligam o carrinho
ao encaixe da grade. Use E junto ao puxador e arraste agachado. Arrastar em
pé faz o metal raspar, a lâmpada passa do âmbar ao vermelho e a última
criatura se contrai de olhos fechados. Parar ou agachar dissipa o ruído.
Insistir em pé causa captura e restaura o carrinho no checkpoint 14.

`DormitoryGate.gd` monta a passagem e controla a grade física. O teste
percorre a rota sem teleporte, esbarra na grade fechada, provoca a captura,
confere a restauração do carrinho e então abre a grade por comandos.
Também verifica a altura da criança durante a travessia. O piso físico do
capítulo agora começa antes do checkpoint 13, que antes ficava fora dele.

`scripts/systems/Sleepers.gd` gera as malhas originais em Godot. As cabeças
têm maxilar, órbitas e maçãs do rosto na geometria e os corpos usam malhas
com dobras e braços afunilados. Os shaders `sleeper_skin.gdshader` e
`sleeper_linen.gdshader` definem pele irregular, pálpebras, sangue,
trama de tecido e diferenças de rugosidade. Cabeça e caixa torácica reagem
em ritmos diferentes. As três alcovas receberam luz lateral, contraluz e
estruturas distintas no fundo. `CameraController.gd` abre o quadro nesse
trecho. `NightmareThree.gd` integra o trecho à rota existente e põe a
aparição da Mãe depois das alcovas.

`SleeperHand.gd` articula cada dedo e polegar, com juntas em cascata,
tendões sobre o dorso e unhas. As criaturas respiram em tempos diferentes.
Quando a criança faz barulho perto de uma alcova, a cabeça recua, o ombro
puxa o braço e os dedos se fecham antes de relaxarem. As alcovas receberam
luminárias, cortinas rasgadas, frascos, ferragens e reforços nas plataformas.

O preset Windows embute o PCK e inclui os JSON das animações de atuação,
que são carregados em tempo de execução. Use
`--headless --path . --export-release "Windows Desktop" <destino.exe>`
com os templates do Godot 4.8 para gerar o executável independente.

## Validação no Godot 4.8

- `--headless --path . --import` completou a importação.
- `--headless --fixed-fps 60 --path . --script res://scripts/tests/dream_chapter.gd` chegou do capítulo II ao III.
- `--headless --fixed-fps 60 --path . --script res://scripts/tests/dream_restore.gd` passou pela transição e pelo reinício nos quatro checkpoints do II.
- `--fixed-fps 60 --resolution 1280x720 --path . --script res://scripts/tests/nightmare_three.gd -- <pasta-existente>` completou a rota do III em janela com Forward+. A rota usou comandos de movimento, salto e interação. O teste verificou a reação das criaturas e acionou uma captura após a saída para conferir o retorno ao checkpoint 14, sem gravar o progresso normal.
- O teste renderizado grava a solução dos espelhos, a investigação do colosso, as três alcovas, a passagem e a porta. A rota verifica que a primeira marca rejeita agachar, provoca uma captura pela ronda e confirma o retorno ao checkpoint 13 com os espelhos reiniciados. Depois valida a captura do trilho no checkpoint 14, a travessia agachada e a saída. O teste usa comandos de movimento e interação.

Em uma sessão manual, vale observar a leitura dos rostos enquanto se
atravessa agachado e calibrar o volume da respiração em relação aos passos.
