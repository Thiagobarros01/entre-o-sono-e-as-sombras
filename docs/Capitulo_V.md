# Capítulo V — O berçário vazio

A porta levantada do reservatório deixa a criança atravessar um corredor contínuo. O berçário tem camas elevadas à mesma altura que as raízes puxaram seus brinquedos. Conforme a criança avança, a cantaria fria dá lugar a madeira verde, lâmpadas de âmbar e tecido cor de vinho. O rosa do segundo teatro chega ao vermelho no corredor do Cuidador.

Os dois projetores mostram a sombra de um coelho e o lugar em que ele deveria estar. A criança gira cada roda com E para alinhar a silhueta e abrir a grade. No corredor seguinte, o Cuidador tenta alcançar a criança. Seu rosto comprido, as orelhas assimétricas e os cordões de marionete aproximam o monstro do brinquedo visto nas sombras. Agachar atrás dos dois móveis baixos reduz o alerta. O checkpoint após o primeiro projetor guarda a primeira grade aberta e restaura a segunda.

O coelho pequeno diante das janelas fecha a sequência. A interação deixa a câmera na sala e registra a conclusão. O menu de pausa continua disponível.

## Implementação

- `EmptyNursery.gd` compõe cenário, materiais, encenação, projetores, grades, Cuidador e desfecho em Godot. Usa a escultura procedural e o coelho originais já presentes no projeto.
- `Underhouse.gd` abre a porta e conduz a criança até o checkpoint do V na mesma cena. `SceneManager.gd` e `Menu.gd` integram o retorno pelo salvamento e o acesso direto por Capítulos.
- A rota acelerada em `scripts/tests/underhouse.gd` começa no IV, entra no V pela porta, prova que a primeira grade bloqueia, resolve as duas sombras, provoca a captura, confere o retorno e termina o capítulo usando os abrigos.
