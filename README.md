# EonLux 🌌

**EonLux** é uma distribuição Linux customizada, baseada no **Debian 13 (Trixie)** e no ambiente gráfico **XFCE**, projetada especificamente para **revitalizar computadores legados**. 

Desenvolvida tendo como principal hardware de referência o *Acer Aspire D260* (Intel Atom, 1-2GB de RAM), a EonLux foca em entregar uma experiência de usuário moderna, fluida e visualmente impressionante, sem sacrificar a performance em máquinas com recursos limitados.

---

## ✨ Principais Características

### 🎨 Interface e Design Customizados
*   **Barra Superior Transparente:** Painel superior limpo, sem bordas e totalmente integrado ao papel de parede.
*   **Dock em Cápsula:** Uma dock flutuante no estilo *Glassmorphism*, otimizada para acesso rápido aos aplicativos favoritos.
*   **Menu Iniciar e Launchpad Próprios:** Menus construídos em Python/GTK para oferecer uma navegação suave, rápida e categorizada.
*   **Tema Unificado:** Janelas, menus e botões seguem um design coeso com paleta de cores em tons de azul escuro e ciano (Dark Mode nativo).

### 🚀 Otimização Extrema para Hardware Legado
*   **Baixo Consumo de RAM:** Remoção de serviços desnecessários (CUPS, clientes de e-mail, Avahi, ModemManager) para liberar memória.
*   **ZRAM Ativado:** Compressão de memória Swap na própria RAM, evitando o uso lento do disco rígido (HDD).
*   **EarlyOOM:** Gerenciamento inteligente de memória para evitar congelamentos do sistema em situações de estresse.
*   **Kernel e Init Otimizados:** Ajustes finos para inicialização rápida em processadores single/dual-core.

### 🛠️ Aplicativos Exclusivos
*   **Eonlux Care Center:** Central de controle para gerenciar o sistema e limpar arquivos temporários.
*   **Eonlux Safe Guard:** Ferramenta de segurança e privacidade integrada.
*   **Eonlux Store:** Gerenciador de pacotes simplificado.
*   **Eonlux Shell:** Terminal customizado com visual moderno.

<!-- 
[ESPAÇO RESERVADO PARA SCREENSHOTS]
Quando o projeto estiver mais maduro, adicione imagens aqui no formato:
![Área de Trabalho](link-da-imagem.png)
![Menu Iniciar](link-da-imagem.png)
-->

---

## 💻 Hardware Alvo (Requisitos Mínimos)

O EonLux foi desenhado para rodar onde outros sistemas falham:
*   **Processador:** Intel Atom, Celeron ou equivalentes (1.0 GHz+)
*   **Memória RAM:** 1 GB (Recomendado 2 GB para navegação web fluida)
*   **Armazenamento:** 8 GB (HDD ou SSD)
*   **Arquitetura:** amd64 (64-bit)

---

## 📥 Como Baixar e Instalar

Como o projeto está em desenvolvimento ativo, as ISOs são geradas automaticamente via GitHub Actions a cada atualização bem-sucedida.

1. Acesse a aba **[Actions](https://github.com/Dirgoro/EonLux/actions)** no repositório.
2. Clique no workflow mais recente com o ícone verde (build bem-sucedido).
3. Role até a parte inferior da página e baixe o artefato **`eonlux-iso`**.
4. Descompacte o arquivo `.zip` para obter a imagem `.iso`.
5. Grave a ISO em um pendrive (mínimo 8GB) usando ferramentas como **BalenaEtcher**, **Ventoy** ou o comando `dd` no Linux:
   ```bash
   sudo dd if=eonlux.iso of=/dev/sdX bs=4M status=progress && sync
