# Entre o Sono e as Sombras

Capítulo I • A casa

Abra **JOGAR.cmd** nesta pasta. O iniciador usa o Godot 4.8 instalado na pasta Ferramentas. Para editar, importe **project.godot** e pressione F5. A cena Chapter monta o cenário ao iniciar, então a visualização estática do editor fica vazia. A versão atual precisa do Godot para rodar.

## Controles

| Tecla | Ação |
|---|---|
| A e D ou setas | Andar |
| W e S ou setas | Variar a profundidade no quarto |
| Espaço | Saltar |
| Shift | Correr |
| Ctrl | Abaixar e rastejar |
| E | Interagir com objetos, abrir, esconder-se, sair ou subir de uma borda |
| E + direção | Segurar o baú e empurrar ou puxar |
| Esc | Pausar ou voltar |

As teclas de jogo podem ser trocadas em Configurações. Esc permanece reservado. O perfil cinematográfico é o padrão para instalações novas. Ativa MSAA 4×, oclusão ambiente, névoa volumétrica, profundidade de campo em cenas específicas, sombras locais e bloom. O perfil econômico reduz a resolução interna e desliga esses efeitos. A seleção salva tem prioridade. Ambos usam Forward+.

O jogo salva o trecho ao começar e ao alcançar cada um dos sete checkpoints. Continuar volta ao último trecho salvo. Novo jogo substitui esse progresso. A escadaria leva ao andar inferior. No final, Rever desfecho abre o último quarto. Configurações e progresso ficam em user://casa.cfg.

## Produção e testes

[Arquitetura e reconstrução](docs/Arquitetura.md) · [Validação e limites](docs/Validacao.md)

Os modelos editáveis estão em assets/models/blender, as exportações em assets/models, as texturas em assets/textures e os efeitos em assets/audio. Os geradores Python só são necessários para recriar os recursos. O jogo usa os arquivos já produzidos.
