# Guilty as Sin

> *"As desculpas passam. A culpa fica."*

**Guilty as Sin** é um jogo 2D de terror psicológico e investigação desenvolvido na **Godot Engine** para a **II GameJam ValeTech**[cite: 1]. Na pele de **Luke Maggs**, você explora corredores sombrios e fragmentos de memória munido apenas de uma lanterna, examinando evidências físicas e desvendando palavras-chave para abrir caminho através da história[cite: 1].

🔗 **Jogue agora no itch.io:** [lucas-magalhaes.itch.io/guiltyassin](https://lucas-magalhaes.itch.io/guiltyassin)

---

## 🎮 Sobre o Jogo

Ambientado em um espaço opressivo moldado por lembranças fragmentadas, **Guilty as Sin** coloca o jogador diante de registros, cartas, relatórios e objetos pessoais ligados a eventos do passado de Luke Maggs[cite: 1]. A narrativa se constrói pelo contraste entre os fatos documentados nas evidências e as justificativas em primeira pessoa do protagonista — cabendo ao jogador investigar cada pista e montar as peças para avançar.

* **Gênero:** Terror Psicológico / Investigação 2D[cite: 1]
* **Duração média:** ~30 minutos[cite: 1]
* **Idiomas:** Português (Brasil) e Inglês[cite: 1]
* **Plataformas:** Windows (`x64`) e Linux (`x86_64`)[cite: 1]

---

## ⚙️ Mecânicas Principais

* **Exploração e Lanterna Direcional:** Navegação top-down por ambientes escuros utilizando o mouse para mirar o feixe de luz e gerenciar o uso da lanterna durante a exploração[cite: 1].
* **Inspeção de Evidências (`ItemViewer`):** Coleta e exame detalhado de documentos, fotografias, gravações e objetos de cena com texto formatado e comentários internos do protagonista.
* **Sistema de Medo e Bateria:** Mecânicas de tensão ligadas à visibilidade, gerenciamento da bateria da lanterna e efeitos visuais de vinheta conforme o nível de medo aumenta.
* **Puzzles de Palavra-Chave e Portas Trancadas:** Desbloqueio de passagens e progressão narrativa por meio de senhas e chaves descobertas na leitura atenta das pistas[cite: 1].
* **Localização Bilíngue (PT-BR / EN):** Sistema de tradução integrado via arquivos CSV, alternando textos de interface, documentos e diálogos dinamicamente[cite: 1].
* **Sistema de Save por Slots:** Salvamento e carregamento de progresso em múltiplos slots com persistência em JSON.

---

## 🕹️ Controles

| Tecla / Botão | Ação |
| :--- | :--- |
| **W A S D** / **Setas** | Movimentar o personagem |
| **Mouse** | Mirar a lanterna |
| **Botão Direito do Mouse** | Ligar / desligar a lanterna |
| **E** | Interagir / Fechar inspeção |
| **ESC** | Fechar janela / Pausar jogo[cite: 1] |

---

## 🛠️ Tecnologias Utilizadas

* **Engine:** [Godot Engine](https://godotengine.org/) (GDScript)[cite: 1]
* **Interface e Narrativa:** `RichTextLabel` com BBCode, `CanvasLayer` para HUD/efeitos e localização via CSV
* **Persistência:** Sistema de save em JSON

---

## 👥 Equipe — Blueberry

* **Desenvolvimento:** Lucas Magalhães[cite: 1]
* **Game Design:** Luiz Amaral[cite: 1]
* **História e Elementos:** Vagner Vilck[cite: 1]
* **Artes:** Mary Gabriely[cite: 1]
* **Músicas:** Marcio Ferreira[cite: 1]

---

## 📦 Recursos e Créditos Externos

* **Sprite do Jogador:** *Animated Top-Down Survivor Player* (OpenGameArt)[cite: 1]
* **Arte Auxiliar:** Google Gemini[cite: 1]
* **Efeitos Sonoros (SFX):** *Inventory Sound Effects*, *3 Item Sounds*, *Menu Selection Click*, *Grass Foot Step Sounds*, *UI Sound Effects Library*, *JRPG Style UI Sounds*, *Fireplace Sound Loop*, *Background Rumble Noise*, *Rain and Thunder Loop*[cite: 1]
* **Fontes:** *Nightmare 5*, *Damned Deluxe*, *The Gonjuring*[cite: 1]

---

## 🚀 Como Executar o Projeto Localmente

1. Clone este repositório:
   ```bash
   git clone [https://github.com/seu-usuario/guilty-as-sin.git](https://github.com/seu-usuario/guilty-as-sin.git)
